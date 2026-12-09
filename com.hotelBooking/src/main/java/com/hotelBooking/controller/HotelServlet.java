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
import com.hotelBooking.model.Hotel;
import com.hotelBooking.model.Review;
import com.hotelBooking.model.RoomType;
import com.hotelBooking.model.User;
import com.hotelBooking.util.ValidationUtil;

@WebServlet(name = "HotelServlet", urlPatterns = { "/home", "/hotels", "/hotels/detail", "/hotels/rooms" })
public class HotelServlet extends HttpServlet {

	private static final int PAGE_SIZE = 8;
	private static final int REVIEW_SIZE = 5;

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
		req.setAttribute("favoriteHotels", favoriteHotels);
		req.setAttribute("totalHotelsCount", totalHotelsCount);
		req.setAttribute("checkIn", checkIn.toString());
		req.setAttribute("checkOut", checkOut.toString());

		req.getRequestDispatcher("/views/customer/home.jsp").forward(req, resp);
	}

	// ── DANH SÁCH KHÁCH SẠN ──────────────────────────────────

	private void showList(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {

		int areaId = ValidationUtil.parseInt(req.getParameter("areaId"), 0);

		String minPriceStr = req.getParameter("minPrice");
		String maxPriceStr = req.getParameter("maxPrice");
		BigDecimal minPrice = null, maxPrice = null;
		try {
			if (ValidationUtil.notBlank(minPriceStr)) {
				minPrice = new BigDecimal(minPriceStr.trim());
			}
			if (ValidationUtil.notBlank(maxPriceStr)) {
				maxPrice = new BigDecimal(maxPriceStr.trim());
			}
		} catch (NumberFormatException ignored) {
		}

		int minRating = ValidationUtil.parseInt(req.getParameter("minRating"), 0);
		int minStars = ValidationUtil.parseInt(req.getParameter("minStars"), 0);
		String keyword = req.getParameter("keyword");
		String sortBy = req.getParameter("sortBy");
		int page = Math.max(1, ValidationUtil.parseInt(req.getParameter("page"), 1));
		int offset = (page - 1) * PAGE_SIZE;

		LocalDate checkIn = ValidationUtil.parseDate(req.getParameter("checkIn"));
		LocalDate checkOut = ValidationUtil.parseDate(req.getParameter("checkOut"));

		if (checkIn != null && checkOut != null && !checkOut.isAfter(checkIn)) {
			checkOut = null;
		}

		// ── Query ─────────────────────────────────────────────
		List<Hotel> hotels = hotelDAO.search(areaId, minPrice, maxPrice, minRating, minStars, keyword, sortBy, offset,
				PAGE_SIZE);

		int totalCount = hotelDAO.countSearch(areaId, minPrice, maxPrice, minRating, minStars, keyword);
		int totalPages = (int) Math.ceil((double) totalCount / PAGE_SIZE);

		List<Integer> hotelIds = new ArrayList<>();
		for (Hotel h : hotels) {
			hotelIds.add(h.getId());
		}
		Map<Integer, List<String>> hotelAmenitiesMap = hotelDAO.findAmenitiesByHotelIds(hotelIds);
		List<Hotel> favoriteHotels = hotelDAO.findMostFavorite(4);

		req.setAttribute("hotels", hotels);
		req.setAttribute("hotelAmenitiesMap", hotelAmenitiesMap);
		req.setAttribute("favoriteHotels", favoriteHotels);
		req.setAttribute("areas", areaDAO.findAll());
		req.setAttribute("totalCount", totalCount);
		req.setAttribute("totalPages", totalPages);
		req.setAttribute("currentPage", page);

		// Truyền lại các filter để JSP giữ state form tìm kiếm
		req.setAttribute("selectedAreaId", areaId);
		req.setAttribute("minPrice", minPriceStr);
		req.setAttribute("maxPrice", maxPriceStr);
		req.setAttribute("minRating", minRating);
		req.setAttribute("minStars", minStars);
		req.setAttribute("keyword", keyword);
		req.setAttribute("sortBy", sortBy);

		// Truyền ngày đã chọn (dạng String để dùng thẳng trong input value và query
		// string)
		req.setAttribute("checkIn", checkIn != null ? checkIn.toString() : "");
		req.setAttribute("checkOut", checkOut != null ? checkOut.toString() : "");
		req.setAttribute("errorMessage", req.getParameter("error"));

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

		com.hotelBooking.dao.RoomDAO rDAO = new com.hotelBooking.dao.RoomDAO();
		// Dùng query có JOIN bookings để loại trừ phòng đã đặt trong khoảng ngày
		List<Map<String, Object>> rooms = rDAO.findAvailableByRoomTypeAndDates(roomTypeId, checkIn, checkOut);

		resp.setContentType("application/json");
		resp.setCharacterEncoding("UTF-8");

		StringBuilder json = new StringBuilder("[");
		for (int i = 0; i < rooms.size(); i++) {
			Map<String, Object> r = rooms.get(i);
			json.append("{");
			json.append("\"id\":").append(r.get("id")).append(",");
			json.append("\"roomNumber\":\"").append(r.get("roomNumber")).append("\",");
			json.append("\"floor\":").append(r.get("floor"));
			json.append("}");
			if (i < rooms.size() - 1) {
				json.append(",");
			}
		}
		json.append("]");

		resp.getWriter().write(json.toString());
	}
}
