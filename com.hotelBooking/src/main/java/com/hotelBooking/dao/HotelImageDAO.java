package com.hotelBooking.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;

import com.hotelBooking.util.DBConnection;

/**
 * HotelImageDAO – thao tác với bảng `hotel_images`.
 *
 * Cột: id | hotel_id | image_url | is_primary | created_at
 */
public class HotelImageDAO {

	private static final Logger LOGGER = Logger.getLogger(HotelImageDAO.class.getName());

	/**
	 * Thêm ảnh mới cho khách sạn. Nếu là ảnh đầu tiên → tự động đặt is_primary = 1.
	 *
	 * @return id ảnh mới hoặc -1 nếu thất bại
	 */
	public int insert(int hotelId, String imageUrl, boolean isPrimary) {
		String sql = "INSERT INTO hotel_images (hotel_id, image_url, is_primary) VALUES (?,?,?)";
		try (Connection conn = DBConnection.getConnection();
				PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
			ps.setInt(1, hotelId);
			ps.setString(2, imageUrl);
			ps.setBoolean(3, isPrimary);
			ps.executeUpdate();
			try (ResultSet rs = ps.getGeneratedKeys()) {
				if (rs.next()) {
					return rs.getInt(1);
				}
			}
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "insert() hotel_images thất bại hotelId=" + hotelId, e);
		}
		return -1;
	}

	/**
	 * Lấy tất cả ảnh của một khách sạn dưới dạng Map {id, imageUrl, isPrimary}. Ảnh
	 * primary đứng đầu.
	 */
	public java.util.List<java.util.Map<String, Object>> findByHotel(int hotelId) {
		java.util.List<java.util.Map<String, Object>> list = new java.util.ArrayList<>();
		String sql = "SELECT id, image_url, is_primary FROM hotel_images "
				+ "WHERE hotel_id = ? ORDER BY is_primary DESC, id ASC";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, hotelId);
			try (ResultSet rs = ps.executeQuery()) {
				while (rs.next()) {
					java.util.Map<String, Object> row = new java.util.LinkedHashMap<>();
					row.put("id", rs.getInt("id"));
					row.put("imageUrl", rs.getString("image_url"));
					row.put("isPrimary", rs.getBoolean("is_primary"));
					list.add(row);
				}
			}
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "findByHotel() hotelId=" + hotelId, e);
		}
		return list;
	}

	/**
	 * Lấy tất cả URL ảnh của một khách sạn, ảnh primary đứng đầu.
	 */
	public List<String> findUrlsByHotel(int hotelId) {
		List<String> list = new ArrayList<>();
		String sql = "SELECT image_url FROM hotel_images WHERE hotel_id = ? ORDER BY is_primary DESC, id ASC";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, hotelId);
			try (ResultSet rs = ps.executeQuery()) {
				while (rs.next()) {
					list.add(rs.getString("image_url"));
				}
			}
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "findUrlsByHotel() hotelId=" + hotelId, e);
		}
		return list;
	}

	/** Lấy URL ảnh primary (hoặc null nếu chưa có ảnh). */
	public String findPrimaryUrl(int hotelId) {
		String sql = "SELECT image_url FROM hotel_images WHERE hotel_id = ? AND is_primary = 1 LIMIT 1";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, hotelId);
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					return rs.getString("image_url");
				}
			}
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "findPrimaryUrl() hotelId=" + hotelId, e);
		}
		return null;
	}

	/** Đếm số ảnh của khách sạn. */
	public int countByHotel(int hotelId) {
		String sql = "SELECT COUNT(*) FROM hotel_images WHERE hotel_id = ?";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, hotelId);
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					return rs.getInt(1);
				}
			}
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "countByHotel() thất bại", e);
		}
		return 0;
	}

	/**
	 * Đặt ảnh làm primary: clear primary cũ rồi set ảnh mới. Dùng trong 1
	 * transaction.
	 */
	public boolean setPrimary(int imageId, int hotelId) {
		String clear = "UPDATE hotel_images SET is_primary = 0 WHERE hotel_id = ?";
		String set = "UPDATE hotel_images SET is_primary = 1 WHERE id = ? AND hotel_id = ?";
		try (Connection conn = DBConnection.getConnection()) {
			conn.setAutoCommit(false);
			try (PreparedStatement ps1 = conn.prepareStatement(clear)) {
				ps1.setInt(1, hotelId);
				ps1.executeUpdate();
			}
			try (PreparedStatement ps2 = conn.prepareStatement(set)) {
				ps2.setInt(1, imageId);
				ps2.setInt(2, hotelId);
				ps2.executeUpdate();
			}
			conn.commit();
			return true;
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "setPrimary() thất bại imageId=" + imageId, e);
		}
		return false;
	}

	/** Xóa ảnh theo id (chỉ xóa trong DB, file vật lý do Servlet xóa). */
	public boolean delete(int imageId, int hotelId) {
		String sql = "DELETE FROM hotel_images WHERE id = ? AND hotel_id = ?";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, imageId);
			ps.setInt(2, hotelId);
			return ps.executeUpdate() > 0;
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "delete() imageId=" + imageId, e);
		}
		return false;
	}
}
