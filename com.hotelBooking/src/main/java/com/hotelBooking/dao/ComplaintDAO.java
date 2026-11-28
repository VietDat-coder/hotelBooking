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

import com.hotelBooking.model.Complaint;
import com.hotelBooking.util.DBConnection;

/**
 * ComplaintDAO – thao tác với bảng `complaints` và `complaint_logs`.
 *
 * Mọi thay đổi status đều phải ghi vào complaint_logs để audit. Method
 * updateStatus() tự động log thay đổi trong cùng transaction.
 */
public class ComplaintDAO {

	private static final Logger LOGGER = Logger.getLogger(ComplaintDAO.class.getName());

	private static final String SELECT_BASE = "SELECT c.id, c.customer_id, c.booking_id, c.hotel_id, c.title, c.content, "
			+ "       c.status, c.admin_id, c.admin_note, c.refund_amount, " + "       c.created_at, c.updated_at, "
			+ "       cu.full_name AS customer_name, " + "       h.name       AS hotel_name, "
			+ "       ad.full_name AS admin_name " + "FROM complaints c " + "JOIN users  cu ON c.customer_id = cu.id "
			+ "JOIN hotels h  ON c.hotel_id    = h.id " + "LEFT JOIN users ad ON c.admin_id = ad.id ";

	// ==========================================================
	// TẠO KHIẾU NẠI
	// ==========================================================

