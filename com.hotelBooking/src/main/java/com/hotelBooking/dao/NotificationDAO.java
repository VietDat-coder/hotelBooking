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

import com.hotelBooking.model.User;
import com.hotelBooking.util.DBConnection;
import com.hotelBooking.util.EmailUtil;

/**
 * NotificationDAO – gửi và đọc thông báo in-app cho mọi loại user.
 *
 * Dùng Map<String,Object> thay vì model riêng để giữ đơn giản. Keys: id,
 * userId, title, message, linkUrl, isRead, createdAt
 */
public class NotificationDAO {

	private static final Logger LOGGER = Logger.getLogger(NotificationDAO.class.getName());

	// ==========================================================
	// GỬI THÔNG BÁO
	// ==========================================================

	/**
	 * Tạo một thông báo mới.
	 *
	 * @param userId  người nhận
	 * @param title   tiêu đề ngắn
	 * @param message nội dung
	 * @param linkUrl URL khi click (null nếu không có)
	 * @return id mới hoặc -1 nếu thất bại
	 */
	public int create(int userId, String title, String message, String linkUrl) {
		String sql = "INSERT INTO notifications (user_id, title, message, link_url, is_read) "
				+ "VALUES (?, ?, ?, ?, 0)";

		try (Connection conn = DBConnection.getConnection();
				PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

			ps.setInt(1, userId);
			ps.setString(2, title);
			ps.setString(3, message);
			ps.setString(4, linkUrl);
			ps.executeUpdate();

			try (ResultSet rs = ps.getGeneratedKeys()) {
				if (rs.next()) {
					int notifId = rs.getInt(1);
					// Send email asynchronously
					new Thread(() -> {
						UserDAO userDAO = new UserDAO();
						User user = userDAO.findById(userId);
						if (user != null && user.getEmail() != null && !user.getEmail().isEmpty()) {
							String subject = "Thông báo: " + title;
							String body = EmailUtil.buildNotificationTemplate(user.getFullName(), title, message,
									linkUrl);
							EmailUtil.sendEmail(user.getEmail(), subject, body);
						}
					}).start();
					return notifId;
				}
			}

		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "create() notification thất bại userId=" + userId, e);
		}
		return -1;
	}

	/**
	 * Gửi thông báo đến tất cả ADMIN. Dùng khi customer tạo complaint mới.
	 */
	public void notifyAllAdmins(String title, String message, String linkUrl) {
		String findAdmins = "SELECT id FROM users WHERE role='ADMIN' AND status='ACTIVE'";

		try (Connection conn = DBConnection.getConnection();
				PreparedStatement ps = conn.prepareStatement(findAdmins);
				ResultSet rs = ps.executeQuery()) {

			while (rs.next()) {
				create(rs.getInt("id"), title, message, linkUrl);
			}

		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "notifyAllAdmins() thất bại", e);
		}
	}

	// ==========================================================
	// ĐỌC THÔNG BÁO
	// ==========================================================

	/**
	 * Danh sách thông báo của user (mới nhất trước).
	 *
	 * @return List<Map> mỗi map chứa: id, title, message, linkUrl, isRead,
	 *         createdAt
	 */
	public List<Map<String, Object>> findByUser(int userId, int limit) {
		List<Map<String, Object>> list = new ArrayList<>();
		String sql = "SELECT id, title, message, link_url, is_read, created_at "
				+ "FROM notifications WHERE user_id=? ORDER BY created_at DESC LIMIT ?";

		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setInt(1, userId);
			ps.setInt(2, limit);

			try (ResultSet rs = ps.executeQuery()) {
				while (rs.next()) {
					Map<String, Object> row = new LinkedHashMap<>();
					row.put("id", rs.getInt("id"));
					row.put("title", rs.getString("title"));
					row.put("message", rs.getString("message"));
					row.put("linkUrl", rs.getString("link_url"));
					row.put("isRead", rs.getBoolean("is_read"));
					row.put("createdAt", rs.getTimestamp("created_at"));
					list.add(row);
				}
			}

		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "findByUser() thất bại userId=" + userId, e);
		}
		return list;
	}

	/** Đếm số thông báo chưa đọc – dùng cho badge trên navbar */
	public int countUnread(int userId) {
		String sql = "SELECT COUNT(*) FROM notifications WHERE user_id=? AND is_read=0";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, userId);
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					return rs.getInt(1);
				}
			}
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "countUnread() thất bại", e);
		}
		return 0;
	}

	/** Đánh dấu đã đọc một thông báo */
	public void markRead(int notifId, int userId) {
		String sql = "UPDATE notifications SET is_read=1 WHERE id=? AND user_id=?";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, notifId);
			ps.setInt(2, userId);
			ps.executeUpdate();
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "markRead() thất bại", e);
		}
	}

	/** Đánh dấu tất cả đã đọc */
	public void markAllRead(int userId) {
		String sql = "UPDATE notifications SET is_read=1 WHERE user_id=? AND is_read=0";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, userId);
			ps.executeUpdate();
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "markAllRead() thất bại", e);
		}
	}
}
