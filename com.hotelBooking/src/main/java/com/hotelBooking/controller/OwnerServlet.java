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
import com.hotelBooking.dao.SupplyDAO;
import com.hotelBooking.model.Booking;
import com.hotelBooking.model.Hotel;
import com.hotelBooking.model.Review;
import com.hotelBooking.model.RoomSupply;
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
		"/owner/bookings/confirm-deposit", "/owner/bookings/checkin", "/owner/bookings/checkout", "/owner/reviews",
		"/owner/reviews/reply", "/owner/notifications/markread", "/owner/room-status", "/owner/revenue",
		"/owner/booking/new", "/owner/booking/create", "/owner/booking/available-rooms", "/owner/booking/vnpay-create",
		"/owner/booking/vnpay-return", "/owner/booking/quick", "/owner/booking/quick-create", "/owner/supplies",
		"/owner/supplies/add", "/owner/supplies/edit", "/owner/supplies/delete" })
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
	private final SupplyDAO supplyDAO = new SupplyDAO();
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
		} else if (uri.contains("/bookings")) {
			showBookings(req, resp);
		} else if (uri.contains("/reviews")) {
			showReviews(req, resp);
		} else if (uri.contains("/booking/quick")) {
			showQuickBook(req, resp);
		} else if (uri.contains("/room-status")) {
			showRoomStatus(req, resp);
		} else if (uri.contains("/supplies")) {
			showSupplies(req, resp);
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
		} else if (uri.contains("/supplies/add")) {
			handleSupplyAdd(req, resp);
		} else if (uri.contains("/supplies/edit")) {
			handleSupplyEdit(req, resp);
		} else if (uri.contains("/supplies/delete")) {
			handleSupplyDelete(req, resp);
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
		// Lấy tối đa 5 booking PENDING mới nhất để hiển thị nút duyệt nhanh trên
		// dashboard
		List<Booking> pendingBookings = bookingDAO.findByOwner(ownerId, "PENDING", 0, 5);
		List<Booking> todayActions = bookingDAO.findTodayActionsByOwner(ownerId);

		req.setAttribute("hotels", hotels);
		req.setAttribute("pendingCount", pendingCount);
		req.setAttribute("totalBookings", totalBookings);
		req.setAttribute("totalRevenue", totalRevenue);
		req.setAttribute("roomStatus", roomStatus);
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

		// Validate quyền sở hữu
		if (hotelId > 0 && !hotelDAO.isOwner(hotelId, owner.getId())) {
			resp.sendError(403);
			return;
		}

		// Nếu có roomTypeId thì load ngay, nếu không thì load tất cả rooms của hotel
		java.util.List<Hotel> hotels = hotelDAO.findByOwner(owner.getId());

		// Nếu không chỉ định hotel, lấy hotel đầu tiên
		if (hotelId == 0 && !hotels.isEmpty()) {
			hotelId = hotels.get(0).getId();
		}

		java.util.List<RoomType> roomTypes = new java.util.ArrayList<>();
		if (hotelId > 0 && hotelDAO.isOwner(hotelId, owner.getId())) {
			roomTypes = roomTypeDAO.findByHotelForOwner(hotelId);
		}

		RoomType selectedRoom = (roomTypeId > 0) ? roomTypeDAO.findById(roomTypeId) : null;

		// Tính tổng tiền tạm nếu có đủ thông tin
		String checkInStr = req.getParameter("checkIn");
		String checkOutStr = req.getParameter("checkOut");
		java.math.BigDecimal estimatedTotal = null;
		long nights = 0;

		if (selectedRoom != null && checkInStr != null && checkOutStr != null) {
			java.time.LocalDate ci = ValidationUtil.parseDate(checkInStr);
			java.time.LocalDate co = ValidationUtil.parseDate(checkOutStr);
			if (ci != null && co != null && co.isAfter(ci)) {
				nights = java.time.temporal.ChronoUnit.DAYS.between(ci, co);
				int numRooms = ValidationUtil.parseInt(req.getParameter("numRooms"), 1);
				java.math.BigDecimal price = roomTypeDAO.getEffectivePrice(selectedRoom.getId(), ci, co);
				estimatedTotal = price.multiply(java.math.BigDecimal.valueOf(nights))
						.multiply(java.math.BigDecimal.valueOf(numRooms));
			}
		}

		req.setAttribute("hotels", hotels);
		req.setAttribute("selectedHotelId", hotelId);
		req.setAttribute("roomTypes", roomTypes);
		req.setAttribute("selectedRoom", selectedRoom);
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

		if (!hotelDAO.isOwner(hotelId, owner.getId())) {
			resp.sendError(403);
			return;
		}

		String checkInStr = req.getParameter("checkIn");
		String checkOutStr = req.getParameter("checkOut");
		int numGuests = ValidationUtil.parseInt(req.getParameter("numGuests"), 1);
		int numRooms = ValidationUtil.parseInt(req.getParameter("numRooms"), 1);
		String methodStr = req.getParameter("paymentMethod");
		String guestName = req.getParameter("guestName");
		String guestPhone = req.getParameter("guestPhone");
		String special = req.getParameter("specialRequest");

		// Ghi tên & SĐT khách vào specialRequest nếu chưa có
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
			resp.sendRedirect(req.getContextPath() + "/owner/booking/new?hotelId=" + hotelId + "&roomTypeId="
					+ roomTypeId + "&error=" + MessageUtil.encode("Ngày không hợp lệ!"));
			return;
		}

		com.hotelBooking.model.Payment.Method payMethod;
		try {
			payMethod = com.hotelBooking.model.Payment.Method.valueOf(methodStr);
		} catch (Exception e) {
			payMethod = com.hotelBooking.model.Payment.Method.CASH;
		}

		// Sử dụng owner.getId() làm customerId (đặt trực tiếp với tên khách trong
		// special request)
		com.hotelBooking.service.BookingService svc = new com.hotelBooking.service.BookingService();
		com.hotelBooking.service.BookingService.BookingResult result = svc.createBooking(owner.getId(), roomTypeId,
				checkIn, checkOut, numGuests, numRooms, payMethod, special);

		if (!result.isSuccess()) {
			resp.sendRedirect(req.getContextPath() + "/owner/booking/new?hotelId=" + hotelId + "&roomTypeId="
					+ roomTypeId + "&checkIn=" + checkInStr + "&checkOut=" + checkOutStr + "&error="
					+ MessageUtil.encode(result.getErrorMessage()));
			return;
		}

		com.hotelBooking.model.Booking booking = result.getBooking();

		// Gán phòng cụ thể nếu owner đã chọn
		String selectedRoomIds = req.getParameter("selectedRoomIds");
		boolean assignedRooms = false;
		if (selectedRoomIds != null && !selectedRoomIds.trim().isEmpty()) {
			java.util.List<Integer> rIds = new java.util.ArrayList<>();
			for (String idStr : selectedRoomIds.split("[,]")) {
				int rId = ValidationUtil.parseInt(idStr.trim(), 0);
				if (rId > 0) {
					rIds.add(rId);
				}
			}
			if (!rIds.isEmpty()) {
				assignedRooms = roomDAO.assignSpecificRoomsToBooking(booking.getId(), rIds) != null;
			}
		}
		if (!assignedRooms) {
			roomDAO.assignRoomToBooking(booking.getId(), roomTypeId);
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
			out.print("{\"error\":\"Không có quyền\"}");
			return;
		}
		if (checkIn == null || checkOut == null || !checkOut.isAfter(checkIn)) {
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
			java.util.List<java.util.Map<String, Object>> avail = roomDAO.findAvailableByRoomTypeAndDates(rt.getId(),
					checkIn, checkOut);
			if (avail.isEmpty()) {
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
					.append(",\"availableCount\":").append(avail.size()).append(",\"rooms\":[");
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
			User owner = getOwner(req);
			if (owner != null && failed) {
				bookingDAO.cancelByCustomer(bookingId, owner.getId(), "Huỷ thanh toán VNPay");
			}
			if (!failed) {
				resp.sendRedirect(req.getContextPath() + "/owner/bookings/detail?id=" + bookingId + "&error="
						+ MessageUtil.encode("Phản hồi thanh toán không còn hiệu lực."));
				return;
			}
			resp.sendRedirect(req.getContextPath() + "/owner/bookings?error="
					+ MessageUtil.encode("Đã huỷ đơn đặt phòng do thanh toán VNPay không thành công."));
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
		int offset = (page - 1) * PAGE_SIZE;

		List<Hotel> hotels = hotelDAO.findByOwner(ownerId);

		// Cross-hotel: load tất cả booking của owner
		List<Booking> bookings = bookingDAO.findByOwner(ownerId, status, offset, PAGE_SIZE);
		int total = bookingDAO.countByOwner(ownerId, status);
		int totalPages = (int) Math.ceil((double) total / PAGE_SIZE);

		req.setAttribute("hotels", hotels);
		req.setAttribute("bookings", bookings);
		req.setAttribute("statusFilter", status);
		req.setAttribute("selectedHotelId", selectedHotelId);
		req.setAttribute("currentPage", page);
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
			notifDAO.create(b.getCustomerId(), "Đặt phòng đã được xác nhận",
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
				notifDAO.create(b.getCustomerId(), "Check-in được xác nhận",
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
			paymentDAO.createPending(bookingId, java.math.BigDecimal.valueOf(depositAmount),
					com.hotelBooking.model.Payment.Method.CASH);
		} else {
			paymentDAO.updateMethodAndAmount(bookingId, b.getPayment().getMethod(),
					java.math.BigDecimal.valueOf(depositAmount));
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
			notifDAO.create(b.getCustomerId(), "🧾 Hóa đơn thanh toán điện tử",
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
				notifDAO.create(b.getCustomerId(), "🌟 Cảm ơn và khảo sát dịch vụ",
						"Cảm ơn bạn đã lưu trú tại " + b.getHotelName()
								+ ". Vui lòng dành chút thời gian để đánh giá trải nghiệm của bạn nhé!",
						req.getContextPath() + "/customer/booking/detail?id=" + bookingId + "#reviews");

				// Gửi thêm hóa đơn điện tử tự động
				com.hotelBooking.dao.UserDAO userDAO = new com.hotelBooking.dao.UserDAO();
				com.hotelBooking.model.User customer = userDAO.findById(b.getCustomerId());
				com.hotelBooking.util.EmailUtil.sendInvoiceAsync(b, customer);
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
			notifDAO.create(b.getCustomerId(), "⚠️ Thông báo hủy/thay đổi phòng",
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
			notifDAO.create(b.getCustomerId(), "🧾 Hóa đơn thanh toán điện tử",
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

		// Gán chính xác phòng đã chọn
		boolean assignedRoom = false;
		if (roomId > 0) {
			java.util.List<Integer> rIds = java.util.Arrays.asList(roomId);
			assignedRoom = roomDAO.assignSpecificRoomsToBooking(booking.getId(), rIds) != null;
		}
		if (!assignedRoom) {
			roomDAO.assignRoomToBooking(booking.getId(), roomTypeId);
		}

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

	// ── QUẢN LÝ VẬT TƯ ────────────────────────────────────────────

	private void showSupplies(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		User owner = getOwner(req);
		int ownerId = owner.getId();
		List<Hotel> hotels = hotelDAO.findByOwner(ownerId);
		int hotelId = ValidationUtil.parseInt(req.getParameter("hotelId"), 0);
		int roomTypeId = ValidationUtil.parseInt(req.getParameter("roomTypeId"), 0);
		int roomNum = ValidationUtil.parseInt(req.getParameter("roomNum"), 0);

		Hotel selectedHotel = null;
		RoomType selectedRoomType = null; // loại phòng đã chọn (bước 2)
		RoomType selectedRoom = null; // = selectedRoomType khi đã chọn phòng cụ thể (bước 3)
		List<RoomType> roomTypes = new java.util.ArrayList<>();
		java.util.List<com.hotelBooking.model.RoomSupply> supplies = new java.util.ArrayList<>();

		if (hotelId > 0 && hotelDAO.isOwner(hotelId, ownerId)) {
			for (Hotel h : hotels) {
				if (h.getId() == hotelId) {
					selectedHotel = h;
					break;
				}
			}
			roomTypes = roomTypeDAO.findByHotelForOwner(hotelId);

			if (roomTypeId > 0) {
				selectedRoomType = roomTypeDAO.findById(roomTypeId);
				// Chỉ load supplies khi đã chọn phòng cụ thể (roomNum > 0)
				if (roomNum > 0 && selectedRoomType != null) {
					selectedRoom = selectedRoomType;
					supplies = supplyDAO.findByRoomType(roomTypeId);
				}
			}
		}

		req.setAttribute("hotels", hotels);
		req.setAttribute("selectedHotel", selectedHotel);
		req.setAttribute("selectedRoomType", selectedRoomType); // loại phòng (bước 2)
		req.setAttribute("selectedRoom", selectedRoom); // phòng cụ thể (bước 3)
		req.setAttribute("selectedRoomNum", roomNum > 0 ? roomNum : null);
		req.setAttribute("roomTypes", roomTypes);
		req.setAttribute("supplies", supplies);
		injectOwnerNotif(req, ownerId);
		req.getRequestDispatcher("/views/owner/supply-manage.jsp").forward(req, resp);
	}

	private void handleSupplyAdd(HttpServletRequest req, HttpServletResponse resp) throws IOException {
		User owner = getOwner(req);
		int hotelId = ValidationUtil.parseInt(req.getParameter("hotelId"), 0);
		int roomTypeId = ValidationUtil.parseInt(req.getParameter("roomTypeId"), 0);
		int roomNum = ValidationUtil.parseInt(req.getParameter("roomNum"), 0);

		if (!hotelDAO.isOwner(hotelId, owner.getId())) {
			resp.sendError(403);
			return;
		}

		RoomSupply s = buildSupplyFromRequest(req, roomTypeId);
		supplyDAO.insert(s);
		String roomNumPart = roomNum > 0 ? "&roomNum=" + roomNum : "";
		resp.sendRedirect(req.getContextPath() + "/owner/supplies?hotelId=" + hotelId + "&roomTypeId=" + roomTypeId
				+ roomNumPart + "&msg=" + MessageUtil.encode("Đã thêm vật tư thành công"));
	}

	private void handleSupplyEdit(HttpServletRequest req, HttpServletResponse resp) throws IOException {
		User owner = getOwner(req);
		int id = ValidationUtil.parseInt(req.getParameter("id"), 0);
		int hotelId = ValidationUtil.parseInt(req.getParameter("hotelId"), 0);
		int roomTypeId = ValidationUtil.parseInt(req.getParameter("roomTypeId"), 0);
		int roomNum = ValidationUtil.parseInt(req.getParameter("roomNum"), 0);

		if (!hotelDAO.isOwner(hotelId, owner.getId())) {
			resp.sendError(403);
			return;
		}

		RoomSupply s = buildSupplyFromRequest(req, roomTypeId);
		s.setId(id);
		supplyDAO.update(s);
		String roomNumPart = roomNum > 0 ? "&roomNum=" + roomNum : "";
		resp.sendRedirect(req.getContextPath() + "/owner/supplies?hotelId=" + hotelId + "&roomTypeId=" + roomTypeId
				+ roomNumPart + "&msg=" + MessageUtil.encode("Cập nhật vật tư thành công"));
	}

	private void handleSupplyDelete(HttpServletRequest req, HttpServletResponse resp) throws IOException {
		User owner = getOwner(req);
		int id = ValidationUtil.parseInt(req.getParameter("id"), 0);
		int hotelId = ValidationUtil.parseInt(req.getParameter("hotelId"), 0);
		int roomTypeId = ValidationUtil.parseInt(req.getParameter("roomTypeId"), 0);
		int roomNum = ValidationUtil.parseInt(req.getParameter("roomNum"), 0);

		if (!hotelDAO.isOwner(hotelId, owner.getId())) {
			resp.sendError(403);
			return;
		}

		supplyDAO.delete(id, roomTypeId);
		String roomNumPart = roomNum > 0 ? "&roomNum=" + roomNum : "";
		resp.sendRedirect(req.getContextPath() + "/owner/supplies?hotelId=" + hotelId + "&roomTypeId=" + roomTypeId
				+ roomNumPart + "&msg=" + MessageUtil.encode("Đã xóa vật tư"));
	}

	private RoomSupply buildSupplyFromRequest(HttpServletRequest req, int roomTypeId) {
		RoomSupply s = new RoomSupply();
		s.setRoomTypeId(roomTypeId);
		s.setName(req.getParameter("name"));
		s.setUnit(req.getParameter("unit"));
		s.setQuantity(ValidationUtil.parseInt(req.getParameter("quantity"), 0));
		try {
			String p = req.getParameter("pricePerUnit");
			if (ValidationUtil.notBlank(p)) {
				s.setPricePerUnit(new BigDecimal(p.replace(",", "")));
			}
		} catch (NumberFormatException ignored) {
		}
		try {
			String cat = req.getParameter("category");
			if (ValidationUtil.notBlank(cat)) {
				s.setCategory(RoomSupply.Category.valueOf(cat));
			}
		} catch (Exception e) {
			s.setCategory(RoomSupply.Category.OTHER);
		}
		s.setNotes(req.getParameter("notes"));
		return s;
	}

	private Hotel buildHotelFromRequest(HttpServletRequest req, int ownerId) {
		Hotel h = new Hotel();
		h.setOwnerId(ownerId);
		h.setAreaId(ValidationUtil.parseInt(req.getParameter("areaId"), 0));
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
