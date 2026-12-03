package com.hotelBooking.controller;

import java.io.IOException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.hotelBooking.dao.UserDAO;
import com.hotelBooking.model.LoginResult;
import com.hotelBooking.model.User;
import com.hotelBooking.util.MessageUtil;
import com.hotelBooking.util.ValidationUtil;

@WebServlet(name = "AuthServlet", urlPatterns = { "/auth/login", "/auth/logout", "/auth/register" })
public class AuthServlet extends HttpServlet {

	private final UserDAO userDAO = new UserDAO();

	// ── GET ──────────────────────────────────────────────────
	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {

		String uri = req.getRequestURI();

		if (uri.endsWith("/logout")) {
			handleLogout(req, resp);

		} else if (uri.endsWith("/register")) {
			if (isLoggedIn(req)) {
				resp.sendRedirect(getHome(req));
				return;
			}
			req.getRequestDispatcher("/views/common/register.jsp").forward(req, resp);

		} else {
			// /auth/login
			if (isLoggedIn(req)) {
				resp.sendRedirect(getHome(req));
				return;
			}
			req.getRequestDispatcher("/views/common/login.jsp").forward(req, resp);
		}
	}

	// ── POST ─────────────────────────────────────────────────
	@Override
	protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {

		String uri = req.getRequestURI();

		if (uri.endsWith("/login")) {
			handleLogin(req, resp);
		} else if (uri.endsWith("/register")) {
			handleRegister(req, resp);
		}
	}

	// ── HANDLERS ─────────────────────────────────────────────

	private void handleLogin(HttpServletRequest req, HttpServletResponse resp) throws IOException, ServletException {

		String email = req.getParameter("email");
		String password = req.getParameter("password");

		// Validate input không rỗng
		if (!ValidationUtil.notBlank(email) || !ValidationUtil.notBlank(password)) {
			req.setAttribute("error", "Email và mật khẩu không được để trống.");
			req.getRequestDispatcher("/views/common/login.jsp").forward(req, resp);
			return;
		}

		// Xác thực
		LoginResult result = userDAO.login(email.trim(), password);
		User user = result.getUser();

		if (result.getStatus() == LoginResult.Status.INVALID_CREDENTIALS) {
			req.setAttribute("error", "Email hoặc mật khẩu không đúng.");
			req.setAttribute("email", ValidationUtil.escapeHtml(email));
			req.getRequestDispatcher("/views/common/login.jsp").forward(req, resp);
			return;
		}

		if (result.getStatus() == LoginResult.Status.INVALID_PASSWORD_HASH
				|| result.getStatus() == LoginResult.Status.DATABASE_ERROR) {
			req.setAttribute("error",
					"Hệ thống hiện không thể xác thực đăng nhập. Vui lòng thử lại sau hoặc liên hệ quản trị viên.");
			req.setAttribute("email", ValidationUtil.escapeHtml(email));
			req.getRequestDispatcher("/views/common/login.jsp").forward(req, resp);
			return;
		}

		if (!user.isActive()) {
			getServletContext().log("LOGIN_FAILED reason=ACCOUNT_INACTIVE userId=" + user.getId());
			req.setAttribute("error", "Tài khoản của bạn đã bị khóa. Liên hệ admin để được hỗ trợ.");
			req.getRequestDispatcher("/views/common/login.jsp").forward(req, resp);
			return;
		}


		HttpSession old = req.getSession(false);
		if (old != null) {
			old.invalidate();
		}
		HttpSession session = req.getSession(true);
		session.setAttribute("loggedUser", user);
		session.setMaxInactiveInterval(30 * 60); // 30 phút


		String redirect = req.getParameter("redirect");
		if (redirect != null && !redirect.isEmpty()) {

			try {
				redirect = java.net.URLDecoder.decode(redirect, "UTF-8");
			} catch (java.io.UnsupportedEncodingException ignored) {
			}

			if (redirect.startsWith("/") && !redirect.startsWith("//")) {
				resp.sendRedirect(req.getContextPath() + redirect);
				return;
			}
		}
		resp.sendRedirect(getHomeByRole(req, user));
	}

