package com.hotelBooking.model;

import java.math.BigDecimal;
import java.time.LocalDateTime;

/**
 * Model ánh xạ bảng `room_supplies`. Quản lý vật tư/trang thiết bị trong từng
 * loại phòng.
 */
public class RoomSupply {

	public enum Category {
		AMENITY, // Tiện nghi (dầu gội, xà phòng...)
		ELECTRONICS, // Điện tử (TV, điều khiển...)
		FURNITURE, // Nội thất
		FOOD, // Đồ ăn uống (minibar...)
		LINEN, // Vải vóc (khăn, ga...)
		OTHER
	}

	// ── Fields ────────────────────────────────────────────────
	private int id;
	private int roomTypeId; // FK → room_types.id
	private String name; // Tên vật tư
	private String unit; // Đơn vị (cái, chiếc, bộ...)
	private int quantity; // Số lượng hiện tại
	private BigDecimal pricePerUnit; // Giá mỗi đơn vị khi bị hư/mất
	private Category category;
	private String notes;
	private LocalDateTime createdAt;
	private LocalDateTime updatedAt;

	// ── Join fields ────────────────────────────────────────────
	private String roomTypeName;
	private String hotelName;
	private int hotelId;

	// ── Constructor ────────────────────────────────────────────
	public RoomSupply() {
		this.category = Category.OTHER;
		this.quantity = 1;
		this.pricePerUnit = BigDecimal.ZERO;
	}

	// ── Helper ─────────────────────────────────────────────────
	public String getCategoryStr() {
		return category == null ? "" : category.name();
	}

	public String getCategoryDisplay() {
		if (category == null) {
			return "Khác";
		}
		switch (category) {
		case AMENITY:
			return "Tiện nghi";
		case ELECTRONICS:
			return "Điện tử";
		case FURNITURE:
			return "Nội thất";
		case FOOD:
			return "Đồ ăn uống";
		case LINEN:
			return "Vải vóc";
		default:
			return "Khác";
		}
	}

	// ── Getters & Setters ──────────────────────────────────────
	public int getId() {
		return id;
	}

	public void setId(int id) {
		this.id = id;
	}

	public int getRoomTypeId() {
		return roomTypeId;
	}

	public void setRoomTypeId(int roomTypeId) {
		this.roomTypeId = roomTypeId;
	}

	public String getName() {
		return name;
	}

	public void setName(String name) {
		this.name = name;
	}

	public String getUnit() {
		return unit;
	}

	public void setUnit(String unit) {
		this.unit = unit;
	}

	public int getQuantity() {
		return quantity;
	}

	public void setQuantity(int quantity) {
		this.quantity = quantity;
	}

	public BigDecimal getPricePerUnit() {
		return pricePerUnit;
	}

	public void setPricePerUnit(BigDecimal pricePerUnit) {
		this.pricePerUnit = pricePerUnit;
	}

	public Category getCategory() {
		return category;
	}

	public void setCategory(Category category) {
		this.category = category;
	}

	public String getNotes() {
		return notes;
	}

	public void setNotes(String notes) {
		this.notes = notes;
	}

	public LocalDateTime getCreatedAt() {
		return createdAt;
	}

	public void setCreatedAt(LocalDateTime createdAt) {
		this.createdAt = createdAt;
	}

	public LocalDateTime getUpdatedAt() {
		return updatedAt;
	}

	public void setUpdatedAt(LocalDateTime updatedAt) {
		this.updatedAt = updatedAt;
	}

	// Join fields
	public String getRoomTypeName() {
		return roomTypeName;
	}

	public void setRoomTypeName(String roomTypeName) {
		this.roomTypeName = roomTypeName;
	}

	public String getHotelName() {
		return hotelName;
	}

	public void setHotelName(String hotelName) {
		this.hotelName = hotelName;
	}

	public int getHotelId() {
		return hotelId;
	}

	public void setHotelId(int hotelId) {
		this.hotelId = hotelId;
	}
}
