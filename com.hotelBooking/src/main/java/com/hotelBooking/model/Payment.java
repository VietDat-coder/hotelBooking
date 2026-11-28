package com.hotelBooking.model;

import java.math.BigDecimal;
import java.time.LocalDateTime;

/**
 * Model ánh xạ bảng `payments`. Quan hệ 1-1 với bookings (booking_id UNIQUE).
 */
public class Payment {

	public enum Method {
		BANK_TRANSFER, VNPAY, MOMO, CREDIT_CARD, CASH
	}

	public enum Status {
		PENDING, PAID, REFUNDED, PARTIALLY_REFUNDED, FAILED
	}

	// ── Fields ────────────────────────────────────────────────
	private int id;
	private int bookingId; // FK → bookings.id (UNIQUE)
	private BigDecimal amount;
	private Method method;
	private Status status;
	private String transactionRef; // Mã từ cổng thanh toán (VNPay, MoMo…)
	private BigDecimal refundAmount;
	private String refundNote;
	private LocalDateTime paidAt;
	private LocalDateTime refundedAt;
	private LocalDateTime createdAt;

	// ── Constructor ───────────────────────────────────────────
	public Payment() {
		this.status = Status.PENDING;
		this.refundAmount = BigDecimal.ZERO;
	}

	public Payment(int bookingId, BigDecimal amount, Method method) {
		this.bookingId = bookingId;
		this.amount = amount;
		this.method = method;
		this.status = Status.PENDING;
		this.refundAmount = BigDecimal.ZERO;
	}

	// ── Helper methods ────────────────────────────────────────
	public boolean isPaid() {
		return Status.PAID == this.status;
	}

	public boolean isPending() {
		return Status.PENDING == this.status;
	}

	public boolean isRefunded() {
		return Status.REFUNDED == this.status || Status.PARTIALLY_REFUNDED == this.status;
	}

	public String getStatusStr() {
		return status == null ? "" : status.name();
	}

	public String getMethodStr() {
		return method == null ? "" : method.name();
	}

	// ── Getters & Setters ─────────────────────────────────────
	public int getId() {
		return id;
	}

	public void setId(int id) {
		this.id = id;
	}

	public int getBookingId() {
		return bookingId;
	}

	public void setBookingId(int bookingId) {
		this.bookingId = bookingId;
	}

	public BigDecimal getAmount() {
		return amount;
	}

	public void setAmount(BigDecimal amount) {
		this.amount = amount;
	}

	public Method getMethod() {
		return method;
	}

	public void setMethod(Method method) {
		this.method = method;
	}

	public Status getStatus() {
		return status;
	}

	public void setStatus(Status status) {
		this.status = status;
	}

	public String getTransactionRef() {
		return transactionRef;
	}

	public void setTransactionRef(String transactionRef) {
		this.transactionRef = transactionRef;
	}

	public BigDecimal getRefundAmount() {
		return refundAmount;
	}

	public void setRefundAmount(BigDecimal refundAmount) {
		this.refundAmount = refundAmount;
	}

	public String getRefundNote() {
		return refundNote;
	}

	public void setRefundNote(String refundNote) {
		this.refundNote = refundNote;
	}

	public LocalDateTime getPaidAt() {
		return paidAt;
	}

	public void setPaidAt(LocalDateTime paidAt) {
		this.paidAt = paidAt;
	}

	public LocalDateTime getRefundedAt() {
		return refundedAt;
	}

	public void setRefundedAt(LocalDateTime refundedAt) {
		this.refundedAt = refundedAt;
	}

	public LocalDateTime getCreatedAt() {
		return createdAt;
	}

	public void setCreatedAt(LocalDateTime createdAt) {
		this.createdAt = createdAt;
	}
}