	private void handleRegister(HttpServletRequest req, HttpServletResponse resp) throws IOException, ServletException {

		String fullName = req.getParameter("fullName");
		String email = req.getParameter("email");
		String password = req.getParameter("password");
		String confirm = req.getParameter("confirmPassword");
		String phone = req.getParameter("phone");
		String roleStr = req.getParameter("role");

		// Validate
		StringBuilder err = new StringBuilder();

		if (!ValidationUtil.isValidLength(fullName, 150)) {
			err.append("Họ tên không hợp lệ (tối đa 150 ký tự). ");
		}
		if (!ValidationUtil.isValidEmail(email)) {
			err.append("Email không hợp lệ. ");
		}
		if (!ValidationUtil.isValidPassword(password)) {
			err.append("Mật khẩu tối thiểu 8 ký tự, gồm chữ và số. ");
		}
		if (password == null || !password.equals(confirm)) {
			err.append("Xác nhận mật khẩu không khớp. ");
		}
		if (phone != null && !phone.isEmpty() && !ValidationUtil.isValidPhone(phone)) {
			err.append("Số điện thoại không hợp lệ. ");
		}

		User.Role role;
		try {
			role = User.Role.valueOf(roleStr);
			if (role == User.Role.ADMIN) {
				role = User.Role.CUSTOMER;
			}
		} catch (Exception e) {
			role = User.Role.CUSTOMER;
		}

		if (err.length() > 0) {
			req.setAttribute("error", err.toString().trim());
			req.setAttribute("fullName", ValidationUtil.escapeHtml(fullName));
			req.setAttribute("email", ValidationUtil.escapeHtml(email));
			req.setAttribute("phone", ValidationUtil.escapeHtml(phone));
			req.getRequestDispatcher("/views/common/register.jsp").forward(req, resp);
			return;
		}


		if (userDAO.emailExists(email)) {
			req.setAttribute("error", "Email này đã được đăng ký. Vui lòng đăng nhập.");
			req.setAttribute("email", ValidationUtil.escapeHtml(email));
			req.getRequestDispatcher("/views/common/register.jsp").forward(req, resp);
			return;
		}


		User newUser = new User(fullName.trim(), email.trim().toLowerCase(), password, phone, role);
		int newId = userDAO.register(newUser);

		if (newId == -1) {
			req.setAttribute("error", "Đăng ký thất bại. Vui lòng thử lại.");
			req.getRequestDispatcher("/views/common/register.jsp").forward(req, resp);
			return;
		}


		resp.sendRedirect(req.getContextPath() + "/auth/login?msg="
				+ MessageUtil.encode("Đăng ký thành công, vui lòng đăng nhập!"));
	}

	private void handleLogout(HttpServletRequest req, HttpServletResponse resp) throws IOException {
		HttpSession session = req.getSession(false);
		if (session != null) {
			session.invalidate();
		}
		resp.sendRedirect(req.getContextPath() + "/auth/login?msg=" + MessageUtil.encode("Đã đăng xuất!"));
	}

	// ── HELPERS ──────────────────────────────────────────────

	private boolean isLoggedIn(HttpServletRequest req) {
		HttpSession session = req.getSession(false);
		return session != null && session.getAttribute("loggedUser") != null;
	}


	private String getHomeByRole(HttpServletRequest req, User user) {
		String ctx = req.getContextPath();
		if (user.isAdmin()) {
			return ctx + "/admin/dashboard";
		}
		if (user.isHotelOwner()) {
			return ctx + "/owner/dashboard";
		}
		return ctx + "/hotels";
	}


	private String getHome(HttpServletRequest req) {
		HttpSession session = req.getSession(false);
		if (session == null) {
			return req.getContextPath() + "/hotels";
		}
		User user = (User) session.getAttribute("loggedUser");
		return user != null ? getHomeByRole(req, user) : req.getContextPath() + "/hotels";
	}
}
