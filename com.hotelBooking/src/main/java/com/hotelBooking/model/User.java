package com.hotelBooking.model;

import java.time.LocalDateTime;


public class User {

	public enum Role {
		CUSTOMER, HOTEL_OWNER, ADMIN
	}

	public enum Status {
		ACTIVE, INACTIVE, BANNED
	}

	// ── Fields ────────────────────────────────────────────────
	private int id;
	private String fullName;
	private String email;
	private String passwordHash; 
	private String phone;
	private String avatarUrl;
	private Role role;
	private Status status;
	private boolean emailVerified;
	private LocalDateTime createdAt;
	private LocalDateTime updatedAt;

	// ── Constructors ──────────────────────────────────────────
	public User() {
	}


	public User(String fullName, String email, String passwordHash, String phone, Role role) {
		this.fullName = fullName;
		this.email = email;
		this.passwordHash = passwordHash;
		this.phone = phone;
		this.role = role;
		this.status = Status.ACTIVE;
		this.emailVerified = false;
	}

	// ── Helper methods ────────────────────────────────────────
	public boolean isCustomer() {
		return Role.CUSTOMER == this.role;
	}

	public boolean isHotelOwner() {
		return Role.HOTEL_OWNER == this.role;
	}

	public boolean isAdmin() {
		return Role.ADMIN == this.role;
	}

	public boolean isActive() {
		return Status.ACTIVE == this.status;
	}

	// ── Getters & Setters ─────────────────────────────────────
	public int getId() {
		return id;
	}

	public void setId(int id) {
		this.id = id;
	}

	public String getFullName() {
		return fullName;
	}

	public void setFullName(String fullName) {
		this.fullName = fullName;
	}

	public String getEmail() {
		return email;
	}

	public void setEmail(String email) {
		this.email = email;
	}

	public String getPasswordHash() {
		return passwordHash;
	}

	public void setPasswordHash(String passwordHash) {
		this.passwordHash = passwordHash;
	}

	public String getPhone() {
		return phone;
	}

	public void setPhone(String phone) {
		this.phone = phone;
	}

	public String getAvatarUrl() {
		return avatarUrl;
	}

	public void setAvatarUrl(String avatarUrl) {
		this.avatarUrl = avatarUrl;
	}

	public Role getRole() {
		return role;
	}

	public void setRole(Role role) {
		this.role = role;
	}

	public Status getStatus() {
		return status;
	}

	public void setStatus(Status status) {
		this.status = status;
	}

	public boolean isEmailVerified() {
		return emailVerified;
	}

	public void setEmailVerified(boolean emailVerified) {
		this.emailVerified = emailVerified;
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

	@Override
	public String toString() {
		return "User{id=" + id + ", email='" + email + "', role=" + role + "}";
	}
}
