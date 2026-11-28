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
 * RoleFilter – kiểm tra role sau khi AuthFilter đã xác nhận đăng nhập.
 *
 * /owner/* → chỉ HOTEL_OWNER /admin/* → chỉ ADMIN
 *
 * Customer cố truy cập /owner hoặc /admin → 403.
 */
@WebFilter(filterName = "RoleFilter", urlPatterns = { "/owner/*", "/admin/*" })
public class RoleFilter implements Filter {

	@Override
	public void init(FilterConfig config) throws ServletException {
	}

	@Override
	public void doFilter(ServletRequest req, ServletResponse res, FilterChain chain)
			throws IOException, ServletException {

		HttpServletRequest request = (HttpServletRequest) req;
		HttpServletResponse response = (HttpServletResponse) res;

		HttpSession session = request.getSession(false);
		User loggedUser = (User) session.getAttribute("loggedUser");
		// loggedUser không null vì AuthFilter đã kiểm tra trước

		String uri = request.getRequestURI();

		boolean allowed = false;

		if (uri.startsWith(request.getContextPath() + "/owner/")) {
			allowed = loggedUser.isHotelOwner();
		} else if (uri.startsWith(request.getContextPath() + "/admin/")) {
			allowed = loggedUser.isAdmin();
		}

		if (!allowed) {
			response.sendError(HttpServletResponse.SC_FORBIDDEN, "Bạn không có quyền truy cập trang này.");
			return;
		}

		chain.doFilter(req, res);
	}

	@Override
	public void destroy() {
	}
}
