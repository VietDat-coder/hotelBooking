package com.hotelBooking.model;

import java.time.LocalDateTime;

/**
 * Model ánh xạ bảng `areas`. Dùng cho tính năng tìm kiếm khách sạn theo khu
 * vực.
 */
public class Area {

	private int id;
	private String name; // Ví dụ: Hà Nội
	private String slug; // URL-friendly: ha-noi
	private String province; // Tỉnh/Thành phố
	private String description;
	private LocalDateTime createdAt;
	private int hotelCount;

	public Area() {
	}

	public Area(String name, String slug, String province) {
		this.name = name;
		this.slug = slug;
		this.province = province;
	}

	// ── Getters & Setters ─────────────────────────────────────
	public int getId() {
		return id;
	}

	public void setId(int id) {
		this.id = id;
	}

	public String getName() {
		return name;
	}

	public void setName(String name) {
		this.name = name;
	}

	public String getSlug() {
		return slug;
	}

	public void setSlug(String slug) {
		this.slug = slug;
	}

	public String getProvince() {
		return province;
	}

	public void setProvince(String province) {
		this.province = province;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String d) {
		this.description = d;
	}

	public LocalDateTime getCreatedAt() {
		return createdAt;
	}

	public void setCreatedAt(LocalDateTime createdAt) {
		this.createdAt = createdAt;
	}

	public int getHotelCount() {
		return hotelCount;
	}

	public void setHotelCount(int hotelCount) {
		this.hotelCount = hotelCount;
	}
}
