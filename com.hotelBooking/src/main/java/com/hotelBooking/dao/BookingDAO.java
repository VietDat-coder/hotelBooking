package com.hotelBooking.dao;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Timestamp;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;

import com.hotelBooking.model.Booking;
import com.hotelBooking.model.Payment;
import com.hotelBooking.util.DBConnection;


public class BookingDAO {

	private static final Logger LOGGER = Logger.getLogger(BookingDAO.class.getName());

	private static final String SELECT_FULL = "SELECT b.id, b.customer_id, b.hotel_id, b.room_type_id, b.room_id, "
			+ "       b.check_in, b.check_out, b.num_guests, b.num_rooms, "
			+ "       b.total_price, b.status, b.cancel_reason, b.special_request, "
			+ "       b.created_at, b.updated_at, " + "       u.full_name  AS customer_name, "
			+ "       u.phone      AS customer_phone, " + "       u.email      AS customer_email, "
			+ "       h.name       AS hotel_name, " + "       h.address    AS hotel_address, "
			+ "       ho.full_name AS owner_name, " + "       ho.phone     AS owner_phone, "
			+ "       ho.email     AS owner_email, " + "       rt.name      AS room_type_name, "
			+ "       (SELECT image_url FROM room_type_images "
			+ "        WHERE room_type_id = b.room_type_id AND is_primary = 1 LIMIT 1) AS room_image, "
			+ "       p.status     AS pay_status, " + "       p.method     AS pay_method, "
			+ "       p.amount     AS pay_amount " + "FROM bookings b " + "JOIN users      u  ON b.customer_id  = u.id "
			+ "JOIN hotels     h  ON b.hotel_id     = h.id " + "JOIN users      ho ON h.owner_id     = ho.id "
			+ "JOIN room_types rt ON b.room_type_id = rt.id " + "LEFT JOIN payments p ON p.booking_id = b.id ";

