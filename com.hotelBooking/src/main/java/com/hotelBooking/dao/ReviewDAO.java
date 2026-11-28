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

import com.hotelBooking.model.Review;
import com.hotelBooking.util.DBConnection;

/**
 * ReviewDAO – thao tác với bảng `reviews`.
 *
 * Sau khi INSERT, trigger trg_review_after_insert trong DB sẽ tự cập nhật
 * avg_rating và review_count trên bảng hotels. Java KHÔNG được tự UPDATE hai
 * cột đó.
 */
public class ReviewDAO {

	private static final Logger LOGGER = Logger.getLogger(ReviewDAO.class.getName());

	private static final String SELECT_BASE = "SELECT r.id, r.booking_id, r.customer_id, r.hotel_id, r.rating, "
			+ "       r.comment, r.owner_reply, r.owner_replied_at, r.is_hidden, r.created_at, "
			+ "       u.full_name AS customer_name, " + "       h.name      AS hotel_name, "
			+ "       rt.name     AS room_type_name " + "FROM reviews r "
			+ "JOIN users      u  ON r.customer_id  = u.id " + "JOIN hotels     h  ON r.hotel_id     = h.id "
			+ "JOIN bookings   b  ON r.booking_id   = b.id " + "JOIN room_types rt ON b.room_type_id = rt.id ";

	// ==========================================================
	// TẠO REVIEW
	// ==========================================================

	/**
	 * Customer viết review sau khi booking COMPLETED. Trước khi gọi method này,
	 * Servlet phải kiểm tra: 1. booking.customerId == loggedUser.id 2.
	 * booking.status == COMPLETED 3. Chưa có review nào cho booking này
	 * (existsByBookingId)
	 *
	 * @return id mới hoặc -1 nếu thất bại
	 */
	public int insert(Review review) {
		String sql = "INSERT INTO reviews (booking_id, customer_id, hotel_id, rating, comment) "
				+ "VALUES (?, ?, ?, ?, ?)";

		try (Connection conn = DBConnection.getConnection();
				PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

			ps.setInt(1, review.getBookingId());
			ps.setInt(2, review.getCustomerId());
			ps.setInt(3, review.getHotelId());
			ps.setInt(4, review.getRating());
			ps.setString(5, review.getComment());

			ps.executeUpdate();
			// Trigger trg_review_after_insert tự cập nhật avg_rating trên hotels
			try (ResultSet rs = ps.getGeneratedKeys()) {
				if (rs.next()) {
					return rs.getInt(1);
				}
			}

		} catch (SQLException e) {
			// SQLIntegrityConstraintViolationException nếu booking_id đã có review
			LOGGER.log(Level.SEVERE, "insert() review thất bại bookingId=" + review.getBookingId(), e);
		}
		return -1;
	}

	// ==========================================================
	// TÌM KIẾM
	// ==========================================================

	/** Kiểm tra booking đã có review chưa */
	public boolean existsByBookingId(int bookingId) {
		String sql = "SELECT 1 FROM reviews WHERE booking_id = ? LIMIT 1";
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

	public Review findByBookingId(int bookingId) {
		String sql = SELECT_BASE + "WHERE r.booking_id = ?";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, bookingId);
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					return mapRow(rs);
				}
			}
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "findByBookingId() thất bại", e);
		}
		return null;
	}

	/**
	 * Danh sách review của một khách sạn (chỉ hiện is_hidden=0). Dùng trên trang
	 * chi tiết khách sạn.
	 */
	public List<Review> findByHotel(int hotelId, int offset, int limit) {
		List<Review> list = new ArrayList<>();
		String sql = SELECT_BASE + "WHERE r.hotel_id = ? AND r.is_hidden = 0 "
				+ "ORDER BY r.created_at DESC LIMIT ? OFFSET ?";

		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setInt(1, hotelId);
			ps.setInt(2, limit);
			ps.setInt(3, offset);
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

	public int countByHotel(int hotelId) {
		String sql = "SELECT COUNT(*) FROM reviews WHERE hotel_id=? AND is_hidden=0";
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

	// ==========================================================
	// HOTEL OWNER – PHẢN HỒI REVIEW
	// ==========================================================

	/**
	 * Owner trả lời một review. Kiểm tra hotelId để đảm bảo owner đúng khách sạn.
	 */
	public boolean addOwnerReply(int reviewId, int hotelId, String reply) {
		String sql = "UPDATE reviews SET owner_reply=?, owner_replied_at=NOW() "
				+ "WHERE id=? AND hotel_id=? AND owner_reply IS NULL";
		// IS NULL: chỉ cho phép reply một lần

		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setString(1, reply);
			ps.setInt(2, reviewId);
			ps.setInt(3, hotelId);
			return ps.executeUpdate() > 0;

		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "addOwnerReply() reviewId=" + reviewId, e);
		}
		return false;
	}

	// ==========================================================
	// ADMIN – ẨN/HIỆN REVIEW
	// ==========================================================

	public boolean setHidden(int reviewId, boolean hidden) {
		String sql = "UPDATE reviews SET is_hidden=? WHERE id=?";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setBoolean(1, hidden);
			ps.setInt(2, reviewId);
			return ps.executeUpdate() > 0;
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "setHidden() reviewId=" + reviewId, e);
		}
		return false;
	}

	/** Admin xem tất cả review kể cả is_hidden=1 */
	public List<Review> findAll(int offset, int limit) {
		List<Review> list = new ArrayList<>();
		String sql = SELECT_BASE + "ORDER BY r.created_at DESC LIMIT ? OFFSET ?";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, limit);
			ps.setInt(2, offset);
			try (ResultSet rs = ps.executeQuery()) {
				while (rs.next()) {
					list.add(mapRow(rs));
				}
			}
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "findAll() reviews thất bại", e);
		}
		return list;
	}

	/** Customer xem lịch sử review của mình */
	public List<Review> findByCustomer(int customerId, int offset, int limit) {
		List<Review> list = new ArrayList<>();
		String sql = SELECT_BASE + "WHERE r.customer_id = ? ORDER BY r.created_at DESC LIMIT ? OFFSET ?";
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
			LOGGER.log(Level.SEVERE, "findByCustomer() customerId=" + customerId, e);
		}
		return list;
	}

	public int countByCustomer(int customerId) {
		String sql = "SELECT COUNT(*) FROM reviews WHERE customer_id=?";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, customerId);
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

	// ==========================================================
	// MAPPER
	// ==========================================================

	private Review mapRow(ResultSet rs) throws SQLException {
		Review r = new Review();
		r.setId(rs.getInt("id"));
		r.setBookingId(rs.getInt("booking_id"));
		r.setCustomerId(rs.getInt("customer_id"));
		r.setHotelId(rs.getInt("hotel_id"));
		r.setRating(rs.getInt("rating"));
		r.setComment(rs.getString("comment"));
		r.setOwnerReply(rs.getString("owner_reply"));
		r.setHidden(rs.getBoolean("is_hidden"));

		Timestamp replied = rs.getTimestamp("owner_replied_at");
		if (replied != null) {
			r.setOwnerRepliedAt(replied.toLocalDateTime());
		}

		Timestamp created = rs.getTimestamp("created_at");
		if (created != null) {
			r.setCreatedAt(created.toLocalDateTime());
		}

		try {
			r.setCustomerName(rs.getString("customer_name"));
		} catch (SQLException ignored) {
		}
		try {
			r.setHotelName(rs.getString("hotel_name"));
		} catch (SQLException ignored) {
		}
		try {
			r.setRoomTypeName(rs.getString("room_type_name"));
		} catch (SQLException ignored) {
		}

		return r;
	}
}
