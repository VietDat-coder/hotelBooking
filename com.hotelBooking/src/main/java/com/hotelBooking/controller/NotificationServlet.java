package com.hotelBooking.controller;

import java.io.IOException;
import java.util.List;
import java.util.Map;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.hotelBooking.dao.NotificationDAO;
import com.hotelBooking.model.User;


@WebServlet(urlPatterns = { "/customer/notifications", "/owner/notifications", "/admin/notifications" })
public class NotificationServlet extends HttpServlet {

	private final NotificationDAO notifDAO = new NotificationDAO();

	// ── GET: hiển thị trang thông báo ─────────────────────────
	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {

		User user = getLoggedUser(req);
		if (user == null) {
			resp.sendRedirect(req.getContextPath() + "/auth/login");
			return;
		}

		int userId = user.getId();
		List<Map<String, Object>> notifications = notifDAO.findByUser(userId, 100);
		int unreadCount = notifDAO.countUnread(userId);

		req.setAttribute("notifications", notifications);
		req.setAttribute("unreadNotifCount", unreadCount);

		String uri = req.getRequestURI();
		String view;
		if (uri.contains("/owner/")) {
			try {
				com.hotelBooking.dao.BookingDAO bDao = new com.hotelBooking.dao.BookingDAO();
				req.setAttribute("upcomingCheckIns", bDao.upcomingCheckInsByOwner(userId, 3));
				req.setAttribute("pendingCount", bDao.countPendingByOwner(userId));
			} catch (Exception ignored) {
			}
			view = "/views/owner/notifications.jsp";
		} else if (uri.contains("/admin/")) {
			try {
				com.hotelBooking.dao.HotelDAO hDao = new com.hotelBooking.dao.HotelDAO();
				com.hotelBooking.dao.ComplaintDAO cDao = new com.hotelBooking.dao.ComplaintDAO();
				req.setAttribute("adminPendingHotels", hDao.countSearch(0, null, null, 0, 0, null, "PENDING_APPROVAL"));
				req.setAttribute("adminPendingComplaints", cDao.countAll("PENDING"));
			} catch (Exception ignored) {
			}
			view = "/views/admin/notifications.jsp";
		} else {
			view = "/views/customer/notifications.jsp";
		}

		req.getRequestDispatcher(view).forward(req, resp);
	}

	// ── POST: đánh dấu tất cả đã đọc ─────────────────────────
	@Override
	protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {

		User user = getLoggedUser(req);
		if (user == null) {
			resp.sendRedirect(req.getContextPath() + "/auth/login");
			return;
		}

		String action = req.getParameter("action");
		if ("markAll".equals(action)) {
			notifDAO.markAllRead(user.getId());
		}

		// Redirect lại trang thông báo tương ứng
		resp.sendRedirect(req.getRequestURI());
	}

	// ── Helper ────────────────────────────────────────────────
	private User getLoggedUser(HttpServletRequest req) {
		HttpSession session = req.getSession(false);
		if (session == null) {
			return null;
		}
		Object u = session.getAttribute("loggedUser");
		return (u instanceof User) ? (User) u : null;
	}
}
