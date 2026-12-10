package com.hotelBooking.model;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.time.LocalTime;


public class Hotel {

	public enum Status {
		PENDING_APPROVAL, ACTIVE, SUSPENDED, CLOSED
	}

	// ── Fields ────────────────────────────────────────────────
	private int id;
	private int ownerId; // FK → users.id
	private int areaId; // FK → areas.id
	private int hotelTypeId;
	private String name;
	private String description;
	private String address;
	private BigDecimal latitude;
	private BigDecimal longitude;
	private int starRating; // 1-5
	private BigDecimal avgRating;
	private int reviewCount;
	private Status status;
	private boolean autoAccept;
	private LocalTime checkInTime;
	private LocalTime checkOutTime;
	private String cancelPolicy;
	private LocalDateTime createdAt;
	private LocalDateTime updatedAt;

	// ── Join fields ───────
	private String ownerName;
	private String areaName;
	private String hotelTypeName;
	private String primaryImage;
	private BigDecimal minPrice;

	// ── Constructor ───────────────────────────────────────────
	public Hotel() {
		this.avgRating = BigDecimal.ZERO;
		this.starRating = 3;
		this.status = Status.PENDING_APPROVAL;
		this.autoAccept = false;
		this.checkInTime = LocalTime.of(14, 0);
		this.checkOutTime = LocalTime.of(12, 0);
	}

	// ── Getters & Setters ─────────────────────────────────────
	public int getId() {
		return id;
	}

	public void setId(int id) {
		this.id = id;
	}

	public int getOwnerId() {
		return ownerId;
	}

	public void setOwnerId(int ownerId) {
		this.ownerId = ownerId;
	}

	public int getAreaId() {
		return areaId;
	}

	public void setAreaId(int areaId) {
		this.areaId = areaId;
	}

	public int getHotelTypeId() {
		return hotelTypeId;
	}

	public void setHotelTypeId(int hotelTypeId) {
		this.hotelTypeId = hotelTypeId;
	}

	public String getHotelTypeName() {
		return hotelTypeName;
	}

	public void setHotelTypeName(String hotelTypeName) {
		this.hotelTypeName = hotelTypeName;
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

	public String getAddress() {
		return address;
	}

	public void setAddress(String address) {
		this.address = address;
	}

	public BigDecimal getLatitude() {
		return latitude;
	}

	public void setLatitude(BigDecimal lat) {
		this.latitude = lat;
	}

	public BigDecimal getLongitude() {
		return longitude;
	}

	public void setLongitude(BigDecimal lng) {
		this.longitude = lng;
	}

	public int getStarRating() {
		return starRating;
	}

	public void setStarRating(int starRating) {
		this.starRating = starRating;
	}

	public BigDecimal getAvgRating() {
		return avgRating;
	}

	public void setAvgRating(BigDecimal avgRating) {
		this.avgRating = avgRating;
	}

	public int getReviewCount() {
		return reviewCount;
	}

	public void setReviewCount(int reviewCount) {
		this.reviewCount = reviewCount;
	}

	public Status getStatus() {
		return status;
	}

	public void setStatus(Status status) {
		this.status = status;
	}

	public boolean isAutoAccept() {
		return autoAccept;
	}

	public void setAutoAccept(boolean autoAccept) {
		this.autoAccept = autoAccept;
	}

	public LocalTime getCheckInTime() {
		return checkInTime;
	}

	public void setCheckInTime(LocalTime t) {
		this.checkInTime = t;
	}

	public LocalTime getCheckOutTime() {
		return checkOutTime;
	}

	public void setCheckOutTime(LocalTime t) {
		this.checkOutTime = t;
	}

	public String getCancelPolicy() {
		return cancelPolicy;
	}

	public void setCancelPolicy(String p) {
		this.cancelPolicy = p;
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

	// ── Join fields ───────────────────────────────────────────
	public String getOwnerName() {
		return ownerName;
	}

	public void setOwnerName(String ownerName) {
		this.ownerName = ownerName;
	}

	public String getAreaName() {
		return areaName;
	}

	public void setAreaName(String areaName) {
		this.areaName = areaName;
	}

	public String getPrimaryImage() {
		return primaryImage;
	}

	public void setPrimaryImage(String primaryImage) {
		this.primaryImage = primaryImage;
	}

	/** Giá phòng rẻ nhất – được load bởng sub-query trong HotelDAO.search() */
	public BigDecimal getMinPrice() {
		return minPrice;
	}

	public void setMinPrice(BigDecimal minPrice) {
		this.minPrice = minPrice;
	}

	public boolean isActive() {
		return Status.ACTIVE == this.status;
	}

	/**
	 * Trả tên status dạng String để dùng trong JSP EL. Dùng: ${hotel.statusStr ==
	 * 'ACTIVE'} thay vì ${hotel.status == 'ACTIVE'}
	 */
	public String getStatusStr() {
		return status == null ? "" : status.name();
	}
}
