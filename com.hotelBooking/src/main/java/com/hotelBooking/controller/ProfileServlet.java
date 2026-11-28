package com.hotelBooking.controller;

import java.io.IOException;
import java.util.List;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.hotelBooking.dao.BookingDAO;
import com.hotelBooking.dao.ReviewDAO;
import com.hotelBooking.dao.UserDAO;
import com.hotelBooking.model.Booking;
import com.hotelBooking.model.Review;
import com.hotelBooking.model.User;
import com.hotelBooking.util.MessageUtil;
import com.hotelBooking.util.ValidationUtil;

/**
 * ProfileServlet – quản lý trang hồ sơ cá nhân của customer.
 *
 * Routes: GET /customer/profile → hiển thị hồ sơ POST /customer/profile/update
 * → cập nhật thông tin cơ bản
 */
@WebServlet(name = "ProfileServlet", urlPatterns = { "/customer/profile", "/customer/profile/update" })
public class ProfileServlet extends HttpServlet {

	private final UserDAO userDAO = new UserDAO();
	private final BookingDAO bookingDAO = new BookingDAO();
	private final ReviewDAO reviewDAO = new ReviewDAO();

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		showProfile(req, resp);
	}

	@Override
	protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		handleUpdate(req, resp);
	}

	// ── HIỂN THỊ HỒ SƠ ───────────────────────────────────────

	private void showProfile(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {

		User user = getUser(req);

		// Lấy lịch sử booking gần nhất (5 booking)
		List<Booking> recentBookings = bookingDAO.findByCustomer(user.getId(), null, 0, 5);

		// Lấy review gần nhất (3 review)
		List<Review> recentReviews = reviewDAO.findByCustomer(user.getId(), 0, 3);

		// Thống kê
		int totalBookings = bookingDAO.countByCustomer(user.getId(), null);
		int completedCount = bookingDAO.countByCustomer(user.getId(), "COMPLETED");

		req.setAttribute("profileUser", user);
		req.setAttribute("recentBookings", recentBookings);
		req.setAttribute("recentReviews", recentReviews);
		req.setAttribute("totalBookings", totalBookings);
		req.setAttribute("completedCount", completedCount);

		req.getRequestDispatcher("/views/customer/profile.jsp").forward(req, resp);
	}

	// ── CẬP NHẬT THÔNG TIN ───────────────────────────────────

	private void handleUpdate(HttpServletRequest req, HttpServletResponse resp) throws IOException, ServletException {

		User user = getUser(req);
		String fullName = req.getParameter("fullName");
		String phone = req.getParameter("phone");

		// Validate
		if (!ValidationUtil.isValidLength(fullName, 150) || fullName == null || fullName.trim().isEmpty()) {
			req.setAttribute("error", "Họ tên không hợp lệ (tối đa 150 ký tự).");
			showProfile(req, resp);
			return;
		}
		if (phone != null && !phone.isEmpty() && !ValidationUtil.isValidPhone(phone)) {
			req.setAttribute("error", "Số điện thoại không hợp lệ.");
			showProfile(req, resp);
			return;
		}

		boolean ok = userDAO.updateProfile(user.getId(), fullName, phone);

		if (ok) {
			// Cập nhật session để navbar hiển thị tên mới ngay
			user.setFullName(fullName.trim());
			user.setPhone(phone);
			req.getSession(false).setAttribute("loggedUser", user);

			resp.sendRedirect(req.getContextPath() + "/customer/profile?msg="
					+ MessageUtil.encode("Cập nhật thông tin thành công!"));
		} else {
			resp.sendRedirect(req.getContextPath() + "/customer/profile?error="
					+ MessageUtil.encode("Cập nhật thất bại. Vui lòng thử lại."));
		}
	}

	private User getUser(HttpServletRequest req) {
		HttpSession session = req.getSession(false);
		return (User) session.getAttribute("loggedUser");
	}
}
