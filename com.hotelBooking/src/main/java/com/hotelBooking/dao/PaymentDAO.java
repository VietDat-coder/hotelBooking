package com.hotelBooking.dao;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Timestamp;
import java.util.logging.Level;
import java.util.logging.Logger;

import com.hotelBooking.model.Payment;
import com.hotelBooking.util.DBConnection;

/**
 * PaymentDAO – thao tác với bảng `payments`.
 *
 * Quan hệ 1-1 với bookings: mỗi booking có đúng một payment record. Payment
 * được tạo ngay sau khi booking được tạo thành công.
 */
public class PaymentDAO {

	private static final Logger LOGGER = Logger.getLogger(PaymentDAO.class.getName());

	private static final String SELECT_BASE = "SELECT id, booking_id, amount, method, status, transaction_ref, "
			+ "       refund_amount, refund_note, paid_at, refunded_at, created_at " + "FROM payments ";

	// ==========================================================
	// TẠO PAYMENT
	// ==========================================================

	/**
	 * Tạo payment record mới với status = PENDING. Gọi ngay sau khi
	 * BookingDAO.create() thành công.
	 *
	 * @return id được tạo, hoặc -1 nếu thất bại
	 */
	public int create(Payment payment) {
		String sql = "INSERT INTO payments (booking_id, amount, method, status, transaction_ref) "
				+ "VALUES (?, ?, ?, 'PENDING', ?)";

		try (Connection conn = DBConnection.getConnection();
				PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

			ps.setInt(1, payment.getBookingId());
			ps.setBigDecimal(2, payment.getAmount());
			ps.setString(3, payment.getMethod().name());
			ps.setString(4, payment.getTransactionRef());

			ps.executeUpdate();
			try (ResultSet rs = ps.getGeneratedKeys()) {
				if (rs.next()) {
					return rs.getInt(1);
				}
			}

		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "create() payment thất bại bookingId=" + payment.getBookingId(), e);
		}
		return -1;
	}

	// ==========================================================
	// TÌM KIẾM
	// ==========================================================

	public Payment findByBookingId(int bookingId) {
		String sql = SELECT_BASE + "WHERE booking_id = ?";

		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setInt(1, bookingId);
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					return mapRow(rs);
				}
			}

		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "findByBookingId() bookingId=" + bookingId, e);
		}
		return null;
	}

	public Payment findById(int id) {
		String sql = SELECT_BASE + "WHERE id = ?";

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
	// CẬP NHẬT TRẠNG THÁI THANH TOÁN
	// ==========================================================

	/**
	 * Tạo payment record với status=PENDING (dùng khi chưa có record nào). Khác với
	 * create(Payment) ở chỗ nhận tham số trực tiếp, không cần tạo object.
	 */
	public int createPending(int bookingId, BigDecimal amount, Payment.Method method) {
		String sql = "INSERT INTO payments (booking_id, amount, method, status) VALUES (?, ?, ?, 'PENDING')";
		try (Connection conn = DBConnection.getConnection();
				PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
			ps.setInt(1, bookingId);
			ps.setBigDecimal(2, amount);
			ps.setString(3, method.name());
			ps.executeUpdate();
			try (ResultSet rs = ps.getGeneratedKeys()) {
				if (rs.next()) {
					return rs.getInt(1);
				}
			}
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "createPending() thất bại bookingId=" + bookingId, e);
		}
		return -1;
	}

	public boolean prepareVnpay(int bookingId, BigDecimal amount, String orderReference) {
		Connection conn = null;
		try {
			conn = DBConnection.getConnection();
			conn.setAutoCommit(false);
			String status = null;
			try (PreparedStatement ps = conn.prepareStatement(
					"SELECT status FROM payments WHERE booking_id=? FOR UPDATE")) {
				ps.setInt(1, bookingId);
				try (ResultSet rs = ps.executeQuery()) {
					if (rs.next()) {
						status = rs.getString("status");
					}
				}
			}

			if (Payment.Status.PAID.name().equals(status)) {
				conn.rollback();
				return false;
			}
			if (status == null) {
				try (PreparedStatement ps = conn.prepareStatement(
						"INSERT INTO payments (booking_id, amount, method, status, transaction_ref) "
								+ "VALUES (?, ?, 'VNPAY', 'PENDING', ?)")) {
					ps.setInt(1, bookingId);
					ps.setBigDecimal(2, amount);
					ps.setString(3, orderReference);
					ps.executeUpdate();
				}
			} else {
				try (PreparedStatement ps = conn.prepareStatement(
						"UPDATE payments SET amount=?, method='VNPAY', status='PENDING', transaction_ref=?, "
								+ "paid_at=NULL WHERE booking_id=? AND status IN ('PENDING','FAILED')")) {
					ps.setBigDecimal(1, amount);
					ps.setString(2, orderReference);
					ps.setInt(3, bookingId);
					if (ps.executeUpdate() != 1) {
						conn.rollback();
						return false;
					}
				}
			}
			conn.commit();
			return true;
		} catch (SQLException e) {
			DBConnection.rollback(conn);
			LOGGER.log(Level.SEVERE, "prepareVnpay() thất bại bookingId=" + bookingId, e);
			return false;
		} finally {
			DBConnection.closeConnection(conn);
		}
	}

	public boolean markVnpayAsPaid(int bookingId, String orderReference, String transactionNo, BigDecimal amount) {
		Connection conn = null;
		boolean updated = false;
		try {
			conn = DBConnection.getConnection();
			conn.setAutoCommit(false);
			String status;
			String method;
			BigDecimal storedAmount;
			String storedReference;
			String bookingStatus;
			String sql = "SELECT p.status, p.method, p.amount, p.transaction_ref, b.status AS booking_status "
					+ "FROM payments p JOIN bookings b ON b.id=p.booking_id "
					+ "WHERE p.booking_id=? FOR UPDATE";
			try (PreparedStatement ps = conn.prepareStatement(sql)) {
				ps.setInt(1, bookingId);
				try (ResultSet rs = ps.executeQuery()) {
					if (!rs.next()) {
						conn.rollback();
						return false;
					}
					status = rs.getString("status");
					method = rs.getString("method");
					storedAmount = rs.getBigDecimal("amount");
					storedReference = rs.getString("transaction_ref");
					bookingStatus = rs.getString("booking_status");
				}
			}

			if (Payment.Status.PAID.name().equals(status)) {
				return transactionNo != null && transactionNo.equals(storedReference)
						&& amount.compareTo(storedAmount) == 0;
			}
			if (!Payment.Status.PENDING.name().equals(status) || !Payment.Method.VNPAY.name().equals(method)
					|| !orderReference.equals(storedReference) || amount.compareTo(storedAmount) != 0
					|| !("CONFIRMED".equals(bookingStatus) || "CHECKED_IN".equals(bookingStatus))) {
				conn.rollback();
				return false;
			}

			try (PreparedStatement ps = conn.prepareStatement(
					"UPDATE payments SET status='PAID', paid_at=NOW(), transaction_ref=? "
							+ "WHERE booking_id=? AND status='PENDING' AND method='VNPAY' "
							+ "AND amount=? AND transaction_ref=?")) {
				ps.setString(1, transactionNo);
				ps.setInt(2, bookingId);
				ps.setBigDecimal(3, amount);
				ps.setString(4, orderReference);
				updated = ps.executeUpdate() == 1;
			}
			if (!updated) {
				conn.rollback();
				return false;
			}
			conn.commit();
		} catch (SQLException e) {
			DBConnection.rollback(conn);
			LOGGER.log(Level.SEVERE, "markVnpayAsPaid() thất bại bookingId=" + bookingId, e);
			return false;
		} finally {
			DBConnection.closeConnection(conn);
		}
		recordAdminFee(bookingId);
		return updated;
	}

	public boolean markVnpayAsFailed(int bookingId, String orderReference, BigDecimal amount) {
		String sql = "UPDATE payments SET status='FAILED' WHERE booking_id=? AND method='VNPAY' "
				+ "AND status='PENDING' AND transaction_ref=? AND amount=?";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, bookingId);
			ps.setString(2, orderReference);
			ps.setBigDecimal(3, amount);
			return ps.executeUpdate() == 1;
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "markVnpayAsFailed() thất bại bookingId=" + bookingId, e);
			return false;
		}
	}

	/**
	 * Cập nhật phương thức thanh toán và số tiền (dùng khi user chuyển từ phương
	 * thức khác sang VNPay hoặc cập nhật số tiền đặt cọc).
	 */
	public boolean updateMethodAndAmount(int bookingId, Payment.Method method, BigDecimal amount) {
		String sql = "UPDATE payments SET method=?, amount=? WHERE booking_id=? AND status='PENDING'";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setString(1, method.name());
			ps.setBigDecimal(2, amount);
			ps.setInt(3, bookingId);
			return ps.executeUpdate() > 0;
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "updateMethodAndAmount() thất bại bookingId=" + bookingId, e);
		}
		return false;
	}

	/**
	 * Hoàn tiền (toàn phần hoặc một phần). Được gọi khi Admin giải quyết complaint
	 * hoặc booking bị cancel.
	 *
	 * @param bookingId    id booking
	 * @param refundAmount số tiền hoàn (có thể < total)
	 * @param refundNote   lý do hoàn tiền
	 */
	public boolean refund(int bookingId, BigDecimal refundAmount, String refundNote) {
		// Xác định status mới: nếu hoàn toàn bộ → REFUNDED, hoàn một phần →
		// PARTIALLY_REFUNDED
		String statusSql = "SELECT amount FROM payments WHERE booking_id=?";
		String newStatus = "REFUNDED";

		try (Connection conn = DBConnection.getConnection()) {

			// Lấy total amount để so sánh
			try (PreparedStatement ps = conn.prepareStatement(statusSql)) {
				ps.setInt(1, bookingId);
				try (ResultSet rs = ps.executeQuery()) {
					if (rs.next()) {
						BigDecimal total = rs.getBigDecimal("amount");
						if (refundAmount.compareTo(total) < 0) {
							newStatus = "PARTIALLY_REFUNDED";
						}
					}
				}
			}

			// Cập nhật
			String sql = "UPDATE payments SET status=?, refund_amount=?, refund_note=?, refunded_at=NOW() "
					+ "WHERE booking_id=? AND status='PAID'";

			try (PreparedStatement ps = conn.prepareStatement(sql)) {
				ps.setString(1, newStatus);
				ps.setBigDecimal(2, refundAmount);
				ps.setString(3, refundNote);
				ps.setInt(4, bookingId);
				return ps.executeUpdate() > 0;
			}

		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "refund() bookingId=" + bookingId, e);
		}
		return false;
	}

	/** Đánh dấu thanh toán thất bại */
	public boolean markAsFailed(int bookingId) {
		String sql = "UPDATE payments SET status='FAILED' WHERE booking_id=? AND status='PENDING'";

		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setInt(1, bookingId);
			return ps.executeUpdate() > 0;

		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "markAsFailed() bookingId=" + bookingId, e);
		}
		return false;
	}

	// ==========================================================
	// MAPPER
	// ==========================================================

	private Payment mapRow(ResultSet rs) throws SQLException {
		Payment p = new Payment();
		p.setId(rs.getInt("id"));
		p.setBookingId(rs.getInt("booking_id"));
		p.setAmount(rs.getBigDecimal("amount"));
		p.setMethod(Payment.Method.valueOf(rs.getString("method")));
		p.setStatus(Payment.Status.valueOf(rs.getString("status")));
		p.setTransactionRef(rs.getString("transaction_ref"));

		BigDecimal refund = rs.getBigDecimal("refund_amount");
		p.setRefundAmount(refund != null ? refund : BigDecimal.ZERO);
		p.setRefundNote(rs.getString("refund_note"));

		Timestamp paid = rs.getTimestamp("paid_at");
		if (paid != null) {
			p.setPaidAt(paid.toLocalDateTime());
		}

		Timestamp refunded = rs.getTimestamp("refunded_at");
		if (refunded != null) {
			p.setRefundedAt(refunded.toLocalDateTime());
		}

		Timestamp created = rs.getTimestamp("created_at");
		if (created != null) {
			p.setCreatedAt(created.toLocalDateTime());
		}

		return p;
	}

	/**
	 * Owner xác nhận đã nhận tiền mặt hoặc chuyển khoản thủ công. Cập nhật payment
	 * record: status → PAID, paid_at → NOW(), transaction_ref = tham chiếu. Tự động
	 * ghi nhận 10% phí nền tảng vào admin_revenue.
	 *
	 * @param bookingId      ID booking cần xác nhận
	 * @param transactionRef chuỗi tham chiếu (ví dụ "CASH-123")
	 * @return true nếu thành công
	 */
	public boolean markAsPaid(int bookingId, String transactionRef) {
		// Kiểm tra xem đã có payment chưa
		String checkSql = "SELECT status FROM payments WHERE booking_id=?";
		boolean exists = false;
		String currentStatus = null;

		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(checkSql)) {
			ps.setInt(1, bookingId);
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					exists = true;
					currentStatus = rs.getString("status");
				}
			}
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "markAsPaid() check thất bại bookingId=" + bookingId, e);
			return false;
		}

		if (exists) {
			if ("PAID".equals(currentStatus)) {
				// Đã thanh toán rồi, không làm gì cả
				return true;
			}
			// Nếu đã có payment → UPDATE
			String updateSql = "UPDATE payments SET status='PAID', paid_at=NOW(), transaction_ref=? WHERE booking_id=? AND status != 'PAID'";
			try (Connection conn = DBConnection.getConnection();
					PreparedStatement ps = conn.prepareStatement(updateSql)) {
				ps.setString(1, transactionRef);
				ps.setInt(2, bookingId);
				int rows = ps.executeUpdate();
				if (rows > 0) {
					recordAdminFee(bookingId); // 🔑 Ghi nhận 10% phí nền tảng
					return true;
				}
			} catch (SQLException e) {
				LOGGER.log(Level.SEVERE, "markAsPaid() UPDATE thất bại bookingId=" + bookingId, e);
			}
			return false;
		} else {
			// Nếu chưa có payment record → INSERT mới với PAID
			String insertSql = "INSERT INTO payments (booking_id, amount, method, status, transaction_ref, paid_at) "
					+ "SELECT id, total_price, 'CASH', 'PAID', ?, NOW() FROM bookings WHERE id=?";
			try (Connection conn = DBConnection.getConnection();
					PreparedStatement ps = conn.prepareStatement(insertSql)) {
				ps.setString(1, transactionRef);
				ps.setInt(2, bookingId);
				boolean ok = ps.executeUpdate() > 0;
				if (ok) {
					recordAdminFee(bookingId); // 🔑 Ghi nhận 10% phí nền tảng
				}
				return ok;
			} catch (SQLException e) {
				LOGGER.log(Level.SEVERE, "markAsPaid() INSERT thất bại bookingId=" + bookingId, e);
			}
			return false;
		}
	}

	/**
	 * Ghi nhận 10% phí nền tảng vào bảng admin_revenue sau khi thanh toán thành
	 * công. Lấy thông tin hotel từ bảng bookings (hotel_id, hotel_name,
	 * total_price).
	 */
	private void recordAdminFee(int bookingId) {
		String sql = "SELECT b.hotel_id, h.name AS hotel_name, b.total_price "
				+ "FROM bookings b JOIN hotels h ON b.hotel_id = h.id "
				+ "JOIN payments p ON p.booking_id=b.id AND p.amount >= b.total_price WHERE b.id = ?";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, bookingId);
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					int hotelId = rs.getInt("hotel_id");
					String hotelName = rs.getString("hotel_name");
					java.math.BigDecimal totalPrice = rs.getBigDecimal("total_price");
					new AdminRevenueDAO().recordFee(bookingId, hotelId, hotelName, totalPrice);
				}
			}
		} catch (SQLException e) {
			LOGGER.log(Level.WARNING, "recordAdminFee() thất bại bookingId=" + bookingId, e);
		}
	}

	/**
	 * Owner thu nốt số tiền còn lại (đối với đơn đã cọc). Cập nhật payment record:
	 * amount = total_price của booking.
	 */
	public boolean markRemainingAsPaid(int bookingId, String transactionRef) {
		String sql = "UPDATE payments p " + "JOIN bookings b ON p.booking_id = b.id "
				+ "SET p.amount = b.total_price, p.paid_at = NOW(), p.transaction_ref = CONCAT(COALESCE(p.transaction_ref, ''), ', ', ?) "
				+ "WHERE p.booking_id = ? AND p.status = 'PAID'";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setString(1, transactionRef);
			ps.setInt(2, bookingId);
			boolean updated = ps.executeUpdate() > 0;
			if (updated) {
				recordAdminFee(bookingId);
			}
			return updated;
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "markRemainingAsPaid() thất bại bookingId=" + bookingId, e);
		}
		return false;
	}
}
