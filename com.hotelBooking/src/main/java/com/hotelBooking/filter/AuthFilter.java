package com.hotelBooking.filter;

import java.io.IOException;

import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.FilterConfig;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;
import javax.servlet.annotation.WebFilter;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.hotelBooking.model.User;

/**
 * AuthFilter – chặn tất cả route /customer/*, /owner/*, /admin/* nếu chưa đăng
 * nhập (không có attribute "loggedUser" trong session).
 *
 * Sau khi login, AuthServlet đặt: session.setAttribute("loggedUser", user)
 */
@WebFilter(filterName = "AuthFilter", urlPatterns = { "/customer/*", "/owner/*", "/admin/*" })
public class AuthFilter implements Filter {

	@Override
	public void init(FilterConfig config) throws ServletException {
	}

	@Override
	public void doFilter(ServletRequest req, ServletResponse res, FilterChain chain)
			throws IOException, ServletException {

		HttpServletRequest request = (HttpServletRequest) req;
		HttpServletResponse response = (HttpServletResponse) res;

		HttpSession session = request.getSession(false);
		User loggedUser = (session != null) ? (User) session.getAttribute("loggedUser") : null;

		if (loggedUser == null) {
			String servletPath = request.getServletPath();

			// ── Whitelist: VNPay callback không cần session (trình duyệt redirect từ
			// VNPay) ──
			if (servletPath.contains("/payment/vnpay-return")) {
				chain.doFilter(req, res);
				return;
			}

			String pathInfo = request.getPathInfo();
			String fullPath = (pathInfo != null) ? servletPath + pathInfo : servletPath;

			String qs = request.getQueryString();
			if (qs != null && !qs.isEmpty()) {
				fullPath += "?" + qs;
			}

			String encodedPath;
			try {
				encodedPath = java.net.URLEncoder.encode(fullPath, "UTF-8");
			} catch (java.io.UnsupportedEncodingException e) {
				encodedPath = "";
			}

			String loginUrl = request.getContextPath() + "/auth/login" + "?redirect=" + encodedPath
					+ "&msg=Vui+long+dang+nhap+de+tiep+tuc";
			response.sendRedirect(loginUrl);
			return;
		}

		// Tài khoản bị khóa → logout ngay
		if (!loggedUser.isActive()) {
			session.invalidate();
			response.sendRedirect(request.getContextPath() + "/auth/login?msg=Tai+khoan+da+bi+khoa");
			return;
		}

		chain.doFilter(req, res);
	}

	@Override
	public void destroy() {
	}
}
