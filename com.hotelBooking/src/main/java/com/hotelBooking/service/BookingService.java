package com.hotelBooking.service;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.logging.Logger;

import com.hotelBooking.dao.BookingDAO;
import com.hotelBooking.dao.HotelDAO;
import com.hotelBooking.dao.PaymentDAO;
import com.hotelBooking.dao.RoomTypeDAO;
import com.hotelBooking.model.Booking;
import com.hotelBooking.model.Hotel;
import com.hotelBooking.model.Payment;
import com.hotelBooking.model.RoomType;

public class BookingService {

	private static final Logger LOGGER = Logger.getLogger(BookingService.class.getName());

	private final BookingDAO bookingDAO = new BookingDAO();
	private final RoomTypeDAO roomTypeDAO = new RoomTypeDAO();
	private final PaymentDAO paymentDAO = new PaymentDAO();
	private final HotelDAO hotelDAO = new HotelDAO();
	private final com.hotelBooking.dao.NotificationDAO notifDAO = new com.hotelBooking.dao.NotificationDAO();


	public static class BookingResult {
		private final boolean success;
		private final String errorMessage;
		private final Booking booking;

		private BookingResult(boolean success, String errorMessage, Booking booking) {
			this.success = success;
			this.errorMessage = errorMessage;
			this.booking = booking;
		}

		public static BookingResult ok(Booking booking) {
			return new BookingResult(true, null, booking);
		}

		public static BookingResult fail(String message) {
			return new BookingResult(false, message, null);
		}

		public boolean isSuccess() {
			return success;
		}

		public String getErrorMessage() {
			return errorMessage;
		}

		public Booking getBooking() {
			return booking;
		}
	}


	public BookingResult createBooking(int customerId, int roomTypeId, LocalDate checkIn, LocalDate checkOut,
			int numGuests, int numRooms, Payment.Method paymentMethod, String specialRequest) {
		return createBooking(customerId, roomTypeId, checkIn, checkOut, numGuests, numRooms, paymentMethod,
				specialRequest, null, null, null);
	}

