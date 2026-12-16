package com.hotelBooking.controller;

import java.io.IOException;
import java.math.BigDecimal;
import java.util.List;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.hotelBooking.dao.AreaDAO;
import com.hotelBooking.dao.BookingDAO;
import com.hotelBooking.dao.HotelDAO;
import com.hotelBooking.dao.HotelImageDAO;
import com.hotelBooking.dao.NotificationDAO;
import com.hotelBooking.dao.PaymentDAO;
import com.hotelBooking.dao.ReviewDAO;
import com.hotelBooking.dao.RoomTypeDAO;
import com.hotelBooking.dao.RoomTypeImageDAO;
import com.hotelBooking.dao.UserDAO;
import com.hotelBooking.model.Booking;
import com.hotelBooking.model.Hotel;
import com.hotelBooking.model.Review;
import com.hotelBooking.model.RoomType;
import com.hotelBooking.model.User;
import com.hotelBooking.util.MessageUtil;
import com.hotelBooking.util.ValidationUtil;

/**
 * OwnerServlet – toàn bộ chức năng của Hotel Owner.
 *
 * Routes: GET /owner/dashboard → dashboard tổng quan GET /owner/hotels → danh
 * sách khách sạn của owner GET /owner/hotels/add → form thêm khách sạn POST
 * /owner/hotels/add → xử lý thêm GET /owner/hotels/edit → form sửa khách sạn
 * POST /owner/hotels/edit → xử lý sửa POST /owner/hotels/toggle-auto → bật/tắt
 * auto_accept GET /owner/rooms → danh sách phòng theo hotel GET
 * /owner/rooms/add → form thêm loại phòng POST /owner/rooms/add → xử lý thêm
 * phòng GET /owner/rooms/edit → form sửa phòng POST /owner/rooms/edit → xử lý
 * sửa phòng GET /owner/bookings → danh sách booking của hotel POST
 * /owner/bookings/confirm → xác nhận booking (auto_accept=false) POST
 * /owner/bookings/reject → từ chối booking GET /owner/reviews → danh sách
 * review, phản hồi POST /owner/reviews/reply → gửi phản hồi review
 */
@WebServlet(name = "OwnerServlet", urlPatterns = { "/owner/dashboard", "/owner/hotels", "/owner/hotels/add",
		"/owner/hotels/edit", "/owner/hotels/toggle-auto", "/owner/rooms", "/owner/rooms/add", "/owner/rooms/edit",
		"/owner/rooms/toggle", "/owner/bookings", "/owner/bookings/confirm", "/owner/bookings/reject",
		"/owner/bookings/detail", "/owner/bookings/confirm-payment", "/owner/bookings/confirm-remaining-payment",
		"/owner/bookings/confirm-deposit", "/owner/bookings/checkin", "/owner/bookings/checkout",
		"/owner/bookings/edit", "/owner/bookings/cancel", "/owner/reviews",
		"/owner/reviews/reply", "/owner/notifications/markread", "/owner/room-status", "/owner/revenue",
		"/owner/booking/new", "/owner/booking/create", "/owner/booking/available-rooms", "/owner/booking/vnpay-create",
		"/owner/booking/vnpay-return", "/owner/booking/quick", "/owner/booking/quick-create" })
public class OwnerServlet extends HttpServlet {

	private static final int PAGE_SIZE = 10;

	private final HotelDAO hotelDAO = new HotelDAO();
	private final HotelImageDAO hotelImageDAO = new HotelImageDAO();
	private final RoomTypeDAO roomTypeDAO = new RoomTypeDAO();
	private final RoomTypeImageDAO roomTypeImageDAO = new RoomTypeImageDAO();
	private final BookingDAO bookingDAO = new BookingDAO();
	private final ReviewDAO reviewDAO = new ReviewDAO();
	private final AreaDAO areaDAO = new AreaDAO();
	private final NotificationDAO notifDAO = new NotificationDAO();
	private final PaymentDAO paymentDAO = new PaymentDAO();
	private final UserDAO userDAO = new UserDAO();
	private final com.hotelBooking.dao.RoomDAO roomDAO = new com.hotelBooking.dao.RoomDAO();

	// ── DISPATCH ─────────────────────────────────────────────
	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		String uri = req.getRequestURI();

