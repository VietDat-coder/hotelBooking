package com.hotelBooking.controller;

import java.io.IOException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.hotelBooking.dao.BookingDAO;
import com.hotelBooking.dao.ReviewDAO;
import com.hotelBooking.model.Booking;
import com.hotelBooking.model.Review;
import com.hotelBooking.model.User;
import com.hotelBooking.util.MessageUtil;
import com.hotelBooking.util.ValidationUtil;

/**
 * ReviewServlet – customer viết đánh giá sau khi lưu trú.
 *
 * Routes: GET /customer/review/write → hiện form viết review POST
 * /customer/review/write → lưu review vào DB
 *
 * Điều kiện tiên quyết (kiểm tra trong cả GET và POST): 1. booking.customer_id
 * == loggedUser.id (đúng chủ) 2. booking.status == COMPLETED (đã lưu trú xong)
 * 3. Chưa có review cho booking này (UNIQUE constraint)
 */
@WebServlet(name = "ReviewServlet", urlPatterns = { "/customer/review/write" })
public class ReviewServlet extends HttpServlet {

	private final BookingDAO bookingDAO = new BookingDAO();
	private final ReviewDAO reviewDAO = new ReviewDAO();

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {

		User customer = getUser(req);
		int bookingId = ValidationUtil.parseInt(req.getParameter("bookingId"), 0);

		if (bookingId <= 0) {
			resp.sendRedirect(req.getContextPath() + "/customer/booking/history");
			return;
		}

		Booking booking = bookingDAO.findById(bookingId);

		// Kiểm tra quyền và điều kiện
		if (booking == null || booking.getCustomerId() != customer.getId()) {
			resp.sendError(HttpServletResponse.SC_FORBIDDEN);
			return;
		}
		// Ngăn owner tự đánh giá đơn mình đặt thay khách
		String specialReq = booking.getSpecialRequest();
		if (specialReq != null && specialReq.startsWith("[Đặt bởi Owner")) {
			resp.sendRedirect(req.getContextPath() + "/customer/booking/detail?id=" + bookingId + "&error="
					+ MessageUtil.encode("Đơn này do chủ khách sạn đặt trực tiếp, không thể đánh giá"));
			return;
		}
		if (!booking.isCompleted()) {
			resp.sendRedirect(req.getContextPath() + "/customer/booking/detail?id=" + bookingId + "&error="
					+ MessageUtil.encode("Chỉ có thể đánh giá sau khi lưu trú hoàn tất"));
			return;
		}
		if (reviewDAO.existsByBookingId(bookingId)) {
			resp.sendRedirect(req.getContextPath() + "/customer/booking/detail?id=" + bookingId + "&error="
					+ MessageUtil.encode("Bạn đã đánh giá cho phòng này rồi"));
			return;
		}

		req.setAttribute("booking", booking);
		req.getRequestDispatcher("/views/customer/review-write.jsp").forward(req, resp);
	}

	@Override
	protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {

		User customer = getUser(req);
		int bookingId = ValidationUtil.parseInt(req.getParameter("bookingId"), 0);
		int rating = ValidationUtil.parseInt(req.getParameter("rating"), 0);
		String comment = req.getParameter("comment");

		// Validate
		if (bookingId <= 0 || rating < 1 || rating > 5) {
			resp.sendRedirect(req.getContextPath() + "/customer/review/write?bookingId=" + bookingId + "&error="
					+ MessageUtil.encode("Vui lòng chọn số sao từ 1 đến 5"));
			return;
		}

		Booking booking = bookingDAO.findById(bookingId);
		if (booking == null || booking.getCustomerId() != customer.getId()) {
			resp.sendError(HttpServletResponse.SC_FORBIDDEN);
			return;
		}
		// Ngăn owner tự đánh giá đơn mình đặt thay khách
		String specialReq2 = booking.getSpecialRequest();
		if (specialReq2 != null && specialReq2.startsWith("[Đặt bởi Owner")) {
			resp.sendRedirect(req.getContextPath() + "/customer/booking/detail?id=" + bookingId + "&error="
					+ MessageUtil.encode("Đơn này do chủ khách sạn đặt trực tiếp, không thể đánh giá"));
			return;
		}
		if (!booking.isCompleted() || reviewDAO.existsByBookingId(bookingId)) {
			resp.sendRedirect(req.getContextPath() + "/customer/booking/detail?id=" + bookingId + "&error="
					+ MessageUtil.encode("Không thể gửi đánh giá"));
			return;
		}

		// Tạo review – trigger trg_review_after_insert sẽ cập nhật avg_rating trên
		// hotels
		Review review = new Review();
		review.setBookingId(bookingId);
		review.setCustomerId(customer.getId());
		review.setHotelId(booking.getHotelId());
		review.setRating(rating);
		review.setComment(ValidationUtil.notBlank(comment) ? comment.trim() : null);

		int newId = reviewDAO.insert(review);

		if (newId > 0) {
			resp.sendRedirect(req.getContextPath() + "/customer/booking/detail?id=" + bookingId + "&msg="
					+ MessageUtil.encode("Cảm ơn bạn đã gửi đánh giá!"));
		} else {
			resp.sendRedirect(req.getContextPath() + "/customer/review/write?bookingId=" + bookingId + "&error="
					+ MessageUtil.encode("Đã có lỗi xảy ra, vui lòng thử lại"));
		}
	}

	private User getUser(HttpServletRequest req) {
		return (User) req.getSession(false).getAttribute("loggedUser");
	}
}