	/** Cập nhật ngày check-out và tổng tiền */
	public boolean updateCheckoutAndPrice(int bookingId, LocalDate newCheckOut, BigDecimal newTotalPrice) {
		String sql = "UPDATE bookings SET check_out = ?, total_price = ?, updated_at = NOW() WHERE id = ?";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setDate(1, Date.valueOf(newCheckOut));
			ps.setBigDecimal(2, newTotalPrice);
			ps.setInt(3, bookingId);
			return ps.executeUpdate() > 0;
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "updateCheckoutAndPrice() bookingId=" + bookingId, e);
		}
		return false;
	}

	// ==========================================================
	// PHASE 5 – CHECK PHÒNG CÒN TRỐNG (BUSINESS LOGIC QUAN TRỌNG)
	// ==========================================================


	public boolean checkAvailability(int roomTypeId, LocalDate checkIn, LocalDate checkOut, int numRoomsRequested,
			int excludeBookingId) {
		try (Connection conn = DBConnection.getConnection()) {
			return hasAvailability(conn, roomTypeId, checkIn, checkOut, numRoomsRequested, excludeBookingId, false);
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "checkAvailability() thất bại", e);
			return false;
		}
	}

	private boolean hasAvailability(Connection conn, int roomTypeId, LocalDate checkIn, LocalDate checkOut,
			int requestedRooms, int excludeBookingId, boolean lockRoomType) throws SQLException {
		String roomTypeSql = "SELECT total_rooms FROM room_types WHERE id=? AND status='ACTIVE'"
				+ (lockRoomType ? " FOR UPDATE" : "");
		int totalRooms;
		try (PreparedStatement ps = conn.prepareStatement(roomTypeSql)) {
			ps.setInt(1, roomTypeId);
			try (ResultSet rs = ps.executeQuery()) {
				if (!rs.next()) {
					return false;
				}
				totalRooms = rs.getInt("total_rooms");
			}
		}

		String bookedSql = "SELECT COALESCE(SUM(num_rooms), 0) AS booked_rooms FROM bookings "
				+ "WHERE room_type_id=? AND status IN ('PENDING','CONFIRMED','CHECKED_IN') "
				+ "AND check_in < ? AND check_out > ? AND id <> ?";
		try (PreparedStatement ps = conn.prepareStatement(bookedSql)) {
			ps.setInt(1, roomTypeId);
			ps.setDate(2, Date.valueOf(checkOut));
			ps.setDate(3, Date.valueOf(checkIn));
			ps.setInt(4, excludeBookingId);
			try (ResultSet rs = ps.executeQuery()) {
				int bookedRooms = rs.next() ? rs.getInt("booked_rooms") : totalRooms;
				int availableRooms = totalRooms - bookedRooms;
				LOGGER.info(String.format(
						"checkAvailability: roomType=%d, total=%d, booked=%d, available=%d, requested=%d",
						roomTypeId, totalRooms, bookedRooms, availableRooms, requestedRooms));
				return availableRooms >= requestedRooms;
			}
		}
	}

	// ==========================================================
	// TẠO BOOKING MỚI 
	// ==========================================================

	public Booking create(Booking booking) {
		String sql = "INSERT INTO bookings " + "  (customer_id, hotel_id, room_type_id, check_in, check_out, "
				+ "   num_guests, num_rooms, total_price, status, special_request) "
				+ "VALUES (?, ?, ?, ?, ?, ?, ?, ?, 'PENDING', ?)";

		try (Connection conn = DBConnection.getConnection();
				PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

			ps.setInt(1, booking.getCustomerId());
			ps.setInt(2, booking.getHotelId());
			ps.setInt(3, booking.getRoomTypeId());
			ps.setDate(4, Date.valueOf(booking.getCheckIn()));
			ps.setDate(5, Date.valueOf(booking.getCheckOut()));
			ps.setInt(6, booking.getNumGuests());
			ps.setInt(7, booking.getNumRooms());
			ps.setBigDecimal(8, booking.getTotalPrice());
			ps.setString(9, booking.getSpecialRequest());

			int affected = ps.executeUpdate();
			if (affected == 0) {
				LOGGER.severe("create(): INSERT trả 0 rows affected!");
				return null;
			}

			int newId;
			try (ResultSet rs = ps.getGeneratedKeys()) {
				if (!rs.next()) {
					LOGGER.severe("create(): getGeneratedKeys() trống!");
					return null;
				}
				newId = rs.getInt(1);
			}

			LOGGER.info("create(): INSERT booking thành công, id=" + newId + ". Đọc lại từ DB...");


			Booking result = findById(newId);
			if (result == null) {
				LOGGER.severe("create(): findById(" + newId + ") trả null! "
						+ "Booking đã INSERT nhưng SELECT_FULL JOIN thất bại.");
			}
			return result;

		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE,
					"create() booking thất bại! SQLState=" + e.getSQLState() + " ErrorCode=" + e.getErrorCode()
							+ " Message=" + e.getMessage() + " [customer=" + booking.getCustomerId() + ", hotel="
							+ booking.getHotelId() + ", roomType=" + booking.getRoomTypeId() + "]",
					e);
		}
		return null;
	}


	public int createPending(Booking booking) {
		String sql = "INSERT INTO bookings " + "  (customer_id, hotel_id, room_type_id, check_in, check_out, "
				+ "   num_guests, num_rooms, total_price, status, special_request) "
				+ "VALUES (?, ?, ?, ?, ?, ?, ?, ?, 'PENDING', ?)";

		Connection conn = null;
		try {
			conn = DBConnection.getConnection();
			conn.setAutoCommit(false);
			if (!hasAvailability(conn, booking.getRoomTypeId(), booking.getCheckIn(), booking.getCheckOut(),
					booking.getNumRooms(), -1, true)) {
				conn.rollback();
				return -2;
			}
			int newId;
			try (PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
				ps.setInt(1, booking.getCustomerId());
				ps.setInt(2, booking.getHotelId());
				ps.setInt(3, booking.getRoomTypeId());
				ps.setDate(4, Date.valueOf(booking.getCheckIn()));
				ps.setDate(5, Date.valueOf(booking.getCheckOut()));
				ps.setInt(6, booking.getNumGuests());
				ps.setInt(7, booking.getNumRooms());
				ps.setBigDecimal(8, booking.getTotalPrice());
				ps.setString(9, booking.getSpecialRequest());

				ps.executeUpdate();
				try (ResultSet rs = ps.getGeneratedKeys()) {
					if (!rs.next()) {
						conn.rollback();
						return -1;
					}
					newId = rs.getInt(1);
				}
			}
			conn.commit();
			return newId;
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "createPending() thất bại! SQLState=" + e.getSQLState() + " ErrorCode="
					+ e.getErrorCode() + " Message=" + e.getMessage(), e);
			DBConnection.rollback(conn);
		} finally {
			if (conn != null) {
				try {
					conn.setAutoCommit(true);
				} catch (SQLException e) {
					LOGGER.log(Level.WARNING, "createPending() reset auto-commit failed.", e);
				}
				DBConnection.closeConnection(conn);
			}
		}
		return -1;
	}

	// ==========================================================
	// TÌM KIẾM BOOKING
	// ==========================================================

	public Booking findById(int id) {
		String sql = SELECT_FULL + "WHERE b.id = ?";

		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setInt(1, id);
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					return mapRow(rs);
				}
			}

		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "findById() id=" + id, e);
		}
		return null;
	}


	public List<Booking> findByCustomer(int customerId, String status, int offset, int limit) {
		List<Booking> list = new ArrayList<>();

		StringBuilder sql = new StringBuilder(SELECT_FULL + "WHERE b.customer_id = ? ");
		List<Object> params = new ArrayList<>();
		params.add(customerId);

		if (status != null && !status.isEmpty()) {
			sql.append("AND b.status = ? ");
			params.add(status);
		}
		sql.append("ORDER BY b.created_at DESC LIMIT ? OFFSET ?");
		params.add(limit);
		params.add(offset);

		try (Connection conn = DBConnection.getConnection();
				PreparedStatement ps = conn.prepareStatement(sql.toString())) {

			for (int i = 0; i < params.size(); i++) {
				ps.setObject(i + 1, params.get(i));
			}

			try (ResultSet rs = ps.executeQuery()) {
				while (rs.next()) {
					list.add(mapRow(rs));
				}
			}

		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "findByCustomer() customerId=" + customerId, e);
		}
		return list;
	}

	public int countByCustomer(int customerId, String status) {
		StringBuilder sql = new StringBuilder("SELECT COUNT(*) FROM bookings b WHERE b.customer_id = ? ");
		List<Object> params = new ArrayList<>();
		params.add(customerId);

		if (status != null && !status.isEmpty()) {
			sql.append("AND b.status = ? ");
			params.add(status);
		}

		try (Connection conn = DBConnection.getConnection();
				PreparedStatement ps = conn.prepareStatement(sql.toString())) {

			for (int i = 0; i < params.size(); i++) {
				ps.setObject(i + 1, params.get(i));
			}
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					return rs.getInt(1);
				}
			}

		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "countByCustomer() thất bại", e);
		}
		return 0;
	}


	public List<Booking> findByHotel(int hotelId, String status, int offset, int limit) {
		List<Booking> list = new ArrayList<>();

		StringBuilder sql = new StringBuilder(SELECT_FULL + "WHERE b.hotel_id = ? ");
		List<Object> params = new ArrayList<>();
		params.add(hotelId);

		if (status != null && !status.isEmpty()) {
			sql.append("AND b.status = ? ");
			params.add(status);
		}
		sql.append("ORDER BY b.created_at DESC LIMIT ? OFFSET ?");
		params.add(limit);
		params.add(offset);

		try (Connection conn = DBConnection.getConnection();
				PreparedStatement ps = conn.prepareStatement(sql.toString())) {

			for (int i = 0; i < params.size(); i++) {
				ps.setObject(i + 1, params.get(i));
			}

			try (ResultSet rs = ps.executeQuery()) {
				while (rs.next()) {
					list.add(mapRow(rs));
				}
			}

		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "findByHotel() hotelId=" + hotelId, e);
		}
		return list;
	}

	// ==========================================================
	// CẬP NHẬT TRẠNG THÁI
	// ==========================================================

	public boolean cancelByCustomer(int bookingId, int customerId, String reason) {
		String sql = "UPDATE bookings SET status='CANCELLED', cancel_reason=?, updated_at=NOW() "
				+ "WHERE id=? AND customer_id=? AND status IN ('PENDING','CONFIRMED')";

		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setString(1, reason);
			ps.setInt(2, bookingId);
			ps.setInt(3, customerId);
			return ps.executeUpdate() > 0;

		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "cancelByCustomer() bookingId=" + bookingId, e);
		}
		return false;
	}

	public boolean confirmByOwner(int bookingId, int hotelId) {
		String sql = "UPDATE bookings SET status='CONFIRMED', updated_at=NOW() "
				+ "WHERE id=? AND hotel_id=? AND status='PENDING'";

		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setInt(1, bookingId);
			ps.setInt(2, hotelId);
			return ps.executeUpdate() > 0;

		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "confirmByOwner() bookingId=" + bookingId, e);
		}
		return false;
	}


	public int createAndConfirm(Booking booking) {
		String insertSql = "INSERT INTO bookings " + "  (customer_id, hotel_id, room_type_id, check_in, check_out, "
				+ "   num_guests, num_rooms, total_price, status, special_request) "
				+ "VALUES (?, ?, ?, ?, ?, ?, ?, ?, 'CONFIRMED', ?)";
		String updateRoomsSql = "UPDATE room_types " + "SET available_rooms = GREATEST(0, available_rooms - ?) "
				+ "WHERE id = ?";

		Connection conn = null;
		try {
			conn = DBConnection.getConnection();
			conn.setAutoCommit(false);
			if (!hasAvailability(conn, booking.getRoomTypeId(), booking.getCheckIn(), booking.getCheckOut(),
					booking.getNumRooms(), -1, true)) {
				conn.rollback();
				return -2;
			}

			int newId;
			try (PreparedStatement ps = conn.prepareStatement(insertSql, Statement.RETURN_GENERATED_KEYS)) {
				ps.setInt(1, booking.getCustomerId());
				ps.setInt(2, booking.getHotelId());
				ps.setInt(3, booking.getRoomTypeId());
				ps.setDate(4, Date.valueOf(booking.getCheckIn()));
				ps.setDate(5, Date.valueOf(booking.getCheckOut()));
				ps.setInt(6, booking.getNumGuests());
				ps.setInt(7, booking.getNumRooms());
				ps.setBigDecimal(8, booking.getTotalPrice());
				ps.setString(9, booking.getSpecialRequest());
				ps.executeUpdate();

				try (ResultSet rs = ps.getGeneratedKeys()) {
					if (!rs.next()) {
						conn.rollback();
						LOGGER.severe("createAndConfirm(): getGeneratedKeys() rỗng!");
						return -1;
					}
					newId = rs.getInt(1);
				}
			}

			try (PreparedStatement ps = conn.prepareStatement(updateRoomsSql)) {
				ps.setInt(1, booking.getNumRooms());
				ps.setInt(2, booking.getRoomTypeId());
				ps.executeUpdate();
			}

			conn.commit();
			LOGGER.info("createAndConfirm(): booking #" + newId + " tạo thành công với CONFIRMED, bypass triggers.");
			return newId;

		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "createAndConfirm() thất bại! SQLState=" + e.getSQLState() + " ErrorCode="
					+ e.getErrorCode() + " Msg=" + e.getMessage(), e);
			if (conn != null) {
				try {
					conn.rollback();
				} catch (SQLException ex) {
					LOGGER.log(Level.SEVERE, "rollback thất bại", ex);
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
		return -1;
	}


	public boolean rejectByOwner(int bookingId, int hotelId, String reason) {
		String sql = "UPDATE bookings SET status='REJECTED', cancel_reason=?, updated_at=NOW() "
				+ "WHERE id=? AND hotel_id=? AND status='PENDING'";

		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setString(1, reason);
			ps.setInt(2, bookingId);
			ps.setInt(3, hotelId);
			return ps.executeUpdate() > 0;

		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "rejectByOwner() bookingId=" + bookingId, e);
		}
		return false;
	}


	public boolean updateStatus(int bookingId, Booking.Status newStatus) {
		String sql = "UPDATE bookings SET status=?, updated_at=NOW() WHERE id=?";

		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setString(1, newStatus.name());
			ps.setInt(2, bookingId);
			return ps.executeUpdate() > 0;

		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "updateStatus() bookingId=" + bookingId, e);
		}
		return false;
	}


	public boolean checkInByCustomer(int bookingId, int customerId) {
		String sql = "UPDATE bookings SET status='CHECKED_IN', updated_at=NOW() "
				+ "WHERE id=? AND customer_id=? AND status='CONFIRMED' AND check_in=CURDATE()";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, bookingId);
			ps.setInt(2, customerId);
			return ps.executeUpdate() > 0;
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "checkInByCustomer() bookingId=" + bookingId, e);
		}
		return false;
	}


	public List<Booking> findByOwner(int ownerId, String status, int offset, int limit) {
		List<Booking> list = new ArrayList<>();
		StringBuilder sql = new StringBuilder(SELECT_FULL + "WHERE h.owner_id = ? ");
		List<Object> params = new ArrayList<>();
		params.add(ownerId);
		if (status != null && !status.isEmpty()) {
			sql.append("AND b.status = ? ");
			params.add(status);
		}
		sql.append("ORDER BY b.created_at DESC LIMIT ? OFFSET ?");
		params.add(limit);
		params.add(offset);
		try (Connection conn = DBConnection.getConnection();
				PreparedStatement ps = conn.prepareStatement(sql.toString())) {
			for (int i = 0; i < params.size(); i++) {
				ps.setObject(i + 1, params.get(i));
			}
			try (ResultSet rs = ps.executeQuery()) {
				while (rs.next()) {
					list.add(mapRow(rs));
				}
			}
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "findByOwner() ownerId=" + ownerId, e);
		}
		return list;
	}


	public List<Booking> findTodayActionsByOwner(int ownerId) {
		List<Booking> list = new ArrayList<>();
		String sql = SELECT_FULL + "WHERE h.owner_id = ? " + "AND ((b.status = 'CONFIRMED' AND b.check_in = CURDATE()) "
				+ "OR (b.status = 'CHECKED_IN' AND b.check_out = CURDATE())) " + "ORDER BY b.check_in ASC";

		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, ownerId);
			try (ResultSet rs = ps.executeQuery()) {
				while (rs.next()) {
					list.add(mapRow(rs));
				}
			}
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "findTodayActionsByOwner() ownerId=" + ownerId, e);
		}
		return list;
	}

	public int countByOwner(int ownerId, String status) {
		StringBuilder sql = new StringBuilder(
				"SELECT COUNT(*) FROM bookings b JOIN hotels h ON b.hotel_id=h.id WHERE h.owner_id=? ");
		List<Object> params = new ArrayList<>();
		params.add(ownerId);
		if (status != null && !status.isEmpty()) {
			sql.append("AND b.status=? ");
			params.add(status);
		}
		try (Connection conn = DBConnection.getConnection();
				PreparedStatement ps = conn.prepareStatement(sql.toString())) {
			for (int i = 0; i < params.size(); i++) {
				ps.setObject(i + 1, params.get(i));
			}
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					return rs.getInt(1);
				}
			}
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "countByOwner() ownerId=" + ownerId, e);
		}
		return 0;
	}

	// ==========================================================
	// THỐNG KÊ – ADMIN / OWNER DASHBOARD
	// ==========================================================

	/** Tổng doanh thu của một hotel trong khoảng thời gian */
	public BigDecimal getTotalRevenue(int hotelId, LocalDate from, LocalDate to) {
		String sql = "SELECT COALESCE(SUM(b.total_price), 0) " + "FROM bookings b " + "WHERE b.hotel_id = ? "
				+ "  AND b.status IN ('CONFIRMED','CHECKED_IN','COMPLETED') "
				+ "  AND DATE(b.created_at) BETWEEN ? AND ?";

		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setInt(1, hotelId);
			ps.setDate(2, Date.valueOf(from));
			ps.setDate(3, Date.valueOf(to));
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					return rs.getBigDecimal(1);
				}
			}

		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "getTotalRevenue() thất bại", e);
		}
		return BigDecimal.ZERO;
	}

	/** Kiểm tra booking thuộc về customer (dùng trước thao tác nhạy cảm) */
	public boolean isBookingOwner(int bookingId, int customerId) {
		String sql = "SELECT 1 FROM bookings WHERE id=? AND customer_id=? LIMIT 1";

		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setInt(1, bookingId);
			ps.setInt(2, customerId);
			try (ResultSet rs = ps.executeQuery()) {
				return rs.next();
			}

		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "isBookingOwner() thất bại", e);
		}
		return false;
	}

	/**
	 * Lấy các booking đang active hôm nay (check-in hoặc đang ở) của một khách sạn.
	 * Dùng cho Room Status Board của owner.
	 */
	public List<Booking> findTodayByHotel(int hotelId) {
		String sql = SELECT_FULL + "WHERE b.hotel_id = ? " + "  AND b.status IN ('PENDING','CONFIRMED','CHECKED_IN') "
				+ "  AND b.check_in <= CURDATE() AND b.check_out >= CURDATE() " + "ORDER BY b.status, b.check_in";
		List<Booking> list = new ArrayList<>();
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, hotelId);
			try (ResultSet rs = ps.executeQuery()) {
				while (rs.next()) {
					list.add(mapRow(rs));
				}
			}
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "findTodayByHotel() hotelId=" + hotelId, e);
		}
		return list;
	}

	/**
	 * Lấy danh sách booking (CONFIRMED) sẽ check-in vào ngày mai để gửi nhắc nhở
	 */
	public List<Booking> findCheckInsTomorrow() {
		String sql = SELECT_FULL + "WHERE b.status = 'CONFIRMED' AND b.check_in = CURDATE() + INTERVAL 1 DAY";
		List<Booking> list = new ArrayList<>();
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			try (ResultSet rs = ps.executeQuery()) {
				while (rs.next()) {
					list.add(mapRow(rs));
				}
			}
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "findCheckInsTomorrow() thất bại", e);
		}
		return list;
	}

	/**
	 * Báo cáo doanh thu và số lượng đơn hàng mới trong ngày hôm nay của từng khách
	 * sạn. Dùng cho tác vụ tự động gửi báo cáo doanh thu mỗi ngày.
	 */
	public List<java.util.Map<String, Object>> getDailyRevenueSummary() {
		String sql = "SELECT h.owner_id, h.name AS hotel_name, u.email AS owner_email, "
				+ "COUNT(b.id) AS total_bookings, COALESCE(SUM(b.total_price), 0) AS total_revenue " + "FROM hotels h "
				+ "JOIN users u ON h.owner_id = u.id "
				+ "JOIN bookings b ON h.id = b.hotel_id AND DATE(b.created_at) = CURDATE() "
				+ "WHERE b.status NOT IN ('CANCELLED', 'REJECTED') " + "GROUP BY h.id, h.owner_id, h.name, u.email "
				+ "HAVING COUNT(b.id) > 0";

		List<java.util.Map<String, Object>> list = new ArrayList<>();
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			try (ResultSet rs = ps.executeQuery()) {
				while (rs.next()) {
					java.util.Map<String, Object> map = new java.util.HashMap<>();
					map.put("ownerId", rs.getInt("owner_id"));
					map.put("hotelName", rs.getString("hotel_name"));
					map.put("ownerEmail", rs.getString("owner_email"));
					map.put("totalBookings", rs.getInt("total_bookings"));
					map.put("totalRevenue", rs.getBigDecimal("total_revenue"));
					list.add(map);
				}
			}
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "getDailyRevenueSummary error", e);
		}
		return list;
	}

	// FIX 5: Đếm booking PENDING cho tất cả hotel của owner (tránh N+1 query)
	/**
	 * Đếm tổng booking đang PENDING thuộc tất cả hotel của một owner. Thay thế việc
	 * lặp qua từng hotel và gọi findByHotel() – tránh N+1 query.
	 */
	public int countPendingByOwner(int ownerId) {
		String sql = "SELECT COUNT(*) FROM bookings b " + "JOIN hotels h ON b.hotel_id = h.id "
				+ "WHERE h.owner_id = ? AND b.status = 'PENDING'";

		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setInt(1, ownerId);
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					return rs.getInt(1);
				}
			}

		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "countPendingByOwner() thất bại ownerId=" + ownerId, e);
		}
		return 0;
	}

	// FIX 6: Đếm booking theo hotel và status – dùng cho phân trang Owner booking
	// list
	/**
	 * Đếm số booking của một khách sạn, có lọc theo status.
	 *
	 * @param hotelId id khách sạn
	 * @param status  null = tất cả status
	 */
	public int countByHotel(int hotelId, String status) {
		StringBuilder sql = new StringBuilder("SELECT COUNT(*) FROM bookings b WHERE b.hotel_id = ? ");
		List<Object> params = new ArrayList<>();
		params.add(hotelId);

		if (status != null && !status.isEmpty()) {
			sql.append("AND b.status = ? ");
			params.add(status);
		}

		try (Connection conn = DBConnection.getConnection();
				PreparedStatement ps = conn.prepareStatement(sql.toString())) {

			for (int i = 0; i < params.size(); i++) {
				ps.setObject(i + 1, params.get(i));
			}
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					return rs.getInt(1);
				}
			}

		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "countByHotel() thất bại hotelId=" + hotelId, e);
		}
		return 0;
	}

	// ==========================================================
	// ADMIN – BOOKING MANAGEMENT
	// ==========================================================

	/** Admin: lấy tất cả booking với filter status/date/keyword, phân trang */
	public List<Booking> findAllAdmin(String status, String dateFrom, String dateTo, String keyword, int offset,
			int limit) {
		List<Booking> list = new ArrayList<>();
		StringBuilder sql = new StringBuilder(SELECT_FULL + "WHERE 1=1 ");
		List<Object> params = new ArrayList<>();

		if (status != null && !status.isEmpty()) {
			sql.append("AND b.status = ? ");
			params.add(status);
		}
		if (dateFrom != null && !dateFrom.isEmpty()) {
			sql.append("AND b.check_in >= ? ");
			params.add(dateFrom);
		}
		if (dateTo != null && !dateTo.isEmpty()) {
			sql.append("AND b.check_in <= ? ");
			params.add(dateTo);
		}
		if (keyword != null && !keyword.trim().isEmpty()) {
			sql.append("AND (u.full_name LIKE ? OR h.name LIKE ?) ");
			params.add("%" + keyword.trim() + "%");
			params.add("%" + keyword.trim() + "%");
		}
		sql.append("ORDER BY b.created_at DESC LIMIT ? OFFSET ?");
		params.add(limit);
		params.add(offset);

		try (Connection conn = DBConnection.getConnection();
				PreparedStatement ps = conn.prepareStatement(sql.toString())) {
			for (int i = 0; i < params.size(); i++) {
				ps.setObject(i + 1, params.get(i));
			}
			try (ResultSet rs = ps.executeQuery()) {
				while (rs.next()) {
					list.add(mapRow(rs));
				}
			}
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "findAllAdmin() thất bại", e);
		}
		return list;
	}

	/** Admin: đếm tổng booking theo filter */
	public int countAllAdmin(String status, String dateFrom, String dateTo, String keyword) {
		StringBuilder sql = new StringBuilder("SELECT COUNT(*) FROM bookings b "
				+ "JOIN users  u ON b.customer_id = u.id " + "JOIN hotels h ON b.hotel_id    = h.id " + "WHERE 1=1 ");
		List<Object> params = new ArrayList<>();

		if (status != null && !status.isEmpty()) {
			sql.append("AND b.status = ? ");
			params.add(status);
		}
		if (dateFrom != null && !dateFrom.isEmpty()) {
			sql.append("AND b.check_in >= ? ");
			params.add(dateFrom);
		}
		if (dateTo != null && !dateTo.isEmpty()) {
			sql.append("AND b.check_in <= ? ");
			params.add(dateTo);
		}
		if (keyword != null && !keyword.trim().isEmpty()) {
			sql.append("AND (u.full_name LIKE ? OR h.name LIKE ?) ");
			params.add("%" + keyword.trim() + "%");
			params.add("%" + keyword.trim() + "%");
		}

		try (Connection conn = DBConnection.getConnection();
				PreparedStatement ps = conn.prepareStatement(sql.toString())) {
			for (int i = 0; i < params.size(); i++) {
				ps.setObject(i + 1, params.get(i));
			}
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					return rs.getInt(1);
				}
			}
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "countAllAdmin() thất bại", e);
		}
		return 0;
	}

	/** Tổng doanh thu toàn hệ thống từ COMPLETED/CHECKED_IN bookings */
	public java.math.BigDecimal totalRevenue() {
		String sql = "SELECT COALESCE(SUM(total_price),0) FROM bookings "
				+ "WHERE status IN ('COMPLETED','CHECKED_IN')";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					return rs.getBigDecimal(1);
				}
			}
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "totalRevenue() thất bại", e);
		}
		return java.math.BigDecimal.ZERO;
	}

	/**
	 * Doanh thu theo tháng trong N tháng gần nhất. Trả List<Map> mỗi map: {
	 * month:"2025-03", revenue:1234567.00, count:12 }
	 */
	public java.util.List<java.util.Map<String, Object>> revenueByMonth(int months) {
		java.util.List<java.util.Map<String, Object>> list = new java.util.ArrayList<>();
		String sql = "SELECT DATE_FORMAT(check_in,'%Y-%m') AS month, "
				+ "       COALESCE(SUM(total_price),0)  AS revenue, " + "       COUNT(*) AS cnt " + "FROM bookings "
				+ "WHERE status IN ('COMPLETED','CONFIRMED','CHECKED_IN') "
				+ "  AND check_in >= DATE_SUB(CURDATE(), INTERVAL ? MONTH) " + "GROUP BY month ORDER BY month ASC";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, months);
			try (ResultSet rs = ps.executeQuery()) {
				while (rs.next()) {
					java.util.Map<String, Object> row = new java.util.LinkedHashMap<>();
					row.put("month", rs.getString("month"));
					row.put("revenue", rs.getBigDecimal("revenue"));
					row.put("count", rs.getInt("cnt"));
					list.add(row);
				}
			}
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "revenueByMonth() thất bại", e);
		}
		return list;
	}

	/**
	 * Top N khách sạn theo số lượng booking (không tính CANCELLED/REJECTED). Trả
	 * List<Map>: { hotelId, hotelName, bookingCount, totalRevenue }
	 */
	public java.util.List<java.util.Map<String, Object>> topHotelsByBookings(int topN) {
		java.util.List<java.util.Map<String, Object>> list = new java.util.ArrayList<>();
		String sql = "SELECT h.id AS hotel_id, h.name AS hotel_name, " + "       COUNT(b.id) AS booking_count, "
				+ "       COALESCE(SUM(b.total_price),0) AS total_revenue "
				+ "FROM bookings b JOIN hotels h ON b.hotel_id = h.id "
				+ "WHERE b.status NOT IN ('CANCELLED','REJECTED') "
				+ "GROUP BY h.id, h.name ORDER BY booking_count DESC LIMIT ?";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, topN);
			try (ResultSet rs = ps.executeQuery()) {
				while (rs.next()) {
					java.util.Map<String, Object> row = new java.util.LinkedHashMap<>();
					row.put("hotelId", rs.getInt("hotel_id"));
					row.put("hotelName", rs.getString("hotel_name"));
					row.put("bookingCount", rs.getInt("booking_count"));
					row.put("totalRevenue", rs.getBigDecimal("total_revenue"));
					list.add(row);
				}
			}
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "topHotelsByBookings() thất bại", e);
		}
		return list;
	}

	// ==========================================================
	// OWNER DASHBOARD – REVENUE & ROOM STATUS
	// ==========================================================

	/**
	 * Tổng doanh thu của owner từ các booking COMPLETED hoặc CHECKED_IN.
	 */
	public java.math.BigDecimal totalRevenueByOwner(int ownerId) {
		String sql = "SELECT COALESCE(SUM(b.total_price), 0) " + "FROM bookings b "
				+ "JOIN hotels h ON b.hotel_id = h.id "
				+ "WHERE h.owner_id = ? AND b.status IN ('COMPLETED', 'CHECKED_IN')";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, ownerId);
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					return rs.getBigDecimal(1);
				}
			}
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "totalRevenueByOwner() ownerId=" + ownerId, e);
		}
		return java.math.BigDecimal.ZERO;
	}

	/**
	 * Tổng số booking của tất cả khách sạn thuộc owner.
	 */
	public int countTotalByOwner(int ownerId) {
		String sql = "SELECT COUNT(*) FROM bookings b " + "JOIN hotels h ON b.hotel_id = h.id "
				+ "WHERE h.owner_id = ?";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, ownerId);
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					return rs.getInt(1);
				}
			}
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "countTotalByOwner() ownerId=" + ownerId, e);
		}
		return 0;
	}

	/**
	 * Trạng thái phòng hôm nay: mỗi hàng = { hotel_id, hotel_name, room_type_id,
	 * room_type_name, total_rooms, booked_rooms, available_rooms }. Booked = đang
	 * có booking CONFIRMED hoặc CHECKED_IN overlap ngày hôm nay.
	 */
	public java.util.List<java.util.Map<String, Object>> todayRoomStatusByOwner(int ownerId) {
		java.util.List<java.util.Map<String, Object>> list = new java.util.ArrayList<>();
		String sql = "SELECT h.id AS hotel_id, h.name AS hotel_name, "
				+ "       rt.id AS room_type_id, rt.name AS room_type_name, " + "       rt.total_rooms, "
				+ "       COALESCE(SUM(CASE WHEN b.id IS NOT NULL THEN b.num_rooms ELSE 0 END), 0) AS booked_rooms "
				+ "FROM hotels h " + "JOIN room_types rt ON rt.hotel_id = h.id AND rt.status = 'ACTIVE' "
				+ "LEFT JOIN bookings b ON b.room_type_id = rt.id " + "    AND b.status IN ('CONFIRMED','CHECKED_IN') "
				+ "    AND b.check_in  <= CURDATE() " + "    AND b.check_out >  CURDATE() " + "WHERE h.owner_id = ? "
				+ "GROUP BY h.id, h.name, rt.id, rt.name, rt.total_rooms " + "ORDER BY h.name, rt.name";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, ownerId);
			try (ResultSet rs = ps.executeQuery()) {
				while (rs.next()) {
					java.util.Map<String, Object> row = new java.util.LinkedHashMap<>();
					row.put("hotelId", rs.getInt("hotel_id"));
					row.put("hotelName", rs.getString("hotel_name"));
					row.put("roomTypeId", rs.getInt("room_type_id"));
					row.put("roomTypeName", rs.getString("room_type_name"));
					int total = rs.getInt("total_rooms");
					int booked = rs.getInt("booked_rooms");
					row.put("totalRooms", total);
					row.put("bookedRooms", booked);
					row.put("availableRooms", Math.max(0, total - booked));
					list.add(row);
				}
			}
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "todayRoomStatusByOwner() ownerId=" + ownerId, e);
		}
		return list;
	}

	// ==========================================================
	// MAPPER
	// ==========================================================

	private Booking mapRow(ResultSet rs) throws SQLException {
		Booking b = new Booking();
		b.setId(rs.getInt("id"));
		b.setCustomerId(rs.getInt("customer_id"));
		b.setHotelId(rs.getInt("hotel_id"));
		b.setRoomTypeId(rs.getInt("room_type_id"));
		b.setCheckIn(rs.getDate("check_in").toLocalDate());
		b.setCheckOut(rs.getDate("check_out").toLocalDate());
		b.setNumGuests(rs.getInt("num_guests"));
		b.setNumRooms(rs.getInt("num_rooms"));
		try {
			b.setRoomId(rs.getInt("room_id"));
		} catch (SQLException ignored) {
		}
		b.setTotalPrice(rs.getBigDecimal("total_price"));
		b.setStatus(Booking.Status.valueOf(rs.getString("status")));
		b.setCancelReason(rs.getString("cancel_reason"));
		b.setSpecialRequest(rs.getString("special_request"));

		Timestamp created = rs.getTimestamp("created_at");
		if (created != null) {
			b.setCreatedAt(created.toLocalDateTime());
		}

		Timestamp updated = rs.getTimestamp("updated_at");
		if (updated != null) {
			b.setUpdatedAt(updated.toLocalDateTime());
		}

		// Join fields
		try {
			b.setCustomerName(rs.getString("customer_name"));
		} catch (SQLException ignored) {
		}
		try {
			b.setHotelName(rs.getString("hotel_name"));
		} catch (SQLException ignored) {
		}
		try {
			b.setHotelAddress(rs.getString("hotel_address"));
		} catch (SQLException ignored) {
		}
		try {
			b.setRoomTypeName(rs.getString("room_type_name"));
		} catch (SQLException ignored) {
		}
		try {
			b.setRoomTypePrimaryImage(rs.getString("room_image"));
		} catch (SQLException ignored) {
		}
		// Payment info (từ LEFT JOIN payments)
		try {
			String payStatus = rs.getString("pay_status");
			String payMethod = rs.getString("pay_method");
			BigDecimal payAmount = rs.getBigDecimal("pay_amount");
			if (payStatus != null) {
				Payment p = new Payment();
				p.setStatus(Payment.Status.valueOf(payStatus));
				if (payMethod != null) {
					p.setMethod(Payment.Method.valueOf(payMethod));
				}
				if (payAmount != null) {
					p.setAmount(payAmount);
				}
				b.setPayment(p);
			}
		} catch (SQLException ignored) {
		}
		// Customer contact
		try {
			b.setCustomerPhone(rs.getString("customer_phone"));
		} catch (SQLException ignored) {
		}
		try {
			b.setCustomerEmail(rs.getString("customer_email"));
		} catch (SQLException ignored) {
		}
		// Owner contact
		try {
			b.setOwnerName(rs.getString("owner_name"));
		} catch (SQLException ignored) {
		}
		try {
			b.setOwnerPhone(rs.getString("owner_phone"));
		} catch (SQLException ignored) {
		}
		try {
			b.setOwnerEmail(rs.getString("owner_email"));
		} catch (SQLException ignored) {
		}

		return b;
	}

	// ==========================================================
	// NOTIFICATIONS
	// ==========================================================


	public int countUpcoming(int customerId, int daysBefore) {
		String sql = "SELECT COUNT(*) FROM bookings " + "WHERE customer_id = ? " + "  AND status = 'CONFIRMED' "
				+ "  AND check_in >= CURDATE() " + "  AND check_in <= DATE_ADD(CURDATE(), INTERVAL ? DAY)";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, customerId);
			ps.setInt(2, daysBefore);
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					return rs.getInt(1);
				}
			}
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "countUpcoming() thất bại", e);
		}
		return 0;
	}


	public int countExpired(int customerId) {
		String sql = "SELECT COUNT(*) FROM bookings " + "WHERE customer_id = ? "
				+ "  AND status IN ('CONFIRMED','CHECKED_IN') " + "  AND check_out < CURDATE()";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, customerId);
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					return rs.getInt(1);
				}
			}
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "countExpired() thất bại", e);
		}
		return 0;
	}

	// ==========================================================
	// OWNER – BÁO CÁO DOANH THU THEO THÁNG/NĂM
	// ==========================================================

	public java.util.List<java.util.Map<String, Object>> revenueByMonthByOwner(int ownerId, int year) {
		java.util.List<java.util.Map<String, Object>> result = new java.util.ArrayList<>();
		for (int m = 1; m <= 12; m++) {
			java.util.Map<String, Object> row = new java.util.LinkedHashMap<>();
			row.put("month", m);
			row.put("revenue", java.math.BigDecimal.ZERO);
			row.put("bookingCount", 0);
			result.add(row);
		}

		String sql = "SELECT MONTH(b.check_out) AS month, " + "       COALESCE(SUM(b.total_price), 0) AS revenue, "
				+ "       COUNT(*) AS booking_count " + "FROM bookings b " + "JOIN hotels h ON b.hotel_id = h.id "
				+ "WHERE h.owner_id = ? " + "  AND YEAR(b.check_out) = ? "
				+ "  AND b.status IN ('COMPLETED', 'CHECKED_IN') " + "GROUP BY MONTH(b.check_out) " + "ORDER BY month";

		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, ownerId);
			ps.setInt(2, year);
			try (ResultSet rs = ps.executeQuery()) {
				while (rs.next()) {
					int month = rs.getInt("month");
					result.get(month - 1).put("revenue", rs.getBigDecimal("revenue"));
					result.get(month - 1).put("bookingCount", rs.getInt("booking_count"));
				}
			}
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "revenueByMonthByOwner() thất bại ownerId=" + ownerId, e);
		}
		return result;
	}


	public java.math.BigDecimal totalRevenueByOwnerAndYear(int ownerId, int year) {
		String sql = "SELECT COALESCE(SUM(b.total_price), 0) FROM bookings b " + "JOIN hotels h ON b.hotel_id = h.id "
				+ "WHERE h.owner_id = ? AND YEAR(b.check_out) = ? " + "  AND b.status IN ('COMPLETED', 'CHECKED_IN')";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, ownerId);
			ps.setInt(2, year);
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					return rs.getBigDecimal(1);
				}
			}
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "totalRevenueByOwnerAndYear() thất bại", e);
		}
		return java.math.BigDecimal.ZERO;
	}


	public java.util.List<java.util.Map<String, Object>> upcomingCheckInsByOwner(int ownerId, int daysAhead) {
		java.util.List<java.util.Map<String, Object>> list = new java.util.ArrayList<>();
		String sql = "SELECT b.id, u.full_name AS customer_name, h.name AS hotel_name, "
				+ "       rt.name AS room_type_name, b.check_in, b.check_out " + "FROM bookings b "
				+ "JOIN hotels h ON b.hotel_id = h.id " + "JOIN users u ON b.customer_id = u.id "
				+ "JOIN room_types rt ON b.room_type_id = rt.id " + "WHERE h.owner_id = ? "
				+ "  AND b.status = 'CONFIRMED' " + "  AND b.check_in >= CURDATE() "
				+ "  AND b.check_in <= DATE_ADD(CURDATE(), INTERVAL ? DAY) " + "ORDER BY b.check_in ASC LIMIT 20";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, ownerId);
			ps.setInt(2, daysAhead);
			try (ResultSet rs = ps.executeQuery()) {
				while (rs.next()) {
					java.util.Map<String, Object> row = new java.util.LinkedHashMap<>();
					row.put("bookingId", rs.getInt("id"));
					row.put("customerName", rs.getString("customer_name"));
					row.put("hotelName", rs.getString("hotel_name"));
					row.put("roomTypeName", rs.getString("room_type_name"));
					row.put("checkIn", rs.getDate("check_in").toLocalDate());
					row.put("checkOut", rs.getDate("check_out").toLocalDate());
					list.add(row);
				}
			}
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "upcomingCheckInsByOwner() thất bại", e);
		}
		return list;
	}
}