		if (uri.contains("/dashboard")) {
			showDashboard(req, resp);
		} else if (uri.contains("/hotels/add")) {
			showHotelForm(req, resp, 0);
		} else if (uri.contains("/hotels/edit")) {
			showHotelForm(req, resp, ValidationUtil.parseInt(req.getParameter("id"), 0));
		} else if (uri.contains("/hotels")) {
			showHotels(req, resp);
		} else if (uri.contains("/rooms/add")) {
			showRoomForm(req, resp, 0);
		} else if (uri.contains("/rooms/edit")) {
			showRoomForm(req, resp, ValidationUtil.parseInt(req.getParameter("id"), 0));
		} else if (uri.contains("/rooms")) {
			showRooms(req, resp);
		} else if (uri.contains("/bookings/detail")) {
			showBookingDetail(req, resp);
		} else if (uri.contains("/bookings/edit")) {
			showBookingEditForm(req, resp);
		} else if (uri.contains("/bookings")) {
			showBookings(req, resp);
		} else if (uri.contains("/reviews")) {
			showReviews(req, resp);
		} else if (uri.contains("/booking/quick")) {
			showQuickBook(req, resp);
		} else if (uri.contains("/room-status")) {
			showRoomStatus(req, resp);
		} else if (uri.contains("/booking/available-rooms")) {
			handleGetAvailableRooms(req, resp);
		} else if (uri.contains("/booking/vnpay-return")) {
			handleOwnerVnpayReturn(req, resp);
		} else if (uri.contains("/booking/new")) {
			showOwnerBookingForm(req, resp);
		} else if (uri.contains("/revenue")) {
			showRevenue(req, resp);
		} else {
			resp.sendError(404);
		}
	}

	@Override
	protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		String uri = req.getRequestURI();

		if (uri.contains("/hotels/toggle-auto")) {
			handleToggleAutoAccept(req, resp);
		} else if (uri.contains("/hotels/add")) {
			handleHotelAdd(req, resp);
		} else if (uri.contains("/hotels/edit")) {
			handleHotelEdit(req, resp);
		} else if (uri.contains("/rooms/add")) {
			handleRoomAdd(req, resp);
		} else if (uri.contains("/rooms/edit")) {
			handleRoomEdit(req, resp);
		} else if (uri.contains("/rooms/toggle")) {
			handleRoomToggle(req, resp);
		} else if (uri.contains("/bookings/checkout")) {
			handleBookingCheckout(req, resp);
		} else if (uri.contains("/bookings/cancel")) {
			handleBookingCancel(req, resp);
		} else if (uri.contains("/bookings/edit")) {
			handleBookingEdit(req, resp);
		} else if (uri.contains("/bookings/checkin")) {
			handleBookingCheckin(req, resp);
		} else if (uri.contains("/bookings/confirm-payment")) {
			handleConfirmPayment(req, resp);
		} else if (uri.contains("/bookings/confirm-deposit")) {
			handleConfirmDepositPayment(req, resp);
		} else if (uri.contains("/bookings/confirm-remaining-payment")) {
			handleConfirmRemainingPayment(req, resp);
		} else if (uri.contains("/bookings/confirm")) {
			handleBookingConfirm(req, resp);
		} else if (uri.contains("/bookings/reject")) {
			handleBookingReject(req, resp);
		} else if (uri.contains("/notifications/markread")) {
			handleMarkReadNotif(req, resp);
		} else if (uri.contains("/reviews/reply")) {
			handleReviewReply(req, resp);
		} else if (uri.contains("/booking/vnpay-create")) {
			handleOwnerVnpayCreate(req, resp);
		} else if (uri.contains("/booking/quick-create")) {
			handleQuickBookCreate(req, resp);
		} else if (uri.contains("/booking/create")) {
			handleOwnerBookingCreate(req, resp);
		} else {
			resp.sendError(404);
		}
	}

	// ── DASHBOARD ─────────────────────────────────────────────

	private void showDashboard(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		User owner = getOwner(req);
		int ownerId = owner.getId();
		List<Hotel> hotels = hotelDAO.findByOwner(ownerId);

		int pendingCount = bookingDAO.countPendingByOwner(ownerId);
		int totalBookings = bookingDAO.countTotalByOwner(ownerId);
		java.math.BigDecimal totalRevenue = bookingDAO.totalRevenueByOwner(ownerId);
		java.util.List<java.util.Map<String, Object>> roomStatus = bookingDAO.todayRoomStatusByOwner(ownerId);
		java.util.List<java.util.Map<String, Object>> revenue7Days = bookingDAO.revenueLast7DaysByOwner(ownerId);
		java.util.Map<String, Integer> roomStatusCounts = roomDAO.countStatusesByOwner(ownerId);
		// Lấy tối đa 5 booking PENDING mới nhất để hiển thị nút duyệt nhanh trên
		// dashboard
		List<Booking> pendingBookings = bookingDAO.findByOwner(ownerId, "PENDING", 0, 5);
		List<Booking> todayActions = bookingDAO.findTodayActionsByOwner(ownerId);

		req.setAttribute("hotels", hotels);
		req.setAttribute("pendingCount", pendingCount);
		req.setAttribute("totalBookings", totalBookings);
		req.setAttribute("totalRevenue", totalRevenue);
		req.setAttribute("roomStatus", roomStatus);
		req.setAttribute("revenue7Days", revenue7Days);
		req.setAttribute("roomStatusCounts", roomStatusCounts);
		req.setAttribute("pendingBookings", pendingBookings);
		req.setAttribute("todayActions", todayActions);
		req.setAttribute("ownerUser", owner);
		injectOwnerNotif(req, ownerId);
		req.getRequestDispatcher("/views/owner/dashboard.jsp").forward(req, resp);
	}

	// ── QUẢN LÝ KHÁCH SẠN ────────────────────────────────────

	private void showHotels(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		User owner = getOwner(req);
		int ownerId = owner.getId();
		req.setAttribute("hotels", hotelDAO.findByOwner(ownerId));
		req.setAttribute("pendingCount", bookingDAO.countPendingByOwner(ownerId));
		injectOwnerNotif(req, ownerId);
		req.getRequestDispatcher("/views/owner/hotel-list.jsp").forward(req, resp);
	}

	private void showHotelForm(HttpServletRequest req, HttpServletResponse resp, int hotelId)
			throws ServletException, IOException {
		User owner = getOwner(req);
		Hotel hotel = null;
		if (hotelId > 0) {
			hotel = hotelDAO.findById(hotelId);
			// Bảo vệ: chỉ owner đúng mới được sửa
			if (hotel == null || hotel.getOwnerId() != owner.getId()) {
				resp.sendError(403);
				return;
			}
		}
		req.setAttribute("hotel", hotel); // null = chế độ thêm mới
		req.setAttribute("areas", areaDAO.findAll());
		req.setAttribute("hotelTypes", hotelDAO.findHotelTypes());
		if (hotelId > 0) {
			req.setAttribute("hotelImages", hotelImageDAO.findByHotel(hotelId));
		}
		req.getRequestDispatcher("/views/owner/hotel-form.jsp").forward(req, resp);
	}

	private void handleHotelAdd(HttpServletRequest req, HttpServletResponse resp) throws IOException {
		User owner = getOwner(req);
		Hotel hotel = buildHotelFromRequest(req, owner.getId());

		int newId = hotelDAO.insert(hotel);
		if (newId == -1) {
			resp.sendRedirect(req.getContextPath() + "/owner/hotels/add?error="
					+ MessageUtil.encode("Thêm khách sạn thất bại. Vui lòng thử lại."));
			return;
		}
		// Redirect sang trang edit để owner upload ảnh ngay
		resp.sendRedirect(req.getContextPath() + "/owner/hotels/edit?id=" + newId + "&msg="
				+ MessageUtil.encode("Thêm khách sạn thành công! Hãy tải ảnh lên bên dưới.") + "#sectionImages");
	}

	private void handleHotelEdit(HttpServletRequest req, HttpServletResponse resp) throws IOException {
		User owner = getOwner(req);
		int hotelId = ValidationUtil.parseInt(req.getParameter("id"), 0);

		// Kiểm tra quyền sở hữu
		if (!hotelDAO.isOwner(hotelId, owner.getId())) {
			resp.sendError(403);
			return;
		}

		Hotel hotel = buildHotelFromRequest(req, owner.getId());
		hotel.setId(hotelId);

		boolean ok = hotelDAO.update(hotel);
		resp.sendRedirect(req.getContextPath() + "/owner/hotels?msg="
				+ MessageUtil.encode(ok ? "Cập nhật thành công" : "Cập nhật thất bại. Vui lòng thử lại."));
	}

	/**
	 * Bật / tắt chế độ tự động nhận đặt phòng.
	 *
	 * Khi auto_accept = true: Trigger trg_booking_auto_accept sẽ tự UPDATE booking
	 * PENDING → CONFIRMED ngay sau khi INSERT nếu còn đủ phòng. Khi auto_accept =
	 * false: Booking ở PENDING, owner phải duyệt thủ công qua trang
	 * /owner/bookings.
	 */
	private void handleToggleAutoAccept(HttpServletRequest req, HttpServletResponse resp) throws IOException {
		User owner = getOwner(req);
		int hotelId = ValidationUtil.parseInt(req.getParameter("hotelId"), 0);
		boolean auto = "true".equals(req.getParameter("autoAccept"));

		if (!hotelDAO.isOwner(hotelId, owner.getId())) {
			resp.sendError(403);
			return;
		}

		boolean ok = hotelDAO.updateAutoAccept(hotelId, owner.getId(), auto);
		String msg = ok
				? (auto ? MessageUtil.encode("Đã bật tự động nhận đặt phòng")
						: MessageUtil.encode("Đã tắt tự động nhận, sẽ duyệt thủ công"))
				: MessageUtil.encode("Cập nhật thất bại");

		resp.sendRedirect(req.getContextPath() + "/owner/hotels?msg=" + msg);
	}

	// ── ĐẶT PHÒNG CHO KHÁCH (OWNER) ──────────────────────────

	/**
	 * Hiển thị form đặt phòng cho khách (owner thao tác trực tiếp). GET
	 * /owner/booking/new?roomTypeId=X&hotelId=Y&checkIn=...&checkOut=...
	 */
	private void showOwnerBookingForm(HttpServletRequest req, HttpServletResponse resp)
			throws ServletException, IOException {
		User owner = getOwner(req);
		int roomTypeId = ValidationUtil.parseInt(req.getParameter("roomTypeId"), 0);
		int hotelId = ValidationUtil.parseInt(req.getParameter("hotelId"), 0);
		roomTypeId = Math.max(0, roomTypeId);
		hotelId = Math.max(0, hotelId);

		String formError = null;
		if (hotelId > 0 && !hotelDAO.isOwner(hotelId, owner.getId())) {
			resp.sendError(403);
			return;
		}

		java.util.List<Hotel> hotels = hotelDAO.findActiveByOwner(owner.getId());
		RoomType selectedRoom = null;
		if (roomTypeId > 0) {
			RoomType requestedRoom = roomTypeDAO.findById(roomTypeId);
			if (requestedRoom == null || requestedRoom.getStatus() != RoomType.Status.ACTIVE
					|| !hotelDAO.isOwner(requestedRoom.getHotelId(), owner.getId())) {
				formError = "Loại phòng không tồn tại, đã ngừng hoạt động hoặc không thuộc khách sạn của bạn.";
			} else if (hotelId > 0 && hotelId != requestedRoom.getHotelId()) {
				formError = "Loại phòng không thuộc khách sạn đã chọn.";
			} else {
				hotelId = requestedRoom.getHotelId();
				selectedRoom = requestedRoom;
			}
		}

		if (hotelId > 0 && hotelDAO.findActiveById(hotelId) == null) {
			formError = "Khách sạn chưa được Admin duyệt hoặc hiện không nhận đặt phòng.";
			hotelId = 0;
			selectedRoom = null;
		}

		if (hotelId == 0 && formError == null && !hotels.isEmpty()) {
			hotelId = hotels.get(0).getId();
		}

		java.util.List<RoomType> roomTypes = hotelId > 0
				? roomTypeDAO.findByHotelForOwner(hotelId)
				: new java.util.ArrayList<>();

		// Tính tổng tiền tạm nếu có đủ thông tin
		String checkInStr = req.getParameter("checkIn");
		String checkOutStr = req.getParameter("checkOut");
		java.math.BigDecimal estimatedTotal = null;
		long nights = 0;

		if (selectedRoom != null && hotelId == selectedRoom.getHotelId()
				&& checkInStr != null && checkOutStr != null) {
			java.time.LocalDate ci = ValidationUtil.parseDate(checkInStr);
			java.time.LocalDate co = ValidationUtil.parseDate(checkOutStr);
			if (ci != null && co != null && !ci.isBefore(java.time.LocalDate.now()) && co.isAfter(ci)) {
				nights = java.time.temporal.ChronoUnit.DAYS.between(ci, co);
				int numRooms = ValidationUtil.parseInt(req.getParameter("numRooms"), 1);
				java.math.BigDecimal price = roomTypeDAO.getEffectivePrice(selectedRoom.getId(), ci, co);
				if (price != null && price.signum() > 0 && numRooms > 0) {
					estimatedTotal = price.multiply(java.math.BigDecimal.valueOf(nights))
							.multiply(java.math.BigDecimal.valueOf(numRooms));
				}
			}
		}

		req.setAttribute("hotels", hotels);
		req.setAttribute("selectedHotelId", hotelId);
		req.setAttribute("roomTypes", roomTypes);
		req.setAttribute("selectedRoom", selectedRoom);
		req.setAttribute("bookingFormError", formError);
		req.setAttribute("estimatedTotal", estimatedTotal);
		req.setAttribute("nights", nights);
		injectOwnerNotif(req, owner.getId());
		req.getRequestDispatcher("/views/owner/owner-booking-create.jsp").forward(req, resp);
	}

	/**
	 * Xử lý tạo booking mới từ owner (đặt phòng trực tiếp cho khách). POST
	 * /owner/booking/create
	 */
	private void handleOwnerBookingCreate(HttpServletRequest req, HttpServletResponse resp) throws IOException {
		User owner = getOwner(req);
		int hotelId = ValidationUtil.parseInt(req.getParameter("hotelId"), 0);
		int roomTypeId = ValidationUtil.parseInt(req.getParameter("roomTypeId"), 0);

		if (hotelId <= 0 || roomTypeId <= 0) {
			resp.sendError(400, "Vui lòng chọn khách sạn và loại phòng hợp lệ.");
			return;
		}
		if (!hotelDAO.isOwner(hotelId, owner.getId())) {
			resp.sendError(403);
			return;
		}

		String checkInStr = req.getParameter("checkIn");
		String checkOutStr = req.getParameter("checkOut");
		if (hotelDAO.findActiveById(hotelId) == null) {
			redirectOwnerBookingError(req, resp, hotelId, roomTypeId, checkInStr, checkOutStr,
					"Chỉ khách sạn đã được Admin duyệt mới có thể nhận đặt phòng.");
			return;
		}

		RoomType roomType = roomTypeDAO.findById(roomTypeId);
		if (roomType == null || roomType.getStatus() != RoomType.Status.ACTIVE
				|| roomType.getHotelId() != hotelId) {
			redirectOwnerBookingError(req, resp, hotelId, roomTypeId, checkInStr, checkOutStr,
					"Loại phòng không hợp lệ hoặc không thuộc khách sạn đã chọn.");
			return;
		}

		java.time.LocalDate checkIn = ValidationUtil.parseDate(checkInStr);
		java.time.LocalDate checkOut = ValidationUtil.parseDate(checkOutStr);
		if (checkIn == null || checkOut == null || checkIn.isBefore(java.time.LocalDate.now())
				|| !checkOut.isAfter(checkIn)) {
			redirectOwnerBookingError(req, resp, hotelId, roomTypeId, checkInStr, checkOutStr,
					"Ngày nhận phòng phải từ hôm nay trở đi và ngày trả phòng phải sau ngày nhận phòng.");
			return;
		}

		int numGuests = ValidationUtil.parseInt(req.getParameter("numGuests"), 0);
		int numRooms = ValidationUtil.parseInt(req.getParameter("numRooms"), 0);
		if (numRooms < 1 || numGuests < 1 || numGuests > 20
				|| numGuests > (long) roomType.getMaxGuests() * numRooms) {
			redirectOwnerBookingError(req, resp, hotelId, roomTypeId, checkInStr, checkOutStr,
					"Số phòng hoặc số khách không hợp lệ cho sức chứa loại phòng đã chọn.");
			return;
		}

		String methodStr = req.getParameter("paymentMethod");
		com.hotelBooking.model.Payment.Method payMethod;
		try {
			payMethod = com.hotelBooking.model.Payment.Method.valueOf(methodStr == null ? "" : methodStr.trim());
		} catch (IllegalArgumentException e) {
			redirectOwnerBookingError(req, resp, hotelId, roomTypeId, checkInStr, checkOutStr,
					"Vui lòng chọn phương thức thanh toán hợp lệ.");
			return;
		}
		if (payMethod != com.hotelBooking.model.Payment.Method.CASH
				&& payMethod != com.hotelBooking.model.Payment.Method.BANK_TRANSFER
				&& payMethod != com.hotelBooking.model.Payment.Method.CREDIT_CARD
				&& payMethod != com.hotelBooking.model.Payment.Method.VNPAY) {
			redirectOwnerBookingError(req, resp, hotelId, roomTypeId, checkInStr, checkOutStr,
					"Phương thức thanh toán này hiện chưa được hỗ trợ.");
			return;
		}

		String guestName = req.getParameter("guestName");
		String guestPhone = req.getParameter("guestPhone");
		String guestEmail = req.getParameter("guestEmail");
		String special = req.getParameter("specialRequest");
		guestName = guestName == null ? null : guestName.trim();
		guestPhone = guestPhone == null ? null : guestPhone.trim();
		guestEmail = guestEmail == null ? null : guestEmail.trim();
		if ((ValidationUtil.notBlank(guestEmail) && !ValidationUtil.isValidEmail(guestEmail))
				|| (ValidationUtil.notBlank(guestPhone) && !ValidationUtil.isValidPhone(guestPhone))
				|| (guestName != null && guestName.length() > 150)
				|| (guestEmail != null && guestEmail.length() > 191)
				|| (guestPhone != null && guestPhone.length() > 20)) {
			redirectOwnerBookingError(req, resp, hotelId, roomTypeId, checkInStr, checkOutStr,
					"Thông tin khách hàng không hợp lệ hoặc vượt quá độ dài cho phép.");
			return;
		}

		List<User> matchingCustomers = userDAO.findCustomersByContact(guestEmail, guestPhone);
		if (matchingCustomers == null) {
			redirectOwnerBookingError(req, resp, hotelId, roomTypeId, checkInStr, checkOutStr,
					"Không thể kiểm tra tài khoản khách hàng. Vui lòng thử lại.");
			return;
		}
		if (matchingCustomers.size() > 1) {
			redirectOwnerBookingError(req, resp, hotelId, roomTypeId, checkInStr, checkOutStr,
					emailAndPhoneMismatchMessage());
			return;
		}

		User linkedCustomer = matchingCustomers.isEmpty() ? null : matchingCustomers.get(0);
		if (linkedCustomer != null && !contactsMatch(linkedCustomer, guestEmail, guestPhone)) {
			redirectOwnerBookingError(req, resp, hotelId, roomTypeId, checkInStr, checkOutStr,
					"Email và số điện thoại không cùng thuộc một tài khoản khách hàng.");
			return;
		}
		if (linkedCustomer != null) {
			guestName = linkedCustomer.getFullName();
			guestPhone = linkedCustomer.getPhone();
			guestEmail = linkedCustomer.getEmail();
		} else if (!ValidationUtil.notBlank(guestName)) {
			redirectOwnerBookingError(req, resp, hotelId, roomTypeId, checkInStr, checkOutStr,
					"Tên khách là bắt buộc khi đặt cho khách chưa có tài khoản.");
			return;
		}

		// Keep guest details as a snapshot while linking registered customers by ID.
		String guestNote = "[Đặt bởi Owner";
		if (ValidationUtil.notBlank(guestName)) {
			guestNote += " | Khách: " + guestName;
		}
		if (ValidationUtil.notBlank(guestPhone)) {
			guestNote += " | SĐT: " + guestPhone;
		}
		if (ValidationUtil.notBlank(guestEmail)) {
			guestNote += " | Email: " + guestEmail;
		}
		guestNote += "]";
		special = guestNote + (special != null && !special.isBlank() ? " " + special : "");

		// Store walk-ins as guest records; don't create accounts for them.
		int customerId = linkedCustomer == null ? 0 : linkedCustomer.getId();
		com.hotelBooking.service.BookingService svc = new com.hotelBooking.service.BookingService();
		com.hotelBooking.service.BookingService.BookingResult result = svc.createBooking(customerId, roomTypeId,
				checkIn, checkOut, numGuests, numRooms, payMethod, special,
				linkedCustomer == null ? guestName : null, linkedCustomer == null ? guestEmail : null,
				linkedCustomer == null ? guestPhone : null);

		if (!result.isSuccess()) {
			resp.sendRedirect(req.getContextPath() + "/owner/booking/new?hotelId=" + hotelId + "&roomTypeId="
					+ roomTypeId + "&checkIn=" + checkInStr + "&checkOut=" + checkOutStr + "&error="
					+ MessageUtil.encode(result.getErrorMessage()));
			return;
		}

		com.hotelBooking.model.Booking booking = result.getBooking();

		if (linkedCustomer != null) {
			notifDAO.create(linkedCustomer.getId(), "Đơn đặt phòng mới",
					"Chủ khách sạn đã tạo đơn đặt phòng #" + booking.getId() + " cho bạn.",
					req.getContextPath() + "/customer/booking/detail?id=" + booking.getId());
		}

		// Bỏ logic tự động xác nhận thanh toán cho CASH, để lưu là PENDING
		// Hệ thống sẽ thu 30% cọc khi check-in

		// Nếu là VNPAY → tạo link và redirect
		if (com.hotelBooking.model.Payment.Method.VNPAY.equals(payMethod)) {
			try {
				long amount = com.hotelBooking.util.VNPayUtil.toGatewayAmount(booking.getTotalPrice());
				Hotel h = hotelDAO.findById(booking.getHotelId());
				String hotelNameAscii = (h != null ? h.getName() : "khach san").replaceAll("[^a-zA-Z0-9 ]", "");
				String orderInfo = "Thanh toan dat phong #" + booking.getId() + " tai " + hotelNameAscii;
				String ipAddr = com.hotelBooking.util.VNPayUtil.getClientIp(req);
				String ownerReturnUrl = req.getScheme() + "://" + req.getServerName() + ":" + req.getServerPort()
						+ req.getContextPath() + "/owner/booking/vnpay-return";
				com.hotelBooking.util.VNPayUtil.PaymentRequest paymentRequest =
						com.hotelBooking.util.VNPayUtil.createPaymentRequest(booking.getId(), amount, orderInfo, ipAddr,
								ownerReturnUrl);
				if (!paymentDAO.prepareVnpay(booking.getId(), java.math.BigDecimal.valueOf(amount),
						paymentRequest.getTransactionReference())) {
					throw new IllegalStateException("Không thể khởi tạo giao dịch VNPay.");
				}
				resp.sendRedirect(paymentRequest.getUrl());
				return;
			} catch (Exception e) {
				getServletContext().log("Owner VNPay creation failed for booking " + booking.getId(), e);
				resp.sendRedirect(req.getContextPath() + "/owner/bookings/detail?id=" + booking.getId() + "&error="
						+ MessageUtil.encode("Không thể khởi tạo thanh toán VNPay. Đơn đặt phòng vẫn được lưu."));
				return;
			}
		}

		resp.sendRedirect(req.getContextPath() + "/owner/bookings/detail?id=" + booking.getId() + "&msg="
				+ MessageUtil.encode("Đặt phòng thành công! Booking #" + booking.getId()));
	}

	private void redirectOwnerBookingError(HttpServletRequest req, HttpServletResponse resp, int hotelId,
			int roomTypeId, String checkIn, String checkOut, String message) throws IOException {
		resp.sendRedirect(req.getContextPath() + "/owner/booking/new?hotelId=" + hotelId + "&roomTypeId="
				+ roomTypeId + "&checkIn=" + MessageUtil.encode(checkIn == null ? "" : checkIn) + "&checkOut="
				+ MessageUtil.encode(checkOut == null ? "" : checkOut) + "&error=" + MessageUtil.encode(message));
	}

	private boolean contactsMatch(User customer, String email, String phone) {
		if (ValidationUtil.notBlank(email)
				&& !email.trim().equalsIgnoreCase(customer.getEmail() == null ? "" : customer.getEmail().trim())) {
			return false;
		}
		return !ValidationUtil.notBlank(phone)
				|| phone.trim().equals(customer.getPhone() == null ? "" : customer.getPhone().trim());
	}

	private String emailAndPhoneMismatchMessage() {
		return "Email và số điện thoại khớp với nhiều tài khoản khác nhau. Hãy nhập thông tin của một khách hàng.";
	}

	// ── API: LẤY PHÒNG TRỐNG THEO NGÀY (JSON) ─────────────────

	private void handleGetAvailableRooms(HttpServletRequest req, HttpServletResponse resp) throws IOException {
		User owner = getOwner(req);
		int hotelId = ValidationUtil.parseInt(req.getParameter("hotelId"), 0);
		java.time.LocalDate checkIn = ValidationUtil.parseDate(req.getParameter("checkIn"));
		java.time.LocalDate checkOut = ValidationUtil.parseDate(req.getParameter("checkOut"));

		resp.setContentType("application/json;charset=UTF-8");
		resp.setCharacterEncoding("UTF-8");
		java.io.PrintWriter out = resp.getWriter();

		if (hotelId <= 0 || !hotelDAO.isOwner(hotelId, owner.getId())) {
			resp.setStatus(HttpServletResponse.SC_FORBIDDEN);
			out.print("{\"error\":\"Không có quyền\"}");
			return;
		}
		if (hotelDAO.findActiveById(hotelId) == null) {
			resp.setStatus(HttpServletResponse.SC_CONFLICT);
			out.print("{\"error\":\"Khách sạn chưa được Admin duyệt hoặc hiện không nhận đặt phòng.\"}");
			return;
		}
		if (checkIn == null || checkOut == null || checkIn.isBefore(java.time.LocalDate.now())
				|| !checkOut.isAfter(checkIn)) {
			resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
			out.print("{\"error\":\"Ngày không hợp lệ\"}");
			return;
		}

		List<RoomType> roomTypes = roomTypeDAO.findByHotelForOwner(hotelId);
		StringBuilder json = new StringBuilder("[");
		boolean first = true;
		for (RoomType rt : roomTypes) {
			if (rt.getStatus() != com.hotelBooking.model.RoomType.Status.ACTIVE) {
				continue;
			}
			int physicalRoomCount = roomDAO.countPhysicalRoomsByRoomType(rt.getId());
			if (physicalRoomCount < 0) {
				resp.sendError(500, "Không thể kiểm tra tồn kho phòng.");
				return;
			}
			java.util.List<java.util.Map<String, Object>> avail = physicalRoomCount > 0
					? roomDAO.findAvailableByRoomTypeAndDates(rt.getId(), checkIn, checkOut)
					: new java.util.ArrayList<>();
			int availableCount = avail.size();
			int inventoryAvailability = bookingDAO.countAvailableRooms(rt.getId(), checkIn, checkOut);
			if (inventoryAvailability < 0) {
				resp.sendError(500, "Không thể kiểm tra tình trạng phòng.");
				return;
			}
			if (physicalRoomCount == 0) {
				availableCount = inventoryAvailability;
			} else {
				availableCount = Math.min(availableCount, inventoryAvailability);
				if (avail.size() > availableCount) {
					avail = new java.util.ArrayList<>(avail.subList(0, availableCount));
				}
			}
			if (availableCount == 0) {
				continue;
			}
			java.math.BigDecimal price = roomTypeDAO.getEffectivePrice(rt.getId(), checkIn, checkOut);
			if (!first) {
				json.append(",");
			}
			first = false;
			json.append("{\"id\":").append(rt.getId()).append(",\"name\":\"").append(esc(rt.getName())).append("\"")
					.append(",\"bedType\":\"").append(rt.getBedType() != null ? esc(rt.getBedType()) : "").append("\"")
					.append(",\"maxGuests\":").append(rt.getMaxGuests()).append(",\"pricePerNight\":").append(price)
					.append(",\"availableCount\":").append(availableCount).append(",\"rooms\":[");
			boolean fr = true;
			for (java.util.Map<String, Object> r : avail) {
				if (!fr) {
					json.append(",");
				}
				fr = false;
				json.append("{\"id\":").append(r.get("id")).append(",\"roomNumber\":\"")
						.append(esc((String) r.get("roomNumber"))).append("\"").append(",\"floor\":")
						.append(r.get("floor")).append("}");
			}
			json.append("]}");
		}
		json.append("]");
		out.print(json.toString());
	}

	private String esc(String s) {
		if (s == null) {
			return "";
		}
		return s.replace("\\", "\\\\").replace("\"", "\\\"").replace("\n", "\\n").replace("\r", "\\r");
	}

	// ── OWNER VNPAY CREATE ─────────────────────────────────────

	private void handleOwnerVnpayCreate(HttpServletRequest req, HttpServletResponse resp) throws IOException {
		User owner = getOwner(req);
		int bookingId = ValidationUtil.parseInt(req.getParameter("bookingId"), 0);
		if (bookingId <= 0) {
			resp.sendError(400);
			return;
		}
		Booking b = bookingDAO.findById(bookingId);
		if (b == null || !hotelDAO.isOwner(b.getHotelId(), owner.getId())) {
			resp.sendError(403);
			return;
		}
		try {
			long amount = com.hotelBooking.util.VNPayUtil.toGatewayAmount(b.getTotalPrice());
			String hotelNameAscii = b.getHotelName().replaceAll("[^a-zA-Z0-9 ]", "");
			String orderInfo = "Thanh toan dat phong #" + bookingId + " tai " + hotelNameAscii;
			String ipAddr = com.hotelBooking.util.VNPayUtil.getClientIp(req);
			String ownerReturnUrl = req.getScheme() + "://" + req.getServerName() + ":" + req.getServerPort()
					+ req.getContextPath() + "/owner/booking/vnpay-return";
			com.hotelBooking.util.VNPayUtil.PaymentRequest paymentRequest =
					com.hotelBooking.util.VNPayUtil.createPaymentRequest(bookingId, amount, orderInfo, ipAddr,
							ownerReturnUrl);
			com.hotelBooking.dao.PaymentDAO pd = new com.hotelBooking.dao.PaymentDAO();
			if (!pd.prepareVnpay(bookingId, java.math.BigDecimal.valueOf(amount),
					paymentRequest.getTransactionReference())) {
				resp.sendRedirect(req.getContextPath() + "/owner/bookings/detail?id=" + bookingId + "&error="
						+ MessageUtil.encode("Không thể khởi tạo giao dịch VNPay."));
				return;
			}
			resp.sendRedirect(paymentRequest.getUrl());
		} catch (Exception e) {
			resp.sendRedirect(req.getContextPath() + "/owner/bookings/detail?id=" + bookingId + "&error="
					+ MessageUtil.encode("Lỗi kết nối VNPay: " + e.getMessage()));
		}
	}

	// ── OWNER VNPAY RETURN ─────────────────────────────────────

	private void handleOwnerVnpayReturn(HttpServletRequest req, HttpServletResponse resp) throws IOException {
		boolean valid = com.hotelBooking.util.VNPayUtil.verifyReturnSignature(req.getParameterMap());
		String responseCode = com.hotelBooking.util.VNPayUtil.getResponseCode(req.getParameterMap());
		String transactionNo = com.hotelBooking.util.VNPayUtil.getTransactionNo(req.getParameterMap());
		String txnRef = com.hotelBooking.util.VNPayUtil.getTxnRef(req.getParameterMap());
		int bookingId = com.hotelBooking.util.VNPayUtil.extractBookingId(txnRef);
		java.math.BigDecimal callbackAmount = null;
		try {
			callbackAmount = com.hotelBooking.util.VNPayUtil.parseScaledAmount(req.getParameter("vnp_Amount"));
		} catch (IllegalArgumentException e) {
			callbackAmount = null;
		}
		if (!valid || bookingId <= 0 || callbackAmount == null) {
			resp.sendRedirect(req.getContextPath() + "/owner/bookings?error="
					+ MessageUtil.encode("Phản hồi VNPay không hợp lệ!"));
			return;
		}
		if ("00".equals(responseCode)) {
			if (!paymentDAO.markVnpayAsPaid(bookingId, txnRef, transactionNo, callbackAmount)) {
				resp.sendRedirect(req.getContextPath() + "/owner/bookings/detail?id=" + bookingId + "&error="
						+ MessageUtil.encode("Số tiền hoặc giao dịch VNPay không khớp với đơn đặt phòng."));
				return;
			}
			resp.sendRedirect(req.getContextPath() + "/owner/bookings/detail?id=" + bookingId + "&msg="
					+ MessageUtil.encode("Thanh toán VNPay thành công! Mã GD: " + transactionNo));
		} else {
			boolean failed = paymentDAO.markVnpayAsFailed(bookingId, txnRef, callbackAmount);
			if (!failed) {
				resp.sendRedirect(req.getContextPath() + "/owner/bookings/detail?id=" + bookingId + "&error="
						+ MessageUtil.encode("Phản hồi thanh toán không còn hiệu lực."));
				return;
			}
			resp.sendRedirect(req.getContextPath() + "/owner/bookings/detail?id=" + bookingId + "&error="
					+ MessageUtil.encode("Thanh toán VNPay đã bị hủy. Đơn vẫn còn hiệu lực; bạn có thể thu cọc trực tiếp."));
		}
	}

	// ── QUẢN LÝ LOẠI PHÒNG ───────────────────────────────────

	private void showRooms(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		User owner = getOwner(req);
		int hotelId = ValidationUtil.parseInt(req.getParameter("hotelId"), 0);

		// Verify owner
		if (hotelId > 0 && !hotelDAO.isOwner(hotelId, owner.getId())) {
			resp.sendError(403);
			return;
		}

		java.util.List<RoomType> roomTypes = roomTypeDAO.findByHotelForOwner(hotelId);
		req.setAttribute("rooms", roomTypes);
		req.setAttribute("hotel", hotelDAO.findById(hotelId));

		// Lấy danh sách số phòng (room_number) cho mỗi loại phòng
		java.util.Map<Integer, String> roomNumbersMap = new java.util.HashMap<>();
		for (RoomType rt : roomTypes) {
			java.util.List<java.util.Map<String, Object>> physRooms = roomDAO.findByRoomType(rt.getId());
			java.util.List<String> rNums = new java.util.ArrayList<>();
			for (java.util.Map<String, Object> physRoom : physRooms) {
				rNums.add((String) physRoom.get("roomNumber"));
			}
			roomNumbersMap.put(rt.getId(), rNums.isEmpty() ? "Chưa có phòng" : String.join(", ", rNums));
		}
		req.setAttribute("roomNumbersMap", roomNumbersMap);
		req.getRequestDispatcher("/views/owner/room-list.jsp").forward(req, resp);
	}

	private void showRoomForm(HttpServletRequest req, HttpServletResponse resp, int roomId)
			throws ServletException, IOException {
		User owner = getOwner(req);
		int hotelId = ValidationUtil.parseInt(req.getParameter("hotelId"), 0);

		if (!hotelDAO.isOwner(hotelId, owner.getId())) {
			resp.sendError(403);
			return;
		}

		RoomType room = (roomId > 0) ? roomTypeDAO.findById(roomId) : null;
		req.setAttribute("room", room);
		req.setAttribute("hotel", hotelDAO.findById(hotelId));
		// Truyền ảnh hiện có khi ở chế độ edit
		if (roomId > 0) {
			req.setAttribute("roomImages", roomTypeImageDAO.findByRoomType(roomId));
		}
		req.getRequestDispatcher("/views/owner/room-form.jsp").forward(req, resp);
	}

	private void handleRoomAdd(HttpServletRequest req, HttpServletResponse resp) throws IOException {
		User owner = getOwner(req);
		int hotelId = ValidationUtil.parseInt(req.getParameter("hotelId"), 0);

		if (!hotelDAO.isOwner(hotelId, owner.getId())) {
			resp.sendError(403);
			return;
		}

		RoomType room = buildRoomFromRequest(req, hotelId);
		int newId = roomTypeDAO.insert(room);

		if (newId > 0) {
			// Redirect sang trang edit để upload ảnh ngay
			resp.sendRedirect(req.getContextPath() + "/owner/rooms/edit?id=" + newId + "&hotelId=" + hotelId + "&msg="
					+ MessageUtil.encode("Thêm phòng thành công! Hãy tải ảnh lên bên dưới.") + "#sectionImages");
		} else {
			resp.sendRedirect(req.getContextPath() + "/owner/rooms?hotelId=" + hotelId + "&msg="
					+ MessageUtil.encode("Thêm phòng thất bại. Vui lòng thử lại"));
		}
	}

	private void handleRoomEdit(HttpServletRequest req, HttpServletResponse resp) throws IOException {
		User owner = getOwner(req);
		int roomId = ValidationUtil.parseInt(req.getParameter("id"), 0);
		int hotelId = ValidationUtil.parseInt(req.getParameter("hotelId"), 0);

		if (!hotelDAO.isOwner(hotelId, owner.getId())) {
			resp.sendError(403);
			return;
		}

		RoomType room = buildRoomFromRequest(req, hotelId);
		room.setId(roomId);
		boolean ok = roomTypeDAO.update(room);

		resp.sendRedirect(req.getContextPath() + "/owner/rooms?hotelId=" + hotelId + "&msg="
				+ MessageUtil.encode(ok ? "Cập nhật phòng thành công" : "Cập nhật phòng thất bại. Vui lòng thử lại"));
	}

	private void handleRoomToggle(HttpServletRequest req, HttpServletResponse resp) throws IOException {
		User owner = getOwner(req);
		int roomId = ValidationUtil.parseInt(req.getParameter("id"), 0);
		int hotelId = ValidationUtil.parseInt(req.getParameter("hotelId"), 0);
		String statusStr = req.getParameter("status"); // ACTIVE | INACTIVE

		if (!hotelDAO.isOwner(hotelId, owner.getId())) {
			resp.sendError(403);
			return;
		}

		RoomType.Status newStatus;
		try {
			newStatus = RoomType.Status.valueOf(statusStr);
		} catch (Exception e) {
			resp.sendError(400);
			return;
		}

		roomTypeDAO.updateStatus(roomId, newStatus);
		resp.sendRedirect(req.getContextPath() + "/owner/rooms?hotelId=" + hotelId);
	}

	// ── QUẢN LÝ BOOKING ──────────────────────────────────────

	private void showBookings(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		User owner = getOwner(req);
		int ownerId = owner.getId();
		String status = req.getParameter("status");
		int selectedHotelId = ValidationUtil.parseInt(req.getParameter("hotelId"), 0);
		int page = Math.max(1, ValidationUtil.parseInt(req.getParameter("page"), 1));

		List<Hotel> hotels = hotelDAO.findByOwner(ownerId);

		int total = bookingDAO.countByOwner(ownerId, selectedHotelId, status);
		int totalPages = (int) Math.ceil((double) total / PAGE_SIZE);
		if (page > totalPages) {
			page = totalPages > 0 ? totalPages : 1;
		}
		int offset = (page - 1) * PAGE_SIZE;
		List<Booking> bookings = bookingDAO.findByOwner(ownerId, selectedHotelId, status, offset, PAGE_SIZE);

		req.setAttribute("hotels", hotels);
		req.setAttribute("bookings", bookings);
		req.setAttribute("statusFilter", status);
		req.setAttribute("selectedHotelId", selectedHotelId);
		req.setAttribute("currentPage", page);
		req.setAttribute("pageSize", PAGE_SIZE);
		req.setAttribute("totalPages", totalPages);
		req.setAttribute("total", total);
		injectOwnerNotif(req, ownerId);
		req.getRequestDispatcher("/views/owner/booking-list.jsp").forward(req, resp);
	}

	/**
	 * Xác nhận booking thủ công. Chỉ có ý nghĩa khi hotel.auto_accept = false.
	 * Trigger trg_booking_confirmed sẽ tự giảm available_rooms.
	 */
	private void handleBookingConfirm(HttpServletRequest req, HttpServletResponse resp) throws IOException {
		User owner = getOwner(req);
		int bookingId = ValidationUtil.parseInt(req.getParameter("bookingId"), 0);

		if (bookingId <= 0) {
			resp.sendError(400, "bookingId không hợp lệ");
			return;
		}

		// Đọc booking từ DB để lấy hotelId thực tế (tránh phụ thuộc form)
		Booking b = bookingDAO.findById(bookingId);
		if (b == null) {
			resp.sendError(404, "Không tìm thấy đặt phòng");
			return;
		}
		int hotelId = b.getHotelId();

		// Xác minh quyền sở hữu khách sạn
		if (!hotelDAO.isOwner(hotelId, owner.getId())) {
			resp.sendError(403, "Bạn không có quyền xác nhận đơn này");
			return;
		}

		boolean ok = bookingDAO.confirmByOwner(bookingId, hotelId);
		if (ok) {
			// Gửi thông báo cho customer
			notifyRegisteredCustomer(b, "Đặt phòng đã được xác nhận",
					"Đơn #" + bookingId + " tại " + b.getHotelName() + " đã được xác nhận.",
					req.getContextPath() + "/customer/booking/detail?id=" + bookingId);
		}

		// Lấy hotelId từ param để redirect đúng trang filter
		int redirectHotelId = ValidationUtil.parseInt(req.getParameter("hotelId"), 0);
		resp.sendRedirect(req.getContextPath() + "/owner/bookings?hotelId=" + redirectHotelId + "&status=PENDING&msg="
				+ MessageUtil.encode(ok ? "Đã xác nhận đặt phòng"
						: "Xác nhận thất bại. Có thể do không còn đủ phòng hoặc lỗi hệ thống. Vui lòng thử lại."));
	}

	/** Owner check-in: CONFIRMED → CHECKED_IN khi đến ngày */
	private void handleBookingCheckin(HttpServletRequest req, HttpServletResponse resp) throws IOException {
		User owner = getOwner(req);
		int bookingId = ValidationUtil.parseInt(req.getParameter("bookingId"), 0);
		if (bookingId <= 0) {
			resp.sendError(400);
			return;
		}
		Booking b = bookingDAO.findById(bookingId);
		if (b == null) {
			resp.sendError(404);
			return;
		}
		if (!hotelDAO.isOwner(b.getHotelId(), owner.getId())) {
			resp.sendError(403);
			return;
		}

		boolean isNotPaid = b.getPayment() == null || !"PAID".equals(b.getPayment().getStatusStr());
		if (isNotPaid) {
			resp.sendRedirect(req.getContextPath() + "/owner/bookings/detail?id=" + bookingId + "&error="
					+ MessageUtil.encode("Vui lòng xác nhận thu tiền cọc trước khi Check-in!"));
			return;
		}

		boolean canCheckIn = "CONFIRMED".equals(b.getStatusStr()) && b.getCheckIn() != null
				&& !java.time.LocalDate.now().isBefore(b.getCheckIn());
		boolean ok = false;
		if (canCheckIn) {
			ok = bookingDAO.updateStatus(bookingId, com.hotelBooking.model.Booking.Status.CHECKED_IN);
			if (ok) {
				notifyRegisteredCustomer(b, "Check-in được xác nhận",
						"Đơn #" + bookingId + " tại " + b.getHotelName() + " đã được check-in.",
						req.getContextPath() + "/customer/booking/detail?id=" + bookingId);
			}
		}

		int hotelId = ValidationUtil.parseInt(req.getParameter("hotelId"), 0);
		String msg = ok ? "Đã check-in thành công!" : "Chưa đến ngày check-in hoặc trạng thái không hợp lệ";
		resp.sendRedirect(req.getContextPath() + "/owner/bookings?hotelId=" + hotelId + (ok ? "&msg=" : "&error=")
				+ MessageUtil.encode(msg));
	}

	/** Owner xác nhận thu cọc trước khi check-in */
	private void handleConfirmDepositPayment(HttpServletRequest req, HttpServletResponse resp) throws IOException {
		User owner = getOwner(req);
		int bookingId = ValidationUtil.parseInt(req.getParameter("bookingId"), 0);
		if (bookingId <= 0) {
			resp.sendError(400);
			return;
		}
		Booking b = bookingDAO.findById(bookingId);
		if (b == null || !hotelDAO.isOwner(b.getHotelId(), owner.getId())) {
			resp.sendError(403);
			return;
		}

		long depositAmount = b.getTotalPrice().longValue() * 30 / 100;
		if (b.getPayment() == null) {
			int paymentId = paymentDAO.createPending(bookingId, java.math.BigDecimal.valueOf(depositAmount),
					com.hotelBooking.model.Payment.Method.CASH);
			if (paymentId < 0) {
				resp.sendRedirect(req.getContextPath() + "/owner/bookings/detail?id=" + bookingId + "&error="
						+ MessageUtil.encode("Không thể tạo thông tin thu cọc. Vui lòng thử lại."));
				return;
			}
		} else {
			boolean prepared = paymentDAO.updateMethodAndAmount(bookingId,
					com.hotelBooking.model.Payment.Method.CASH, java.math.BigDecimal.valueOf(depositAmount));
			if (!prepared) {
				resp.sendRedirect(req.getContextPath() + "/owner/bookings/detail?id=" + bookingId + "&error="
						+ MessageUtil.encode("Không thể cập nhật thông tin thu cọc. Vui lòng tải lại trang."));
				return;
			}
		}
		boolean ok = paymentDAO.markAsPaid(bookingId, "DEPOSIT-CASH-" + bookingId);

		resp.sendRedirect(req.getContextPath() + "/owner/bookings/detail?id=" + bookingId
				+ (ok ? "&msg=" + MessageUtil.encode("Đã xác nhận thu cọc (30%) thành công")
						: "&error=" + MessageUtil.encode("Xác nhận thu cọc thất bại")));
	}

	/** Owner xác nhận thu phần tiền còn lại của khách đã cọc */
	private void handleConfirmRemainingPayment(HttpServletRequest req, HttpServletResponse resp) throws IOException {
		User owner = getOwner(req);
		int bookingId = ValidationUtil.parseInt(req.getParameter("bookingId"), 0);
		if (bookingId <= 0) {
			resp.sendError(400);
			return;
		}
		Booking b = bookingDAO.findById(bookingId);
		if (b == null) {
			resp.sendError(404);
			return;
		}
		if (!hotelDAO.isOwner(b.getHotelId(), owner.getId())) {
			resp.sendError(403);
			return;
		}

		boolean ok = paymentDAO.markRemainingAsPaid(bookingId, "CASH-" + bookingId + "-REMAINING");
		if (ok) {
			notifyRegisteredCustomer(b, "🧾 Hóa đơn thanh toán điện tử",
					"Cảm ơn bạn đã thanh toán. Đơn #" + bookingId + " tại " + b.getHotelName()
							+ " đã thu đủ số tiền còn lại. Vui lòng xem chi tiết biên lai tại link bên dưới.",
					req.getContextPath() + "/customer/booking/detail?id=" + bookingId);
		}

		String back = req.getParameter("back");
		resp.sendRedirect(back != null && !back.isEmpty() ? back
				: req.getContextPath() + "/owner/bookings/detail?id=" + bookingId
						+ (ok ? "&msg=" + MessageUtil.encode("Đã xác nhận thu đủ tiền")
								: "&error=" + MessageUtil.encode("Xác nhận thất bại")));
	}

	/** Owner check-out: CHECKED_IN → COMPLETED */
	private void handleBookingCheckout(HttpServletRequest req, HttpServletResponse resp) throws IOException {
		User owner = getOwner(req);
		int bookingId = ValidationUtil.parseInt(req.getParameter("bookingId"), 0);
		if (bookingId <= 0) {
			resp.sendError(400);
			return;
		}
		Booking b = bookingDAO.findById(bookingId);
		if (b == null) {
			resp.sendError(404);
			return;
		}
		if (!hotelDAO.isOwner(b.getHotelId(), owner.getId())) {
			resp.sendError(403);
			return;
		}

		java.time.LocalDate today = java.time.LocalDate.now();
		if ("CHECKED_IN".equals(b.getStatusStr()) && today.isBefore(b.getCheckOut())) {
			// Checkout sớm
			java.time.LocalDate ci = b.getCheckIn();
			long actualNights = java.time.temporal.ChronoUnit.DAYS.between(ci, today);
			if (actualNights < 1) {
				actualNights = 1;
			}

			long scheduledNights = java.time.temporal.ChronoUnit.DAYS.between(ci, b.getCheckOut());
			if (actualNights < scheduledNights) {
				java.math.BigDecimal originalTotal = b.getTotalPrice();
				java.math.BigDecimal penalty = originalTotal.multiply(new java.math.BigDecimal("0.05"));
				java.math.BigDecimal pricePerNight = originalTotal.divide(java.math.BigDecimal.valueOf(scheduledNights),
						java.math.RoundingMode.HALF_UP);
				java.math.BigDecimal newTotal = pricePerNight.multiply(java.math.BigDecimal.valueOf(actualNights))
						.add(penalty);

				bookingDAO.updateCheckoutAndPrice(bookingId, today, newTotal);
				b.setCheckOut(today);
				b.setTotalPrice(newTotal);
			}
		}

		boolean isFullyPaid = b.getPayment() != null && "PAID".equals(b.getPayment().getStatusStr())
				&& b.getPayment().getAmount() != null && b.getPayment().getAmount().compareTo(b.getTotalPrice()) >= 0;

		int hotelId = ValidationUtil.parseInt(req.getParameter("hotelId"), 0);

		if (!isFullyPaid) {
			resp.sendRedirect(req.getContextPath() + "/owner/bookings/detail?id=" + bookingId + "&error="
					+ MessageUtil.encode("Vui lòng xác nhận thu đủ số tiền phòng còn lại trước khi Check-out!"));
			return;
		}

		boolean canCheckOut = "CHECKED_IN".equals(b.getStatusStr());
		boolean ok = false;
		if (canCheckOut) {
			ok = bookingDAO.updateStatus(bookingId, com.hotelBooking.model.Booking.Status.COMPLETED);
			if (ok) {
				notifyRegisteredCustomer(b, "🌟 Cảm ơn và khảo sát dịch vụ",
						"Cảm ơn bạn đã lưu trú tại " + b.getHotelName()
								+ ". Vui lòng dành chút thời gian để đánh giá trải nghiệm của bạn nhé!",
						req.getContextPath() + "/customer/booking/detail?id=" + bookingId + "#reviews");

				// Gửi thêm hóa đơn điện tử tự động
				User customer = b.getCustomerId() > 0 ? userDAO.findById(b.getCustomerId()) : null;
				if (customer != null && customer.isCustomer()) {
					com.hotelBooking.util.EmailUtil.sendInvoiceAsync(b, customer);
				}
			}
		}

		String msg = ok ? "Đã check-out thành công cho đơn #" + bookingId : "Check-out thất bại";
		resp.sendRedirect(req.getContextPath() + "/owner/bookings?hotelId=" + hotelId + (ok ? "&msg=" : "&error=")
				+ MessageUtil.encode(msg));
	}

	/** Từ chối booking. Trigger tự trả lại available_rooms. */
	private void handleBookingReject(HttpServletRequest req, HttpServletResponse resp) throws IOException {
		User owner = getOwner(req);
		int bookingId = ValidationUtil.parseInt(req.getParameter("bookingId"), 0);
		String reason = req.getParameter("reason");

		if (bookingId <= 0) {
			resp.sendError(400, "bookingId không hợp lệ");
			return;
		}

		// Đọc booking từ DB để lấy hotelId thực tế
		Booking b = bookingDAO.findById(bookingId);
		if (b == null) {
			resp.sendError(404, "Không tìm thấy đặt phòng");
			return;
		}
		int hotelId = b.getHotelId();

		// Xác minh quyền sở hữu
		if (!hotelDAO.isOwner(hotelId, owner.getId())) {
			resp.sendError(403, "Bạn không có quyền từ chối đơn này");
			return;
		}

		boolean ok = bookingDAO.rejectByOwner(bookingId, hotelId,
				ValidationUtil.notBlank(reason) ? reason : "Khách sạn không thể nhận yêu cầu này");

		if (ok) {
			notifyRegisteredCustomer(b, "⚠️ Thông báo hủy/thay đổi phòng",
					"Rất tiếc, đơn #" + bookingId + " đã bị từ chối/hủy. Lý do: "
							+ (ValidationUtil.notBlank(reason) ? reason : "Khách sạn không thể nhận yêu cầu này"),
					req.getContextPath() + "/customer/booking/detail?id=" + bookingId);
		}

		int redirectHotelId = ValidationUtil.parseInt(req.getParameter("hotelId"), 0);
		resp.sendRedirect(req.getContextPath() + "/owner/bookings?hotelId=" + redirectHotelId + "&status=PENDING&msg="
				+ MessageUtil.encode(ok ? "Đã từ chối đặt phòng" : "Thao tác thất bại"));
	}

	// ── QUẢN LÝ REVIEW ───────────────────────────────────────

	private void showReviews(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		User owner = getOwner(req);
		int hotelId = ValidationUtil.parseInt(req.getParameter("hotelId"), 0);
		int page = Math.max(1, ValidationUtil.parseInt(req.getParameter("page"), 1));

		List<Hotel> hotels = hotelDAO.findByOwner(owner.getId());
		if (hotelId == 0 && !hotels.isEmpty()) {
			hotelId = hotels.get(0).getId();
		}

		int offset = (page - 1) * PAGE_SIZE;
		List<Review> reviews = reviewDAO.findByHotel(hotelId, offset, PAGE_SIZE);
		int total = reviewDAO.countByHotel(hotelId);
		int totalPages = (int) Math.ceil((double) total / PAGE_SIZE);

		req.setAttribute("hotels", hotels);
		req.setAttribute("reviews", reviews);
		req.setAttribute("selectedHotelId", hotelId);
		req.setAttribute("currentPage", page);
		req.setAttribute("totalPages", totalPages);
		req.getRequestDispatcher("/views/owner/review-list.jsp").forward(req, resp);
	}

	private void handleReviewReply(HttpServletRequest req, HttpServletResponse resp) throws IOException {
		User owner = getOwner(req);
		int reviewId = ValidationUtil.parseInt(req.getParameter("reviewId"), 0);
		int hotelId = ValidationUtil.parseInt(req.getParameter("hotelId"), 0);
		String reply = req.getParameter("reply");

		if (!hotelDAO.isOwner(hotelId, owner.getId())) {
			resp.sendError(403);
			return;
		}
		if (!ValidationUtil.notBlank(reply)) {
			resp.sendRedirect(req.getContextPath() + "/owner/reviews?hotelId=" + hotelId + "&error="
					+ MessageUtil.encode("Phản hồi không được để trống"));
			return;
		}

		reviewDAO.addOwnerReply(reviewId, hotelId, reply.trim());
		resp.sendRedirect(req.getContextPath() + "/owner/reviews?hotelId=" + hotelId + "&msg="
				+ MessageUtil.encode("Đã gửi phản hồi"));
	}

	// ── HELPERS ───────────────────────────────────────────────

	private User getOwner(HttpServletRequest req) {
		return (User) req.getSession(false).getAttribute("loggedUser");
	}

	/** Inject thông báo + pending count + upcoming check-ins vào mọi trang owner */
	private void injectOwnerNotif(HttpServletRequest req, int ownerId) {
		req.setAttribute("notifications", notifDAO.findByUser(ownerId, 20));
		req.setAttribute("unreadNotifCount", notifDAO.countUnread(ownerId));
		req.setAttribute("pendingCount", bookingDAO.countPendingByOwner(ownerId));
		req.setAttribute("upcomingCheckIns", bookingDAO.upcomingCheckInsByOwner(ownerId, 3));
	}

	private void notifyRegisteredCustomer(Booking booking, String title, String message, String linkUrl) {
		if (booking.getCustomerId() <= 0) {
			return;
		}
		User customer = userDAO.findById(booking.getCustomerId());
		if (customer != null && customer.isCustomer()) {
			notifDAO.create(customer.getId(), title, message, linkUrl);
		}
	}

	/** Xem chi tiết 1 booking – hiển thị thông tin liên hệ khách hàng */
	private void showBookingDetail(HttpServletRequest req, HttpServletResponse resp)
			throws ServletException, IOException {
		User owner = getOwner(req);
		int bookingId = ValidationUtil.parseInt(req.getParameter("id"), 0);
		if (bookingId <= 0) {
			resp.sendError(400);
			return;
		}

		Booking b = bookingDAO.findById(bookingId);
		if (b == null) {
			resp.sendError(404);
			return;
		}

		// Chỉ owner của hotel đó mới xem được
		if (!hotelDAO.isOwner(b.getHotelId(), owner.getId())) {
			resp.sendError(403);
			return;
		}

		req.setAttribute("booking", b);
		injectOwnerNotif(req, owner.getId());
		req.getRequestDispatcher("/views/owner/booking-detail.jsp").forward(req, resp);
	}

	private void showBookingEditForm(HttpServletRequest req, HttpServletResponse resp)
			throws ServletException, IOException {
		User owner = getOwner(req);
		int bookingId = ValidationUtil.parseInt(req.getParameter("id"), 0);
		Booking booking = bookingDAO.findById(bookingId);
		if (booking == null) {
			resp.sendError(404);
			return;
		}
		if (!hotelDAO.isOwner(booking.getHotelId(), owner.getId())) {
			resp.sendError(403);
			return;
		}
		renderBookingEditForm(req, resp, owner, booking, req.getParameter("error"));
	}

	private void renderBookingEditForm(HttpServletRequest req, HttpServletResponse resp, User owner, Booking booking,
			String error) throws ServletException, IOException {
		req.setAttribute("booking", booking);
		req.setAttribute("roomTypes", roomTypeDAO.findByHotelForOwner(booking.getHotelId()));
		req.setAttribute("editError", error);
		req.setAttribute("formSubmitted", Boolean.FALSE);
		injectOwnerNotif(req, owner.getId());
		req.getRequestDispatcher("/views/owner/booking-edit.jsp").forward(req, resp);
	}

	private void handleBookingEdit(HttpServletRequest req, HttpServletResponse resp)
			throws ServletException, IOException {
		User owner = getOwner(req);
		int bookingId = ValidationUtil.parseInt(req.getParameter("bookingId"), 0);
		Booking booking = bookingDAO.findById(bookingId);
		if (booking == null) {
			resp.sendError(404);
			return;
		}
		if (!hotelDAO.isOwner(booking.getHotelId(), owner.getId())) {
			resp.sendError(403);
			return;
		}

		java.time.LocalDate checkIn = ValidationUtil.parseDate(req.getParameter("checkIn"));
		java.time.LocalDate checkOut = ValidationUtil.parseDate(req.getParameter("checkOut"));
		int roomTypeId = ValidationUtil.parseInt(req.getParameter("roomTypeId"), 0);
		int numRooms = ValidationUtil.parseInt(req.getParameter("numRooms"), 0);
		int numGuests = ValidationUtil.parseInt(req.getParameter("numGuests"), 0);
		String specialRequest = req.getParameter("specialRequest");
		String error = null;
		RoomType roomType = roomTypeDAO.findById(roomTypeId);

		if (checkIn == null || checkOut == null || !checkOut.isAfter(checkIn)
				|| checkIn.isBefore(java.time.LocalDate.now())) {
			error = "Ngày nhận phòng phải từ hôm nay trở đi và ngày trả phòng phải sau ngày nhận phòng.";
		} else if (numRooms < 1 || numGuests < 1) {
			error = "Số phòng và số khách phải lớn hơn 0.";
		} else if (roomType == null || !roomType.isActive() || roomType.getHotelId() != booking.getHotelId()) {
			error = "Loại phòng không hợp lệ hoặc không còn hoạt động.";
		} else if (numGuests > roomType.getMaxGuests() * numRooms) {
			error = "Số khách vượt quá sức chứa của loại phòng đã chọn.";
		}

		BigDecimal totalPrice = null;
		if (error == null) {
			BigDecimal pricePerNight = roomTypeDAO.getEffectivePrice(roomTypeId, checkIn, checkOut);
			if (pricePerNight == null || pricePerNight.signum() <= 0) {
				error = "Không thể xác định giá phòng cho khoảng ngày đã chọn.";
			} else {
				long nights = java.time.temporal.ChronoUnit.DAYS.between(checkIn, checkOut);
				totalPrice = pricePerNight.multiply(BigDecimal.valueOf(nights))
						.multiply(BigDecimal.valueOf(numRooms));
			}
		}

		BookingDAO.OwnerUpdateResult result = null;
		if (error == null) {
			result = bookingDAO.updateByOwner(bookingId, owner.getId(), roomTypeId, checkIn, checkOut, numGuests,
					numRooms, totalPrice, specialRequest);
			if (result == BookingDAO.OwnerUpdateResult.UPDATED) {
				User customer = userDAO.findById(booking.getCustomerId());
				if (customer != null && customer.isCustomer()) {
					notifDAO.create(customer.getId(), "Đơn đặt phòng đã được cập nhật",
							"Thông tin đơn đặt phòng #" + bookingId + " đã được chủ khách sạn cập nhật.",
							req.getContextPath() + "/customer/booking/detail?id=" + bookingId);
				}
				resp.sendRedirect(req.getContextPath() + "/owner/bookings/detail?id=" + bookingId + "&msg="
						+ MessageUtil.encode("Đã cập nhật đơn đặt phòng."));
				return;
			} else if (result == BookingDAO.OwnerUpdateResult.NOT_FOUND) {
				resp.sendError(404);
				return;
			} else if (result == BookingDAO.OwnerUpdateResult.NOT_EDITABLE) {
				error = "Chỉ có thể sửa đơn đang chờ duyệt hoặc đã xác nhận.";
			} else if (result == BookingDAO.OwnerUpdateResult.PAYMENT_ALREADY_PAID) {
				error = "Không thể sửa đơn đã thanh toán hoặc có giao dịch hoàn tiền.";
			} else if (result == BookingDAO.OwnerUpdateResult.ROOM_ALREADY_ASSIGNED) {
				error = "Không thể sửa vì đơn đã được gán phòng cụ thể.";
			} else if (result == BookingDAO.OwnerUpdateResult.NO_AVAILABILITY) {
				error = "Không còn đủ phòng trống cho lựa chọn này.";
			} else {
				error = "Cập nhật thất bại do lỗi dữ liệu. Vui lòng thử lại.";
			}
		}

		req.setAttribute("booking", booking);
		req.setAttribute("roomTypes", roomTypeDAO.findByHotelForOwner(booking.getHotelId()));
		req.setAttribute("editError", error);
		req.setAttribute("formSubmitted", Boolean.TRUE);
		req.setAttribute("formCheckIn", req.getParameter("checkIn"));
		req.setAttribute("formCheckOut", req.getParameter("checkOut"));
		req.setAttribute("formRoomTypeId", roomTypeId);
		req.setAttribute("formNumRooms", req.getParameter("numRooms"));
		req.setAttribute("formNumGuests", req.getParameter("numGuests"));
		req.setAttribute("formSpecialRequest", specialRequest);
		injectOwnerNotif(req, owner.getId());
		req.getRequestDispatcher("/views/owner/booking-edit.jsp").forward(req, resp);
	}

	private void handleBookingCancel(HttpServletRequest req, HttpServletResponse resp) throws IOException {
		User owner = getOwner(req);
		int bookingId = ValidationUtil.parseInt(req.getParameter("bookingId"), 0);
		Booking booking = bookingDAO.findById(bookingId);
		if (booking == null) {
			resp.sendError(404);
			return;
		}
		if (!hotelDAO.isOwner(booking.getHotelId(), owner.getId())) {
			resp.sendError(403);
			return;
		}
		String reason = req.getParameter("reason");
		if (!ValidationUtil.notBlank(reason)) {
			reason = "Chủ khách sạn hủy đơn";
		}
		BookingDAO.OwnerCancelResult result = bookingDAO.cancelByOwner(bookingId, owner.getId(), reason.trim());
		if (result == BookingDAO.OwnerCancelResult.CANCELLED) {
			User customer = userDAO.findById(booking.getCustomerId());
			if (customer != null && customer.isCustomer()) {
				notifDAO.create(customer.getId(), "Đơn đặt phòng đã bị hủy",
						"Đơn đặt phòng #" + bookingId + " tại " + booking.getHotelName()
								+ " đã được chủ khách sạn hủy. Lý do: " + reason.trim(),
						req.getContextPath() + "/customer/booking/detail?id=" + bookingId);
			}
			resp.sendRedirect(req.getContextPath() + "/owner/bookings?msg="
					+ MessageUtil.encode("Đã hủy đơn đặt phòng. Lịch sử vẫn được lưu."));
			return;
		}
		String message;
		if (result == BookingDAO.OwnerCancelResult.NOT_FOUND) {
			resp.sendError(404);
			return;
		} else if (result == BookingDAO.OwnerCancelResult.PAYMENT_ALREADY_PAID) {
			message = "Không thể hủy đơn đã thanh toán hoặc có giao dịch hoàn tiền.";
		} else if (result == BookingDAO.OwnerCancelResult.NOT_CANCELLABLE) {
			message = "Chỉ có thể hủy đơn đang chờ duyệt hoặc đã xác nhận.";
		} else {
			message = "Hủy đơn thất bại do lỗi dữ liệu. Vui lòng thử lại.";
		}
		resp.sendRedirect(req.getContextPath() + "/owner/bookings?error=" + MessageUtil.encode(message));
	}

	/** Đánh dấu đã đọc notification */
	private void handleMarkReadNotif(HttpServletRequest req, HttpServletResponse resp) throws IOException {
		User owner = getOwner(req);
		String idStr = req.getParameter("id");
		if ("all".equals(idStr)) {
			notifDAO.markAllRead(owner.getId());
		} else {
			int id = ValidationUtil.parseInt(idStr, 0);
			if (id > 0) {
				notifDAO.markRead(id, owner.getId());
			}
		}
		String back = req.getParameter("back");
		resp.sendRedirect(back != null && !back.isEmpty() ? back : req.getContextPath() + "/owner/dashboard");
	}

	// ── BÁO CÁO DOANH THU ──────────────────────────────────────────────

	private void showRevenue(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		User owner = getOwner(req);
		int ownerId = owner.getId();
		int currentYear = java.time.LocalDate.now().getYear();
		int selectedYear = ValidationUtil.parseInt(req.getParameter("year"), currentYear);

		java.util.List<java.util.Map<String, Object>> monthlyData = bookingDAO.revenueByMonthByOwner(ownerId,
				selectedYear);
		java.math.BigDecimal yearTotal = bookingDAO.totalRevenueByOwnerAndYear(ownerId, selectedYear);

		req.setAttribute("monthlyData", monthlyData);
		req.setAttribute("yearTotal", yearTotal);
		req.setAttribute("selectedYear", selectedYear);
		req.setAttribute("currentYear", currentYear);
		injectOwnerNotif(req, ownerId);
		req.getRequestDispatcher("/views/owner/revenue-report.jsp").forward(req, resp);
	}

	// ── XÁC NHẪN THANH TOÁN TIỀN MẶT ────────────────────────────────

	/** Owner xác nhận khách đã thanh toán tiền mặt / chuyển khoản trực tiếp */
	private void handleConfirmPayment(HttpServletRequest req, HttpServletResponse resp) throws IOException {
		User owner = getOwner(req);
		int bookingId = ValidationUtil.parseInt(req.getParameter("bookingId"), 0);
		if (bookingId <= 0) {
			resp.sendError(400, "bookingId không hợp lệ");
			return;
		}
		Booking b = bookingDAO.findById(bookingId);
		if (b == null) {
			resp.sendError(404);
			return;
		}
		if (!hotelDAO.isOwner(b.getHotelId(), owner.getId())) {
			resp.sendError(403);
			return;
		}

		boolean ok = paymentDAO.markAsPaid(bookingId, "CASH-" + bookingId);
		if (ok) {
			notifyRegisteredCustomer(b, "🧾 Hóa đơn thanh toán điện tử",
					"Thanh toán cho đơn #" + bookingId + " tại " + b.getHotelName()
							+ " đã được xác nhận. Vui lòng xem hóa đơn chi tiết tại link đính kèm.",
					req.getContextPath() + "/customer/booking/detail?id=" + bookingId);
		}
		resp.sendRedirect(req.getContextPath() + "/owner/bookings/detail?id=" + bookingId
				+ (ok ? "&msg=" + MessageUtil.encode("Đã xác nhận thanh toán thành công")
						: "&error=" + MessageUtil.encode("Xác nhận thất bại")));
	}

	// ── TRẠNG THÁI PHÒNG HÔM NAY ──────────────────────────────────

	private void showRoomStatus(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		User owner = getOwner(req);
		int ownerId = owner.getId();
		List<Hotel> hotels = hotelDAO.findByOwner(ownerId);
		int selectedHotelId = ValidationUtil.parseInt(req.getParameter("hotelId"), 0);

		// Chọn hotel mặc định nếu chưa chọn
		if (selectedHotelId == 0 && !hotels.isEmpty()) {
			selectedHotelId = hotels.get(0).getId();
		}

		Hotel selectedHotel = null;
		List<RoomType> roomTypes = new java.util.ArrayList<>();
		List<Booking> todayBookings = new java.util.ArrayList<>();

		if (selectedHotelId > 0) {
			for (Hotel h : hotels) {
				if (h.getId() == selectedHotelId) {
					selectedHotel = h;
					break;
				}
			}
			if (selectedHotel != null && hotelDAO.isOwner(selectedHotelId, ownerId)) {
				roomTypes = roomTypeDAO.findByHotelForOwner(selectedHotelId);
				// Lấy booking hôm nay (PENDING, CONFIRMED, CHECKED_IN)
				todayBookings = bookingDAO.findTodayByHotel(selectedHotelId);
			}
		}

		// Lấy danh sách phòng vật lý AVAILABLE theo từng room_type_id
		// Key: roomTypeId, Value: List<Map> với mỗi phần tử có "id", "roomNumber"
		java.util.Map<Integer, java.util.List<java.util.Map<String, Object>>> physicalRoomsMap = new java.util.HashMap<>();
		for (RoomType rt : roomTypes) {
			List<java.util.Map<String, Object>> allRooms = roomDAO.findByRoomType(rt.getId());
			physicalRoomsMap.put(rt.getId(), allRooms);
		}

		req.setAttribute("hotels", hotels);
		req.setAttribute("selectedHotel", selectedHotel);
		req.setAttribute("selectedHotelId", selectedHotelId);
		req.setAttribute("roomTypes", roomTypes);
		req.setAttribute("todayBookings", todayBookings);
		req.setAttribute("physicalRoomsMap", physicalRoomsMap);
		injectOwnerNotif(req, ownerId);
		req.getRequestDispatcher("/views/owner/room-status.jsp").forward(req, resp);
	}

	/**
	 * Hiển thị form đặt phòng nhanh – đã biết phòng cụ thể (room_id). GET
	 * /owner/booking/quick?roomId=&hotelId=
	 */
	private void showQuickBook(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		User owner = getOwner(req);
		int hotelId = ValidationUtil.parseInt(req.getParameter("hotelId"), 0);
		int roomId = ValidationUtil.parseInt(req.getParameter("roomId"), 0);

		if (!hotelDAO.isOwner(hotelId, owner.getId())) {
			resp.sendError(403);
			return;
		}

		// Lấy thông tin phòng vật lý
		java.util.List<java.util.Map<String, Object>> allRooms = roomDAO.findByRoomType(0); // placeholder
		// Tìm phòng cụ thể theo roomId trong tất cả room_types của hotel
		List<RoomType> roomTypes = roomTypeDAO.findByHotelForOwner(hotelId);
		java.util.Map<String, Object> selectedPhysRoom = null;
		RoomType selectedRoomType = null;
		for (RoomType rt : roomTypes) {
			for (java.util.Map<String, Object> pr : roomDAO.findByRoomType(rt.getId())) {
				if (((Integer) pr.get("id")) == roomId) {
					selectedPhysRoom = pr;
					selectedRoomType = rt;
					break;
				}
			}
			if (selectedPhysRoom != null) {
				break;
			}
		}

		if (selectedPhysRoom == null || selectedRoomType == null) {
			resp.sendRedirect(req.getContextPath() + "/owner/room-status?hotelId=" + hotelId + "&error="
					+ MessageUtil.encode("Không tìm thấy phòng"));
			return;
		}

		req.setAttribute("hotel", hotelDAO.findById(hotelId));
		req.setAttribute("roomType", selectedRoomType);
		req.setAttribute("physRoom", selectedPhysRoom);
		injectOwnerNotif(req, owner.getId());
		req.getRequestDispatcher("/views/owner/quick-book.jsp").forward(req, resp);
	}

	/**
	 * Xử lý đặt phòng nhanh – POST /owner/booking/quick-create
	 */
	private void handleQuickBookCreate(HttpServletRequest req, HttpServletResponse resp) throws IOException {
		User owner = getOwner(req);
		int hotelId = ValidationUtil.parseInt(req.getParameter("hotelId"), 0);
		int roomTypeId = ValidationUtil.parseInt(req.getParameter("roomTypeId"), 0);
		int roomId = ValidationUtil.parseInt(req.getParameter("roomId"), 0);

		if (!hotelDAO.isOwner(hotelId, owner.getId())) {
			resp.sendError(403);
			return;
		}

		String checkInStr = req.getParameter("checkIn");
		String checkOutStr = req.getParameter("checkOut");
		int numGuests = ValidationUtil.parseInt(req.getParameter("numGuests"), 1);
		String methodStr = req.getParameter("paymentMethod");
		String guestName = req.getParameter("guestName");
		String guestPhone = req.getParameter("guestPhone");
		String special = req.getParameter("specialRequest");

		// Ghi tên & SĐT khách vào specialRequest
		String guestNote = "[Đặt bởi Owner";
		if (ValidationUtil.notBlank(guestName)) {
			guestNote += " | Khách: " + guestName;
		}
		if (ValidationUtil.notBlank(guestPhone)) {
			guestNote += " | SĐT: " + guestPhone;
		}
		guestNote += "]";
		special = guestNote + (special != null && !special.isBlank() ? " " + special : "");

		java.time.LocalDate checkIn = ValidationUtil.parseDate(checkInStr);
		java.time.LocalDate checkOut = ValidationUtil.parseDate(checkOutStr);

		if (checkIn == null || checkOut == null || !checkOut.isAfter(checkIn)) {
			resp.sendRedirect(req.getContextPath() + "/owner/booking/quick?hotelId=" + hotelId + "&roomId=" + roomId
					+ "&error=" + MessageUtil.encode("Ngày không hợp lệ!"));
			return;
		}

		com.hotelBooking.model.Payment.Method payMethod;
		try {
			payMethod = com.hotelBooking.model.Payment.Method.valueOf(methodStr);
		} catch (Exception e) {
			payMethod = com.hotelBooking.model.Payment.Method.CASH;
		}

		com.hotelBooking.service.BookingService svc = new com.hotelBooking.service.BookingService();
		com.hotelBooking.service.BookingService.BookingResult result = svc.createBooking(owner.getId(), roomTypeId,
				checkIn, checkOut, numGuests, 1, payMethod, special);

		if (!result.isSuccess()) {
			resp.sendRedirect(req.getContextPath() + "/owner/booking/quick?hotelId=" + hotelId + "&roomId=" + roomId
					+ "&error=" + MessageUtil.encode(result.getErrorMessage()));
			return;
		}

		com.hotelBooking.model.Booking booking = result.getBooking();

		// Nếu là VNPAY → tạo link và redirect
		if (com.hotelBooking.model.Payment.Method.VNPAY.equals(payMethod)) {
			try {
				long amount = com.hotelBooking.util.VNPayUtil.toGatewayAmount(booking.getTotalPrice());
				Hotel h = hotelDAO.findById(booking.getHotelId());
				String hotelNameAscii = (h != null ? h.getName() : "khach san").replaceAll("[^a-zA-Z0-9 ]", "");
				String orderInfo = "Thanh toan dat phong #" + booking.getId() + " tai " + hotelNameAscii;
				String ipAddr = com.hotelBooking.util.VNPayUtil.getClientIp(req);
				String ownerReturnUrl = req.getScheme() + "://" + req.getServerName() + ":" + req.getServerPort()
						+ req.getContextPath() + "/owner/booking/vnpay-return";
				com.hotelBooking.util.VNPayUtil.PaymentRequest paymentRequest =
						com.hotelBooking.util.VNPayUtil.createPaymentRequest(booking.getId(), amount, orderInfo, ipAddr,
								ownerReturnUrl);
				if (!paymentDAO.prepareVnpay(booking.getId(), java.math.BigDecimal.valueOf(amount),
						paymentRequest.getTransactionReference())) {
					throw new IllegalStateException("Không thể khởi tạo giao dịch VNPay.");
				}
				resp.sendRedirect(paymentRequest.getUrl());
				return;
			} catch (Exception e) {
				getServletContext().log("Owner VNPay creation failed for booking " + booking.getId(), e);
				resp.sendRedirect(req.getContextPath() + "/owner/bookings/detail?id=" + booking.getId() + "&error="
						+ MessageUtil.encode("Không thể khởi tạo thanh toán VNPay. Đơn đặt phòng vẫn được lưu."));
				return;
			}
		}

		resp.sendRedirect(req.getContextPath() + "/owner/bookings/detail?id=" + booking.getId() + "&msg="
				+ MessageUtil.encode("Đặt phòng thành công! Booking #" + booking.getId()));
	}

	private Hotel buildHotelFromRequest(HttpServletRequest req, int ownerId) {
		Hotel h = new Hotel();
		h.setOwnerId(ownerId);
		h.setAreaId(ValidationUtil.parseInt(req.getParameter("areaId"), 0));
		h.setHotelTypeId(ValidationUtil.parseInt(req.getParameter("hotelTypeId"), 1));
		h.setName(req.getParameter("name"));
		h.setDescription(req.getParameter("description"));
		h.setAddress(req.getParameter("address"));
		h.setStarRating(ValidationUtil.parseInt(req.getParameter("starRating"), 3));
		h.setAutoAccept("true".equals(req.getParameter("autoAccept")));
		h.setCancelPolicy(req.getParameter("cancelPolicy"));

		String lat = req.getParameter("latitude");
		String lng = req.getParameter("longitude");
		try {
			if (ValidationUtil.notBlank(lat)) {
				h.setLatitude(new BigDecimal(lat));
			}
			if (ValidationUtil.notBlank(lng)) {
				h.setLongitude(new BigDecimal(lng));
			}
		} catch (NumberFormatException ignored) {
		}

		String ci = req.getParameter("checkInTime");
		String co = req.getParameter("checkOutTime");
		try {
			if (ValidationUtil.notBlank(ci)) {
				h.setCheckInTime(java.time.LocalTime.parse(ci));
			}
			if (ValidationUtil.notBlank(co)) {
				h.setCheckOutTime(java.time.LocalTime.parse(co));
			}
		} catch (Exception ignored) {
		}

		return h;
	}

	private RoomType buildRoomFromRequest(HttpServletRequest req, int hotelId) {
		RoomType rt = new RoomType();
		rt.setHotelId(hotelId);
		rt.setName(req.getParameter("name"));
		rt.setDescription(req.getParameter("description"));
		rt.setMaxGuests(ValidationUtil.parseInt(req.getParameter("maxGuests"), 2));
		rt.setBedType(req.getParameter("bedType"));
		rt.setTotalRooms(ValidationUtil.parseInt(req.getParameter("totalRooms"), 1));

		String price = req.getParameter("basePrice");
		try {
			if (ValidationUtil.notBlank(price)) {
				rt.setBasePrice(new BigDecimal(price.replace(",", "")));
			}
		} catch (NumberFormatException ignored) {
		}

		String area = req.getParameter("areaSqm");
		try {
			if (ValidationUtil.notBlank(area)) {
				rt.setAreaSqm(new BigDecimal(area));
			}
		} catch (NumberFormatException ignored) {
		}

		return rt;
	}
}
