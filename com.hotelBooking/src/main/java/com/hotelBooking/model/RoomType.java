package com.hotelBooking.model;

import java.math.BigDecimal;
import java.time.LocalDateTime;

/**
 * Model ánh xạ bảng `room_types`.
 *
 * Lưu ý quan trọng: - available_rooms là số phòng còn trống. Cột này được
 * trigger trg_booking_confirmed tự cập nhật. Java KHÔNG được tự UPDATE cột này.
 * - base_price là giá mặc định. Giá thực tế khi booking có thể bị override bởi
 * bảng room_prices.
 */
public class RoomType {

	public enum Status {
		ACTIVE, INACTIVE
	}

	// ── Fields ────────────────────────────────────────────────
	private int id;
	private int hotelId; // FK → hotels.id
	private String name; // Standard, Deluxe, Suite…
	private String description;
	private int maxGuests;
	private String bedType; // King, Twin, Double…
	private BigDecimal areaSqm; // Diện tích m²
	private BigDecimal basePrice; // Giá/đêm mặc định (VNĐ)
	private int totalRooms;
	private int availableRooms; // Được trigger quản lý – KHÔNG tự update
	private Status status;
	private LocalDateTime createdAt;
	private LocalDateTime updatedAt;

	// ── Join / computed fields ─────────────────────────────────
	private String hotelName; // hotels.name
	private String primaryImage; // room_type_images.image_url WHERE is_primary=1
	/**
	 * Giá thực tế áp dụng cho ngày customer chọn. Có thể là base_price hoặc giá
	 * override từ room_prices. Được tính trong RoomTypeDAO.getEffectivePrice().
	 */
	private BigDecimal effectivePrice;

	// ── Constructor ───────────────────────────────────────────
	public RoomType() {
		this.status = Status.ACTIVE;
		this.maxGuests = 2;
		this.totalRooms = 1;
		this.availableRooms = 1;
	}

	// ── Getters & Setters ─────────────────────────────────────
	public int getId() {
		return id;
	}

	public void setId(int id) {
		this.id = id;
	}

	public int getHotelId() {
		return hotelId;
	}

	public void setHotelId(int hotelId) {
		this.hotelId = hotelId;
	}

	public String getName() {
		return name;
	}

	public void setName(String name) {
		this.name = name;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String d) {
		this.description = d;
	}

	public int getMaxGuests() {
		return maxGuests;
	}

	public void setMaxGuests(int maxGuests) {
		this.maxGuests = maxGuests;
	}

	public String getBedType() {
		return bedType;
	}

	public void setBedType(String bedType) {
		this.bedType = bedType;
	}

	public BigDecimal getAreaSqm() {
		return areaSqm;
	}

	public void setAreaSqm(BigDecimal areaSqm) {
		this.areaSqm = areaSqm;
	}

	public BigDecimal getBasePrice() {
		return basePrice;
	}

	public void setBasePrice(BigDecimal basePrice) {
		this.basePrice = basePrice;
	}

	public int getTotalRooms() {
		return totalRooms;
	}

	public void setTotalRooms(int totalRooms) {
		this.totalRooms = totalRooms;
	}

	public int getAvailableRooms() {
		return availableRooms;
	}

	public void setAvailableRooms(int availableRooms) {
		this.availableRooms = availableRooms;
	}

	public Status getStatus() {
		return status;
	}

	public void setStatus(Status status) {
		this.status = status;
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
	public String getHotelName() {
		return hotelName;
	}

	public void setHotelName(String hotelName) {
		this.hotelName = hotelName;
	}

	public String getPrimaryImage() {
		return primaryImage;
	}

	public void setPrimaryImage(String primaryImage) {
		this.primaryImage = primaryImage;
	}

	public BigDecimal getEffectivePrice() {
		return effectivePrice;
	}

	public void setEffectivePrice(BigDecimal effectivePrice) {
		this.effectivePrice = effectivePrice;
	}

	/** Trả effectivePrice nếu có, không thì trả basePrice */
	public BigDecimal getDisplayPrice() {
		return (effectivePrice != null) ? effectivePrice : basePrice;
	}

	public boolean isActive() {
		return Status.ACTIVE == this.status;
	}
}
