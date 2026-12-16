package com.hotelBooking.model;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.temporal.ChronoUnit;


public class Booking {

	public enum Status {
		PENDING, CONFIRMED, CHECKED_IN, COMPLETED, CANCELLED, REJECTED
	}

	// ── Fields ────────────────────────────────────────────────
	private int id;
	private int customerId; // 0 for walk-in guests without an account
	private String guestName;
	private String guestEmail;
	private String guestPhone;
	private int hotelId; // FK → hotels.id
	private int roomTypeId; // FK → room_types.id
	private int roomId; // 0 when no physical room has been assigned
	private LocalDate checkIn;
	private LocalDate checkOut;
	private int numGuests;
	private int numRooms;
	private BigDecimal totalPrice; // Giá tổng TẠI THỜI ĐIỂM đặt (lock giá)
	private Status status;
	private String cancelReason;
	private String specialRequest;
	private LocalDateTime createdAt;
	private LocalDateTime updatedAt;

	// ── Join / computed fields ─────────────────────────────────
	private String customerName; // users.full_name
	private String customerPhone; // users.phone
	private String customerEmail; // users.email
	private String hotelName; // hotels.name
	private String hotelAddress; // hotels.address
	private String ownerName; // owner users.full_name
	private String ownerPhone; // owner users.phone
	private String ownerEmail; // owner users.email
	private String roomTypeName; // room_types.name
	private String roomTypePrimaryImage;
	private Payment payment; // join từ payments

	// ── Constructor ───────────────────────────────────────────
	public Booking() {
		this.status = Status.PENDING;
		this.numGuests = 1;
		this.numRooms = 1;
	}


	public Booking(int customerId, int hotelId, int roomTypeId, LocalDate checkIn, LocalDate checkOut, int numGuests,
			int numRooms, BigDecimal totalPrice, String specialRequest) {
		this.customerId = customerId;
		this.hotelId = hotelId;
		this.roomTypeId = roomTypeId;
		this.checkIn = checkIn;
		this.checkOut = checkOut;
		this.numGuests = numGuests;
		this.numRooms = numRooms;
		this.totalPrice = totalPrice;
		this.specialRequest = specialRequest;
		this.status = Status.PENDING; // Trigger sẽ tự confirm nếu đủ điều kiện
	}

	// ── Helper methods ────────────────────────────────────────
	/** Số đêm lưu trú */
	public long getNights() {
		if (checkIn == null || checkOut == null) {
			return 0;
		}
		return ChronoUnit.DAYS.between(checkIn, checkOut);
	}

	public boolean isPending() {
		return Status.PENDING == this.status;
	}

	public boolean isConfirmed() {
		return Status.CONFIRMED == this.status;
	}

	public boolean isCheckedIn() {
		return Status.CHECKED_IN == this.status;
	}

	public boolean isCompleted() {
		return Status.COMPLETED == this.status;
	}

	public boolean isCancelled() {
		return Status.CANCELLED == this.status;
	}

	public boolean isRejected() {
		return Status.REJECTED == this.status;
	}


	public boolean isCancellable() {
		return status == Status.PENDING || status == Status.CONFIRMED;
	}

	public boolean canReview() {
		return Status.COMPLETED == this.status;
	}


	public String getStatusStr() {
		return status == null ? "" : status.name();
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

	public void setCustomerId(int customerId) {
		this.customerId = customerId;
	}

	public String getGuestName() {
		return guestName;
	}

	public void setGuestName(String guestName) {
		this.guestName = guestName;
	}

	public String getGuestEmail() {
		return guestEmail;
	}

	public void setGuestEmail(String guestEmail) {
		this.guestEmail = guestEmail;
	}

	public String getGuestPhone() {
		return guestPhone;
	}

	public void setGuestPhone(String guestPhone) {
		this.guestPhone = guestPhone;
	}

	public int getHotelId() {
		return hotelId;
	}

	public void setHotelId(int hotelId) {
		this.hotelId = hotelId;
	}

	public int getRoomTypeId() {
		return roomTypeId;
	}

	public void setRoomTypeId(int roomTypeId) {
		this.roomTypeId = roomTypeId;
	}

	public int getRoomId() {
		return roomId;
	}

	public void setRoomId(int roomId) {
		this.roomId = roomId;
	}

	public LocalDate getCheckIn() {
		return checkIn;
	}

	public void setCheckIn(LocalDate checkIn) {
		this.checkIn = checkIn;
	}

	public LocalDate getCheckOut() {
		return checkOut;
	}

	public void setCheckOut(LocalDate checkOut) {
		this.checkOut = checkOut;
	}

	public int getNumGuests() {
		return numGuests;
	}

	public void setNumGuests(int numGuests) {
		this.numGuests = numGuests;
	}

	public int getNumRooms() {
		return numRooms;
	}

	public void setNumRooms(int numRooms) {
		this.numRooms = numRooms;
	}

	public BigDecimal getTotalPrice() {
		return totalPrice;
	}

	public void setTotalPrice(BigDecimal totalPrice) {
		this.totalPrice = totalPrice;
	}

	public Status getStatus() {
		return status;
	}

	public void setStatus(Status status) {
		this.status = status;
	}

	public String getCancelReason() {
		return cancelReason;
	}

	public void setCancelReason(String cancelReason) {
		this.cancelReason = cancelReason;
	}

	public String getSpecialRequest() {
		return specialRequest;
	}

	public void setSpecialRequest(String specialRequest) {
		this.specialRequest = specialRequest;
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
	public String getCustomerName() {
		return customerName;
	}

	public void setCustomerName(String customerName) {
		this.customerName = customerName;
	}

	public String getCustomerPhone() {
		return customerPhone;
	}

	public void setCustomerPhone(String customerPhone) {
		this.customerPhone = customerPhone;
	}

	public String getCustomerEmail() {
		return customerEmail;
	}

	public void setCustomerEmail(String customerEmail) {
		this.customerEmail = customerEmail;
	}

	public String getOwnerName() {
		return ownerName;
	}

	public void setOwnerName(String ownerName) {
		this.ownerName = ownerName;
	}

	public String getOwnerPhone() {
		return ownerPhone;
	}

	public void setOwnerPhone(String ownerPhone) {
		this.ownerPhone = ownerPhone;
	}

	public String getOwnerEmail() {
		return ownerEmail;
	}

	public void setOwnerEmail(String ownerEmail) {
		this.ownerEmail = ownerEmail;
	}

	public String getHotelName() {
		return hotelName;
	}

	public void setHotelName(String hotelName) {
		this.hotelName = hotelName;
	}

	public String getHotelAddress() {
		return hotelAddress;
	}

	public void setHotelAddress(String hotelAddress) {
		this.hotelAddress = hotelAddress;
	}

	public String getRoomTypeName() {
		return roomTypeName;
	}

	public void setRoomTypeName(String roomTypeName) {
		this.roomTypeName = roomTypeName;
	}

	public String getRoomTypePrimaryImage() {
		return roomTypePrimaryImage;
	}

	public void setRoomTypePrimaryImage(String roomTypePrimaryImage) {
		this.roomTypePrimaryImage = roomTypePrimaryImage;
	}

	public Payment getPayment() {
		return payment;
	}

	public void setPayment(Payment payment) {
		this.payment = payment;
	}
}
