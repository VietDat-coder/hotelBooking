package com.hotelBooking.dao;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Time;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.logging.Level;
import java.util.logging.Logger;

import com.hotelBooking.model.Hotel;
import com.hotelBooking.util.DBConnection;


public class HotelDAO {

	private static final Logger LOGGER = Logger.getLogger(HotelDAO.class.getName());


	private static final String SELECT_FULL = "SELECT h.id, h.owner_id, h.area_id, h.hotel_type_id, h.name, h.description, h.address, "
			+ "       h.latitude, h.longitude, h.star_rating, h.avg_rating, h.review_count, "
			+ "       h.status, h.auto_accept, h.check_in_time, h.check_out_time, "
			+ "       h.cancel_policy, h.created_at, h.updated_at, " + "       a.name AS area_name, ht.name AS hotel_type_name, "
			+ "       u.full_name AS owner_name, " + "       (SELECT image_url FROM hotel_images "
			+ "        WHERE hotel_id = h.id AND is_primary = 1 LIMIT 1) AS primary_image " + "FROM hotels h "
			+ "LEFT JOIN areas a ON h.area_id = a.id " 			+ "LEFT JOIN users u ON h.owner_id = u.id "
			+ "LEFT JOIN hotel_types ht ON h.hotel_type_id = ht.id ";

	// ==========================================================
	// CUSTOMER – TÌM KIẾM KHÁCH SẠN
	// ==========================================================

	public List<Hotel> search(int areaId, BigDecimal minPrice, BigDecimal maxPrice, int minRating, int minStars,
			String keyword, String sortBy, int offset, int limit) {
		return search(areaId, 0, minPrice, maxPrice, minRating, minStars, keyword, sortBy, offset, limit);
	}

