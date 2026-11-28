package com.hotelBooking.model;

import java.time.LocalDateTime;

/**
 * Model ánh xạ bảng `reviews`. Chỉ tạo được khi booking.status = COMPLETED. Mỗi
 * booking chỉ có đúng 1 review (UNIQUE constraint trên booking_id).
 */
public class Review {

	// ── Fields ────────────────────────────────────────────────
	private int id;
	private int bookingId; // FK → bookings.id (UNIQUE)
	private int customerId; // FK → users.id
	private int hotelId; // FK → hotels.id
	private int rating; // 1-5
	private String comment;
	private String ownerReply;
	private LocalDateTime ownerRepliedAt;
	private boolean isHidden; // Admin ẩn nếu vi phạm
	private LocalDateTime createdAt;

	// ── Join fields ───────────────────────────────────────────
	private String customerName;
	private String hotelName;
	private String roomTypeName;

	public Review() {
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

	public void setBookingId(int v) {
		this.bookingId = v;
	}

	public int getCustomerId() {
		return customerId;
	}

	public void setCustomerId(int v) {
		this.customerId = v;
	}

	public int getHotelId() {
		return hotelId;
	}

	public void setHotelId(int v) {
		this.hotelId = v;
	}

	public int getRating() {
		return rating;
	}

	public void setRating(int rating) {
		this.rating = rating;
	}

	public String getComment() {
		return comment;
	}

	public void setComment(String v) {
		this.comment = v;
	}

	public String getOwnerReply() {
		return ownerReply;
	}

	public void setOwnerReply(String v) {
		this.ownerReply = v;
	}

	public LocalDateTime getOwnerRepliedAt() {
		return ownerRepliedAt;
	}

	public void setOwnerRepliedAt(LocalDateTime v) {
		this.ownerRepliedAt = v;
	}

	public boolean isHidden() {
		return isHidden;
	}

	public void setHidden(boolean hidden) {
		this.isHidden = hidden;
	}

	public LocalDateTime getCreatedAt() {
		return createdAt;
	}

	public java.util.Date getCreatedAtDate() {
		return (createdAt != null) ? java.sql.Timestamp.valueOf(createdAt) : null;
	}

	public void setCreatedAt(LocalDateTime v) {
		this.createdAt = v;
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

	public String getRoomTypeName() {
		return roomTypeName;
	}

	public void setRoomTypeName(String v) {
		this.roomTypeName = v;
	}

	/** Trả chuỗi sao "★★★★☆" dùng trong JSP */
	public String getStarDisplay() {
		StringBuilder sb = new StringBuilder();
		for (int i = 1; i <= 5; i++) {
			sb.append(i <= rating ? "★" : "☆");
		}
		return sb.toString();
	}
}