	/**
	 * Customer gửi khiếu nại. Trước khi gọi, Servlet phải verify: 1.
	 * booking.customerId == loggedUser.id 2. booking.status == COMPLETED hoặc có
	 * vấn đề 3. Chưa có complaint cho booking này (existsByBookingId)
	 *
	 * @return id mới hoặc -1 nếu thất bại
	 */
	public int insert(Complaint c) {
		String sql = "INSERT INTO complaints (customer_id, booking_id, hotel_id, title, content, status) "
				+ "VALUES (?, ?, ?, ?, ?, 'PENDING')";

		try (Connection conn = DBConnection.getConnection();
				PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

			ps.setInt(1, c.getCustomerId());
			ps.setInt(2, c.getBookingId());
			ps.setInt(3, c.getHotelId());
			ps.setString(4, c.getTitle());
			ps.setString(5, c.getContent());

			ps.executeUpdate();
			try (ResultSet rs = ps.getGeneratedKeys()) {
				if (rs.next()) {
					int newId = rs.getInt(1);
					// Log việc tạo complaint
					insertLog(conn, newId, c.getCustomerId(), "CREATED", null, "PENDING", "Khiếu nại mới được gửi");
					return newId;
				}
			}

		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "insert() complaint thất bại bookingId=" + c.getBookingId(), e);
		}
		return -1;
	}

	/** Kiểm tra booking đã có complaint chưa */
	public boolean existsByBookingId(int bookingId) {
		String sql = "SELECT 1 FROM complaints WHERE booking_id=? LIMIT 1";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, bookingId);
			try (ResultSet rs = ps.executeQuery()) {
				return rs.next();
			}
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "existsByBookingId() thất bại", e);
		}
		return false;
	}

	// ==========================================================
	// TÌM KIẾM
	// ==========================================================

	public Complaint findById(int id) {
		String sql = SELECT_BASE + "WHERE c.id = ?";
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

	/** Danh sách khiếu nại của customer */
	public List<Complaint> findByCustomer(int customerId, int offset, int limit) {
		List<Complaint> list = new ArrayList<>();
		String sql = SELECT_BASE + "WHERE c.customer_id=? ORDER BY c.created_at DESC LIMIT ? OFFSET ?";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, customerId);
			ps.setInt(2, limit);
			ps.setInt(3, offset);
			try (ResultSet rs = ps.executeQuery()) {
				while (rs.next()) {
					list.add(mapRow(rs));
				}
			}
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "findByCustomer() thất bại", e);
		}
		return list;
	}

	/**
	 * Admin: danh sách khiếu nại với filter status và phân trang.
	 *
	 * @param status null = tất cả
	 */
	public List<Complaint> findAll(String status, int offset, int limit) {
		List<Complaint> list = new ArrayList<>();
		StringBuilder sql = new StringBuilder(SELECT_BASE + "WHERE 1=1 ");
		List<Object> params = new ArrayList<>();

		if (status != null && !status.isEmpty()) {
			sql.append("AND c.status=? ");
			params.add(status);
		}
		sql.append("ORDER BY c.created_at DESC LIMIT ? OFFSET ?");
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
			LOGGER.log(Level.SEVERE, "findAll() complaints thất bại", e);
		}
		return list;
	}

	public int countAll(String status) {
		StringBuilder sql = new StringBuilder("SELECT COUNT(*) FROM complaints WHERE 1=1 ");
		List<Object> params = new ArrayList<>();
		if (status != null && !status.isEmpty()) {
			sql.append("AND status=? ");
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
			LOGGER.log(Level.SEVERE, "countAll() complaints thất bại", e);
		}
		return 0;
	}

	// ==========================================================
	// ADMIN – CẬP NHẬT TRẠNG THÁI (kèm log)
	// ==========================================================

	/**
	 * Admin cập nhật trạng thái complaint. Dùng transaction để đảm bảo cả UPDATE
	 * complaints và INSERT complaint_logs thành công hoặc thất bại cùng nhau.
	 *
	 * @param complaintId  id khiếu nại
	 * @param adminId      id admin xử lý
	 * @param newStatus    trạng thái mới
	 * @param adminNote    ghi chú của admin
	 * @param refundAmount số tiền hoàn (0 nếu không hoàn)
	 */
	public boolean updateStatus(int complaintId, int adminId, Complaint.Status newStatus, String adminNote,
			BigDecimal refundAmount) {
		Connection conn = null;
		try {
			conn = DBConnection.getConnection();
			conn.setAutoCommit(false); // Bắt đầu transaction

			// Lấy status hiện tại để ghi vào log
			String oldStatus = null;
			try (PreparedStatement ps = conn.prepareStatement("SELECT status FROM complaints WHERE id=?")) {
				ps.setInt(1, complaintId);
				try (ResultSet rs = ps.executeQuery()) {
					if (rs.next()) {
						oldStatus = rs.getString("status");
					}
				}
			}

			if (oldStatus == null) {
				conn.rollback();
				return false; // Không tìm thấy complaint
			}

			// UPDATE complaints
			String updateSql = "UPDATE complaints SET status=?, admin_id=?, admin_note=?, "
					+ "  refund_amount=?, updated_at=NOW() WHERE id=?";

			try (PreparedStatement ps = conn.prepareStatement(updateSql)) {
				ps.setString(1, newStatus.name());
				ps.setInt(2, adminId);
				ps.setString(3, adminNote);
				ps.setBigDecimal(4, refundAmount != null ? refundAmount : BigDecimal.ZERO);
				ps.setInt(5, complaintId);
				ps.executeUpdate();
			}

			// INSERT complaint_logs
			insertLog(conn, complaintId, adminId, "STATUS_CHANGED", oldStatus, newStatus.name(), adminNote);

			conn.commit();
			return true;

		} catch (SQLException e) {
			DBConnection.rollback(conn);
			LOGGER.log(Level.SEVERE, "updateStatus() thất bại complaintId=" + complaintId, e);
			return false;
		} finally {
			if (conn != null) {
				try {
					conn.setAutoCommit(true);
				} catch (SQLException ignored) {
				}
				DBConnection.closeConnection(conn);
			}
		}
	}

	// ==========================================================
	// COMPLAINT LOGS
	// ==========================================================

	/**
	 * Ghi một dòng vào complaint_logs. Gọi trong cùng Connection (cùng transaction)
	 * với thao tác chính.
	 */
	private void insertLog(Connection conn, int complaintId, int actorId, String action, String oldStatus,
			String newStatus, String note) throws SQLException {
		String sql = "INSERT INTO complaint_logs " + "  (complaint_id, actor_id, action, old_status, new_status, note) "
				+ "VALUES (?, ?, ?, ?, ?, ?)";

		try (PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, complaintId);
			ps.setInt(2, actorId);
			ps.setString(3, action);
			ps.setString(4, oldStatus); // null nếu là lần đầu
			ps.setString(5, newStatus);
			ps.setString(6, note);
			ps.executeUpdate();
		}
	}

	// ==========================================================
	// MAPPER
	// ==========================================================

	private Complaint mapRow(ResultSet rs) throws SQLException {
		Complaint c = new Complaint();
		c.setId(rs.getInt("id"));
		c.setCustomerId(rs.getInt("customer_id"));
		c.setBookingId(rs.getInt("booking_id"));
		c.setHotelId(rs.getInt("hotel_id"));
		c.setTitle(rs.getString("title"));
		c.setContent(rs.getString("content"));
		c.setStatus(Complaint.Status.valueOf(rs.getString("status")));

		int adminId = rs.getInt("admin_id");
		if (!rs.wasNull()) {
			c.setAdminId(adminId);
		}

		c.setAdminNote(rs.getString("admin_note"));
		c.setRefundAmount(rs.getBigDecimal("refund_amount"));

		Timestamp created = rs.getTimestamp("created_at");
		if (created != null) {
			c.setCreatedAt(created.toLocalDateTime());
		}

		Timestamp updated = rs.getTimestamp("updated_at");
		if (updated != null) {
			c.setUpdatedAt(updated.toLocalDateTime());
		}

		try {
			c.setCustomerName(rs.getString("customer_name"));
		} catch (SQLException ignored) {
		}
		try {
			c.setHotelName(rs.getString("hotel_name"));
		} catch (SQLException ignored) {
		}
		try {
			c.setAdminName(rs.getString("admin_name"));
		} catch (SQLException ignored) {
		}

		return c;
	}
}
