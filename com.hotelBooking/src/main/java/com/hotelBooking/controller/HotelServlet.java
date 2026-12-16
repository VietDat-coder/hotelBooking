package com.hotelBooking.controller;

import java.io.IOException;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.hotelBooking.dao.AreaDAO;
import com.hotelBooking.dao.HotelDAO;
import com.hotelBooking.dao.HotelImageDAO;
import com.hotelBooking.dao.ReviewDAO;
import com.hotelBooking.dao.RoomTypeDAO;
import com.hotelBooking.dao.UserDAO;
import com.hotelBooking.model.Area;
import com.hotelBooking.model.Hotel;
import com.hotelBooking.model.Review;
import com.hotelBooking.model.RoomType;
import com.hotelBooking.model.User;
import com.hotelBooking.util.ValidationUtil;

@WebServlet(name = "HotelServlet", urlPatterns = { "/home", "/hotels", "/hotels/detail", "/hotels/rooms" })
public class HotelServlet extends HttpServlet {

	private static final int PAGE_SIZE = 8;
	private static final int REVIEW_SIZE = 5;

	static int parseFilterInteger(String value, int defaultValue) {
		if (!ValidationUtil.notBlank(value)) {
			return defaultValue;
		}
		try {
			return Integer.parseInt(value.trim());
		} catch (NumberFormatException e) {
			throw new IllegalArgumentException("Invalid filter integer", e);
		}
	}

	static BigDecimal parseFilterPrice(String value) {
		if (!ValidationUtil.notBlank(value)) {
			return null;
		}

		BigDecimal price = new BigDecimal(value.trim());
		if (price.signum() < 0) {
			throw new IllegalArgumentException("Filter price cannot be negative");
		}
		return price;
	}

	static boolean isValidPriceRange(BigDecimal minPrice, BigDecimal maxPrice) {
		return minPrice == null || maxPrice == null || maxPrice.signum() == 0
				|| minPrice.compareTo(maxPrice) <= 0;
	}

	static boolean isAllowedThreshold(int value) {
		return value >= 0 && value <= 5;
	}

	static boolean isAllowedRatingThreshold(int value) {
		return value == 0 || value == 2 || value == 3 || value == 4 || value == 5;
	}

	static boolean isAllowedSortOption(String value) {
		return !ValidationUtil.notBlank(value) || "price_asc".equals(value) || "price_desc".equals(value)
				|| "rating".equals(value);
	}

	static String validateStayDates(String checkInValue, String checkOutValue, LocalDate today) {
		boolean hasCheckIn = ValidationUtil.notBlank(checkInValue);
		boolean hasCheckOut = ValidationUtil.notBlank(checkOutValue);
		if (hasCheckIn != hasCheckOut) {
			return "Vui lòng chọn cả ngày nhận phòng và ngày trả phòng.";
		}
		if (!hasCheckIn) {
			return null;
		}

		LocalDate checkIn = ValidationUtil.parseDate(checkInValue);
		LocalDate checkOut = ValidationUtil.parseDate(checkOutValue);
		if (checkIn == null || checkOut == null) {
			return "Ngày nhận phòng hoặc ngày trả phòng không hợp lệ.";
		}
		if (checkIn.isBefore(today)) {
			return "Ngày nhận phòng không được ở trong quá khứ.";
		}
		if (!checkOut.isAfter(checkIn)) {
			return "Ngày trả phòng phải sau ngày nhận phòng.";
		}
		return null;
	}

	private final HotelDAO hotelDAO = new HotelDAO();
	private final RoomTypeDAO roomTypeDAO = new RoomTypeDAO();
	private final AreaDAO areaDAO = new AreaDAO();
	private final ReviewDAO reviewDAO = new ReviewDAO();
	private final HotelImageDAO hotelImageDAO = new HotelImageDAO();
	private final UserDAO userDAO = new UserDAO();

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {

		String uri = req.getRequestURI();

		if (uri.endsWith("/home")) {
			showHome(req, resp);
		} else if (uri.endsWith("/detail")) {
			showDetail(req, resp);
		} else if (uri.endsWith("/rooms")) {
			getAvailableRooms(req, resp);
		} else {
			showList(req, resp);
		}
	}

	private void showHome(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		LocalDate checkIn = LocalDate.now();
		LocalDate checkOut = checkIn.plusDays(1);

		List<Hotel> favoriteHotels = hotelDAO.findMostFavorite(4);
		int totalHotelsCount = hotelDAO.countSearch(0, null, null, 0, 0, null);

		req.setAttribute("areas", areaDAO.findAll());
		req.setAttribute("hotelTypes", hotelDAO.findHotelTypes());
		req.setAttribute("favoriteHotels", favoriteHotels);
		req.setAttribute("totalHotelsCount", totalHotelsCount);
		req.setAttribute("checkIn", checkIn.toString());
		req.setAttribute("checkOut", checkOut.toString());

		req.getRequestDispatcher("/views/customer/home.jsp").forward(req, resp);
	}

	// ── DANH SÁCH KHÁCH SẠN ──────────────────────────────────

