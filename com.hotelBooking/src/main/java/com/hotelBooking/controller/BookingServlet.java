package com.hotelBooking.controller;

import java.io.IOException;
import java.time.LocalDate;
import java.util.List;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.hotelBooking.dao.BookingDAO;
import com.hotelBooking.dao.ComplaintDAO;
import com.hotelBooking.dao.HotelDAO;
import com.hotelBooking.dao.NotificationDAO;
import com.hotelBooking.dao.ReviewDAO;
import com.hotelBooking.dao.RoomDAO;
import com.hotelBooking.dao.RoomTypeDAO;
import com.hotelBooking.dao.RoomTypeImageDAO;
import com.hotelBooking.dao.SupplyDAO;
import com.hotelBooking.model.Booking;
import com.hotelBooking.model.Payment;
import com.hotelBooking.model.RoomType;
import com.hotelBooking.model.User;
import com.hotelBooking.service.BookingService;
import com.hotelBooking.service.BookingService.BookingResult;
import com.hotelBooking.service.BookingService.CancelResult;
import com.hotelBooking.util.BookingRequestParser;
import com.hotelBooking.util.MessageUtil;
import com.hotelBooking.util.ValidationUtil;

/**
 * BookingServlet – xử lý đặt phòng và quản lý booking của customer.
 *
 * Route mapping: GET /customer/booking/new → form đặt phòng (step 2: confirm)
 * POST /customer/booking/create → xử lý tạo booking GET
 * /customer/booking/history → lịch sử đặt phòng GET /customer/booking/detail →
 * chi tiết 1 booking POST /customer/booking/cancel → hủy booking
 */
@WebServlet(name = "BookingServlet", urlPatterns = { "/customer/booking/new", "/customer/booking/create",
		"/customer/booking/history", "/customer/booking/detail", "/customer/booking/cancel",
		"/customer/booking/checkin", "/customer/room/detail" })
public class BookingServlet extends HttpServlet {

	private static final int PAGE_SIZE = 10;

	private final BookingService bookingService = new BookingService();
	private final BookingDAO bookingDAO = new BookingDAO();
	private final HotelDAO hotelDAO = new HotelDAO();
	private final RoomTypeDAO roomTypeDAO = new RoomTypeDAO();
	private final RoomTypeImageDAO roomTypeImageDAO = new RoomTypeImageDAO();
	private final ReviewDAO reviewDAO = new ReviewDAO();
	private final ComplaintDAO complaintDAO = new ComplaintDAO();
	private final NotificationDAO notifDAO = new NotificationDAO();
	private final SupplyDAO supplyDAO = new SupplyDAO();
	private final RoomDAO roomDAO = new RoomDAO();

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {

		String uri = req.getRequestURI();

		if (uri.contains("/history")) {
			showHistory(req, resp);
		} else if (uri.contains("/detail") && uri.contains("/room/")) {
			showRoomDetail(req, resp);
		} else if (uri.contains("/detail")) {
			showDetail(req, resp);
		} else if (uri.contains("/new")) {
			showBookingForm(req, resp);
		} else {
			resp.sendError(404);
		}
	}

	@Override
	protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {

		String uri = req.getRequestURI();

		if (uri.contains("/create")) {
			handleCreate(req, resp);
		} else if (uri.contains("/cancel")) {
			handleCancel(req, resp);
		} else if (uri.contains("/checkin")) {
			handleCheckIn(req, resp);
		} else {
			resp.sendError(404);
		}
	}

	// ── FORM ĐẶT PHÒNG (trang xác nhận trước khi submit) ─────

