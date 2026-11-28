package com.hotelBooking.controller;

import java.io.IOException;
import java.util.List;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.hotelBooking.dao.BookingDAO;
import com.hotelBooking.dao.ComplaintDAO;
import com.hotelBooking.dao.NotificationDAO;
import com.hotelBooking.model.Booking;
import com.hotelBooking.model.Complaint;
import com.hotelBooking.model.User;
import com.hotelBooking.util.MessageUtil;
import com.hotelBooking.util.ValidationUtil;

/**
 * ComplaintServlet – customer gửi và theo dõi khiếu nại.
 *
 * Routes: GET /customer/complaints → danh sách khiếu nại của customer GET
 * /customer/complaints/submit → form gửi khiếu nại POST
 * /customer/complaints/submit → xử lý gửi
 */
@WebServlet(name = "ComplaintServlet", urlPatterns = { "/customer/complaints", "/customer/complaints/submit" })
public class ComplaintServlet extends HttpServlet {

	private final ComplaintDAO complaintDAO = new ComplaintDAO();
	private final BookingDAO bookingDAO = new BookingDAO();
	private final NotificationDAO notifDAO = new NotificationDAO();

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {

		String uri = req.getRequestURI();

		if (uri.contains("/submit")) {
			showSubmitForm(req, resp);
		} else {
			showList(req, resp);
		}
	}

	@Override
	protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		handleSubmit(req, resp);
	}

	// ── DANH SÁCH KHIẾU NẠI CỦA CUSTOMER ────────────────────

	private void showList(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		User customer = getCustomer(req);
		List<Complaint> complaints = complaintDAO.findByCustomer(customer.getId(), 0, 20);
		req.setAttribute("complaints", complaints);
		req.getRequestDispatcher("/views/customer/complaint-list.jsp").forward(req, resp);
	}

	// ── FORM GỬI KHIẾU NẠI ───────────────────────────────────

	private void showSubmitForm(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		User customer = getCustomer(req);
		int bookingId = ValidationUtil.parseInt(req.getParameter("bookingId"), 0);

		if (bookingId <= 0) {
			resp.sendRedirect(req.getContextPath() + "/customer/booking/history?error="
					+ MessageUtil.encode("Chọn đơn đặt phòng cần khiếu nại"));
			return;
		}

		Booking booking = bookingDAO.findById(bookingId);

		// Kiểm tra: booking phải thuộc về customer này
		if (booking == null || booking.getCustomerId() != customer.getId()) {
			resp.sendError(403);
			return;
		}

		// Đã có khiếu nại cho booking này rồi
		if (complaintDAO.existsByBookingId(bookingId)) {
			resp.sendRedirect(req.getContextPath() + "/customer/booking/detail?id=" + bookingId + "&error="
					+ MessageUtil.encode("Đơn này đã gửi khiếu nại, không thể gửi thêm!"));
			return;
		}

		req.setAttribute("booking", booking);
		req.getRequestDispatcher("/views/customer/complaint-submit.jsp").forward(req, resp);
	}

	// ── XỬ LÝ GỬI KHIẾU NẠI ─────────────────────────────────

	private void handleSubmit(HttpServletRequest req, HttpServletResponse resp) throws IOException, ServletException {

		User customer = getCustomer(req);
		int bookingId = ValidationUtil.parseInt(req.getParameter("bookingId"), 0);
		String title = req.getParameter("title");
		String content = req.getParameter("content");

		// Validate input
		if (bookingId <= 0 || !ValidationUtil.isValidLength(title, 255) || !ValidationUtil.notBlank(content)) {
			req.setAttribute("error", "Vui lòng điền đầy đủ thông tin khiếu nại.");
			showSubmitForm(req, resp);
			return;
		}

		Booking booking = bookingDAO.findById(bookingId);
		if (booking == null || booking.getCustomerId() != customer.getId()) {
			resp.sendError(403);
			return;
		}

		if (complaintDAO.existsByBookingId(bookingId)) {
			resp.sendRedirect(req.getContextPath() + "/customer/booking/detail?id=" + bookingId + "&error="
					+ MessageUtil.encode("Đơn này đã có khiếu nại"));
			return;
		}

		// Tạo complaint
		Complaint complaint = new Complaint();
		complaint.setCustomerId(customer.getId());
		complaint.setBookingId(bookingId);
		complaint.setHotelId(booking.getHotelId());
		complaint.setTitle(title.trim());
		complaint.setContent(content.trim());

		int newId = complaintDAO.insert(complaint);

		if (newId == -1) {
			req.setAttribute("error", "Gửi khiếu nại thất bại. Vui lòng thử lại.");
			req.setAttribute("booking", booking);
			req.getRequestDispatcher("/views/customer/complaint-submit.jsp").forward(req, resp);
			return;
		}

		// Gửi thông báo đến tất cả Admin
		notifDAO.notifyAllAdmins("Khiếu nại mới từ khách hàng",
				customer.getFullName() + " gửi khiếu nại: \"" + title + "\"",
				req.getContextPath() + "/admin/complaints/detail?id=" + newId);

		resp.sendRedirect(req.getContextPath() + "/customer/complaints?msg="
				+ MessageUtil.encode("Đã gửi khiếu nại thành công admin sẽ sớm xử lý"));
	}

	private User getCustomer(HttpServletRequest req) {
		return (User) req.getSession(false).getAttribute("loggedUser");
	}
}
