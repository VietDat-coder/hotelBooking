package com.hotelBooking.controller;

import java.io.IOException;
import java.util.logging.Logger;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.hotelBooking.dao.BookingDAO;
import com.hotelBooking.dao.NotificationDAO;
import com.hotelBooking.dao.PaymentDAO;
import com.hotelBooking.model.Booking;
import com.hotelBooking.model.Payment;
import com.hotelBooking.model.User;
import com.hotelBooking.util.MessageUtil;
import com.hotelBooking.util.VNPayUtil;
import com.hotelBooking.util.ValidationUtil;

/**
 * PaymentServlet – Tích hợp thanh toán thật qua cổng VNPay Sandbox.
 *
 * Routes: GET /customer/payment/process?bookingId=X → Trang xác nhận thanh toán
 * POST /customer/payment/vnpay-create → Tạo link VNPay & redirect GET
 * /customer/payment/vnpay-return → VNPay callback xử lý kết quả
 */
@WebServlet(name = "PaymentServlet", urlPatterns = { "/customer/payment/process", "/customer/payment/vnpay-create",
		"/customer/payment/vnpay-return" })
public class PaymentServlet extends HttpServlet {

	private static final Logger LOG = Logger.getLogger(PaymentServlet.class.getName());

	private final BookingDAO bookingDAO = new BookingDAO();
	private final PaymentDAO paymentDAO = new PaymentDAO();
	private final NotificationDAO notifDAO = new NotificationDAO();

	// ── DISPATCH GET ──────────────────────────────────────────

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {

		String uri = req.getRequestURI();

		if (uri.contains("/vnpay-return")) {
			handleVnpayReturn(req, resp);
		} else {
			showPaymentPage(req, resp);
		}
	}

	// ── DISPATCH POST ─────────────────────────────────────────

