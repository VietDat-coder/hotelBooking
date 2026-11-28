package com.hotelBooking.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.logging.Level;
import java.util.logging.Logger;

import com.hotelBooking.util.DBConnection;

/**
 * RoomTypeImageDAO – thao tác với bảng `room_type_images`. Cột: id |
 * room_type_id | image_url | is_primary | sort_order | uploaded_at
 */
public class RoomTypeImageDAO {

	private static final Logger LOGGER = Logger.getLogger(RoomTypeImageDAO.class.getName());

	/**
	 * Thêm ảnh mới cho loại phòng.
	 *
	 * @return id ảnh mới hoặc -1 nếu thất bại
	 */
	public int insert(int roomTypeId, String imageUrl, boolean isPrimary) {
		String sql = "INSERT INTO room_type_images (room_type_id, image_url, is_primary) VALUES (?,?,?)";
		try (Connection conn = DBConnection.getConnection();
				PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
			ps.setInt(1, roomTypeId);
			ps.setString(2, imageUrl);
			ps.setBoolean(3, isPrimary);
			ps.executeUpdate();
			try (ResultSet rs = ps.getGeneratedKeys()) {
				if (rs.next()) {
					return rs.getInt(1);
				}
			}
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "insert() room_type_images thất bại roomTypeId=" + roomTypeId, e);
		}
		return -1;
	}

	/**
	 * Lấy tất cả ảnh của một loại phòng, primary đứng đầu.
	 */
	public List<Map<String, Object>> findByRoomType(int roomTypeId) {
		List<Map<String, Object>> list = new ArrayList<>();
		String sql = "SELECT id, image_url, is_primary FROM room_type_images "
				+ "WHERE room_type_id = ? ORDER BY is_primary DESC, id ASC";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, roomTypeId);
			try (ResultSet rs = ps.executeQuery()) {
				while (rs.next()) {
					Map<String, Object> row = new LinkedHashMap<>();
					row.put("id", rs.getInt("id"));
					row.put("imageUrl", rs.getString("image_url"));
					row.put("isPrimary", rs.getBoolean("is_primary"));
					list.add(row);
				}
			}
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "findByRoomType() roomTypeId=" + roomTypeId, e);
		}
		return list;
	}

	/** Đếm số ảnh của một loại phòng. */
	public int countByRoomType(int roomTypeId) {
		String sql = "SELECT COUNT(*) FROM room_type_images WHERE room_type_id = ?";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, roomTypeId);
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					return rs.getInt(1);
				}
			}
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "countByRoomType() thất bại", e);
		}
		return 0;
	}

	/** Lấy URL ảnh primary (hoặc null). */
	public String findPrimaryUrl(int roomTypeId) {
		String sql = "SELECT image_url FROM room_type_images WHERE room_type_id = ? AND is_primary = 1 LIMIT 1";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, roomTypeId);
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					return rs.getString("image_url");
				}
			}
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "findPrimaryUrl() roomTypeId=" + roomTypeId, e);
		}
		return null;
	}

	/** Đặt ảnh làm primary trong 1 transaction. */
	public boolean setPrimary(int imageId, int roomTypeId) {
		String clear = "UPDATE room_type_images SET is_primary = 0 WHERE room_type_id = ?";
		String set = "UPDATE room_type_images SET is_primary = 1 WHERE id = ? AND room_type_id = ?";
		try (Connection conn = DBConnection.getConnection()) {
			conn.setAutoCommit(false);
			try (PreparedStatement ps1 = conn.prepareStatement(clear)) {
				ps1.setInt(1, roomTypeId);
				ps1.executeUpdate();
			}
			try (PreparedStatement ps2 = conn.prepareStatement(set)) {
				ps2.setInt(1, imageId);
				ps2.setInt(2, roomTypeId);
				ps2.executeUpdate();
			}
			conn.commit();
			return true;
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "setPrimary() thất bại imageId=" + imageId, e);
		}
		return false;
	}

	/** Xóa ảnh theo id (file vật lý do Servlet xóa). */
	public boolean delete(int imageId, int roomTypeId) {
		String sql = "DELETE FROM room_type_images WHERE id = ? AND room_type_id = ?";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, imageId);
			ps.setInt(2, roomTypeId);
			return ps.executeUpdate() > 0;
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "delete() imageId=" + imageId, e);
		}
		return false;
	}
}
