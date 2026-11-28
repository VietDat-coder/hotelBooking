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

import com.hotelBooking.model.RoomType;
import com.hotelBooking.util.DBConnection;

/**
 * RoomTypeDAO – thao tác với bảng `room_types` và `room_prices`.
 *
 * ĐIỂM QUAN TRỌNG VỀ GIÁ (Phase 5 business logic): getEffectivePrice() kiểm tra
 * bảng room_prices trước. Nếu có override cho ngày đó → dùng giá override. Nếu
 * không → dùng base_price.
 *
 * ĐIỂM QUAN TRỌNG VỀ SỐ PHÒNG: available_rooms trong DB do trigger quản lý.
 * Java KHÔNG trực tiếp UPDATE cột này. Java chỉ đọc để hiển thị UI.
 */
public class RoomTypeDAO {

	private static final Logger LOGGER = Logger.getLogger(RoomTypeDAO.class.getName());

	private static final String SELECT_BASE = "SELECT rt.id, rt.hotel_id, rt.name, rt.description, rt.max_guests, "
			+ "       rt.bed_type, rt.area_sqm, rt.base_price, rt.total_rooms, "
			+ "       rt.available_rooms, rt.status, rt.created_at, rt.updated_at, " + "       h.name AS hotel_name, "
			+ "       (SELECT image_url FROM room_type_images "
			+ "        WHERE room_type_id = rt.id AND is_primary = 1 LIMIT 1) AS primary_image " + "FROM room_types rt "
			+ "JOIN hotels h ON rt.hotel_id = h.id ";

	// ==========================================================
	// TÌM THEO KHÁCH SẠN
	// ==========================================================