	public List<Hotel> search(int areaId, int hotelTypeId, BigDecimal minPrice, BigDecimal maxPrice, int minRating,
			int minStars, String keyword, String sortBy, int offset, int limit) {
		List<Hotel> list = new ArrayList<>();

		StringBuilder sql = new StringBuilder("SELECT h.id, h.owner_id, h.area_id, h.hotel_type_id, h.name, h.description, h.address, "
				+ "       h.latitude, h.longitude, h.star_rating, h.avg_rating, h.review_count, "
				+ "       h.status, h.auto_accept, h.check_in_time, h.check_out_time, "
				+ "       h.cancel_policy, h.created_at, h.updated_at, "
				+ "       a.name AS area_name, ht.name AS hotel_type_name, u.full_name AS owner_name, "
				+ "       (SELECT image_url FROM hotel_images "
				+ "        WHERE hotel_id = h.id AND is_primary = 1 LIMIT 1) AS primary_image, "
				+ "       (SELECT MIN(rt.base_price) FROM room_types rt "
				+ "        WHERE rt.hotel_id = h.id AND rt.status = 'ACTIVE') AS min_price " + "FROM hotels h "
				+ "LEFT JOIN areas a ON h.area_id = a.id " + "LEFT JOIN hotel_types ht ON h.hotel_type_id = ht.id "
				+ "LEFT JOIN users u ON h.owner_id = u.id "
				+ "WHERE h.status = 'ACTIVE' ");

		List<Object> params = new ArrayList<>();

		if (areaId > 0) {
			sql.append("AND h.area_id = ? ");
			params.add(areaId);
		}
		if (hotelTypeId > 0) {
			sql.append("AND h.hotel_type_id = ? ");
			params.add(hotelTypeId);
		}
		if (minRating > 0) {
			if (minRating == 5) {
				sql.append("AND h.avg_rating >= 5.0 AND h.avg_rating <= 5.0 ");
			} else if (minRating == 4) {
				sql.append("AND h.avg_rating >= 4.0 AND h.avg_rating < 5.0 ");
			} else if (minRating == 3) {
				sql.append("AND h.avg_rating >= 3.0 AND h.avg_rating < 4.0 ");
			} else if (minRating == 2) {
				sql.append("AND h.review_count > 0 AND h.avg_rating < 3.0 ");
			}
		}

		if (minStars > 0) {
			sql.append("AND h.star_rating = ? ");
			params.add(minStars);
		}
		if (keyword != null && !keyword.trim().isEmpty()) {
			sql.append("AND (h.name LIKE ? OR h.address LIKE ? OR a.name LIKE ?) ");
			params.add("%" + keyword.trim() + "%");
			params.add("%" + keyword.trim() + "%");
			params.add("%" + keyword.trim() + "%");
		}


		if (minPrice != null && minPrice.compareTo(BigDecimal.ZERO) > 0) {
			sql.append("AND (SELECT MIN(rt2.base_price) FROM room_types rt2 "
					+ "     WHERE rt2.hotel_id = h.id AND rt2.status = 'ACTIVE') >= ? ");
			params.add(minPrice);
		}
		if (maxPrice != null && maxPrice.compareTo(BigDecimal.ZERO) > 0) {
			sql.append("AND (SELECT MIN(rt2.base_price) FROM room_types rt2 "
					+ "     WHERE rt2.hotel_id = h.id AND rt2.status = 'ACTIVE') <= ? ");
			params.add(maxPrice);
		}

		switch (sortBy == null ? "" : sortBy) {
			case "rating":
				sql.append("ORDER BY h.avg_rating DESC, h.review_count DESC ");
				break;
			case "price_asc":
				sql.append("ORDER BY ISNULL(min_price), min_price ASC ");
				break;
			case "price_desc":
				sql.append("ORDER BY ISNULL(min_price), min_price DESC ");
				break;
			default:
				sql.append("ORDER BY h.created_at DESC ");
		}

		sql.append("LIMIT ? OFFSET ?");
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
			LOGGER.log(Level.SEVERE, "search() thất bại", e);
		}
		return list;
	}

	/** Đếm tổng kết quả tìm kiếm (dể tính số trang) */
	public int countSearch(int areaId, BigDecimal minPrice, BigDecimal maxPrice, int minRating, int minStars,
			String keyword) {
		return countSearch(areaId, 0, minPrice, maxPrice, minRating, minStars, keyword, "ACTIVE");
	}

	public int countSearch(int areaId, int hotelTypeId, BigDecimal minPrice, BigDecimal maxPrice, int minRating,
			int minStars, String keyword) {
		return countSearch(areaId, hotelTypeId, minPrice, maxPrice, minRating, minStars, keyword, "ACTIVE");
	}

	/** Overload dùng cho Admin – truyền status=null để đếm tất cả */
	public int countSearch(int areaId, BigDecimal minPrice, BigDecimal maxPrice, int minRating, int minStars,
			String keyword, String statusFilter) {
		return countSearch(areaId, 0, minPrice, maxPrice, minRating, minStars, keyword, statusFilter);
	}

	public int countSearch(int areaId, int hotelTypeId, BigDecimal minPrice, BigDecimal maxPrice, int minRating,
			int minStars, String keyword, String statusFilter) {
		// Dùng WHERE + correlated sub-query thay vì HAVING (HAVING không GROUP BY =
		// lỗi)
		StringBuilder sql = new StringBuilder(
				"SELECT COUNT(*) FROM hotels h LEFT JOIN areas a ON h.area_id = a.id WHERE 1=1 ");
		List<Object> params = new ArrayList<>();

		if (statusFilter != null && !statusFilter.isEmpty()) {
			sql.append("AND h.status = ? ");
			params.add(statusFilter);
		}
		if (areaId > 0) {
			sql.append("AND h.area_id = ? ");
			params.add(areaId);
		}
		if (hotelTypeId > 0) {
			sql.append("AND h.hotel_type_id = ? ");
			params.add(hotelTypeId);
		}
		if (minRating > 0) {
			if (minRating == 5) {
				sql.append("AND h.avg_rating >= 5.0 AND h.avg_rating <= 5.0 ");
			} else if (minRating == 4) {
				sql.append("AND h.avg_rating >= 4.0 AND h.avg_rating < 5.0 ");
			} else if (minRating == 3) {
				sql.append("AND h.avg_rating >= 3.0 AND h.avg_rating < 4.0 ");
			} else if (minRating == 2) {
				sql.append("AND h.review_count > 0 AND h.avg_rating < 3.0 ");
			}
		}

		if (minStars > 0) {
			sql.append("AND h.star_rating = ? ");
			params.add(minStars);
		}
		if (keyword != null && !keyword.trim().isEmpty()) {
			sql.append("AND (h.name LIKE ? OR h.address LIKE ? OR a.name LIKE ?) ");
			params.add("%" + keyword.trim() + "%");
			params.add("%" + keyword.trim() + "%");
			params.add("%" + keyword.trim() + "%");
		}
		if (minPrice != null && minPrice.compareTo(BigDecimal.ZERO) > 0) {
			sql.append("AND (SELECT MIN(rt.base_price) FROM room_types rt "
					+ "     WHERE rt.hotel_id = h.id AND rt.status = 'ACTIVE') >= ? ");
			params.add(minPrice);
		}
		if (maxPrice != null && maxPrice.compareTo(BigDecimal.ZERO) > 0) {
			sql.append("AND (SELECT MIN(rt.base_price) FROM room_types rt "
					+ "     WHERE rt.hotel_id = h.id AND rt.status = 'ACTIVE') <= ? ");
			params.add(maxPrice);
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
			LOGGER.log(Level.SEVERE, "countSearch() thất bại", e);
		}
		return 0;
	}

	// ==========================================================
	// YÊU THÍCH NHẤT (top rated + most reviewed)
	// ==========================================================

	public List<Hotel> findMostFavorite(int topN) {
		String sql = "SELECT h.id, h.owner_id, h.area_id, h.name, h.description, h.address, "
				+ "       h.latitude, h.longitude, h.star_rating, h.avg_rating, h.review_count, "
				+ "       h.status, h.auto_accept, h.check_in_time, h.check_out_time, "
				+ "       h.cancel_policy, h.created_at, h.updated_at, "
				+ "       a.name AS area_name, u.full_name AS owner_name, "
				+ "       (SELECT image_url FROM hotel_images WHERE hotel_id = h.id AND is_primary = 1 LIMIT 1) AS primary_image, "
				+ "       (SELECT MIN(rt.base_price) FROM room_types rt WHERE rt.hotel_id = h.id AND rt.status = 'ACTIVE') AS min_price "
				+ "FROM hotels h " + "LEFT JOIN areas a ON h.area_id = a.id "
				+ "LEFT JOIN users  u ON h.owner_id = u.id " + "WHERE h.status = 'ACTIVE' AND h.avg_rating > 0 "
				+ "ORDER BY (h.avg_rating * LOG(1 + h.review_count)) DESC " + "LIMIT ?";

		List<Hotel> list = new ArrayList<>();
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, topN);
			try (ResultSet rs = ps.executeQuery()) {
				while (rs.next()) {
					list.add(mapRow(rs));
				}
			}
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "findMostFavorite() thất bại", e);
		}
		return list;
	}

	// ==========================================================
	// FIND BY ID / OWNER
	// ==========================================================


	public Hotel findById(int id) {
		String sql = SELECT_FULL + "WHERE h.id = ?";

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

	/** Lấy chi tiết – chỉ trả khi status = ACTIVE (dùng cho trang public) */
	public Hotel findActiveById(int id) {
		String sql = SELECT_FULL + "WHERE h.id = ? AND h.status = 'ACTIVE'";

		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setInt(1, id);
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					return mapRow(rs);
				}
			}

		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "findActiveById() id=" + id, e);
		}
		return null;
	}

	/** Danh sách khách sạn của một owner */
	public List<Hotel> findByOwner(int ownerId) {
		String sql = SELECT_FULL + "WHERE h.owner_id = ? ORDER BY h.created_at DESC";

		List<Hotel> list = new ArrayList<>();
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setInt(1, ownerId);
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

	/** Danh sách khách sạn đã được duyệt và đang hoạt động của owner */
	public List<Hotel> findActiveByOwner(int ownerId) {
		String sql = SELECT_FULL + "WHERE h.owner_id = ? AND h.status = 'ACTIVE' ORDER BY h.created_at DESC";

		List<Hotel> list = new ArrayList<>();
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, ownerId);
			try (ResultSet rs = ps.executeQuery()) {
				while (rs.next()) {
					list.add(mapRow(rs));
				}
			}
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "findActiveByOwner() ownerId=" + ownerId, e);
		}
		return list;
	}

	// ==========================================================
	// OWNER – CRUD
	// ==========================================================

	public int insert(Hotel hotel) {
		String sql = "INSERT INTO hotels (owner_id, area_id, hotel_type_id, name, description, address, "
				+ "  latitude, longitude, star_rating, status, auto_accept, "
				+ "  check_in_time, check_out_time, cancel_policy) "
				+ "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 'PENDING_APPROVAL', ?, ?, ?, ?)";

		try (Connection conn = DBConnection.getConnection();
				PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

			ps.setInt(1, hotel.getOwnerId());
			ps.setInt(2, hotel.getAreaId());
			ps.setInt(3, hotel.getHotelTypeId() > 0 ? hotel.getHotelTypeId() : 1);
			ps.setString(4, hotel.getName());
			ps.setString(5, hotel.getDescription());
			ps.setString(6, hotel.getAddress());
			ps.setBigDecimal(7, hotel.getLatitude());
			ps.setBigDecimal(8, hotel.getLongitude());
			ps.setInt(9, hotel.getStarRating());
			ps.setBoolean(10, hotel.isAutoAccept());
			ps.setTime(11,
					hotel.getCheckInTime() != null ? Time.valueOf(hotel.getCheckInTime()) : Time.valueOf("14:00:00"));
			ps.setTime(12,
					hotel.getCheckOutTime() != null ? Time.valueOf(hotel.getCheckOutTime()) : Time.valueOf("12:00:00"));
			ps.setString(13, hotel.getCancelPolicy());

			ps.executeUpdate();
			try (ResultSet rs = ps.getGeneratedKeys()) {
				if (rs.next()) {
					return rs.getInt(1);
				}
			}

		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "insert() hotel thất bại", e);
		}
		return -1;
	}

	public boolean update(Hotel hotel) {
		String sql = "UPDATE hotels SET area_id=?, hotel_type_id=?, name=?, description=?, address=?, "
				+ "  latitude=?, longitude=?, star_rating=?, check_in_time=?, "
				+ "  check_out_time=?, cancel_policy=?, updated_at=NOW() " + "WHERE id=? AND owner_id=?"; // owner_id để
																											// chắc chắn
																											// đúng chủ

		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setInt(1, hotel.getAreaId());
			ps.setInt(2, hotel.getHotelTypeId() > 0 ? hotel.getHotelTypeId() : 1);
			ps.setString(3, hotel.getName());
			ps.setString(4, hotel.getDescription());
			ps.setString(5, hotel.getAddress());
			ps.setBigDecimal(6, hotel.getLatitude());
			ps.setBigDecimal(7, hotel.getLongitude());
			ps.setInt(8, hotel.getStarRating());
			ps.setTime(9, Time.valueOf(hotel.getCheckInTime()));
			ps.setTime(10, Time.valueOf(hotel.getCheckOutTime()));
			ps.setString(11, hotel.getCancelPolicy());
			ps.setInt(12, hotel.getId());
			ps.setInt(13, hotel.getOwnerId());
			return ps.executeUpdate() > 0;

		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "update() hotel id=" + hotel.getId(), e);
		}
		return false;
	}


	public boolean updateAutoAccept(int hotelId, int ownerId, boolean autoAccept) {
		String sql = "UPDATE hotels SET auto_accept=?, updated_at=NOW() " + "WHERE id=? AND owner_id=?";

		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setBoolean(1, autoAccept);
			ps.setInt(2, hotelId);
			ps.setInt(3, ownerId);
			return ps.executeUpdate() > 0;

		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "updateAutoAccept() hotelId=" + hotelId, e);
		}
		return false;
	}

	public boolean updateStatus(int hotelId, Hotel.Status newStatus) {
		String sql = "UPDATE hotels SET status=?, updated_at=NOW() WHERE id=?";

		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setString(1, newStatus.name());
			ps.setInt(2, hotelId);
			return ps.executeUpdate() > 0;

		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "updateStatus() hotelId=" + hotelId, e);
		}
		return false;
	}


	public boolean isOwner(int hotelId, int ownerId) {
		String sql = "SELECT 1 FROM hotels WHERE id=? AND owner_id=? LIMIT 1";

		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setInt(1, hotelId);
			ps.setInt(2, ownerId);
			try (ResultSet rs = ps.executeQuery()) {
				return rs.next();
			}

		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "isOwner() thất bại", e);
		}
		return false;
	}

	public List<Map<String, Object>> findHotelTypes() {
		List<Map<String, Object>> list = new ArrayList<>();
		String sql = "SELECT id, code, name, description FROM hotel_types WHERE is_active=1 ORDER BY name";
		try (Connection conn = DBConnection.getConnection();
				PreparedStatement ps = conn.prepareStatement(sql);
				ResultSet rs = ps.executeQuery()) {
			while (rs.next()) {
				Map<String, Object> row = new LinkedHashMap<>();
				row.put("id", rs.getInt("id"));
				row.put("code", rs.getString("code"));
				row.put("name", rs.getString("name"));
				row.put("description", rs.getString("description"));
				list.add(row);
			}
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "findHotelTypes() thất bại", e);
		}
		return list;
	}

	// ==========================================================
	// MAPPER
	// ==========================================================

	private Hotel mapRow(ResultSet rs) throws SQLException {
		Hotel h = new Hotel();
		h.setId(rs.getInt("id"));
		h.setOwnerId(rs.getInt("owner_id"));
		h.setAreaId(rs.getInt("area_id"));
		try {
			h.setHotelTypeId(rs.getInt("hotel_type_id"));
			h.setHotelTypeName(rs.getString("hotel_type_name"));
		} catch (SQLException ignored) {
			h.setHotelTypeId(1);
		}
		h.setName(rs.getString("name"));
		h.setDescription(rs.getString("description"));
		h.setAddress(rs.getString("address"));
		h.setLatitude(rs.getBigDecimal("latitude"));
		h.setLongitude(rs.getBigDecimal("longitude"));
		h.setStarRating(rs.getInt("star_rating"));
		h.setAvgRating(rs.getBigDecimal("avg_rating"));
		h.setReviewCount(rs.getInt("review_count"));
		h.setStatus(Hotel.Status.valueOf(rs.getString("status")));
		h.setAutoAccept(rs.getBoolean("auto_accept"));

		Time ciTime = rs.getTime("check_in_time");
		if (ciTime != null) {
			h.setCheckInTime(ciTime.toLocalTime());
		}

		Time coTime = rs.getTime("check_out_time");
		if (coTime != null) {
			h.setCheckOutTime(coTime.toLocalTime());
		}

		h.setCancelPolicy(rs.getString("cancel_policy"));

		Timestamp created = rs.getTimestamp("created_at");
		if (created != null) {
			h.setCreatedAt(created.toLocalDateTime());
		}

		Timestamp updated = rs.getTimestamp("updated_at");
		if (updated != null) {
			h.setUpdatedAt(updated.toLocalDateTime());
		}

		try {
			h.setAreaName(rs.getString("area_name"));
		} catch (SQLException ignored) {
		}
		try {
			h.setOwnerName(rs.getString("owner_name"));
		} catch (SQLException ignored) {
		}
		try {
			h.setPrimaryImage(rs.getString("primary_image"));
		} catch (SQLException ignored) {
		}
		try {
			h.setMinPrice(rs.getBigDecimal("min_price"));
		} catch (SQLException ignored) {
		}

		return h;
	}

	public List<String> findAmenitiesByHotelId(int hotelId) {
		List<String> amenities = new ArrayList<>();
		String sql = "SELECT amenity_name FROM hotel_amenities WHERE hotel_id = ? "
				+ "GROUP BY amenity_name ORDER BY MIN(id) ASC";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, hotelId);
			try (ResultSet rs = ps.executeQuery()) {
				while (rs.next()) {
					String name = rs.getString("amenity_name");
					if (name != null && !name.trim().isEmpty()) {
						amenities.add(name.trim());
					}
				}
			}
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "findAmenitiesByHotelId() failed hotelId=" + hotelId, e);
		}
		return amenities;
	}

	public Map<Integer, List<String>> findAmenitiesByHotelIds(List<Integer> hotelIds) {
		Map<Integer, List<String>> result = new LinkedHashMap<>();
		if (hotelIds == null || hotelIds.isEmpty()) {
			return result;
		}
		StringBuilder placeholders = new StringBuilder();
		for (int i = 0; i < hotelIds.size(); i++) {
			if (i > 0) {
				placeholders.append(",");
			}
			placeholders.append("?");
		}
		String sql = "SELECT hotel_id, amenity_name FROM hotel_amenities WHERE hotel_id IN ("
				+ placeholders.toString() + ") GROUP BY hotel_id, amenity_name "
				+ "ORDER BY hotel_id ASC, MIN(id) ASC";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			for (int i = 0; i < hotelIds.size(); i++) {
				ps.setInt(i + 1, hotelIds.get(i));
			}
			try (ResultSet rs = ps.executeQuery()) {
				while (rs.next()) {
					int hId = rs.getInt("hotel_id");
					String name = rs.getString("amenity_name");
					if (name != null && !name.trim().isEmpty()) {
						result.computeIfAbsent(hId, k -> new ArrayList<>()).add(name.trim());
					}
				}
			}
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "findAmenitiesByHotelIds() failed", e);
		}
		return result;
	}

	// ==========================================================
	// CHATBOT – LẤY DỮ LIỆU CONTEXT CHO AI
	// ==========================================================

	public String getChatbotContext() {
		return getChatbotContext("");
	}

	public String getChatbotContext(String contextPath) {
		String sql = "SELECT h.id, h.name AS hotel_name, h.address, h.star_rating, h.avg_rating, "
				+ "       h.check_in_time, h.check_out_time, a.name AS area_name, "
				+ "       rt.name AS room_name, rt.max_guests, rt.bed_type, "
				+ "       rt.base_price, rt.available_rooms "
				+ "FROM hotels h "
				+ "LEFT JOIN areas a ON h.area_id = a.id "
				+ "LEFT JOIN room_types rt ON rt.hotel_id = h.id AND rt.status = 'ACTIVE' "
				+ "WHERE h.status = 'ACTIVE' "
				+ "ORDER BY h.id, rt.base_price ASC "
				+ "LIMIT 100";

		StringBuilder sb = new StringBuilder();
		sb.append("Danh sách khách sạn và phòng đang hoạt động:\n\n");

		int currentHotelId = -1;
		int hotelCount = 0;

		try (Connection conn = DBConnection.getConnection();
				PreparedStatement ps = conn.prepareStatement(sql);
				ResultSet rs = ps.executeQuery()) {

			while (rs.next()) {
				int hotelId = rs.getInt("id");


				if (hotelId != currentHotelId) {
					if (hotelCount >= 15) {
						break;
					}
					currentHotelId = hotelId;
					hotelCount++;

					sb.append("[KS").append(hotelCount).append("] ").append(rs.getString("hotel_name")).append("\n");
					sb.append(" KV: ").append(rs.getString("area_name"))
							.append(" | DC: ").append(rs.getString("address")).append("\n");
					sb.append(" Sao: ").append(rs.getInt("star_rating"))
							.append(" | DG: ").append(rs.getBigDecimal("avg_rating")).append("/5");
					sb.append(" | CI: ").append(rs.getString("check_in_time"))
							.append(" | CO: ").append(rs.getString("check_out_time")).append("\n");
					sb.append(" Đường dẫn: ").append(contextPath).append("/hotels/detail?id=").append(hotelId).append("\n");
					sb.append(" Phong:\n");
				}

				// Thêm loại phòng
				String roomName = rs.getString("room_name");
				if (roomName != null) {
					sb.append("  - ").append(roomName)
							.append(": ").append(rs.getBigDecimal("base_price")).append(" VND/dem")
							.append(", ").append(rs.getInt("max_guests")).append(" khach")
							.append(", ").append(rs.getString("bed_type"))
							.append(", con ").append(rs.getInt("available_rooms")).append(" phong\n");
				}
			}

			if (hotelCount == 0) {
				return "Hiện tại chưa có khách sạn nào đang hoạt động.";
			}

		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "getChatbotContext() lỗi", e);
			return "Không thể tải dữ liệu khách sạn.";
		}


		String result = sb.toString();
		if (result.length() > 3500) {
			result = result.substring(0, 3500) + "\n[...con them KS khac, vui long hoi cu the]";
		}
		return result;
	}
}
