package com.hotelBooking.dao;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;

import com.hotelBooking.model.RoomSupply;
import com.hotelBooking.util.DBConnection;

/**
 * SupplyDAO – thao tác với bảng `room_supplies`.
 */
public class SupplyDAO {

	private static final Logger LOGGER = Logger.getLogger(SupplyDAO.class.getName());

	private static final String SELECT_BASE = "SELECT s.id, s.room_type_id, s.name, s.unit, s.quantity, s.price_per_unit, "
			+ "       s.category, s.notes, s.created_at, s.updated_at, "
			+ "       rt.name AS room_type_name, h.name AS hotel_name, h.id AS hotel_id " + "FROM room_supplies s "
			+ "JOIN room_types rt ON s.room_type_id = rt.id " + "JOIN hotels h ON rt.hotel_id = h.id ";

	// ==========================================================
	// TÌM KIẾM
	// ==========================================================

	/** Lấy tất cả vật tư của một loại phòng */
	public List<RoomSupply> findByRoomType(int roomTypeId) {
		String sql = SELECT_BASE + "WHERE s.room_type_id = ? ORDER BY s.category, s.name";
		List<RoomSupply> list = new ArrayList<>();
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, roomTypeId);
			try (ResultSet rs = ps.executeQuery()) {
				while (rs.next()) {
					list.add(mapRow(rs));
				}
			}
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "findByRoomType() roomTypeId=" + roomTypeId, e);
		}
		return list;
	}

	/** Lấy tất cả vật tư thuộc khách sạn (qua room_types) */
	public List<RoomSupply> findByHotel(int hotelId) {
		String sql = SELECT_BASE + "WHERE h.id = ? ORDER BY rt.name, s.category, s.name";
		List<RoomSupply> list = new ArrayList<>();
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, hotelId);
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

	public RoomSupply findById(int id) {
		String sql = SELECT_BASE + "WHERE s.id = ?";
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

	// ==========================================================
	// CRUD
	// ==========================================================

	public int insert(RoomSupply s) {
		String sql = "INSERT INTO room_supplies (room_type_id, name, unit, quantity, price_per_unit, category, notes) "
				+ "VALUES (?, ?, ?, ?, ?, ?, ?)";
		try (Connection conn = DBConnection.getConnection();
				PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
			ps.setInt(1, s.getRoomTypeId());
			ps.setString(2, s.getName());
			ps.setString(3, s.getUnit());
			ps.setInt(4, s.getQuantity());
			ps.setBigDecimal(5, s.getPricePerUnit());
			ps.setString(6, s.getCategory() != null ? s.getCategory().name() : "OTHER");
			ps.setString(7, s.getNotes());
			ps.executeUpdate();
			try (ResultSet rs = ps.getGeneratedKeys()) {
				if (rs.next()) {
					return rs.getInt(1);
				}
			}
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "insert() RoomSupply thất bại", e);
		}
		return -1;
	}

	public boolean update(RoomSupply s) {
		String sql = "UPDATE room_supplies SET name=?, unit=?, quantity=?, price_per_unit=?, "
				+ "category=?, notes=?, updated_at=NOW() WHERE id=? AND room_type_id=?";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setString(1, s.getName());
			ps.setString(2, s.getUnit());
			ps.setInt(3, s.getQuantity());
			ps.setBigDecimal(4, s.getPricePerUnit());
			ps.setString(5, s.getCategory() != null ? s.getCategory().name() : "OTHER");
			ps.setString(6, s.getNotes());
			ps.setInt(7, s.getId());
			ps.setInt(8, s.getRoomTypeId());
			return ps.executeUpdate() > 0;
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "update() id=" + s.getId(), e);
		}
		return false;
	}

	public boolean delete(int id, int roomTypeId) {
		String sql = "DELETE FROM room_supplies WHERE id=? AND room_type_id=?";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, id);
			ps.setInt(2, roomTypeId);
			return ps.executeUpdate() > 0;
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "delete() id=" + id, e);
		}
		return false;
	}

	/**
	 * Tính tổng chi phí vật tư bị hư/tiêu thụ khi checkout.
	 *
	 * @param damages Map<supplyId, quantityUsed>
	 */
	public BigDecimal calculateDamageTotal(java.util.Map<Integer, Integer> damages) {
		if (damages == null || damages.isEmpty()) {
			return BigDecimal.ZERO;
		}
		BigDecimal total = BigDecimal.ZERO;
		String sql = "SELECT price_per_unit FROM room_supplies WHERE id=?";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			for (java.util.Map.Entry<Integer, Integer> entry : damages.entrySet()) {
				ps.setInt(1, entry.getKey());
				try (ResultSet rs = ps.executeQuery()) {
					if (rs.next()) {
						BigDecimal price = rs.getBigDecimal("price_per_unit");
						total = total.add(price.multiply(BigDecimal.valueOf(entry.getValue())));
					}
				}
				ps.clearParameters();
			}
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "calculateDamageTotal() thất bại", e);
		}
		return total;
	}

	// ==========================================================
	// MAPPER
	// ==========================================================

	private RoomSupply mapRow(ResultSet rs) throws SQLException {
		RoomSupply s = new RoomSupply();
		s.setId(rs.getInt("id"));
		s.setRoomTypeId(rs.getInt("room_type_id"));
		s.setName(rs.getString("name"));
		s.setUnit(rs.getString("unit"));
		s.setQuantity(rs.getInt("quantity"));
		s.setPricePerUnit(rs.getBigDecimal("price_per_unit"));

		String cat = rs.getString("category");
		if (cat != null) {
			try {
				s.setCategory(RoomSupply.Category.valueOf(cat));
			} catch (IllegalArgumentException e) {
				s.setCategory(RoomSupply.Category.OTHER);
			}
		}

		s.setNotes(rs.getString("notes"));

		Timestamp created = rs.getTimestamp("created_at");
		if (created != null) {
			s.setCreatedAt(created.toLocalDateTime());
		}

		Timestamp updated = rs.getTimestamp("updated_at");
		if (updated != null) {
			s.setUpdatedAt(updated.toLocalDateTime());
		}

		// Join fields
		try {
			s.setRoomTypeName(rs.getString("room_type_name"));
		} catch (SQLException ignored) {
		}
		try {
			s.setHotelName(rs.getString("hotel_name"));
		} catch (SQLException ignored) {
		}
		try {
			s.setHotelId(rs.getInt("hotel_id"));
		} catch (SQLException ignored) {
		}

		return s;
	}
}
