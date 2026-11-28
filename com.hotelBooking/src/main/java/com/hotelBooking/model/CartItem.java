package com.hotelBooking.model;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;

public class CartItem {
	private int roomTypeId;
	private String roomTypeName;
	private int hotelId;
	private String hotelName;
	private String hotelAddress;
	private LocalDate checkIn;
	private LocalDate checkOut;
	private int numRooms;
	private int numGuests;
	private BigDecimal pricePerNight;
	private BigDecimal totalPrice;
	private List<Integer> selectedRoomIds;
	private List<String> selectedRoomNumbers;
	private boolean isAutoAssigned;

	public int getRoomTypeId() {
		return roomTypeId;
	}

	public void setRoomTypeId(int roomTypeId) {
		this.roomTypeId = roomTypeId;
	}

	public String getRoomTypeName() {
		return roomTypeName;
	}

	public void setRoomTypeName(String roomTypeName) {
		this.roomTypeName = roomTypeName;
	}

	public int getHotelId() {
		return hotelId;
	}

	public void setHotelId(int hotelId) {
		this.hotelId = hotelId;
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

	public int getNumRooms() {
		return numRooms;
	}

	public void setNumRooms(int numRooms) {
		this.numRooms = numRooms;
	}

	public int getNumGuests() {
		return numGuests;
	}

	public void setNumGuests(int numGuests) {
		this.numGuests = numGuests;
	}

	public BigDecimal getPricePerNight() {
		return pricePerNight;
	}

	public void setPricePerNight(BigDecimal pricePerNight) {
		this.pricePerNight = pricePerNight;
	}

	public BigDecimal getTotalPrice() {
		return totalPrice;
	}

	public void setTotalPrice(BigDecimal totalPrice) {
		this.totalPrice = totalPrice;
	}

	public List<Integer> getSelectedRoomIds() {
		return selectedRoomIds;
	}

	public void setSelectedRoomIds(List<Integer> selectedRoomIds) {
		this.selectedRoomIds = selectedRoomIds;
	}

	public List<String> getSelectedRoomNumbers() {
		return selectedRoomNumbers;
	}

	public void setSelectedRoomNumbers(List<String> selectedRoomNumbers) {
		this.selectedRoomNumbers = selectedRoomNumbers;
	}

	public boolean isAutoAssigned() {
		return isAutoAssigned;
	}

	public void setAutoAssigned(boolean autoAssigned) {
		isAutoAssigned = autoAssigned;
	}
}
