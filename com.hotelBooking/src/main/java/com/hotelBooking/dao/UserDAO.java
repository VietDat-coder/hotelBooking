package com.hotelBooking.dao;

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

import org.mindrot.jbcrypt.BCrypt;

import com.hotelBooking.model.LoginResult;
import com.hotelBooking.model.User;
import com.hotelBooking.util.DBConnection;


public class UserDAO {

	private static final Logger LOGGER = Logger.getLogger(UserDAO.class.getName());

	private static final String TABLE = "users";
	private static final String COL_ID = "id";
	private static final String COL_NAME = "full_name";
	private static final String COL_EMAIL = "email";
	private static final String COL_PASS = "password_hash";
	private static final String COL_PHONE = "phone";
	private static final String COL_AVATAR = "avatar_url";
	private static final String COL_ROLE = "role";
	private static final String COL_STATUS = "status";
	private static final String COL_VERIFIED = "email_verified";
	private static final String COL_CREATED = "created_at";
	private static final String COL_UPDATED = "updated_at";

	private static final String SELECT_BASE = "SELECT id, full_name, email, password_hash, phone, avatar_url, "
			+ "       role, status, email_verified, created_at, updated_at " + "FROM users ";

	// ==========================================================
	// ĐĂNG KÝ TÀI KHOẢN MỚI
	// ==========================================================