	public BookingResult createBooking(int customerId, int roomTypeId, LocalDate checkIn, LocalDate checkOut,
			int numGuests, int numRooms, Payment.Method paymentMethod, String specialRequest, String guestName,
			String guestEmail, String guestPhone) {
		if (checkIn == null || checkOut == null) {
			return BookingResult.fail("Ngày check-in và check-out không được để trống.");
		}
		if (!checkOut.isAfter(checkIn)) {
			return BookingResult.fail("Ngày check-out phải sau ngày check-in.");
		}
		if (checkIn.isBefore(LocalDate.now())) {
			return BookingResult.fail("Ngày check-in không thể là ngày trong quá khứ.");
		}
		if (numRooms < 1) {
			return BookingResult.fail("Số phòng phải ít nhất là 1.");
		}
		if (numGuests < 1) {
			return BookingResult.fail("Số khách phải ít nhất là 1.");
		}


		RoomType roomType = roomTypeDAO.findById(roomTypeId);
		if (roomType == null || !roomType.isActive()) {
			return BookingResult.fail("Loại phòng không tồn tại hoặc đã ngưng hoạt động.");
		}


		if (numGuests > roomType.getMaxGuests() * numRooms) {
			return BookingResult.fail("Số khách vượt quá sức chứa. Tối đa " + (roomType.getMaxGuests() * numRooms)
					+ " khách cho " + numRooms + " phòng.");
		}


		boolean available = bookingDAO.checkAvailability(roomTypeId, checkIn, checkOut, numRooms, -1);

		if (!available) {
			return BookingResult.fail("Không còn đủ phòng cho khoảng thời gian " + checkIn + " đến " + checkOut
					+ ". Vui lòng chọn ngày khác hoặc giảm số phòng.");
		}


		BigDecimal pricePerNight = roomTypeDAO.getEffectivePrice(roomTypeId, checkIn, checkOut);
		if (pricePerNight == null || pricePerNight.signum() <= 0) {
			return BookingResult.fail("Không thể xác định giá phòng hiện tại. Vui lòng thử lại sau.");
		}

		long nights = java.time.temporal.ChronoUnit.DAYS.between(checkIn, checkOut);
		BigDecimal totalPrice = pricePerNight.multiply(BigDecimal.valueOf(nights))
				.multiply(BigDecimal.valueOf(numRooms));

		LOGGER.info(String.format("Booking tính giá: roomType=%d, pricePerNight=%s, nights=%d, rooms=%d, total=%s",
				roomTypeId, pricePerNight, nights, numRooms, totalPrice));


		Hotel hotel = hotelDAO.findActiveById(roomType.getHotelId());
		if (hotel == null) {
			return BookingResult.fail("Khách sạn không còn nhận đặt phòng.");
		}
		boolean autoAccept = hotel.isAutoAccept();

		Booking booking = new Booking(customerId, roomType.getHotelId(), roomTypeId, checkIn, checkOut, numGuests,
				numRooms, totalPrice, specialRequest);
		booking.setGuestName(guestName);
		booking.setGuestEmail(guestEmail);
		booking.setGuestPhone(guestPhone);

		int newId;
		if (autoAccept) {
			LOGGER.info("Hotel auto_accept=1 → createAndConfirm().");
			newId = bookingDAO.createAndConfirm(booking);
		} else {
			newId = bookingDAO.createPending(booking);
		}

		if (newId < 0) {
			if (newId == -2) {
				return BookingResult.fail("Phòng vừa được đặt hết cho khoảng ngày đã chọn. Vui lòng chọn ngày hoặc số phòng khác.");
			}
			return BookingResult.fail("Không thể tạo đơn đặt phòng. Vui lòng thử lại.");
		}

		Booking savedBooking = bookingDAO.findById(newId);
		if (savedBooking == null) {
			LOGGER.severe("findById(" + newId + ") trả null sau khi INSERT thành công!");
			if (!bookingDAO.cancelByCustomer(newId, customerId, "Không thể đọc đơn đặt phòng vừa tạo")) {
				LOGGER.severe("Không thể tự hủy booking #" + newId + " sau khi không đọc lại được.");
			}
			return BookingResult.fail("Không thể đọc đơn đặt phòng vừa tạo. Vui lòng kiểm tra lịch sử.");
		}

		LOGGER.info(String.format("Booking #%d tạo thành công. Status: %s", savedBooking.getId(),
				savedBooking.getStatus()));

		Payment payment = new Payment(savedBooking.getId(), totalPrice, paymentMethod);
		int paymentId = paymentDAO.create(payment);
		if (paymentId == -1) {
			LOGGER.severe("Payment tạo thất bại cho booking #" + savedBooking.getId() + ". Cần xử lý thủ công!");
			if (!bookingDAO.cancelByCustomer(savedBooking.getId(), customerId, "Không thể khởi tạo thanh toán")) {
				LOGGER.severe("Không thể tự hủy booking #" + savedBooking.getId() + " sau khi tạo payment thất bại.");
			}
			return BookingResult.fail("Không thể khởi tạo thanh toán cho đơn đặt phòng. Vui lòng thử lại.");
		}

		return BookingResult.ok(savedBooking);
	}

	// ==========================================================
	// HỦY BOOKING
	// ==========================================================

	public static class CancelResult {
		private final boolean success;
		private final String message;

		public CancelResult(boolean success, String message) {
			this.success = success;
			this.message = message;
		}

		public boolean isSuccess() {
			return success;
		}

		public String getMessage() {
			return message;
		}
	}


	public CancelResult cancelBooking(int bookingId, int customerId, String reason) {
		Booking booking = bookingDAO.findById(bookingId);
		if (booking == null) {
			return new CancelResult(false, "Đơn đặt phòng không tồn tại.");
		}
		if (booking.getCustomerId() != customerId) {
			return new CancelResult(false, "Bạn không có quyền hủy đơn này.");
		}
		if (!booking.isCancellable()) {
			return new CancelResult(false, "Không thể hủy đơn ở trạng thái " + booking.getStatus()
					+ ". Chỉ hủy được khi PENDING hoặc CONFIRMED.");
		}

		Payment payment = paymentDAO.findByBookingId(bookingId);
		if (payment != null && (payment.getStatus() == Payment.Status.PAID
				|| payment.getStatus() == Payment.Status.PARTIALLY_REFUNDED)) {
			return new CancelResult(false,
					"Đơn đã thanh toán. Vui lòng liên hệ khách sạn để xử lý hủy và hoàn tiền.");
		}

		boolean ok = bookingDAO.cancelByCustomer(bookingId, customerId, reason != null ? reason : "Khách hàng tự hủy");

		if (!ok) {
			return new CancelResult(false, "Hủy đặt phòng thất bại. Vui lòng thử lại.");
		}

		notifDAO.create(customerId, " Đơn đặt phòng đã hủy", "Đơn #" + bookingId + " đã được hủy thành công.",
				"/hotelBooking/customer/booking/detail?id=" + bookingId);
		return new CancelResult(true, "Đã hủy đặt phòng thành công.");
	}
}
