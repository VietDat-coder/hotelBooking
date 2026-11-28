package com.hotelBooking.controller;

import java.io.IOException;
import java.math.BigDecimal;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.hotelBooking.dao.AdminRevenueDAO;
import com.hotelBooking.dao.AreaDAO;
import com.hotelBooking.dao.BookingDAO;
import com.hotelBooking.dao.ComplaintDAO;
import com.hotelBooking.dao.HotelDAO;
import com.hotelBooking.dao.NotificationDAO;
import com.hotelBooking.dao.PaymentDAO;
import com.hotelBooking.dao.ReviewDAO;
import com.hotelBooking.dao.UserDAO;
import com.hotelBooking.model.Booking;
import com.hotelBooking.model.Complaint;
import com.hotelBooking.model.Hotel;
import com.hotelBooking.model.User;
import com.hotelBooking.util.MessageUtil;
import com.hotelBooking.util.ValidationUtil;

/**
 * AdminServlet – toàn bộ chức năng Admin.
 *
 * Routes: GET /admin/dashboard → tổng quan hệ thống GET /admin/hotels → danh
 * sách hotel, filter status POST /admin/hotels/approve → duyệt hotel
 * (PENDING_APPROVAL → ACTIVE) POST /admin/hotels/suspend → tạm ngưng hotel GET
 * /admin/users → danh sách user, tìm kiếm POST /admin/users/status → khóa / mở
 * tài khoản GET /admin/complaints → danh sách khiếu nại GET
 * /admin/complaints/detail → chi tiết khiếu nại POST /admin/complaints/update →
 * xử lý khiếu nại (RESOLVED / REJECTED) GET /admin/areas → quản lý khu vực du
 * lịch POST /admin/areas/add → thêm khu vực
 */
@WebServlet(name = "AdminServlet", urlPatterns = { "/admin/dashboard", "/admin/hotels", "/admin/hotels/approve",
		"/admin/hotels/suspend", "/admin/hotels/detail", "/admin/users", "/admin/users/status", "/admin/users/detail",
		"/admin/users/add", "/admin/bookings", "/admin/bookings/export", "/admin/complaints",
		"/admin/complaints/detail", "/admin/complaints/update", "/admin/areas", "/admin/areas/add", "/admin/analytics",
		"/admin/revenue", "/admin/notifications/markread" })
public class AdminServlet extends HttpServlet {

	private static final int PAGE_SIZE = 15;

	private final HotelDAO hotelDAO = new HotelDAO();
	private final UserDAO userDAO = new UserDAO();
	private final BookingDAO bookingDAO = new BookingDAO();
	private final ComplaintDAO complaintDAO = new ComplaintDAO();
	private final PaymentDAO paymentDAO = new PaymentDAO();
	private final ReviewDAO reviewDAO = new ReviewDAO();
	private final AreaDAO areaDAO = new AreaDAO();
	private final NotificationDAO notifDAO = new NotificationDAO();
	private final AdminRevenueDAO adminRevenueDAO = new AdminRevenueDAO();

	// ── DISPATCH ─────────────────────────────────────────────
	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		String uri = req.getRequestURI();