	public int register(User user) {

		String hashed = BCrypt.hashpw(user.getPasswordHash(), BCrypt.gensalt(12));

		String sql = "INSERT INTO users (full_name, email, password_hash, phone, role, status, email_verified) "
				+ "VALUES (?, ?, ?, ?, ?, ?, ?)";

		try (Connection conn = DBConnection.getConnection();
				PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

			ps.setString(1, user.getFullName().trim());
			ps.setString(2, user.getEmail().trim().toLowerCase());
			ps.setString(3, hashed);
			ps.setString(4, user.getPhone());
			ps.setString(5, user.getRole().name());
			ps.setString(6, User.Status.ACTIVE.name());
			ps.setBoolean(7, false);

			int affected = ps.executeUpdate();
			if (affected == 0) {
				return -1;
			}

			try (ResultSet rs = ps.getGeneratedKeys()) {
				if (rs.next()) {
					return rs.getInt(1);
				}
			}

		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "register() thất bại cho email: " + user.getEmail(), e);
		}
		return -1;
	}

	// ==========================================================
	// CẬP NHẬT THÔNG TIN CÁ NHÂN
	// ==========================================================

	/**
	 * Cập nhật thông tin cơ bản của customer (không đổi password / email / role).
	 *
	 * @param userId   id user cần cập nhật
	 * @param fullName tên mới
	 * @param phone    số điện thoại mới (null nếu không đổi)
	 * @return true nếu thành công
	 */
	public boolean updateProfile(int userId, String fullName, String phone) {
		String sql = "UPDATE users SET full_name=?, phone=?, updated_at=NOW() WHERE id=?";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setString(1, fullName != null ? fullName.trim() : "");
			ps.setString(2, phone);
			ps.setInt(3, userId);
			return ps.executeUpdate() > 0;
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "updateProfile() userId=" + userId, e);
		}
		return false;
	}

	// ==========================================================
	// ĐĂNG NHẬP
	// ==========================================================

	/**
	 * Xác thực đăng nhập. Trả User object (password_hash đã xóa) nếu đúng, null nếu
	 * sai.
	 *
	 * @param email   email nhập từ form
	 * @param rawPass password thuần nhập từ form
	 */
	public LoginResult login(String email, String rawPass) {
		String sql = SELECT_BASE + "WHERE email = ? AND status != 'BANNED'";

		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setString(1, email.trim().toLowerCase());

			try (ResultSet rs = ps.executeQuery()) {
				if (!rs.next()) {
					LOGGER.info("LOGIN_FAILED reason=ACCOUNT_NOT_FOUND_OR_BANNED");
					return LoginResult.failed(LoginResult.Status.INVALID_CREDENTIALS);
				}

				String storedHash = rs.getString(COL_PASS);
				boolean passwordOk;
				try {
					passwordOk = BCrypt.checkpw(rawPass, storedHash);
				} catch (Exception bcryptEx) {
					LOGGER.log(Level.WARNING, "LOGIN_FAILED reason=INVALID_PASSWORD_HASH", bcryptEx);
					return LoginResult.failed(LoginResult.Status.INVALID_PASSWORD_HASH);
				}
				if (!passwordOk) {
					LOGGER.info("LOGIN_FAILED reason=INVALID_PASSWORD");
					return LoginResult.failed(LoginResult.Status.INVALID_CREDENTIALS);
				}

				User user = mapRow(rs);
				user.setPasswordHash(null); // KHÔNG trả hash ra ngoài
				return LoginResult.authenticated(user);
			}

		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE,
					"LOGIN_FAILED reason=DATABASE_ERROR SQLState=" + e.getSQLState() + " vendorCode="
							+ e.getErrorCode(),
					e);
			return LoginResult.failed(LoginResult.Status.DATABASE_ERROR);
		}
	}

	// ==========================================================
	// TÌM KIẾM
	// ==========================================================

	public User findById(int id) {
		String sql = SELECT_BASE + "WHERE id = ?";

		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setInt(1, id);
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					User u = mapRow(rs);
					u.setPasswordHash(null);
					return u;
				}
			}

		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "findById() id=" + id, e);
		}
		return null;
	}

	public User findByEmail(String email) {
		String sql = SELECT_BASE + "WHERE email = ?";

		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setString(1, email.trim().toLowerCase());
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					User u = mapRow(rs);
					u.setPasswordHash(null);
					return u;
				}
			}

		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "findByEmail() email=" + email, e);
		}
		return null;
	}

	/**
	 * Find active customer accounts matching either contact value. Returning every
	 * match lets the caller reject conflicting email/phone pairs safely.
	 */
	public List<User> findCustomersByContact(String email, String phone) {
		List<User> customers = new ArrayList<>();
		boolean hasEmail = email != null && !email.trim().isEmpty();
		boolean hasPhone = phone != null && !phone.trim().isEmpty();
		if (!hasEmail && !hasPhone) {
			return customers;
		}

		StringBuilder sql = new StringBuilder(SELECT_BASE)
				.append("WHERE role='CUSTOMER' AND status='ACTIVE' AND (");
		if (hasEmail) {
			sql.append("LOWER(email)=?");
		}
		if (hasEmail && hasPhone) {
			sql.append(" OR ");
		}
		if (hasPhone) {
			sql.append("phone=?");
		}
		sql.append(")");

		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql.toString())) {
			int index = 1;
			if (hasEmail) {
				ps.setString(index++, email.trim().toLowerCase());
			}
			if (hasPhone) {
				ps.setString(index, phone.trim());
			}
			try (ResultSet rs = ps.executeQuery()) {
				while (rs.next()) {
					User user = mapRow(rs);
					user.setPasswordHash(null);
					customers.add(user);
				}
			}
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "findCustomersByContact() thất bại", e);
			return null;
		}
		return customers;
	}

	/** Kiểm tra email đã tồn tại – dùng khi register */
	public boolean emailExists(String email) {
		String sql = "SELECT 1 FROM users WHERE email = ? LIMIT 1";

		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setString(1, email.trim().toLowerCase());
			try (ResultSet rs = ps.executeQuery()) {
				return rs.next();
			}

		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "emailExists() email=" + email, e);
		}
		return false;
	}

	// ==========================================================
	// ADMIN – danh sách user với lọc/phân trang
	// ==========================================================

	/**
	 * Lấy danh sách user với filter và phân trang.
	 *
	 * @param role    null = tất cả role
	 * @param status  null = tất cả status
	 * @param keyword tìm theo tên hoặc email, null = không tìm
	 * @param offset  bắt đầu từ bản ghi nào
	 * @param limit   bao nhiêu bản ghi
	 */
	public List<User> findAll(String role, String status, String keyword, int offset, int limit) {
		List<User> list = new ArrayList<>();

		StringBuilder sql = new StringBuilder(SELECT_BASE + "WHERE 1=1 ");
		List<Object> params = new ArrayList<>();

		if (role != null && !role.isEmpty()) {
			sql.append("AND role = ? ");
			params.add(role);
		}
		if (status != null && !status.isEmpty()) {
			sql.append("AND status = ? ");
			params.add(status);
		}
		if (keyword != null && !keyword.trim().isEmpty()) {
			sql.append("AND (full_name LIKE ? OR email LIKE ?) ");
			params.add("%" + keyword.trim() + "%");
			params.add("%" + keyword.trim() + "%");
		}
		sql.append("ORDER BY created_at DESC LIMIT ? OFFSET ?");
		params.add(limit);
		params.add(offset);

		try (Connection conn = DBConnection.getConnection();
				PreparedStatement ps = conn.prepareStatement(sql.toString())) {

			for (int i = 0; i < params.size(); i++) {
				ps.setObject(i + 1, params.get(i));
			}

			try (ResultSet rs = ps.executeQuery()) {
				while (rs.next()) {
					User u = mapRow(rs);
					u.setPasswordHash(null);
					list.add(u);
				}
			}

		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "findAll() thất bại", e);
		}
		return list;
	}

	public int countAll(String role, String status, String keyword) {
		StringBuilder sql = new StringBuilder("SELECT COUNT(*) FROM users WHERE 1=1 ");
		List<Object> params = new ArrayList<>();

		if (role != null && !role.isEmpty()) {
			sql.append("AND role = ? ");
			params.add(role);
		}
		if (status != null && !status.isEmpty()) {
			sql.append("AND status = ? ");
			params.add(status);
		}
		if (keyword != null && !keyword.trim().isEmpty()) {
			sql.append("AND (full_name LIKE ? OR email LIKE ?) ");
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
			LOGGER.log(Level.SEVERE, "countAll() thất bại", e);
		}
		return 0;
	}

	// ==========================================================
	// CẬP NHẬT
	// ==========================================================

	/** Cập nhật thông tin cá nhân (không đổi password, role, status) */
	public boolean updateProfile(int userId, String fullName, String phone, String avatarUrl) {
		String sql = "UPDATE users SET full_name=?, phone=?, avatar_url=?, updated_at=NOW() " + "WHERE id=?";

		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setString(1, fullName.trim());
			ps.setString(2, phone);
			ps.setString(3, avatarUrl);
			ps.setInt(4, userId);
			return ps.executeUpdate() > 0;

		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "updateProfile() id=" + userId, e);
		}
		return false;
	}

	/** Đổi password – BCrypt hash mới */
	public boolean updatePassword(int userId, String newRawPass) {
		String hashed = BCrypt.hashpw(newRawPass, BCrypt.gensalt(12));
		String sql = "UPDATE users SET password_hash=?, updated_at=NOW() WHERE id=?";

		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setString(1, hashed);
			ps.setInt(2, userId);
			return ps.executeUpdate() > 0;

		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "updatePassword() id=" + userId, e);
		}
		return false;
	}

	/** Admin: thay đổi status (ACTIVE / INACTIVE / BANNED) */
	public boolean updateStatus(int userId, User.Status newStatus) {
		String sql = "UPDATE users SET status=?, updated_at=NOW() WHERE id=?";

		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setString(1, newStatus.name());
			ps.setInt(2, userId);
			return ps.executeUpdate() > 0;

		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "updateStatus() id=" + userId, e);
		}
		return false;
	}

	/** Xác nhận mật khẩu hiện tại (dùng trước khi đổi mật khẩu) */
	public boolean verifyPassword(int userId, String rawPass) {
		String sql = "SELECT password_hash FROM users WHERE id=?";

		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setInt(1, userId);
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					return BCrypt.checkpw(rawPass, rs.getString("password_hash"));
				}
			}

		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "verifyPassword() id=" + userId, e);
		}
		return false;
	}

	// ==========================================================
	// MAPPER – ResultSet → User object
	// ==========================================================

	/**
	 * Map một hàng ResultSet thành User. Cursor đã ở đúng hàng (rs.next() đã gọi
	 * trước đó).
	 */
	private User mapRow(ResultSet rs) throws SQLException {
		User u = new User();
		u.setId(rs.getInt(COL_ID));
		u.setFullName(rs.getString(COL_NAME));
		u.setEmail(rs.getString(COL_EMAIL));
		u.setPasswordHash(rs.getString(COL_PASS)); // Caller tự xóa nếu cần
		u.setPhone(rs.getString(COL_PHONE));
		u.setAvatarUrl(rs.getString(COL_AVATAR));
		u.setRole(User.Role.valueOf(rs.getString(COL_ROLE)));
		u.setStatus(User.Status.valueOf(rs.getString(COL_STATUS)));
		u.setEmailVerified(rs.getBoolean(COL_VERIFIED));

		Timestamp created = rs.getTimestamp(COL_CREATED);
		if (created != null) {
			u.setCreatedAt(created.toLocalDateTime());
		}

		Timestamp updated = rs.getTimestamp(COL_UPDATED);
		if (updated != null) {
			u.setUpdatedAt(updated.toLocalDateTime());
		}

		return u;
	}
}
