package com.hotelBooking.filter;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.util.Base64;

import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.FilterConfig;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

public class CsrfFilter implements Filter {

	private static final String SESSION_TOKEN = CsrfFilter.class.getName() + ".token";
	private static final String REQUEST_ATTRIBUTE = "csrfToken";
	private static final String REQUEST_PARAMETER = "_csrf";
	private static final String LEGACY_REQUEST_PARAMETER = "csrfToken";
	private static final SecureRandom RANDOM = new SecureRandom();

	@Override
	public void init(FilterConfig config) throws ServletException {
	}

	@Override
	public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
			throws IOException, ServletException {
		HttpServletRequest httpRequest = (HttpServletRequest) request;
		HttpServletResponse httpResponse = (HttpServletResponse) response;
		String method = httpRequest.getMethod();

		HttpSession session = httpRequest.getSession(true);
		String token = (String) session.getAttribute(SESSION_TOKEN);
		if (token == null) {
			byte[] bytes = new byte[32];
			RANDOM.nextBytes(bytes);
			token = Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
			session.setAttribute(SESSION_TOKEN, token);
		}
		httpRequest.setAttribute(REQUEST_ATTRIBUTE, token);

		if ("GET".equalsIgnoreCase(method) || "HEAD".equalsIgnoreCase(method) || "OPTIONS".equalsIgnoreCase(method)) {
			chain.doFilter(request, response);
			return;
		}

		if (!isValidToken(httpRequest)) {
			httpResponse.sendError(HttpServletResponse.SC_FORBIDDEN, "Yêu cầu không hợp lệ. Vui lòng tải lại trang.");
			return;
		}
		chain.doFilter(request, response);
	}

	private boolean isValidToken(HttpServletRequest request) {
		HttpSession session = request.getSession(false);
		if (session == null) {
			return false;
		}
		String expected = (String) session.getAttribute(SESSION_TOKEN);
		String submitted = request.getHeader("X-CSRF-Token");
		if (submitted == null || submitted.isEmpty()) {
			submitted = request.getParameter(REQUEST_PARAMETER);
		}
		if (submitted == null || submitted.isEmpty()) {
			submitted = request.getParameter(LEGACY_REQUEST_PARAMETER);
		}
		if (expected == null || submitted == null) {
			return false;
		}
		return MessageDigest.isEqual(expected.getBytes(StandardCharsets.UTF_8),
				submitted.getBytes(StandardCharsets.UTF_8));
	}

	@Override
	public void destroy() {
	}
}