	private void showBookingForm(HttpServletRequest req, HttpServletResponse resp)
			throws ServletException, IOException {

		String roomTypesParam = req.getParameter("roomTypes");
		String selectedRoomsParam = req.getParameter("selectedRooms");

		if (roomTypesParam == null || roomTypesParam.trim().isEmpty()) {
			int rId = ValidationUtil.parseInt(req.getParameter("roomTypeId"), 0);
			if (rId > 0) {
				String quantity = req.getParameter("numRooms");
				roomTypesParam = rId + ":" + (quantity == null || quantity.trim().isEmpty() ? "1" : quantity);
			}
		}

		List<BookingRequestParser.RoomSelection> selections;
		try {
			selections = BookingRequestParser.parseRoomTypes(roomTypesParam);
		} catch (IllegalArgumentException e) {
			resp.sendError(400, e.getMessage());
			return;
		}

		LocalDate checkIn = ValidationUtil.parseDate(req.getParameter("checkIn"));
		LocalDate checkOut = ValidationUtil.parseDate(req.getParameter("checkOut"));

		if (checkIn == null || checkOut == null || !checkOut.isAfter(checkIn)
				|| checkIn.isBefore(LocalDate.now())) {
			resp.sendRedirect(req.getContextPath() + "/hotels?error=" + MessageUtil.encode("Ngày không hợp lệ!"));
			return;
		}

		long nights = java.time.temporal.ChronoUnit.DAYS.between(checkIn, checkOut);
		java.util.Map<Integer, List<Integer>> manualMap;
		try {
			manualMap = BookingRequestParser.parseSelectedRooms(selectedRoomsParam, selections);
		} catch (IllegalArgumentException e) {
			resp.sendError(400, e.getMessage());
			return;
		}

		List<com.hotelBooking.model.CartItem> cartItems = new java.util.ArrayList<>();
		java.math.BigDecimal totalGrandPrice = java.math.BigDecimal.ZERO;
		long maxGuests = 0;
		int hotelId = -1;
		com.hotelBooking.model.Hotel hotel = null;
		for (BookingRequestParser.RoomSelection selection : selections) {
			int rtId = selection.getRoomTypeId();
			int nr = selection.getQuantity();
			RoomType rt = roomTypeDAO.findById(rtId);
			if (rt == null || !rt.isActive()) {
				resp.sendError(404, "Loại phòng không tồn tại hoặc đã ngừng hoạt động.");
				return;
			}
			if (hotelId != -1 && hotelId != rt.getHotelId()) {
				resp.sendError(400, "Các loại phòng trong một lần đặt phải thuộc cùng khách sạn.");
				return;
			}
			hotelId = rt.getHotelId();
			if (hotel == null) {
				hotel = hotelDAO.findActiveById(hotelId);
				if (hotel == null) {
					resp.sendError(404, "Khách sạn không còn nhận đặt phòng.");
					return;
				}
			}
			if (rt.getMaxGuests() < 1) {
				resp.sendError(409, "Sức chứa của loại phòng không hợp lệ.");
				return;
			}
			if (!bookingDAO.checkAvailability(rtId, checkIn, checkOut, nr, -1)) {
				resp.sendRedirect(req.getContextPath() + "/hotels?error="
						+ MessageUtil.encode("Phòng vừa hết trong khoảng ngày đã chọn. Vui lòng chọn lại."));
				return;
			}
			java.math.BigDecimal pricePerNight = roomTypeDAO.getEffectivePrice(rtId, checkIn, checkOut);
			if (pricePerNight == null || pricePerNight.signum() <= 0) {
				resp.sendError(503, "Không thể xác định giá phòng hiện tại. Vui lòng thử lại sau.");
				return;
			}
			rt.setEffectivePrice(pricePerNight);

			com.hotelBooking.model.CartItem item = new com.hotelBooking.model.CartItem();
			item.setRoomTypeId(rtId);
			item.setRoomTypeName(rt.getName());
			item.setHotelId(rt.getHotelId());
			item.setHotelName(rt.getHotelName());
			item.setCheckIn(checkIn);
			item.setCheckOut(checkOut);
			item.setNumRooms(nr);
			item.setNumGuests(1);
			item.setPricePerNight(rt.getDisplayPrice());

			java.math.BigDecimal itemTotal = rt.getDisplayPrice().multiply(java.math.BigDecimal.valueOf(nights))
					.multiply(java.math.BigDecimal.valueOf(nr));
			item.setTotalPrice(itemTotal);
			totalGrandPrice = totalGrandPrice.add(itemTotal);
			maxGuests += (long) rt.getMaxGuests() * nr;

			List<java.util.Map<String, Object>> availableRooms = roomDAO.findAvailableByRoomTypeAndDates(rtId, checkIn,
					checkOut);
			if (availableRooms.size() < nr) {
				resp.sendRedirect(req.getContextPath() + "/hotels?error="
						+ MessageUtil.encode("Không còn đủ phòng cho số lượng đã chọn. Vui lòng chọn lại."));
				return;
			}
			List<Integer> selectedRoomIds = manualMap.get(rtId);
			boolean isAuto = selectedRoomIds == null;
			List<String> autoRoomNumbers = new java.util.ArrayList<>();
			List<Integer> autoRoomIds = new java.util.ArrayList<>();

			if (!isAuto) {
				for (java.util.Map<String, Object> room : availableRooms) {
					Integer roomId = (Integer) room.get("id");
					if (selectedRoomIds.contains(roomId)) {
						autoRoomIds.add(roomId);
						autoRoomNumbers.add((String) room.get("roomNumber"));
					}
				}
				if (autoRoomIds.size() != nr) {
					resp.sendRedirect(req.getContextPath() + "/hotels?error="
							+ MessageUtil.encode("Một hoặc nhiều phòng bạn chọn vừa không còn khả dụng."));
					return;
				}
			} else {
				java.util.Map<Integer, List<java.util.Map<String, Object>>> byFloor = new java.util.LinkedHashMap<>();
				for (java.util.Map<String, Object> r : availableRooms) {
					int floor = (Integer) r.get("floor");
					byFloor.computeIfAbsent(floor, k -> new java.util.ArrayList<>()).add(r);
				}
				outer: for (List<java.util.Map<String, Object>> floorRooms : byFloor.values()) {
					if (floorRooms.size() >= nr) {
						for (int i = 0; i <= floorRooms.size() - nr; i++) {
							autoRoomNumbers.clear();
							autoRoomIds.clear();
							for (int j = i; j < i + nr; j++) {
								autoRoomNumbers.add((String) floorRooms.get(j).get("roomNumber"));
								autoRoomIds.add((Integer) floorRooms.get(j).get("id"));
							}
							break outer;
						}
					}
				}
				if (autoRoomNumbers.size() < nr && availableRooms.size() >= nr) {
					autoRoomNumbers.clear();
					autoRoomIds.clear();
					for (int i = 0; i < nr && i < availableRooms.size(); i++) {
						autoRoomNumbers.add((String) availableRooms.get(i).get("roomNumber"));
						autoRoomIds.add((Integer) availableRooms.get(i).get("id"));
					}
				}
			}

			item.setAutoAssigned(isAuto);
			item.setSelectedRoomIds(autoRoomIds);
			item.setSelectedRoomNumbers(autoRoomNumbers);
			cartItems.add(item);
		}

		if (cartItems.isEmpty()) {
			resp.sendError(400, "Không tìm thấy phòng hợp lệ");
			return;
		}

		req.setAttribute("cartItems", cartItems);
		req.setAttribute("totalGrandPrice", totalGrandPrice);
		req.setAttribute("checkIn", checkIn.toString());
		req.setAttribute("checkOut", checkOut.toString());
		req.setAttribute("nights", nights);
		req.setAttribute("roomTypesParam", roomTypesParam);
		req.setAttribute("selectedRoomsParam", selectedRoomsParam != null ? selectedRoomsParam : "");
		req.setAttribute("minGuests", selections.size());
		req.setAttribute("maxGuests", (int) Math.min(maxGuests, Integer.MAX_VALUE));
		req.setAttribute("multipleBookings", cartItems.size() > 1);

		req.setAttribute("roomType", roomTypeDAO.findById(cartItems.get(0).getRoomTypeId()));

		req.getRequestDispatcher("/views/customer/booking-confirm.jsp").forward(req, resp);
	}

