package com.hotelBooking.dao;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.logging.Level;
import java.util.logging.Logger;

import com.hotelBooking.util.DBConnection;

/**
 * AdminRevenueDAO – quản lý bảng `admin_revenue`.
 *
 * Mỗi khi một booking được thanh toán thành công (payment.status = PAID), 10%
 * giá trị booking được ghi nhận vào đây như phí nền tảng.
 *
 * DDL (chạy 1 lần trong MySQL):
 *
 * <pre>
 * CREATE TABLE IF NOT EXISTS admin_revenue (
 *     id           INT AUTO_INCREMENT PRIMARY KEY,
 *     booking_id   INT NOT NULL,
 *     hotel_id     INT NOT NULL,
 *     hotel_name   VARCHAR(255) NOT NULL,
 *     total_amount DECIMAL(18,2) NOT NULL,
 *     fee_amount   DECIMAL(18,2) NOT NULL,
 *     fee_rate     DECIMAL(5,4) NOT NULL DEFAULT 0.10,
 *     created_at   DATETIME DEFAULT CURRENT_TIMESTAMP,
 *     UNIQUE KEY uq_booking (booking_id)
 * );
 * </pre>
 */
public class AdminRevenueDAO {

	private static final Logger LOGGER = Logger.getLogger(AdminRevenueDAO.class.getName());

	/** Tỷ lệ phí nền tảng = 10% */
	public static final BigDecimal FEE_RATE = new BigDecimal("0.10");

	// ==========================================================
	// GHI NHẬN PHÍ
	// ==========================================================

	/**
	 * Tính và ghi nhận 10% phí từ booking vừa được thanh toán. Dùng INSERT IGNORE
	 * để tránh ghi trùng nếu hàm bị gọi nhiều lần cho cùng bookingId.
	 *
	 * @param bookingId   ID booking
	 * @param hotelId     ID khách sạn
	 * @param hotelName   Tên khách sạn
	 * @param totalAmount Tổng số tiền booking (giá trị 100%)
	 * @return true nếu ghi thành công hoặc đã tồn tại
	 */
	public boolean recordFee(int bookingId, int hotelId, String hotelName, BigDecimal totalAmount) {
		String sql = "INSERT IGNORE INTO admin_revenue "
				+ "(booking_id, hotel_id, hotel_name, total_amount, fee_amount, fee_rate) "
				+ "VALUES (?, ?, ?, ?, ?, ?)";

		BigDecimal feeAmount = totalAmount.multiply(FEE_RATE).setScale(2, RoundingMode.HALF_UP);

		try (Connection conn = DBConnection.getConnection();
				PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

			ps.setInt(1, bookingId);
			ps.setInt(2, hotelId);
			ps.setString(3, hotelName != null ? hotelName : "");
			ps.setBigDecimal(4, totalAmount);
			ps.setBigDecimal(5, feeAmount);
			ps.setBigDecimal(6, FEE_RATE);
			ps.executeUpdate();
			LOGGER.info("[AdminRevenue] Recorded fee " + feeAmount + " for bookingId=" + bookingId);
			return true;

		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "recordFee() thất bại bookingId=" + bookingId, e);
		}
		return false;
	}

	// ==========================================================
	// THỐNG KÊ
	// ==========================================================

	/** Tổng phí đã thu (tất cả thời gian) */
	public BigDecimal sumAllFees() {
		String sql = "SELECT COALESCE(SUM(fee_amount), 0) FROM admin_revenue";
		try (Connection conn = DBConnection.getConnection();
				PreparedStatement ps = conn.prepareStatement(sql);
				ResultSet rs = ps.executeQuery()) {
			if (rs.next()) {
				return rs.getBigDecimal(1);
			}
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "sumAllFees() thất bại", e);
		}
		return BigDecimal.ZERO;
	}

	/** Tổng phí trong tháng hiện tại */
	public BigDecimal sumFeesThisMonth() {
		String sql = "SELECT COALESCE(SUM(fee_amount), 0) FROM admin_revenue "
				+ "WHERE MONTH(created_at)=MONTH(NOW()) AND YEAR(created_at)=YEAR(NOW())";
		try (Connection conn = DBConnection.getConnection();
				PreparedStatement ps = conn.prepareStatement(sql);
				ResultSet rs = ps.executeQuery()) {
			if (rs.next()) {
				return rs.getBigDecimal(1);
			}
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "sumFeesThisMonth() thất bại", e);
		}
		return BigDecimal.ZERO;
	}

	/** Số lượng booking đã thu phí */
	public int countBookings() {
		String sql = "SELECT COUNT(*) FROM admin_revenue";
		try (Connection conn = DBConnection.getConnection();
				PreparedStatement ps = conn.prepareStatement(sql);
				ResultSet rs = ps.executeQuery()) {
			if (rs.next()) {
				return rs.getInt(1);
			}
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "countBookings() thất bại", e);
		}
		return 0;
	}

	/** Tổng doanh thu (100%) của tất cả booking đã thanh toán */
	public BigDecimal sumAllRevenue() {
		String sql = "SELECT COALESCE(SUM(total_amount), 0) FROM admin_revenue";
		try (Connection conn = DBConnection.getConnection();
				PreparedStatement ps = conn.prepareStatement(sql);
				ResultSet rs = ps.executeQuery()) {
			if (rs.next()) {
				return rs.getBigDecimal(1);
			}
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "sumAllRevenue() thất bại", e);
		}
		return BigDecimal.ZERO;
	}

	/** Kiểm tra booking đã được ghi nhận phí chưa (tránh duplicate) */
	public boolean exists(int bookingId) {
		String sql = "SELECT 1 FROM admin_revenue WHERE booking_id=? LIMIT 1";
		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, bookingId);
			try (ResultSet rs = ps.executeQuery()) {
				return rs.next();
			}
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "exists() thất bại bookingId=" + bookingId, e);
		}
		return false;
	}
}