	/**
	 * Lấy tất cả loại phòng ACTIVE của một khách sạn. Dùng cho trang chi tiết khách
	 * sạn.
	 *
	 * @param hotelId  id khách sạn
	 * @param checkIn  ngày check-in customer chọn (để tính effectivePrice)
	 * @param checkOut ngày check-out customer chọn
	 */
	public List<RoomType> findByHotel(int hotelId, LocalDate checkIn, LocalDate checkOut) {
		String sql = SELECT_BASE + "WHERE rt.hotel_id = ? AND rt.status = 'ACTIVE' " + "ORDER BY rt.base_price ASC";

		List<RoomType> list = new ArrayList<>();

		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setInt(1, hotelId);

			try (ResultSet rs = ps.executeQuery()) {
				while (rs.next()) {
					RoomType rt = mapRow(rs);

					// Tính giá thực áp dụng cho khoảng ngày này
					if (checkIn != null && checkOut != null) {
						BigDecimal price = getEffectivePrice(conn, rt.getId(), checkIn, checkOut);
						rt.setEffectivePrice(price);
					}

					list.add(rt);
				}
			}

		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "findByHotel() hotelId=" + hotelId, e);
		}
		return list;
	}

	/** Lấy danh sách phòng của owner (bao gồm cả INACTIVE) */
	public List<RoomType> findByHotelForOwner(int hotelId) {
		String sql = SELECT_BASE + "WHERE rt.hotel_id = ? ORDER BY rt.base_price ASC";

		List<RoomType> list = new ArrayList<>();

		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setInt(1, hotelId);
			try (ResultSet rs = ps.executeQuery()) {
				while (rs.next()) {
					list.add(mapRow(rs));
				}
			}

		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "findByHotelForOwner() hotelId=" + hotelId, e);
		}
		return list;
	}

	public RoomType findById(int id) {
		String sql = SELECT_BASE + "WHERE rt.id = ?";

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
	// PHASE 5 – TÍNH GIÁ THỰC TẾ (BUSINESS LOGIC QUAN TRỌNG)
	// ==========================================================

	/**
	 * Tính giá thực áp dụng cho một loại phòng trong khoảng ngày checkIn–checkOut.
	 *
	 * Logic: 1. Query bảng room_prices tìm override cho khoảng ngày này. 2. Nếu có
	 * nhiều override trùng nhau → lấy giá cao nhất (conservative). 3. Nếu không có
	 * override → dùng base_price.
	 *
	 * Giá trả về là giá MỖI ĐÊM. Caller tự nhân với số đêm và số phòng.
	 *
	 * @param conn       Connection đang dùng (tránh mở thêm connection)
	 * @param roomTypeId id loại phòng
	 * @param checkIn    ngày check-in
	 * @param checkOut   ngày check-out
	 */
	public BigDecimal getEffectivePrice(Connection conn, int roomTypeId, LocalDate checkIn, LocalDate checkOut)
			throws SQLException {
		// Tìm override: khoảng ngày của room_prices phải ĐÈ LÊN khoảng ngày booking
		// Điều kiện: date_from <= checkIn AND date_to >= checkOut - 1
		// (vì checkOut là ngày trả phòng, đêm cuối là checkOut - 1)
		String sql = "SELECT MAX(rp.price) AS override_price " + "FROM room_prices rp " + "WHERE rp.room_type_id = ? "
				+ "  AND rp.date_from <= ? " + // date_from <= checkIn
				"  AND rp.date_to   >= ?"; // date_to >= checkOut - 1 ngày

		try (PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, roomTypeId);
			ps.setDate(2, Date.valueOf(checkIn));
			ps.setDate(3, Date.valueOf(checkOut.minusDays(1)));

			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					BigDecimal overridePrice = rs.getBigDecimal("override_price");
					if (overridePrice != null) {
						return overridePrice;
					}
				}
			}
		}

		// Không có override → lấy base_price
		String baseSql = "SELECT base_price FROM room_types WHERE id = ?";
		try (PreparedStatement ps = conn.prepareStatement(baseSql)) {
			ps.setInt(1, roomTypeId);
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					return rs.getBigDecimal("base_price");
				}
			}
		}

		return BigDecimal.ZERO;
	}

	/** Overload – tự mở connection khi gọi độc lập */
	public BigDecimal getEffectivePrice(int roomTypeId, LocalDate checkIn, LocalDate checkOut) {
		try (Connection conn = DBConnection.getConnection()) {
			return getEffectivePrice(conn, roomTypeId, checkIn, checkOut);
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "getEffectivePrice() roomTypeId=" + roomTypeId, e);
			return BigDecimal.ZERO;
		}
	}

	// ==========================================================
	// OWNER – CRUD
	// ==========================================================

	public int insert(RoomType rt) {
		String sql = "INSERT INTO room_types (hotel_id, name, description, max_guests, bed_type, "
				+ "  area_sqm, base_price, total_rooms, available_rooms, status) "
				+ "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 'ACTIVE')";

		try (Connection conn = DBConnection.getConnection();
				PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

			ps.setInt(1, rt.getHotelId());
			ps.setString(2, rt.getName());
			ps.setString(3, rt.getDescription());
			ps.setInt(4, rt.getMaxGuests());
			ps.setString(5, rt.getBedType());
			ps.setBigDecimal(6, rt.getAreaSqm());
			ps.setBigDecimal(7, rt.getBasePrice());
			ps.setInt(8, rt.getTotalRooms());
			ps.setInt(9, rt.getTotalRooms()); // available_rooms ban đầu = total_rooms

			ps.executeUpdate();
			try (ResultSet rs = ps.getGeneratedKeys()) {
				if (rs.next()) {
					return rs.getInt(1);
				}
			}

		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "insert() RoomType thất bại", e);
		}
		return -1;
	}

	public boolean update(RoomType rt) {
		String sql = "UPDATE room_types SET name=?, description=?, max_guests=?, bed_type=?, "
				+ "  area_sqm=?, base_price=?, updated_at=NOW() " + "WHERE id=? AND hotel_id=?";

		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setString(1, rt.getName());
			ps.setString(2, rt.getDescription());
			ps.setInt(3, rt.getMaxGuests());
			ps.setString(4, rt.getBedType());
			ps.setBigDecimal(5, rt.getAreaSqm());
			ps.setBigDecimal(6, rt.getBasePrice());
			ps.setInt(7, rt.getId());
			ps.setInt(8, rt.getHotelId());
			return ps.executeUpdate() > 0;

		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "update() RoomType id=" + rt.getId(), e);
		}
		return false;
	}

	public boolean updateStatus(int id, RoomType.Status status) {
		String sql = "UPDATE room_types SET status=?, updated_at=NOW() WHERE id=?";

		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setString(1, status.name());
			ps.setInt(2, id);
			return ps.executeUpdate() > 0;

		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "updateStatus() id=" + id, e);
		}
		return false;
	}

	// ==========================================================
	// MAPPER
	// ==========================================================

	private RoomType mapRow(ResultSet rs) throws SQLException {
		RoomType rt = new RoomType();
		rt.setId(rs.getInt("id"));
		rt.setHotelId(rs.getInt("hotel_id"));
		rt.setName(rs.getString("name"));
		rt.setDescription(rs.getString("description"));
		rt.setMaxGuests(rs.getInt("max_guests"));
		rt.setBedType(rs.getString("bed_type"));
		rt.setAreaSqm(rs.getBigDecimal("area_sqm"));
		rt.setBasePrice(rs.getBigDecimal("base_price"));
		rt.setTotalRooms(rs.getInt("total_rooms"));
		rt.setAvailableRooms(rs.getInt("available_rooms"));
		rt.setStatus(RoomType.Status.valueOf(rs.getString("status")));

		Timestamp created = rs.getTimestamp("created_at");
		if (created != null) {
			rt.setCreatedAt(created.toLocalDateTime());
		}

		Timestamp updated = rs.getTimestamp("updated_at");
		if (updated != null) {
			rt.setUpdatedAt(updated.toLocalDateTime());
		}

		try {
			rt.setHotelName(rs.getString("hotel_name"));
		} catch (SQLException ignored) {
		}
		try {
			rt.setPrimaryImage(rs.getString("primary_image"));
		} catch (SQLException ignored) {
		}

		return rt;
	}
}
