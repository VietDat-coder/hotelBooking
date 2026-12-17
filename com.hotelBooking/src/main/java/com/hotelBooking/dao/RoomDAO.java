package com.hotelBooking.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;

import com.hotelBooking.util.DBConnection;

/**
 * Reads optional physical-room data for legacy schemas. Current inventory is
 * tracked by room_types; migration V3 removes the physical rooms tables.
 */
public class RoomDAO {

	/**
	 * Đếm phòng theo trạng thái, dùng tồn kho loại phòng nếu không có bảng rooms.
	 */
	public java.util.Map<String, Integer> countStatusesByOwner(int ownerId) {
		java.util.Map<String, Integer> result = new java.util.LinkedHashMap<>();
		result.put("available", 0);
		result.put("occupied", 0);
		result.put("maintenance", 0);

		String sql = "SELECT r.status, COUNT(*) AS room_count " + "FROM rooms r "
				+ "JOIN hotels h ON h.id = r.hotel_id " + "WHERE h.owner_id = ? "
				+ "GROUP BY r.status";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, ownerId);
			try (ResultSet rs = ps.executeQuery()) {
				while (rs.next()) {
					String status = rs.getString("status");
					int count = rs.getInt("room_count");
					if ("AVAILABLE".equals(status)) {
						result.put("available", count);
					} else if ("OCCUPIED".equals(status)) {
						result.put("occupied", count);
					} else if ("MAINTENANCE".equals(status)) {
						result.put("maintenance", count);
					}
				}
			}
		} catch (SQLException e) {
			if (isMissingTable(e)) {
				LOGGER.info("Physical rooms table is not installed; using room-type inventory.");
			} else {
				LOGGER.log(Level.SEVERE, "countStatusesByOwner() ownerId=" + ownerId, e);
			}
		}

		int physicalRoomCount = result.get("available") + result.get("occupied") + result.get("maintenance");
		if (physicalRoomCount == 0) {
			String fallbackSql = "SELECT COALESCE(SUM(rt.total_rooms), 0) AS total_rooms, "
					+ "COALESCE((SELECT SUM(b.num_rooms) FROM bookings b "
					+ "JOIN hotels bh ON bh.id = b.hotel_id "
					+ "WHERE bh.owner_id = ? AND b.status IN ('CONFIRMED','CHECKED_IN') "
					+ "AND b.check_in <= CURDATE() AND b.check_out > CURDATE()), 0) AS booked_rooms "
					+ "FROM room_types rt JOIN hotels h ON h.id = rt.hotel_id "
					+ "WHERE h.owner_id = ? AND rt.status = 'ACTIVE'";
			try (Connection conn = DBConnection.getConnection();
					PreparedStatement ps = conn.prepareStatement(fallbackSql)) {
				ps.setInt(1, ownerId);
				ps.setInt(2, ownerId);
				try (ResultSet rs = ps.executeQuery()) {
					if (rs.next()) {
						int total = rs.getInt("total_rooms");
						int booked = rs.getInt("booked_rooms");
						result.put("available", Math.max(0, total - booked));
						result.put("occupied", Math.max(0, booked));
					}
				}
			} catch (SQLException e) {
				LOGGER.log(Level.SEVERE, "countStatusesByOwner() fallback ownerId=" + ownerId, e);
			}
		}
		return result;
	}

	private static final Logger LOGGER = Logger.getLogger(RoomDAO.class.getName());

	// ==========================================================
	// LẤY DANH SÁCH PHÒNG CỦA MỘT LOẠI PHÒNG
	// ==========================================================

	/** Returns physical rooms for a room type, or an empty list when the table is absent. */
	public List<java.util.Map<String, Object>> findByRoomType(int roomTypeId) {
		List<java.util.Map<String, Object>> list = new ArrayList<>();
		String sql = "SELECT id, hotel_id, room_type_id, room_number, floor, status, notes, created_at "
				+ "FROM rooms WHERE room_type_id = ? ORDER BY floor, room_number";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, roomTypeId);
			try (ResultSet rs = ps.executeQuery()) {
				while (rs.next()) {
					java.util.Map<String, Object> row = new java.util.LinkedHashMap<>();
					row.put("id", rs.getInt("id"));
					row.put("hotelId", rs.getInt("hotel_id"));
					row.put("roomTypeId", rs.getInt("room_type_id"));
					row.put("roomNumber", rs.getString("room_number"));
					row.put("floor", rs.getInt("floor"));
					row.put("status", rs.getString("status"));
					row.put("notes", rs.getString("notes"));
					list.add(row);
				}
			}
		} catch (SQLException e) {
			if (!isMissingTable(e)) {
				LOGGER.log(Level.SEVERE, "findByRoomType() roomTypeId=" + roomTypeId, e);
			}
		}
		return list;
	}

	private static boolean isMissingTable(SQLException e) {
		return e.getErrorCode() == 1146 || "42S02".equals(e.getSQLState());
	}

	/**
	 * Lấy danh sách phòng AVAILABLE của một loại phòng. Dùng khi muốn assign phòng
	 * cho booking mới.
	 */
	public List<java.util.Map<String, Object>> findAvailableByRoomType(int roomTypeId) {
		List<java.util.Map<String, Object>> list = new ArrayList<>();
		String sql = "SELECT id, room_number, floor " + "FROM rooms WHERE room_type_id = ? AND status = 'AVAILABLE' "
				+ "ORDER BY floor, room_number LIMIT 20";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, roomTypeId);
			try (ResultSet rs = ps.executeQuery()) {
				while (rs.next()) {
					java.util.Map<String, Object> row = new java.util.LinkedHashMap<>();
					row.put("id", rs.getInt("id"));
					row.put("roomNumber", rs.getString("room_number"));
					row.put("floor", rs.getInt("floor"));
					list.add(row);
				}
			}
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "findAvailableByRoomType() roomTypeId=" + roomTypeId, e);
		}
		return list;
	}

	/**
	 * Lấy danh sách phòng AVAILABLE thực tế trong một khoảng ngày cụ thể (check
	 * overlap).
	 */
	public List<java.util.Map<String, Object>> findAvailableByRoomTypeAndDates(int roomTypeId,
			java.time.LocalDate checkIn, java.time.LocalDate checkOut) {
		List<java.util.Map<String, Object>> list = new ArrayList<>();
		String sql = "SELECT id, room_number, floor " + "FROM rooms "
				+ "WHERE room_type_id = ? AND status <> 'MAINTENANCE' " + "  AND id NOT IN ("
				+ "      SELECT DISTINCT b.room_id FROM bookings b "
				+ "      WHERE room_type_id = ? AND status IN ('PENDING', 'CONFIRMED', 'CHECKED_IN') "
				+ "        AND b.room_id IS NOT NULL " + "        AND b.check_in < ? AND b.check_out > ?"
				+ "        AND b.id NOT IN (SELECT booking_id FROM booking_rooms WHERE room_id=b.room_id)" + "  ) "
				+ "AND NOT EXISTS (SELECT 1 FROM booking_rooms br JOIN bookings b ON b.id=br.booking_id "
				+ "WHERE br.room_id=rooms.id AND b.status IN ('PENDING','CONFIRMED','CHECKED_IN') "
				+ "AND b.check_in < ? AND b.check_out > ?) "
				+ "ORDER BY floor, room_number";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, roomTypeId);
			ps.setInt(2, roomTypeId);
			ps.setDate(3, java.sql.Date.valueOf(checkOut));
			ps.setDate(4, java.sql.Date.valueOf(checkIn));
			ps.setDate(5, java.sql.Date.valueOf(checkOut));
			ps.setDate(6, java.sql.Date.valueOf(checkIn));
			try (ResultSet rs = ps.executeQuery()) {
				while (rs.next()) {
					java.util.Map<String, Object> row = new java.util.LinkedHashMap<>();
					row.put("id", rs.getInt("id"));
					row.put("roomNumber", rs.getString("room_number"));
					row.put("floor", rs.getInt("floor"));
					list.add(row);
				}
			}
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "findAvailableByRoomTypeAndDates() roomTypeId=" + roomTypeId, e);
		}
		return list;
	}

	public int countPhysicalRoomsByRoomType(int roomTypeId) {
		String sql = "SELECT COUNT(*) FROM rooms WHERE room_type_id=?";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, roomTypeId);
			try (ResultSet rs = ps.executeQuery()) {
				return rs.next() ? rs.getInt(1) : 0;
			}
		} catch (SQLException e) {
			if (isMissingTable(e)) {
				LOGGER.info("Physical rooms table is not installed; using room-type inventory.");
				return 0;
			}
			LOGGER.log(Level.SEVERE, "countPhysicalRoomsByRoomType() roomTypeId=" + roomTypeId, e);
			return -1;
		}
	}

	/**
	 * Lấy số phòng (room_number) của một booking cụ thể. Dùng để hiển thị "Phòng
	 * Stan 103" trong xác nhận đặt phòng.
	 *
	 * @return room_number hoặc null nếu chưa assign
	 */
	public String getRoomNumberByBooking(int bookingId) {
		String sql = "SELECT r.room_number FROM bookings b " + "JOIN rooms r ON b.room_id = r.id " + "WHERE b.id = ?";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, bookingId);
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					return rs.getString("room_number");
				}
			}
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "getRoomNumberByBooking() bookingId=" + bookingId, e);
		}
		return null;
	}

	/**
	 * Assign phòng vật lý còn trống cho toàn bộ số phòng của booking.
	 *
	 * @return room_number đã assign, hoặc null nếu không còn phòng
	 */
	public String assignRoomToBooking(int bookingId, int roomTypeId) {
		java.time.LocalDate checkIn;
		java.time.LocalDate checkOut;
		int roomCount;
		String sql = "SELECT check_in, check_out, num_rooms FROM bookings WHERE id=? AND room_type_id=?";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, bookingId);
			ps.setInt(2, roomTypeId);
			try (ResultSet rs = ps.executeQuery()) {
				if (!rs.next()) {
					return null;
				}
				checkIn = rs.getDate("check_in").toLocalDate();
				checkOut = rs.getDate("check_out").toLocalDate();
				roomCount = rs.getInt("num_rooms");
			}
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "assignRoomToBooking() bookingId=" + bookingId, e);
			return null;
		}

		List<java.util.Map<String, Object>> available = findAvailableByRoomTypeAndDates(roomTypeId, checkIn, checkOut);
		if (available.size() < roomCount) {
			return null;
		}
		List<Integer> roomIds = new ArrayList<>();
		List<String> roomNumbers = new ArrayList<>();
		for (int i = 0; i < roomCount; i++) {
			roomIds.add((Integer) available.get(i).get("id"));
			roomNumbers.add((String) available.get(i).get("roomNumber"));
		}
		return assignSpecificRoomsToBooking(bookingId, roomIds) != null ? String.join(", ", roomNumbers) : null;
	}

	/**
	 * Gán danh sách phòng cụ thể vào booking sau khi kiểm tra lại trong transaction.
	 */
	public String assignSpecificRoomsToBooking(int bookingId, List<Integer> roomIds) {
		if (roomIds == null || roomIds.isEmpty() || new java.util.HashSet<>(roomIds).size() != roomIds.size()) {
			return null;
		}
		Connection conn = null;
		try {
			conn = DBConnection.getConnection();
			conn.setAutoCommit(false);

			int roomTypeId;
			int hotelId;
			int expectedCount;
			java.time.LocalDate checkIn;
			java.time.LocalDate checkOut;
			try (PreparedStatement ps = conn.prepareStatement(
					"SELECT room_type_id, hotel_id, num_rooms, check_in, check_out, status "
							+ "FROM bookings WHERE id=? FOR UPDATE")) {
				ps.setInt(1, bookingId);
				try (ResultSet rs = ps.executeQuery()) {
					if (!rs.next() || !("PENDING".equals(rs.getString("status"))
							|| "CONFIRMED".equals(rs.getString("status")))) {
						conn.rollback();
						return null;
					}
					roomTypeId = rs.getInt("room_type_id");
					hotelId = rs.getInt("hotel_id");
					expectedCount = rs.getInt("num_rooms");
					checkIn = rs.getDate("check_in").toLocalDate();
					checkOut = rs.getDate("check_out").toLocalDate();
				}
			}
			if (roomIds.size() != expectedCount) {
				conn.rollback();
				return null;
			}

			List<String> rNumbers = new ArrayList<>();
			List<Integer> assignedRoomIds = new ArrayList<>();
			StringBuilder inClause = new StringBuilder();
			for (int i = 0; i < roomIds.size(); i++) {
				inClause.append("?");
				if (i < roomIds.size() - 1) {
					inClause.append(",");
				}
			}
			String sql = "SELECT r.id, r.room_number FROM rooms r WHERE r.id IN (" + inClause
					+ ") AND r.room_type_id=? AND r.hotel_id=? AND r.status='AVAILABLE' "
					+ "AND NOT EXISTS (SELECT 1 FROM booking_rooms br JOIN bookings b ON b.id=br.booking_id "
					+ "WHERE br.room_id=r.id AND b.id<>? AND b.status IN ('PENDING','CONFIRMED','CHECKED_IN') "
					+ "AND b.check_in < ? AND b.check_out > ?) "
					+ "AND NOT EXISTS (SELECT 1 FROM bookings b WHERE b.room_id=r.id AND b.id<>? "
					+ "AND b.status IN ('PENDING','CONFIRMED','CHECKED_IN') AND b.check_in < ? AND b.check_out > ? "
					+ "AND NOT EXISTS (SELECT 1 FROM booking_rooms br WHERE br.booking_id=b.id AND br.room_id=r.id)) "
					+ "ORDER BY r.floor, r.room_number FOR UPDATE";
			try (PreparedStatement ps = conn.prepareStatement(sql)) {
				for (int i = 0; i < roomIds.size(); i++) {
					ps.setInt(i + 1, roomIds.get(i));
				}
				int index = roomIds.size() + 1;
				ps.setInt(index++, roomTypeId);
				ps.setInt(index++, hotelId);
				ps.setInt(index++, bookingId);
				ps.setDate(index++, java.sql.Date.valueOf(checkOut));
				ps.setDate(index++, java.sql.Date.valueOf(checkIn));
				ps.setInt(index++, bookingId);
				ps.setDate(index++, java.sql.Date.valueOf(checkOut));
				ps.setDate(index, java.sql.Date.valueOf(checkIn));
				try (ResultSet rs = ps.executeQuery()) {
					while (rs.next()) {
						assignedRoomIds.add(rs.getInt("id"));
						rNumbers.add(rs.getString("room_number"));
					}
				}
			}
			if (rNumbers.size() != expectedCount) {
				conn.rollback();
				return null;
			}

			try (PreparedStatement ps = conn.prepareStatement(
					"INSERT INTO booking_rooms (booking_id, room_id) VALUES (?, ?)")) {
				for (Integer roomId : assignedRoomIds) {
					ps.setInt(1, bookingId);
					ps.setInt(2, roomId);
					ps.addBatch();
				}
				ps.executeBatch();
			}
			try (PreparedStatement ps = conn.prepareStatement("UPDATE bookings SET room_id=? WHERE id=?")) {
				ps.setInt(1, assignedRoomIds.get(0));
				ps.setInt(2, bookingId);
				if (ps.executeUpdate() != 1) {
					conn.rollback();
					return null;
				}
			}

			if (rNumbers.size() > 1) {
				String appendNotes = " [Phòng được xếp: " + String.join(", ", rNumbers) + "]";
				String updateSpecial = "UPDATE bookings SET special_request = CONCAT(IFNULL(special_request,''), ?) WHERE id = ?";
				try (PreparedStatement ps = conn.prepareStatement(updateSpecial)) {
					ps.setString(1, appendNotes);
					ps.setInt(2, bookingId);
					ps.executeUpdate();
				}
			}

			conn.commit();
			LOGGER.info(
					"assignSpecificRoomsToBooking: booking=" + bookingId + " assigned " + rNumbers.size() + " rooms.");
			return String.join(", ", rNumbers);

		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "assignSpecificRoomsToBooking() thất bại", e);
			if (conn != null) {
				try {
					conn.rollback();
				} catch (SQLException ignored) {
				}
			}
		} finally {
			if (conn != null) {
				try {
					conn.setAutoCommit(true);
					conn.close();
				} catch (SQLException ignored) {
				}
			}
		}
		return null;
	}

	// ==========================================================
	// THÊM PHÒNG MỚI
	// ==========================================================

	/**
	 * Thêm một phòng cụ thể mới vào loại phòng.
	 *
	 * @return id mới hoặc -1 nếu thất bại
	 */
	public int insert(int roomTypeId, String roomNumber, int floor) {
		// Query hotel_id from room_types first
		int hotelId = -1;
		String getHotelSql = "SELECT hotel_id FROM room_types WHERE id = ?";
		try (Connection conn = DBConnection.getConnection();
				PreparedStatement ps = conn.prepareStatement(getHotelSql)) {
			ps.setInt(1, roomTypeId);
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					hotelId = rs.getInt("hotel_id");
				}
			}
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "insert() - get hotel_id failed", e);
			return -1;
		}

		if (hotelId == -1) {
			LOGGER.log(Level.SEVERE, "insert() failed: cannot find hotel_id for roomTypeId=" + roomTypeId);
			return -1;
		}

		String sql = "INSERT IGNORE INTO rooms (hotel_id, room_type_id, room_number, floor) VALUES (?, ?, ?, ?)";
		try (Connection conn = DBConnection.getConnection();
				PreparedStatement ps = conn.prepareStatement(sql, java.sql.Statement.RETURN_GENERATED_KEYS)) {
			ps.setInt(1, hotelId);
			ps.setInt(2, roomTypeId);
			ps.setString(3, roomNumber);
			ps.setInt(4, floor);
			ps.executeUpdate();
			try (ResultSet rs = ps.getGeneratedKeys()) {
				if (rs.next()) {
					return rs.getInt(1);
				}
			}
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "insert() room thất bại roomTypeId=" + roomTypeId, e);
		}
		return -1;
	}
}