	// ── TRANG CHI TIẾT PHÒNG (cho customer) ───────────────

	private void showRoomDetail(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {

		int roomTypeId = ValidationUtil.parseInt(req.getParameter("id"), 0);
		if (roomTypeId <= 0) {
			resp.sendError(400, "Thiếu roomTypeId");
			return;
		}

		RoomType roomType = roomTypeDAO.findById(roomTypeId);
		if (roomType == null) {
			resp.sendError(404, "Phòng không tồn tại");
			return;
		}

		LocalDate checkIn = ValidationUtil.parseDate(req.getParameter("checkIn"));
		LocalDate checkOut = ValidationUtil.parseDate(req.getParameter("checkOut"));
		int numRooms = ValidationUtil.parseInt(req.getParameter("numRooms"), 1);
		long nights = 0;

		if (checkIn != null && checkOut != null && checkOut.isAfter(checkIn)) {
			nights = java.time.temporal.ChronoUnit.DAYS.between(checkIn, checkOut);
			// Tính giá effective cho ngày đã chọn
			roomType.setEffectivePrice(roomTypeDAO.getEffectivePrice(roomTypeId, checkIn, checkOut));
		}

		// Ảnh phòng
		req.setAttribute("roomImages", roomTypeImageDAO.findByRoomType(roomTypeId));

		// Review của khách sạn này
		req.setAttribute("reviews", reviewDAO.findByHotel(roomType.getHotelId(), 0, 10));

		// Vật tư / tiện nghi phòng (chỉ lấy AMENITY category trước, nếu không có thì
		// lấy tất cả)
		java.util.List<com.hotelBooking.model.RoomSupply> allSupplies = supplyDAO.findByRoomType(roomTypeId);
		req.setAttribute("roomSupplies", allSupplies);

		req.setAttribute("roomType", roomType);
		req.setAttribute("checkIn", checkIn != null ? checkIn.toString() : "");
		req.setAttribute("checkOut", checkOut != null ? checkOut.toString() : "");
		req.setAttribute("numRooms", numRooms);
		req.setAttribute("nights", nights);

		// Inject nếu có thể (user có thể chưa login)
		HttpSession session = req.getSession(false);
		if (session != null && session.getAttribute("loggedUser") != null) {
			User loggedUser = (User) session.getAttribute("loggedUser");
			injectNotifications(req, loggedUser.getId());
		}

		req.getRequestDispatcher("/views/customer/room-detail.jsp").forward(req, resp);
	}

	// ── TẠO BOOKING MỚI ──────────────────────────────────────

	private void handleCreate(HttpServletRequest req, HttpServletResponse resp) throws IOException, ServletException {
		User loggedUser = getLoggedUser(req);

		String roomTypesParam = req.getParameter("roomTypes");
		if (roomTypesParam == null || roomTypesParam.trim().isEmpty()) {
			int roomTypeId = ValidationUtil.parseInt(req.getParameter("roomTypeId"), 0);
			String quantity = req.getParameter("numRooms");
			if (roomTypeId > 0) {
				roomTypesParam = roomTypeId + ":" + (quantity == null || quantity.trim().isEmpty() ? "1" : quantity);
			}
		}

		List<BookingRequestParser.RoomSelection> selections;
		java.util.Map<Integer, List<Integer>> manualMap;
		try {
			selections = BookingRequestParser.parseRoomTypes(roomTypesParam);
			manualMap = BookingRequestParser.parseSelectedRooms(req.getParameter("selectedRooms"), selections);
		} catch (IllegalArgumentException e) {
			resp.sendError(400, e.getMessage());
			return;
		}

		LocalDate checkIn = ValidationUtil.parseDate(req.getParameter("checkIn"));
		LocalDate checkOut = ValidationUtil.parseDate(req.getParameter("checkOut"));
		int totalGuests = ValidationUtil.parseInt(req.getParameter("numGuests"), 0);
		if (checkIn == null || checkOut == null || !checkOut.isAfter(checkIn)
				|| checkIn.isBefore(LocalDate.now())) {
			resp.sendError(400, "Ngày nhận và trả phòng không hợp lệ.");
			return;
		}
		if (totalGuests < 1) {
			resp.sendError(400, "Số khách phải lớn hơn 0.");
			return;
		}

		String methodStr = req.getParameter("paymentMethod");
		String special = req.getParameter("specialRequest");
		if (methodStr == null || methodStr.trim().isEmpty()) {
			resp.sendError(400, "Vui lòng chọn phương thức thanh toán hợp lệ.");
			return;
		}

		Payment.Method payMethod;
		try {
			payMethod = Payment.Method.valueOf(methodStr.trim());
		} catch (IllegalArgumentException e) {
			resp.sendError(400, "Vui lòng chọn phương thức thanh toán hợp lệ.");
			return;
		}
		if (payMethod != Payment.Method.VNPAY && payMethod != Payment.Method.CASH) {
			resp.sendError(400, "Phương thức thanh toán này hiện chưa được hỗ trợ.");
			return;
		}

		java.util.Map<Integer, Integer> maxGuestsPerRoomType = new java.util.LinkedHashMap<>();
		int hotelId = -1;
		for (BookingRequestParser.RoomSelection selection : selections) {
			RoomType roomType = roomTypeDAO.findById(selection.getRoomTypeId());
			if (roomType == null || !roomType.isActive()) {
				resp.sendError(409, "Một loại phòng trong giỏ không còn hoạt động.");
				return;
			}
			if (hotelId != -1 && hotelId != roomType.getHotelId()) {
				resp.sendError(400, "Các loại phòng trong một lần đặt phải thuộc cùng khách sạn.");
				return;
			}
			hotelId = roomType.getHotelId();
			if (roomType.getMaxGuests() < 1 || !bookingDAO.checkAvailability(roomType.getId(), checkIn, checkOut,
					selection.getQuantity(), -1)) {
				resp.sendError(409, "Phòng không còn đủ số lượng hoặc sức chứa. Vui lòng chọn lại.");
				return;
			}
			List<java.util.Map<String, Object>> availableRooms = roomDAO.findAvailableByRoomTypeAndDates(
					roomType.getId(), checkIn, checkOut);
			if (availableRooms.size() < selection.getQuantity()) {
				resp.sendError(409, "Không còn đủ phòng cụ thể cho số lượng đã chọn. Vui lòng chọn lại.");
				return;
			}
			List<Integer> selectedRoomIds = manualMap.get(roomType.getId());
			if (selectedRoomIds != null) {
				java.util.Set<Integer> availableIds = new java.util.HashSet<>();
				for (java.util.Map<String, Object> room : availableRooms) {
					availableIds.add((Integer) room.get("id"));
				}
				if (!availableIds.containsAll(selectedRoomIds)) {
					resp.sendError(409, "Một hoặc nhiều phòng bạn chọn vừa không còn khả dụng.");
					return;
				}
			}
			maxGuestsPerRoomType.put(roomType.getId(), roomType.getMaxGuests());
		}

		java.util.Map<Integer, Integer> guestsByRoomType;
		try {
			guestsByRoomType = BookingRequestParser.distributeGuests(selections, maxGuestsPerRoomType, totalGuests);
		} catch (IllegalArgumentException e) {
			resp.sendError(400, e.getMessage());
			return;
		}
		if (hotelDAO.findActiveById(hotelId) == null) {
			resp.sendError(409, "Khách sạn không còn nhận đặt phòng.");
			return;
		}

		List<Integer> createdBookingIds = new java.util.ArrayList<>();
		boolean allConfirmed = true;
		String bookingError = null;

		for (BookingRequestParser.RoomSelection selection : selections) {
			int rtId = selection.getRoomTypeId();
			int nr = selection.getQuantity();
			BookingResult result = bookingService.createBooking(loggedUser.getId(), rtId, checkIn, checkOut,
					guestsByRoomType.get(rtId), nr, payMethod, special);

			if (!result.isSuccess()) {
				bookingError = result.getErrorMessage();
				break;
			}

			Booking booking = result.getBooking();
			createdBookingIds.add(booking.getId());
			if (!booking.isConfirmed()) {
				allConfirmed = false;
			}

			// Tự động assign phòng cụ thể cho booking
			List<Integer> selectedRoomIds = manualMap.get(rtId);
			if (selectedRoomIds != null) {
				if (roomDAO.assignSpecificRoomsToBooking(booking.getId(), selectedRoomIds) == null) {
					bookingError = "Phòng bạn chọn vừa được đặt. Đơn chưa được hoàn tất; vui lòng chọn phòng khác.";
					break;
				}
			} else {
				String assignedRooms = roomDAO.assignRoomToBooking(booking.getId(), rtId);
				if (assignedRooms == null) {
					getServletContext().log("Không thể gán phòng cụ thể cho booking #" + booking.getId()
							+ "; yêu cầu đặt phòng vẫn được giữ để khách sạn xếp phòng.");
				}
			}

			com.hotelBooking.model.Hotel hotel = hotelDAO.findById(booking.getHotelId());
			if (hotel != null) {
				String notifTitle = "Đơn đặt phòng mới #" + booking.getId();
				String notifMsg = "Khách hàng " + loggedUser.getFullName() + " đặt phòng tại " + hotel.getName()
						+ ". Check-in: " + checkIn + ", Check-out: " + checkOut + ". Trạng thái: "
						+ (booking.isConfirmed() ? "Đã xác nhận" : "Chờ duyệt") + ".";
				String notifLink = req.getContextPath() + "/owner/bookings/detail?id=" + booking.getId();
				notifDAO.create(hotel.getOwnerId(), notifTitle, notifMsg, notifLink);

				String custNotifTitle = "Đặt phòng đã được tạo #" + booking.getId();
				String custNotifMsg = "Đơn đặt phòng tại " + hotel.getName() + " đã được tạo. Check-in: " + checkIn
						+ ", Check-out: " + checkOut + ".";
				String custNotifLink = req.getContextPath() + "/customer/booking/detail?id=" + booking.getId();
				notifDAO.create(loggedUser.getId(), custNotifTitle, custNotifMsg, custNotifLink);
			}
		}

		if (bookingError != null) {
			for (Integer bookingId : createdBookingIds) {
				if (!bookingDAO.cancelByCustomer(bookingId, loggedUser.getId(),
						"Đặt nhiều loại phòng không hoàn tất")) {
					getServletContext().log(
							"Không thể hủy booking #" + bookingId + " sau khi tạo giỏ nhiều phòng thất bại.");
				}
			}
			resp.sendRedirect(req.getContextPath() + "/hotels?error=" + MessageUtil.encode(bookingError));
			return;
		}

		if (createdBookingIds.isEmpty()) {
			resp.sendRedirect(
					req.getContextPath() + "/hotels?error=" + MessageUtil.encode("Không thể tạo đơn đặt phòng!"));
			return;
		}

		if (payMethod == Payment.Method.VNPAY && createdBookingIds.size() == 1) {
			resp.sendRedirect(req.getContextPath() + "/customer/payment/process?bookingId=" + createdBookingIds.get(0));
			return;
		}

		String msg = "Đặt phòng thành công! "
				+ (allConfirmed ? "Các phòng đã được xác nhận." : "Đang chờ khách sạn xác nhận.");
		if (createdBookingIds.size() > 1) {
			msg += " Mỗi loại phòng là một đơn riêng; bạn có thể xem và thanh toán từng đơn trong lịch sử đặt phòng.";
			resp.sendRedirect(req.getContextPath() + "/customer/booking/history?msg=" + MessageUtil.encode(msg));
		} else {
			resp.sendRedirect(req.getContextPath() + "/customer/booking/detail?id=" + createdBookingIds.get(0) + "&msg="
					+ MessageUtil.encode(msg));
		}
	}

	// ── LỊCH SỬ ĐẶT PHÒNG ────────────────────────────────────

	private void showHistory(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {

		User loggedUser = getLoggedUser(req);
		String statusFilter = req.getParameter("status");
		int page = Math.max(1, ValidationUtil.parseInt(req.getParameter("page"), 1));
		int offset = (page - 1) * PAGE_SIZE;

		List<Booking> bookings = bookingDAO.findByCustomer(loggedUser.getId(), statusFilter, offset, PAGE_SIZE);
		int total = bookingDAO.countByCustomer(loggedUser.getId(), statusFilter);
		int totalPages = (int) Math.ceil((double) total / PAGE_SIZE);

		req.setAttribute("bookings", bookings);
		req.setAttribute("total", total);
		req.setAttribute("totalPages", totalPages);
		req.setAttribute("currentPage", page);
		req.setAttribute("statusFilter", statusFilter);
		req.setAttribute("nowDate", java.time.LocalDate.now()); // dùng để kiểm tra đơn quá hạn
		// Notifications
		req.setAttribute("upcomingCount", bookingDAO.countUpcoming(loggedUser.getId(), 3));
		req.setAttribute("expiredCount", bookingDAO.countExpired(loggedUser.getId()));
		injectNotifications(req, loggedUser.getId());

		req.getRequestDispatcher("/views/customer/booking-history.jsp").forward(req, resp);
	}

	// ── CHI TIẾT 1 BOOKING ───────────────────────────────────

	private void showDetail(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {

		User loggedUser = getLoggedUser(req);
		int bookingId = ValidationUtil.parseInt(req.getParameter("id"), 0);

		if (bookingId <= 0) {
			resp.sendError(400);
			return;
		}

		Booking booking = bookingDAO.findById(bookingId);

		// Kiểm tra booking thuộc về customer này
		if (booking == null || booking.getCustomerId() != loggedUser.getId()) {
			resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Bạn không có quyền xem đơn đặt phòng này.");
			return;
		}

		req.setAttribute("booking", booking);
		req.setAttribute("hasComplaint", complaintDAO.existsByBookingId(bookingId));
		// Lấy số phòng cụ thể đã assign (nếu có)
		req.setAttribute("assignedRoomNumber", roomDAO.getRoomNumberByBooking(bookingId));
		// Kiểm tra có thể check-in (đúng hoặc sau ngày check-in, status CONFIRMED)
		boolean canCheckIn = false;
		if (booking.isConfirmed() && booking.getCheckIn() != null) {
			java.time.LocalDate today = java.time.LocalDate.now();
			canCheckIn = !today.isBefore(booking.getCheckIn()); // today >= checkIn
		}
		req.setAttribute("canCheckIn", canCheckIn);
		// Notifications
		req.setAttribute("upcomingCount", bookingDAO.countUpcoming(loggedUser.getId(), 3));
		req.setAttribute("expiredCount", bookingDAO.countExpired(loggedUser.getId()));
		injectNotifications(req, loggedUser.getId());
		req.getRequestDispatcher("/views/customer/booking-detail.jsp").forward(req, resp);
	}

	// ── HỦY BOOKING ──────────────────────────────────────────

	private void handleCancel(HttpServletRequest req, HttpServletResponse resp) throws IOException {

		User loggedUser = getLoggedUser(req);
		int bookingId = ValidationUtil.parseInt(req.getParameter("bookingId"), 0);
		String reason = req.getParameter("reason");

		if (bookingId <= 0) {
			resp.sendError(400);
			return;
		}

		CancelResult result = bookingService.cancelBooking(bookingId, loggedUser.getId(), reason);

		if (result.isSuccess()) {
			resp.sendRedirect(req.getContextPath() + "/customer/booking/history?msg="
					+ java.net.URLEncoder.encode(result.getMessage(), "UTF-8"));
		} else {
			resp.sendRedirect(req.getContextPath() + "/customer/booking/detail?id=" + bookingId + "&error="
					+ java.net.URLEncoder.encode(result.getMessage(), "UTF-8"));
		}
	}

	// ── CHECK-IN ONLINE ─────────────────────────────

	private void handleCheckIn(HttpServletRequest req, HttpServletResponse resp) throws IOException {
		User loggedUser = getLoggedUser(req);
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

		boolean isNotPaid = b.getPayment() == null || !"PAID".equals(b.getPayment().getStatusStr());
		if (isNotPaid) {
			resp.sendRedirect(
					req.getContextPath() + "/customer/booking/detail?id=" + bookingId + "&error=" + java.net.URLEncoder
							.encode("Vui lòng thanh toán cọc 30% tại quầy lễ tân trước khi Check-in.", "UTF-8"));
			return;
		}

		boolean ok = bookingDAO.checkInByCustomer(bookingId, loggedUser.getId());
		if (ok) {
			// Thông báo cho owner
			Booking bk = bookingDAO.findById(bookingId);
			if (bk != null) {
				// Lấy owner_id từ hotel
				notifDAO.create(
						0, "Khách đã check-in", "Khách " + loggedUser.getFullName() + " đã check-in online cho đơn #"
								+ bookingId + " tại " + bk.getHotelName() + ".",
						req.getContextPath() + "/owner/bookings");
				// Thông báo cho chính customer
				notifDAO.create(loggedUser.getId(), "Check-in thành công!",
						"Bạn đã check-in thành công cho đơn #" + bookingId + " tại " + bk.getHotelName() + ".",
						req.getContextPath() + "/customer/booking/detail?id=" + bookingId);
			}
		}
		String msg = ok ? "Check-in thành công! Chúc bạn lưu trú vui vẻ!"
				: "Không thể check-in. Chỉ được phép vào ngày nhận phòng và khi đơn đã xác nhận.";
		resp.sendRedirect(req.getContextPath() + "/customer/booking/detail?id=" + bookingId + (ok ? "&msg=" : "&error=")
				+ MessageUtil.encode(msg));
	}

	// ── HELPER ───────────────────────────────────────

	private void injectNotifications(HttpServletRequest req, int userId) {
		req.setAttribute("notifications", notifDAO.findByUser(userId, 20));
		req.setAttribute("unreadNotifCount", notifDAO.countUnread(userId));
		// Đánh dấu đã đọc nếu có param readAll
		if ("true".equals(req.getParameter("markRead"))) {
			notifDAO.markAllRead(userId);
		}
	}

	private User getLoggedUser(HttpServletRequest req) {
		HttpSession session = req.getSession(false);
		return (User) session.getAttribute("loggedUser");
		// AuthFilter đã đảm bảo session không null khi vào /customer/*
	}
}