		if (uri.contains("/dashboard")) {
			showDashboard(req, resp);
		} else if (uri.contains("/analytics")) {
			showAnalytics(req, resp);
		} else if (uri.contains("/revenue")) {
			showRevenue(req, resp);
		} else if (uri.contains("/hotels/detail")) {
			showHotelDetail(req, resp);
		} else if (uri.contains("/hotels")) {
			showHotels(req, resp);
		} else if (uri.contains("/users/detail")) {
			showUserDetail(req, resp);
		} else if (uri.contains("/users")) {
			showUsers(req, resp);
		} else if (uri.contains("/bookings/export")) {
			exportBookingsCsv(req, resp);
		} else if (uri.contains("/bookings")) {
			showBookings(req, resp);
		} else if (uri.contains("/complaints/detail")) {
			showComplaintDetail(req, resp);
		} else if (uri.contains("/complaints")) {
			showComplaints(req, resp);
		} else if (uri.contains("/areas")) {
			showAreas(req, resp);
		} else {
			resp.sendError(404);
		}
	}

	@Override
	protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		String uri = req.getRequestURI();

		if (uri.contains("/hotels/approve")) {
			handleHotelApprove(req, resp);
		} else if (uri.contains("/hotels/suspend")) {
			handleHotelSuspend(req, resp);
		} else if (uri.contains("/users/add")) {
			handleUserAdd(req, resp);
		} else if (uri.contains("/users/status")) {
			handleUserStatus(req, resp);
		} else if (uri.contains("/complaints/update")) {
			handleComplaintUpdate(req, resp);
		} else if (uri.contains("/areas/add")) {
			handleAreaAdd(req, resp);
		} else if (uri.contains("/notifications/markread")) {
			handleMarkReadNotif(req, resp);
		} else {
			resp.sendError(404);
		}
	}

	// ── DASHBOARD ─────────────────────────────────────────────

	private void showDashboard(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {

		// Thống kê tổng hợp
		Map<String, Object> stats = new HashMap<>();
		stats.put("totalUsers", userDAO.countAll(null, null, null));
		stats.put("totalHotels", hotelDAO.countSearch(0, null, null, 0, 0, null, null));
		stats.put("activeHotels", hotelDAO.countSearch(0, null, null, 0, 0, null, "ACTIVE"));
		stats.put("pendingHotels", hotelDAO.countSearch(0, null, null, 0, 0, null, "PENDING_APPROVAL"));
		stats.put("pendingComplaints", complaintDAO.countAll("PENDING"));
		stats.put("totalComplaints", complaintDAO.countAll(null));
		stats.put("totalBookings", bookingDAO.countAllAdmin(null, null, null, null));
		stats.put("pendingBookings", bookingDAO.countAllAdmin("PENDING", null, null, null));
		stats.put("totalRevenue", bookingDAO.totalRevenue());

		// Danh sách chờ xử lý (tối đa 5)
		List<Hotel> pendingHotels = findHotelsForAdmin("PENDING_APPROVAL", null, 0, 5);
		List<Complaint> pendingComplaints = complaintDAO.findAll("PENDING", 0, 5);

		// Booking mới nhất (tối đa 6)
		List<Booking> recentBookings = bookingDAO.findAllAdmin(null, null, null, null, 0, 6);

		// User mới nhất (tối đa 5)
		List<User> recentUsers = userDAO.findAll(null, null, null, 0, 5);

		req.setAttribute("stats", stats);
		req.setAttribute("pendingHotels", pendingHotels);
		req.setAttribute("pendingComplaints", pendingComplaints);
		req.setAttribute("recentBookings", recentBookings);
		req.setAttribute("recentUsers", recentUsers);
		injectAdminNotif(req, getAdmin(req).getId());
		req.getRequestDispatcher("/views/admin/dashboard.jsp").forward(req, resp);
	}

	// ── QUẢN LÝ KHÁCH SẠN ────────────────────────────────────

	private void showHotels(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		String status = req.getParameter("status"); // null = tất cả
		String keyword = req.getParameter("keyword");
		int page = Math.max(1, ValidationUtil.parseInt(req.getParameter("page"), 1));
		int offset = (page - 1) * PAGE_SIZE;

		// Dùng HotelDAO.search với status filter
		// search() có WHERE h.status = 'ACTIVE' – với admin cần query riêng
		List<Hotel> hotels = findHotelsForAdmin(status, keyword, offset, PAGE_SIZE);
		int total = countHotelsForAdmin(status, keyword);
		int totalPages = (int) Math.ceil((double) total / PAGE_SIZE);

		req.setAttribute("hotels", hotels);
		req.setAttribute("totalPages", totalPages);
		req.setAttribute("currentPage", page);
		req.setAttribute("statusFilter", status);
		req.setAttribute("keyword", keyword);
		injectAdminNotif(req, getAdmin(req).getId());
		req.getRequestDispatcher("/views/admin/hotel-list.jsp").forward(req, resp);
	}

	/**
	 * Duyệt khách sạn: PENDING_APPROVAL → ACTIVE. Gửi thông báo cho owner ngay sau
	 * khi duyệt.
	 */
	private void handleHotelApprove(HttpServletRequest req, HttpServletResponse resp) throws IOException {
		int hotelId = ValidationUtil.parseInt(req.getParameter("hotelId"), 0);
		Hotel hotel = hotelDAO.findById(hotelId);
		if (hotel == null) {
			resp.sendError(404);
			return;
		}

		String fromStatus = hotel.getStatus() != null ? hotel.getStatus().name() : "";
		boolean ok = hotelDAO.updateStatus(hotelId, Hotel.Status.ACTIVE);
		if (ok) {
			String label = "SUSPENDED".equals(fromStatus) ? "Đã kích hoạt lại khách sạn" : "Đã duyệt khách sạn";
			notifDAO.create(hotel.getOwnerId(),
					"SUSPENDED".equals(fromStatus) ? "Khách sạn đã được kích hoạt lại" : "Khách sạn đã được duyệt",
					"Khách sạn \"" + hotel.getName() + "\" đã được phê duyệt và hiện trên hệ thống.",
					req.getContextPath() + "/owner/hotels");
			resp.sendRedirect(req.getContextPath() + "/admin/hotels?msg=" + MessageUtil.encode(label));
		} else {
			resp.sendRedirect(req.getContextPath() + "/admin/hotels?error=" + MessageUtil.encode("Thao tác thất bại"));
		}
	}

	/** Tạm ngưng khách sạn vi phạm */
	private void handleHotelSuspend(HttpServletRequest req, HttpServletResponse resp) throws IOException {
		int hotelId = ValidationUtil.parseInt(req.getParameter("hotelId"), 0);
		Hotel hotel = hotelDAO.findById(hotelId);
		if (hotel == null) {
			resp.sendError(404);
			return;
		}

		boolean ok = hotelDAO.updateStatus(hotelId, Hotel.Status.SUSPENDED);
		if (ok) {
			notifDAO.create(hotel.getOwnerId(), "Khách sạn bị tạm ngưng",
					"Khách sạn \"" + hotel.getName() + "\" đã bị tạm ngưng. Liên hệ admin để biết thêm.", null);
		}

		resp.sendRedirect(req.getContextPath() + "/admin/hotels?msg="
				+ MessageUtil.encode(ok ? "Đã tạm ngưng khách sạn" : "Thao tác thất bại"));
	}

	// ── QUẢN LÝ USER ─────────────────────────────────────────

	private void showUsers(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		String role = req.getParameter("role");
		String status = req.getParameter("status");
		String keyword = req.getParameter("keyword");
		int page = Math.max(1, ValidationUtil.parseInt(req.getParameter("page"), 1));
		int offset = (page - 1) * PAGE_SIZE;

		List<User> users = userDAO.findAll(role, status, keyword, offset, PAGE_SIZE);
		int total = userDAO.countAll(role, status, keyword);
		int totalPages = (int) Math.ceil((double) total / PAGE_SIZE);

		req.setAttribute("users", users);
		req.setAttribute("totalPages", totalPages);
		req.setAttribute("currentPage", page);
		req.setAttribute("roleFilter", role);
		req.setAttribute("statusFilter", status);
		req.setAttribute("keyword", keyword);
		injectAdminNotif(req, getAdmin(req).getId());
		req.getRequestDispatcher("/views/admin/user-list.jsp").forward(req, resp);
	}

	/** Thay đổi status user: ACTIVE / INACTIVE / BANNED */
	private void handleUserStatus(HttpServletRequest req, HttpServletResponse resp) throws IOException {
		int userId = ValidationUtil.parseInt(req.getParameter("userId"), 0);
		String statusStr = req.getParameter("status");

		User.Status newStatus;
		try {
			newStatus = User.Status.valueOf(statusStr);
		} catch (Exception e) {
			resp.sendError(400, "Status không hợp lệ");
			return;
		}

		// Không cho Admin tự khóa chính mình
		User admin = getAdmin(req);
		if (admin.getId() == userId) {
			resp.sendRedirect(req.getContextPath() + "/admin/users?error="
					+ MessageUtil.encode("Không thể thay đổi trạng thái của chính mình"));
			return;
		}

		userDAO.updateStatus(userId, newStatus);

		// Gửi email cảnh báo tài khoản
		if (newStatus == User.Status.BANNED) {
			notifDAO.create(userId, "🚨 Cảnh báo: Tài khoản bị khóa",
					"Tài khoản của bạn đã bị khóa do vi phạm chính sách của chúng tôi. Vui lòng liên hệ bộ phận hỗ trợ để biết thêm chi tiết.",
					null);
		} else if (newStatus == User.Status.ACTIVE) {
			notifDAO.create(userId, "✅ Tài khoản đã được kích hoạt",
					"Tài khoản của bạn đã được kích hoạt và có thể sử dụng bình thường.", null);
		}

		resp.sendRedirect(
				req.getContextPath() + "/admin/users?msg=" + MessageUtil.encode("Đã cập nhật trạng thái user"));
	}

	// ── XỬ LÝ KHIẾU NẠI ─────────────────────────────────────

	private void showComplaints(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		String status = req.getParameter("status");
		int page = Math.max(1, ValidationUtil.parseInt(req.getParameter("page"), 1));
		int offset = (page - 1) * PAGE_SIZE;

		List<Complaint> complaints = complaintDAO.findAll(status, offset, PAGE_SIZE);
		int total = complaintDAO.countAll(status);
		int totalPages = (int) Math.ceil((double) total / PAGE_SIZE);

		req.setAttribute("complaints", complaints);
		req.setAttribute("totalPages", totalPages);
		req.setAttribute("currentPage", page);
		req.setAttribute("statusFilter", status);
		injectAdminNotif(req, getAdmin(req).getId());
		req.getRequestDispatcher("/views/admin/complaint-list.jsp").forward(req, resp);
	}

	private void showComplaintDetail(HttpServletRequest req, HttpServletResponse resp)
			throws ServletException, IOException {
		int id = ValidationUtil.parseInt(req.getParameter("id"), 0);
		Complaint complaint = complaintDAO.findById(id);
		if (complaint == null) {
			resp.sendError(404);
			return;
		}

		// Thông tin booking liên quan
		Booking booking = bookingDAO.findById(complaint.getBookingId());

		req.setAttribute("complaint", complaint);
		req.setAttribute("booking", booking);
		injectAdminNotif(req, getAdmin(req).getId());
		req.getRequestDispatcher("/views/admin/complaint-detail.jsp").forward(req, resp);
	}

	/**
	 * Admin xử lý khiếu nại: RESOLVED hoặc REJECTED.
	 *
	 * Nếu RESOLVED và refundAmount > 0: 1. Update complaint status + ghi log (trong
	 * ComplaintDAO.updateStatus() – transaction) 2. Update payment: refund 3. Gửi
	 * thông báo cho customer
	 */
	private void handleComplaintUpdate(HttpServletRequest req, HttpServletResponse resp) throws IOException {
		User admin = getAdmin(req);
		int complaintId = ValidationUtil.parseInt(req.getParameter("complaintId"), 0);
		String statusStr = req.getParameter("status"); // RESOLVED | REJECTED | INVESTIGATING
		String adminNote = req.getParameter("adminNote");
		String refundStr = req.getParameter("refundAmount");

		Complaint.Status newStatus;
		try {
			newStatus = Complaint.Status.valueOf(statusStr);
		} catch (Exception e) {
			resp.sendError(400, "Status không hợp lệ");
			return;
		}

		BigDecimal refundAmount = BigDecimal.ZERO;
		try {
			if (ValidationUtil.notBlank(refundStr)) {
				refundAmount = new BigDecimal(refundStr.replace(",", ""));
			}
		} catch (NumberFormatException ignored) {
		}

		// Cập nhật complaint (kèm ghi log – trong transaction)
		boolean ok = complaintDAO.updateStatus(complaintId, admin.getId(), newStatus, adminNote, refundAmount);

		if (!ok) {
			resp.sendRedirect(req.getContextPath() + "/admin/complaints/detail?id=" + complaintId + "&error="
					+ MessageUtil.encode("Cập nhật khiếu nại thất bại"));
			return;
		}

		// Xử lý hoàn tiền nếu RESOLVED và có refundAmount
		Complaint complaint = complaintDAO.findById(complaintId);
		if (newStatus == Complaint.Status.RESOLVED && refundAmount.compareTo(BigDecimal.ZERO) > 0) {
			paymentDAO.refund(complaint.getBookingId(), refundAmount,
					"Hoàn tiền theo quyết định khiếu nại #" + complaintId);
		}

		// Gửi thông báo cho customer
		String notifTitle = newStatus == Complaint.Status.RESOLVED ? "Khiếu nại đã được giải quyết"
				: "Khiếu nại đã bị từ chối";
		String notifMessage = "Khiếu nại \"" + complaint.getTitle() + "\" đã được Admin xử lý.";
		if (newStatus == Complaint.Status.RESOLVED && refundAmount.compareTo(BigDecimal.ZERO) > 0) {
			notifMessage += " Số tiền hoàn: " + refundAmount + " đồng.";
		}

		notifDAO.create(complaint.getCustomerId(), notifTitle, notifMessage,
				req.getContextPath() + "/customer/booking/detail?id=" + complaint.getBookingId());

		resp.sendRedirect(req.getContextPath() + "/admin/complaints/detail?id=" + complaintId + "&msg="
				+ MessageUtil.encode("Đã xử lý khiếu nại"));
	}

	// ── QUẢN LÝ KHU VỰC ──────────────────────────────────────

	private void showAreas(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		req.setAttribute("areas", areaDAO.findAll());
		injectAdminNotif(req, getAdmin(req).getId());
		req.getRequestDispatcher("/views/admin/area-list.jsp").forward(req, resp);
	}

	private void handleAreaAdd(HttpServletRequest req, HttpServletResponse resp) throws IOException {
		String name = req.getParameter("name");
		String slug = req.getParameter("slug");
		String province = req.getParameter("province");

		if (!ValidationUtil.notBlank(name) || !ValidationUtil.notBlank(slug)) {
			resp.sendRedirect(req.getContextPath() + "/admin/areas?error="
					+ MessageUtil.encode("Tên và slug không được để trống"));
			return;
		}

		// Slug chỉ chứa chữ thường, số, dấu gạch ngang
		slug = slug.trim().toLowerCase().replaceAll("[^a-z0-9-]", "-");

		int newId = areaDAO.insert(name.trim(), slug, province);
		resp.sendRedirect(req.getContextPath() + "/admin/areas?msg="
				+ MessageUtil.encode(newId > 0 ? "Thêm khu vực thành công" : "Thêm khu vực thất bại"));
	}

	// ── HELPERS ───────────────────────────────────────────────

	private User getAdmin(HttpServletRequest req) {
		return (User) req.getSession(false).getAttribute("loggedUser");
	}

	/** Inject notifications + sidebar badge counts vào mọi trang admin */
	private void injectAdminNotif(HttpServletRequest req, int adminId) {
		req.setAttribute("notifications", notifDAO.findByUser(adminId, 20));
		req.setAttribute("unreadNotifCount", notifDAO.countUnread(adminId));
		// Sidebar badge: số khách sạn chờ duyệt và khiếu nại chờ xử lý
		req.setAttribute("adminPendingHotels", hotelDAO.countSearch(0, null, null, 0, 0, null, "PENDING_APPROVAL"));
		req.setAttribute("adminPendingComplaints", complaintDAO.countAll("PENDING"));
	}

	/** Admin đánh dấu đã đọc notification */
	private void handleMarkReadNotif(HttpServletRequest req, HttpServletResponse resp) throws IOException {
		User admin = getAdmin(req);
		String idStr = req.getParameter("id");
		if ("all".equals(idStr)) {
			notifDAO.markAllRead(admin.getId());
		} else {
			int id = ValidationUtil.parseInt(idStr, 0);
			if (id > 0) {
				notifDAO.markRead(id, admin.getId());
			}
		}
		String back = req.getParameter("back");
		resp.sendRedirect(back != null && !back.isEmpty() ? back : req.getContextPath() + "/admin/dashboard");
	}

	/** Thêm user mới (Admin) */
	private void handleUserAdd(HttpServletRequest req, HttpServletResponse resp) throws IOException {
		String fullName = req.getParameter("fullName");
		String email = req.getParameter("email");
		String password = req.getParameter("password");
		String phone = req.getParameter("phone");
		String roleStr = req.getParameter("role");

		if (!ValidationUtil.notBlank(fullName) || !ValidationUtil.notBlank(email)
				|| !ValidationUtil.notBlank(password)) {
			resp.sendRedirect(req.getContextPath() + "/admin/users?error="
					+ MessageUtil.encode("Tên, email và mật khẩu không được để trống"));
			return;
		}
		if (userDAO.emailExists(email.trim().toLowerCase())) {
			resp.sendRedirect(
					req.getContextPath() + "/admin/users?error=" + MessageUtil.encode("Email đã được sử dụng"));
			return;
		}
		User.Role role;
		try {
			role = User.Role.valueOf(roleStr);
		} catch (Exception e) {
			role = User.Role.CUSTOMER;
		}

		User newUser = new User(fullName.trim(), email.trim().toLowerCase(), password, phone, role);
		int newId = userDAO.register(newUser);
		resp.sendRedirect(req.getContextPath() + "/admin/users?msg="
				+ MessageUtil.encode(newId > 0 ? "Thêm người dùng thành công" : "Thêm thất bại, vui lòng thử lại"));
	}

	/** Xem chi tiết 1 khách sạn (admin) */
	private void showHotelDetail(HttpServletRequest req, HttpServletResponse resp)
			throws ServletException, IOException {
		int hotelId = ValidationUtil.parseInt(req.getParameter("id"), 0);
		Hotel hotel = hotelDAO.findById(hotelId);
		if (hotel == null) {
			resp.sendError(404);
			return;
		}
		// Load owner info
		User owner = userDAO.findById(hotel.getOwnerId());
		req.setAttribute("hotel", hotel);
		req.setAttribute("hotelOwner", owner);
		injectAdminNotif(req, getAdmin(req).getId());
		req.getRequestDispatcher("/views/admin/hotel-detail.jsp").forward(req, resp);
	}

	/**
	 * Query hotel cho Admin: không lọc status=ACTIVE như HotelDAO.search(). Admin
	 * cần thấy tất cả status kể cả PENDING_APPROVAL và SUSPENDED.
	 */
	private List<Hotel> findHotelsForAdmin(String status, String keyword, int offset, int limit) {
		// Dùng HotelDAO.findByOwner pattern nhưng không lọc owner
		// Tái dùng SELECT_FULL từ HotelDAO thông qua một query thẳng
		StringBuilder sql = new StringBuilder("SELECT h.id, h.owner_id, h.area_id, h.name, h.description, h.address, "
				+ "       h.latitude, h.longitude, h.star_rating, h.avg_rating, h.review_count, "
				+ "       h.status, h.auto_accept, h.check_in_time, h.check_out_time, "
				+ "       h.cancel_policy, h.created_at, h.updated_at, "
				+ "       a.name AS area_name, u.full_name AS owner_name, "
				+ "       (SELECT image_url FROM hotel_images "
				+ "        WHERE hotel_id = h.id AND is_primary = 1 LIMIT 1) AS primary_image " + "FROM hotels h "
				+ "JOIN areas a ON h.area_id = a.id " + "JOIN users u ON h.owner_id = u.id WHERE 1=1 ");
		java.util.List<Object> params = new java.util.ArrayList<>();

		if (status != null && !status.isEmpty()) {
			sql.append("AND h.status=? ");
			params.add(status);
		}
		if (keyword != null && !keyword.trim().isEmpty()) {
			sql.append("AND (h.name LIKE ? OR h.address LIKE ?) ");
			params.add("%" + keyword.trim() + "%");
			params.add("%" + keyword.trim() + "%");
		}
		sql.append("ORDER BY h.created_at DESC LIMIT ? OFFSET ?");
		params.add(limit);
		params.add(offset);

		java.util.List<Hotel> list = new java.util.ArrayList<>();
		try (java.sql.Connection conn = com.hotelBooking.util.DBConnection.getConnection();
				java.sql.PreparedStatement ps = conn.prepareStatement(sql.toString())) {

			for (int i = 0; i < params.size(); i++) {
				ps.setObject(i + 1, params.get(i));
			}
			try (java.sql.ResultSet rs = ps.executeQuery()) {
				while (rs.next()) {
					Hotel h = new Hotel();
					h.setId(rs.getInt("id"));
					h.setOwnerId(rs.getInt("owner_id"));
					h.setAreaId(rs.getInt("area_id"));
					h.setName(rs.getString("name"));
					h.setAddress(rs.getString("address"));
					h.setStarRating(rs.getInt("star_rating"));
					h.setAvgRating(rs.getBigDecimal("avg_rating"));
					h.setStatus(Hotel.Status.valueOf(rs.getString("status")));
					h.setAutoAccept(rs.getBoolean("auto_accept"));
					h.setAreaName(rs.getString("area_name"));
					h.setOwnerName(rs.getString("owner_name"));
					h.setPrimaryImage(rs.getString("primary_image"));
					java.sql.Timestamp ts = rs.getTimestamp("created_at");
					if (ts != null) {
						h.setCreatedAt(ts.toLocalDateTime());
					}
					list.add(h);
				}
			}
		} catch (java.sql.SQLException e) {
			java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE,
					"findHotelsForAdmin() thất bại", e);
		}
		return list;
	}

	private int countHotelsForAdmin(String status, String keyword) {
		StringBuilder sql = new StringBuilder("SELECT COUNT(*) FROM hotels h WHERE 1=1 ");
		java.util.List<Object> params = new java.util.ArrayList<>();
		if (status != null && !status.isEmpty()) {
			sql.append("AND h.status=? ");
			params.add(status);
		}
		if (keyword != null && !keyword.trim().isEmpty()) {
			sql.append("AND (h.name LIKE ? OR h.address LIKE ?) ");
			params.add("%" + keyword.trim() + "%");
			params.add("%" + keyword.trim() + "%");
		}
		try (java.sql.Connection conn = com.hotelBooking.util.DBConnection.getConnection();
				java.sql.PreparedStatement ps = conn.prepareStatement(sql.toString())) {
			for (int i = 0; i < params.size(); i++) {
				ps.setObject(i + 1, params.get(i));
			}
			try (java.sql.ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					return rs.getInt(1);
				}
			}
		} catch (java.sql.SQLException e) {
			java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE,
					"countHotelsForAdmin() thất bại", e);
		}
		return 0;
	}

	// ── ADMIN BOOKINGS ────────────────────────────────────────────

	private void showBookings(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		String status = req.getParameter("status");
		String dateFrom = req.getParameter("dateFrom");
		String dateTo = req.getParameter("dateTo");
		String keyword = req.getParameter("keyword");
		int page = Math.max(1, ValidationUtil.parseInt(req.getParameter("page"), 1));
		int offset = (page - 1) * PAGE_SIZE;

		List<Booking> bookings = bookingDAO.findAllAdmin(status, dateFrom, dateTo, keyword, offset, PAGE_SIZE);
		int total = bookingDAO.countAllAdmin(status, dateFrom, dateTo, keyword);
		int totalPages = (int) Math.ceil((double) total / PAGE_SIZE);

		// Tóm tắt theo status
		Map<String, Integer> statusSummary = new HashMap<>();
		for (Booking.Status s : Booking.Status.values()) {
			statusSummary.put(s.name(), bookingDAO.countAllAdmin(s.name(), null, null, null));
		}

		req.setAttribute("bookings", bookings);
		req.setAttribute("totalPages", totalPages);
		req.setAttribute("currentPage", page);
		req.setAttribute("statusFilter", status);
		req.setAttribute("dateFrom", dateFrom);
		req.setAttribute("dateTo", dateTo);
		req.setAttribute("keyword", keyword);
		req.setAttribute("statusSummary", statusSummary);
		injectAdminNotif(req, getAdmin(req).getId());
		req.getRequestDispatcher("/views/admin/booking-list.jsp").forward(req, resp);
	}

	/** Xu\u1ea5t danh s\u00e1ch booking ra file CSV */
	private void exportBookingsCsv(HttpServletRequest req, HttpServletResponse resp) throws IOException {
		String status = req.getParameter("status");
		String dateFrom = req.getParameter("dateFrom");
		String dateTo = req.getParameter("dateTo");
		String keyword = req.getParameter("keyword");

		// L\u1ea5y t\u1ea5t c\u1ea3 kh\u00f4ng ph\u00e2n trang (offset=0, limit=10000)
		List<Booking> bookings = bookingDAO.findAllAdmin(status, dateFrom, dateTo, keyword, 0, 10000);

		resp.setContentType("text/csv; charset=UTF-8");
		resp.setHeader("Content-Disposition", "attachment; filename=\"bookings_export.csv\"");

		java.io.PrintWriter pw = resp.getWriter();
		// BOM UTF-8 cho Excel
		pw.print('\ufeff');
		pw.println(
				"ID,Kh\u00e1ch h\u00e0ng,Kh\u00e1ch s\u1ea1n,Lo\u1ea1i ph\u00f2ng,Check-in,Check-out,S\u1ed1 \u0111\u00eam,S\u1ed1 ph\u00f2ng,T\u1ed5ng ti\u1ec1n,Tr\u1ea1ng th\u00e1i,Ng\u00e0y \u0111\u1eb7t");
		for (Booking b : bookings) {
			long nights = b.getCheckIn() != null && b.getCheckOut() != null
					? java.time.temporal.ChronoUnit.DAYS.between(b.getCheckIn(), b.getCheckOut())
					: 0;
			pw.printf("%d,\"%s\",\"%s\",\"%s\",%s,%s,%d,%d,%s,%s,%s%n", b.getId(), safe(b.getCustomerName()),
					safe(b.getHotelName()), safe(b.getRoomTypeName()), b.getCheckIn() != null ? b.getCheckIn() : "",
					b.getCheckOut() != null ? b.getCheckOut() : "", nights, b.getNumRooms(),
					b.getTotalPrice() != null ? b.getTotalPrice().toPlainString() : "0", b.getStatusStr(),
					b.getCreatedAt() != null ? b.getCreatedAt().toLocalDate() : "");
		}
		pw.flush();
	}

	/** Escape CSV string */
	private String safe(String s) {
		if (s == null) {
			return "";
		}
		return s.replace("\"", "\"\"");
	}

	// ── USER DETAIL ──────────────────────────────────────────────

	private void showUserDetail(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		int userId = ValidationUtil.parseInt(req.getParameter("id"), 0);
		User user = userDAO.findById(userId);
		if (user == null) {
			resp.sendError(404);
			return;
		}

		List<Booking> userBookings = bookingDAO.findByCustomer(userId, null, 0, 10);
		int totalBookings = bookingDAO.countByCustomer(userId, null);
		List<com.hotelBooking.model.Review> userReviews = reviewDAO.findByCustomer(userId, 0, 10);

		req.setAttribute("profileUser", user);
		req.setAttribute("userBookings", userBookings);
		req.setAttribute("totalBookings", totalBookings);
		req.setAttribute("userReviews", userReviews);
		injectAdminNotif(req, getAdmin(req).getId());
		req.getRequestDispatcher("/views/admin/user-detail.jsp").forward(req, resp);
	}

	// ── REVENUE (Phí nền tảng) ─────────────────────────────────────

	private void showRevenue(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		// Thống kê tổng hợp phí nền tảng
		req.setAttribute("totalPlatformFee", adminRevenueDAO.sumAllFees());
		req.setAttribute("monthlyFee", adminRevenueDAO.sumFeesThisMonth());
		req.setAttribute("totalGrossRevenue", adminRevenueDAO.sumAllRevenue());
		req.setAttribute("totalPaidBookings", adminRevenueDAO.countBookings());
		// Doanh thu booking (từ BookingDAO) – bao gồm cả chưa thanh toán
		req.setAttribute("totalBookingRevenue", bookingDAO.totalRevenue());
		req.setAttribute("totalBookings", bookingDAO.countAllAdmin(null, null, null, null));
		// Doanh thu 12 tháng (chi tiết bởi booking)
		req.setAttribute("revenueByMonth", bookingDAO.revenueByMonth(12));
		// Top 10 khách sạn
		req.setAttribute("topHotels", bookingDAO.topHotelsByBookings(10));
		injectAdminNotif(req, getAdmin(req).getId());
		req.getRequestDispatcher("/views/admin/revenue.jsp").forward(req, resp);
	}

	// ── ANALYTICS ───────────────────────────────────────────────

	private void showAnalytics(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		// Doanh thu 12 tháng gần nhất
		java.util.List<java.util.Map<String, Object>> revenueByMonth = bookingDAO.revenueByMonth(12);
		// Top 5 khách sạn theo booking
		java.util.List<java.util.Map<String, Object>> topHotels = bookingDAO.topHotelsByBookings(5);
		// Tỷ lệ hủy
		int totalB = bookingDAO.countAllAdmin(null, null, null, null);
		int cancelledB = bookingDAO.countAllAdmin("CANCELLED", null, null, null);
		int rejectedB = bookingDAO.countAllAdmin("REJECTED", null, null, null);
		double cancelRate = totalB > 0 ? (cancelledB + rejectedB) * 100.0 / totalB : 0;

		// Stats tổng hợp
		Map<String, Object> stats = new HashMap<>();
		stats.put("totalUsers", userDAO.countAll(null, null, null));
		stats.put("totalHotels", hotelDAO.countSearch(0, null, null, 0, 0, null, null));
		stats.put("totalBookings", totalB);
		stats.put("totalRevenue", bookingDAO.totalRevenue());
		stats.put("cancelRate", cancelRate);

		req.setAttribute("stats", stats);
		req.setAttribute("revenueByMonth", revenueByMonth);
		req.setAttribute("topHotels", topHotels);
		injectAdminNotif(req, getAdmin(req).getId());
		req.getRequestDispatcher("/views/admin/analytics.jsp").forward(req, resp);
	}
}
