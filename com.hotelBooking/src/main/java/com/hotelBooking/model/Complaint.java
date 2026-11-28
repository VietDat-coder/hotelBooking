package com.hotelBooking.model;

import java.math.BigDecimal;
import java.time.LocalDateTime;

/**
 * Model ánh xạ bảng `complaints`. Customer gửi sau khi booking COMPLETED (hoặc
 * có vấn đề). Mỗi booking chỉ khiếu nại được 1 lần (UNIQUE constraint trên
 * booking_id).
 *
 * status flow: PENDING → INVESTIGATING → RESOLVED | REJECTED
 */
public class Complaint {

	public enum Status {
		PENDING, INVESTIGATING, RESOLVED, REJECTED
	}

	// ── Fields ────────────────────────────────────────────────
	private int id;
	private int customerId;
	private int bookingId; // UNIQUE
	private int hotelId;
	private String title;
	private String content;
	private Status status;
	private Integer adminId; // NULL nếu chưa phân công
	private String adminNote;
	private BigDecimal refundAmount; // 0 nếu không hoàn tiền
	private LocalDateTime createdAt;
	private LocalDateTime updatedAt;

	// ── Join fields ───────────────────────────────────────────
	private String customerName;
	private String hotelName;
	private String adminName;

	public Complaint() {
		this.status = Status.PENDING;
		this.refundAmount = BigDecimal.ZERO;
	}

	// ── Getters & Setters ─────────────────────────────────────
	public int getId() {
		return id;
	}

	public void setId(int id) {
		this.id = id;
	}

	public int getCustomerId() {
		return customerId;
	}

	public void setCustomerId(int v) {
		this.customerId = v;
	}

	public int getBookingId() {
		return bookingId;
	}

	public void setBookingId(int v) {
		this.bookingId = v;
	}

	public int getHotelId() {
		return hotelId;
	}

	public void setHotelId(int v) {
		this.hotelId = v;
	}

	public String getTitle() {
		return title;
	}

	public void setTitle(String v) {
		this.title = v;
	}

	public String getContent() {
		return content;
	}

	public void setContent(String v) {
		this.content = v;
	}

	public Status getStatus() {
		return status;
	}

	public void setStatus(Status status) {
		this.status = status;
	}

	public Integer getAdminId() {
		return adminId;
	}

	public void setAdminId(Integer v) {
		this.adminId = v;
	}

	public String getAdminNote() {
		return adminNote;
	}

	public void setAdminNote(String v) {
		this.adminNote = v;
	}

	public BigDecimal getRefundAmount() {
		return refundAmount;
	}

	public void setRefundAmount(BigDecimal v) {
		this.refundAmount = v;
	}

	public LocalDateTime getCreatedAt() {
		return createdAt;
	}

	public void setCreatedAt(LocalDateTime v) {
		this.createdAt = v;
	}

	public LocalDateTime getUpdatedAt() {
		return updatedAt;
	}

	public void setUpdatedAt(LocalDateTime v) {
		this.updatedAt = v;
	}

	public String getCustomerName() {
		return customerName;
	}

	public void setCustomerName(String v) {
		this.customerName = v;
	}

	public String getHotelName() {
		return hotelName;
	}

	public void setHotelName(String v) {
		this.hotelName = v;
	}

	public String getAdminName() {
		return adminName;
	}

	public void setAdminName(String v) {
		this.adminName = v;
	}

	/**
	 * Trả tên status dạng String để dùng trong JSP EL. JSTL không thể so sánh enum
	 * với String literal, nên cần method này. Dùng: ${complaint.statusStr ==
	 * 'PENDING'} thay vì ${complaint.status == 'PENDING'}
	 */
	public String getStatusStr() {
		return status == null ? "" : status.name();
	}

	public boolean isPending() {
		return Status.PENDING == this.status;
	}

	public boolean isInvestigating() {
		return Status.INVESTIGATING == this.status;
	}

	public boolean isResolved() {
		return Status.RESOLVED == this.status;
	}

	public boolean isRejected() {
		return Status.REJECTED == this.status;
	}

	public boolean isClosed() {
		return isResolved() || isRejected();
	}
}