	@Override
	protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {

		String uri = req.getRequestURI();

		if (uri.contains("/vnpay-create")) {
			handleVnpayCreate(req, resp);
		} else {
			resp.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED);
		}
	}

	// ── 1. TRANG XÁC NHẬN THANH TOÁN ────────────────────────

	private void showPaymentPage(HttpServletRequest req, HttpServletResponse resp)
			throws ServletException, IOException {

		User user = getUser(req);
		int bookingId = ValidationUtil.parseInt(req.getParameter("bookingId"), 0);

		if (bookingId <= 0) {
			resp.sendError(400);
			return;
		}

		Booking booking = bookingDAO.findById(bookingId);

		// Bảo mật: chỉ customer sở hữu booking mới được thanh toán
		if (booking == null || booking.getCustomerId() != user.getId()) {
			resp.sendError(403);
			return;
		}

		// Chỉ cho phép thanh toán booking CONFIRMED
		if (booking.getStatus() != Booking.Status.CONFIRMED && booking.getStatus() != Booking.Status.CHECKED_IN) {
			resp.sendRedirect(req.getContextPath() + "/customer/booking/detail?id=" + bookingId + "&error="
					+ MessageUtil.encode("Vui lòng chờ khách sạn xác nhận đơn trước khi thanh toán."));
			return;
		}

		Payment payment = paymentDAO.findByBookingId(bookingId);

		// Đã thanh toán rồi
		if (payment != null && payment.getStatus() == Payment.Status.PAID) {
			resp.sendRedirect(req.getContextPath() + "/customer/booking/detail?id=" + bookingId + "&msg="
					+ MessageUtil.encode("Đơn này đã được thanh toán thành công."));
			return;
		}

		// Tính toán số tiền cần thanh toán (hỗ trợ Đặt cọc 30%)
		boolean isDeposit = booking.getSpecialRequest() != null
				&& booking.getSpecialRequest().startsWith("[ĐẶT CỌC 30%]");
		long amountToPay = calculateAmountToPay(booking, isDeposit);

		req.setAttribute("booking", booking);
		req.setAttribute("payment", payment);
		req.setAttribute("amountToPay", amountToPay);
		req.setAttribute("isDeposit", isDeposit);
		req.getRequestDispatcher("/views/customer/payment-process.jsp").forward(req, resp);
	}

	// ── 2. TẠO LINK VNPAY → REDIRECT ────────────────────────

	private void handleVnpayCreate(HttpServletRequest req, HttpServletResponse resp) throws IOException {

		User user = getUser(req);
		int bookingId = ValidationUtil.parseInt(req.getParameter("bookingId"), 0);

		if (bookingId <= 0) {
			resp.sendError(400);
			return;
		}

		Booking booking = bookingDAO.findById(bookingId);
		if (booking == null || booking.getCustomerId() != user.getId()) {
			resp.sendError(403);
			return;
		}

		// Kiểm tra chưa thanh toán
		Payment existing = paymentDAO.findByBookingId(bookingId);
		if (existing != null && existing.getStatus() == Payment.Status.PAID) {
			resp.sendRedirect(req.getContextPath() + "/customer/booking/detail?id=" + bookingId + "&msg="
					+ MessageUtil.encode("Đơn này đã được thanh toán."));
			return;
		}

		// Chỉ cho phép thanh toán booking CONFIRMED
		if (booking.getStatus() != Booking.Status.CONFIRMED && booking.getStatus() != Booking.Status.CHECKED_IN) {
			resp.sendRedirect(req.getContextPath() + "/customer/booking/detail?id=" + bookingId + "&error="
					+ MessageUtil.encode("Vui lòng chờ khách sạn xác nhận đơn trước khi thanh toán."));
			return;
		}

		try {
			boolean isDeposit = booking.getSpecialRequest() != null
					&& booking.getSpecialRequest().startsWith("[ĐẶT CỌC 30%]");
			long amountVnd = calculateAmountToPay(booking, isDeposit);

			String orderInfo = (isDeposit ? "Thanh toan dat coc " : "Thanh toan dat phong ") + "#" + bookingId + " tai "
					+ booking.getHotelName().replaceAll("[^a-zA-Z0-9 ]", ""); // VNPay chỉ chấp nhận ASCII
			String ipAddr = VNPayUtil.getClientIp(req);

			VNPayUtil.PaymentRequest paymentRequest = VNPayUtil.createPaymentRequest(bookingId, amountVnd, orderInfo,
					ipAddr, VNPayUtil.getConfiguredReturnUrl(req));
			if (!paymentDAO.prepareVnpay(bookingId, java.math.BigDecimal.valueOf(amountVnd),
					paymentRequest.getTransactionReference())) {
				resp.sendRedirect(req.getContextPath() + "/customer/booking/detail?id=" + bookingId + "&error="
						+ MessageUtil.encode("Không thể khởi tạo giao dịch thanh toán."));
				return;
			}

			resp.sendRedirect(paymentRequest.getUrl());

		} catch (Exception e) {
			LOG.severe("VNPay build URL error: " + e.getMessage());
			resp.sendRedirect(req.getContextPath() + "/customer/payment/process?bookingId=" + bookingId + "&error="
					+ MessageUtil.encode("Không thể kết nối cổng thanh toán. Vui lòng thử lại."));
		}
	}

	// ── 3. XỬ LÝ CALLBACK TỪ VNPAY ───────────────────────────

	private void handleVnpayReturn(HttpServletRequest req, HttpServletResponse resp) throws IOException {

		// Xác thực chữ ký HMAC-SHA512
		boolean validSignature = VNPayUtil.verifyReturnSignature(req.getParameterMap());

		String responseCode = VNPayUtil.getResponseCode(req.getParameterMap());
		String transactionNo = VNPayUtil.getTransactionNo(req.getParameterMap());
		String txnRef = VNPayUtil.getTxnRef(req.getParameterMap());
		int bookingId = VNPayUtil.extractBookingId(txnRef);
		java.math.BigDecimal callbackAmount = null;
		try {
			callbackAmount = VNPayUtil.parseScaledAmount(req.getParameter("vnp_Amount"));
		} catch (IllegalArgumentException e) {
			callbackAmount = null;
		}

		LOG.info("[VNPay Return] bookingId=" + bookingId + " responseCode=" + responseCode + " transactionNo="
				+ transactionNo + " validSig=" + validSignature);

		// Nếu chữ ký không hợp lệ → từ chối (có thể bị giả mạo)
		if (!validSignature || callbackAmount == null) {
			resp.sendRedirect(req.getContextPath() + "/customer/booking/history?error="
					+ MessageUtil.encode("Phản hồi thanh toán không hợp lệ!"));
			return;
		}

		if (bookingId <= 0) {
			resp.sendRedirect(req.getContextPath() + "/customer/booking/history");
			return;
		}

		// Mã 00 = thành công
		if ("00".equals(responseCode)) {
			boolean paid = paymentDAO.markVnpayAsPaid(bookingId, txnRef, transactionNo, callbackAmount);
			if (paid) {
				Booking paidBooking = bookingDAO.findById(bookingId);
				if (paidBooking != null) {
					notifDAO.create(paidBooking.getCustomerId(), "💳 Thanh toán thành công!",
							"Đơn đặt phòng #" + bookingId + " tại " + paidBooking.getHotelName()
									+ " đã được thanh toán qua VNPay. Mã GD: " + transactionNo,
							req.getContextPath() + "/customer/booking/detail?id=" + bookingId);
				}

				resp.sendRedirect(req.getContextPath() + "/customer/booking/detail?id=" + bookingId + "&msg="
						+ MessageUtil.encode("Thanh toán thành công! Mã giao dịch VNPay: " + transactionNo));
			} else {
				resp.sendRedirect(req.getContextPath() + "/customer/booking/detail?id=" + bookingId + "&error="
						+ MessageUtil.encode("Thanh toán thành công nhưng cập nhật trạng thái thất bại. "
								+ "Liên hệ hỗ trợ với mã GD: " + transactionNo));
			}
		} else {
			// Thanh toán thất bại / bị hủy
			paymentDAO.markVnpayAsFailed(bookingId, txnRef, callbackAmount);

			String reason = getVnpayErrorMessage(responseCode);
			resp.sendRedirect(req.getContextPath() + "/customer/payment/process?bookingId=" + bookingId + "&error="
					+ MessageUtil.encode("Thanh toán thất bại: " + reason));
		}
	}

	// ── HELPER: Mô tả lỗi từ mã responseCode ─────────────────

	private String getVnpayErrorMessage(String code) {
		if (code == null) {
			return "Lỗi không xác định";
		}
		switch (code) {
		case "07":
			return "Trừ tiền thành công nhưng giao dịch bị nghi ngờ";
		case "09":
			return "Thẻ/Tài khoản chưa đăng ký dịch vụ Internet Banking";
		case "10":
			return "Xác thực thông tin thẻ/tài khoản không đúng quá 3 lần";
		case "11":
			return "Hết hạn chờ thanh toán";
		case "12":
			return "Thẻ/Tài khoản bị khóa";
		case "13":
			return "Sai mật khẩu OTP";
		case "24":
			return "Khách hàng hủy giao dịch";
		case "51":
			return "Tài khoản không đủ số dư";
		case "65":
			return "Vượt hạn mức giao dịch trong ngày";
		case "75":
			return "Ngân hàng thanh toán đang bảo trì";
		case "79":
			return "Nhập sai mật khẩu thanh toán quá số lần cho phép";
		default:
			return "Mã lỗi: " + code;
		}
	}

	private long calculateAmountToPay(Booking booking, boolean deposit) {
		java.math.BigDecimal amount = booking.getTotalPrice();
		if (deposit) {
			amount = amount.multiply(new java.math.BigDecimal("0.30"));
		}
		return VNPayUtil.toGatewayAmount(amount);
	}

	private User getUser(HttpServletRequest req) {
		javax.servlet.http.HttpSession session = req.getSession(false);
		if (session == null) {
			return null;
		}
		return (User) session.getAttribute("loggedUser");
	}
}