	private void showList(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {

		String areaIdValue = req.getParameter("areaId");
		String hotelTypeIdValue = req.getParameter("hotelTypeId");
		int areaId = 0;
		int hotelTypeId = 0;
		int minRating = 0;
		int minStars = 0;
		boolean validFilters = true;
		String errorMessage = req.getParameter("error");
		try {
			areaId = parseFilterInteger(areaIdValue, 0);
			hotelTypeId = parseFilterInteger(hotelTypeIdValue, 0);
			minRating = parseFilterInteger(req.getParameter("minRating"), 0);
			minStars = parseFilterInteger(req.getParameter("minStars"), 0);
		} catch (IllegalArgumentException e) {
			validFilters = false;
			errorMessage = "Một hoặc nhiều lựa chọn bộ lọc không hợp lệ.";
		}
		if (validFilters && (areaId < 0 || hotelTypeId < 0 || !isAllowedRatingThreshold(minRating)
				|| !isAllowedThreshold(minStars))) {
			validFilters = false;
			errorMessage = "Một hoặc nhiều lựa chọn bộ lọc không hợp lệ.";
		}
		List<Area> areas = areaDAO.findAll();
		List<Map<String, Object>> hotelTypes = hotelDAO.findHotelTypes();
		final int requestedAreaId = areaId;
		final int requestedHotelTypeId = hotelTypeId;
		if (validFilters && areaId > 0
				&& areas.stream().noneMatch(area -> area.getId() == requestedAreaId)) {
			validFilters = false;
			errorMessage = "Khu vực đã chọn không tồn tại.";
		}
		if (validFilters && hotelTypeId > 0 && hotelTypes.stream().noneMatch(type ->
				type.get("id") instanceof Number
						&& ((Number) type.get("id")).intValue() == requestedHotelTypeId)) {
			validFilters = false;
			errorMessage = "Kiểu lưu trú đã chọn không hợp lệ.";
		}

		String minPriceStr = req.getParameter("minPrice");
		String maxPriceStr = req.getParameter("maxPrice");
		BigDecimal minPrice = null, maxPrice = null;
		try {
			minPrice = parseFilterPrice(minPriceStr);
			maxPrice = parseFilterPrice(maxPriceStr);
		} catch (IllegalArgumentException e) {
			validFilters = false;
			errorMessage = "Vui lòng nhập mức giá hợp lệ, không âm.";
		}
		if (validFilters && !isValidPriceRange(minPrice, maxPrice)) {
			validFilters = false;
			errorMessage = "Giá tối thiểu không được lớn hơn giá tối đa.";
		}

		String keyword = req.getParameter("keyword");
		String sortBy = req.getParameter("sortBy");
		if (validFilters && !isAllowedSortOption(sortBy)) {
			validFilters = false;
			errorMessage = "Kiểu sắp xếp không hợp lệ.";
		}
		int page = Math.max(1, ValidationUtil.parseInt(req.getParameter("page"), 1));
		int offset = (page - 1) * PAGE_SIZE;

		String checkInValue = req.getParameter("checkIn");
		String checkOutValue = req.getParameter("checkOut");
		LocalDate checkIn = ValidationUtil.parseDate(checkInValue);
		LocalDate checkOut = ValidationUtil.parseDate(checkOutValue);
		String stayDateError = validateStayDates(checkInValue, checkOutValue, LocalDate.now());
		if (validFilters && stayDateError != null) {
			validFilters = false;
			errorMessage = stayDateError;
		}

		// ── Query ─────────────────────────────────────────────
		List<Hotel> hotels = validFilters
				? hotelDAO.search(areaId, hotelTypeId, minPrice, maxPrice, minRating, minStars, keyword, sortBy,
						offset, PAGE_SIZE)
				: new ArrayList<>();
		int totalCount = validFilters
				? hotelDAO.countSearch(areaId, hotelTypeId, minPrice, maxPrice, minRating, minStars, keyword)
				: 0;
		int totalPages = (int) Math.ceil((double) totalCount / PAGE_SIZE);

		List<Integer> hotelIds = new ArrayList<>();
		for (Hotel h : hotels) {
			hotelIds.add(h.getId());
		}
		Map<Integer, List<String>> hotelAmenitiesMap = hotelIds.isEmpty()
				? java.util.Collections.emptyMap()
				: hotelDAO.findAmenitiesByHotelIds(hotelIds);
		List<Hotel> favoriteHotels = hotelDAO.findMostFavorite(4);

		req.setAttribute("hotels", hotels);
		req.setAttribute("hotelAmenitiesMap", hotelAmenitiesMap);
		req.setAttribute("favoriteHotels", favoriteHotels);
		req.setAttribute("areas", areas);
		req.setAttribute("hotelTypes", hotelTypes);
		req.setAttribute("totalCount", totalCount);
		req.setAttribute("totalPages", totalPages);
		req.setAttribute("currentPage", page);

		// Truyền lại các filter để JSP giữ state form tìm kiếm
		req.setAttribute("selectedAreaId", areaId);
		req.setAttribute("selectedHotelTypeId", hotelTypeId);
		req.setAttribute("minPrice", minPriceStr);
		req.setAttribute("maxPrice", maxPriceStr);
		req.setAttribute("minPriceValue", minPrice);
		req.setAttribute("maxPriceValue", maxPrice);
		req.setAttribute("minRating", minRating);
		req.setAttribute("minStars", minStars);
		req.setAttribute("keyword", keyword);
		req.setAttribute("sortBy", sortBy);

		// Truyền ngày đã chọn (dạng String để dùng thẳng trong input value và query
		// string)
		req.setAttribute("checkIn", checkIn != null ? checkIn.toString() : "");
		req.setAttribute("checkOut", checkOut != null ? checkOut.toString() : "");
		req.setAttribute("errorMessage", errorMessage);

		req.getRequestDispatcher("/views/customer/hotel-list.jsp").forward(req, resp);
	}

	// ── CHI TIẾT KHÁCH SẠN ───────────────────────────────────

	private void showDetail(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {

		int hotelId = ValidationUtil.parseInt(req.getParameter("id"), 0);
		if (hotelId <= 0) {
			resp.sendError(HttpServletResponse.SC_NOT_FOUND, "Khách sạn không tồn tại.");
			return;
		}

		Hotel hotel = hotelDAO.findActiveById(hotelId);
		if (hotel == null) {
			resp.sendError(HttpServletResponse.SC_NOT_FOUND, "Khách sạn không tồn tại.");
			return;
		}

		LocalDate checkIn = ValidationUtil.parseDate(req.getParameter("checkIn"));
		LocalDate checkOut = ValidationUtil.parseDate(req.getParameter("checkOut"));

		// Mặc định: hôm nay và ngày mai nếu chưa chọn
		if (checkIn == null) {
			checkIn = LocalDate.now();
		}
		if (checkOut == null) {
			checkOut = checkIn.plusDays(1);
		}

		// Validate ngày trước khi dùng
		if (!checkOut.isAfter(checkIn)) {
			checkOut = checkIn.plusDays(1);
		}

		// Lấy danh sách phòng với giá thực tế cho khoảng ngày này
		List<RoomType> roomTypes = roomTypeDAO.findByHotel(hotelId, checkIn, checkOut);

		// Load reviews
		List<Review> reviews = reviewDAO.findByHotel(hotelId, 0, REVIEW_SIZE);
		int totalReviews = reviewDAO.countByHotel(hotelId);

		// Load danh sách ảnh thực từ DB (primary đứng đầu)
		java.util.List<Map<String, Object>> hotelImages = hotelImageDAO.findByHotel(hotelId);

		// Load owner info (tên, sđt, email)
		User hotelOwner = userDAO.findById(hotel.getOwnerId());

		List<String> amenities = hotelDAO.findAmenitiesByHotelId(hotelId);

		// Truyền vào JSP
		req.setAttribute("hotel", hotel);
		req.setAttribute("amenities", amenities);
		req.setAttribute("roomTypes", roomTypes);
		req.setAttribute("hotelImages", hotelImages);
		req.setAttribute("checkIn", checkIn.toString());
		req.setAttribute("checkOut", checkOut.toString());
		req.setAttribute("nights", java.time.temporal.ChronoUnit.DAYS.between(checkIn, checkOut));
		req.setAttribute("reviews", reviews);
		req.setAttribute("totalReviews", totalReviews);
		req.setAttribute("hotelOwner", hotelOwner);

		req.getRequestDispatcher("/views/customer/hotel-detail.jsp").forward(req, resp);
	}

	// ── LẤY DANH SÁCH PHÒNG TRỐNG (AJAX) ─────────────────────────
	private void getAvailableRooms(HttpServletRequest req, HttpServletResponse resp) throws IOException {
		int roomTypeId = ValidationUtil.parseInt(req.getParameter("roomTypeId"), 0);

		// Lấy checkIn/checkOut từ request để lọc phòng theo ngày thực tế
		// (tránh hiển thị phòng đã có booking trong khoảng ngày đó)
		LocalDate checkIn  = ValidationUtil.parseDate(req.getParameter("checkIn"));
		LocalDate checkOut = ValidationUtil.parseDate(req.getParameter("checkOut"));
		if (checkIn == null) {
			checkIn  = LocalDate.now();
		}
		if (checkOut == null) {
			checkOut = checkIn.plusDays(1);
		}
		if (!checkOut.isAfter(checkIn)) {
			checkOut = checkIn.plusDays(1);
		}

		RoomTypeDAO rtDAO = new RoomTypeDAO();
		com.hotelBooking.model.RoomType roomType = rtDAO.findById(roomTypeId);
		int available = 0;
		if (roomType != null) {
			com.hotelBooking.dao.BookingDAO bookingDAO = new com.hotelBooking.dao.BookingDAO();
			available = bookingDAO.checkAvailability(roomTypeId, checkIn, checkOut, 1, -1)
					? roomType.getAvailableRooms() : 0;
		}

		resp.setContentType("application/json");
		resp.setCharacterEncoding("UTF-8");
		resp.getWriter().write("{\"available\":" + available + "}");
	}
}
