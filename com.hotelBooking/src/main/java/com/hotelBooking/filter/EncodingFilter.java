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

/**
 * EncodingFilter – đặt UTF-8 cho mọi request và response.
 *
 * FIX: Không ghi đè Content-Type cho static files (.css/.js/.png/…). Tomcat's
 * DefaultServlet đã tự xử lý MIME type đúng cho static files. Việc ghi đè
 * text/html cho static files sẽ khiến browser không load được CSS/JS.
 */
@WebFilter(filterName = "EncodingFilter", urlPatterns = "/*")
public class EncodingFilter implements Filter {

	private String encoding = "UTF-8";

	@Override
	public void init(FilterConfig config) throws ServletException {
		String enc = config.getInitParameter("encoding");
		if (enc != null && !enc.isEmpty()) {
			this.encoding = enc;
		}
	}

	/** Extension của static files mà Tomcat DefaultServlet xử lý */
	private static final java.util.regex.Pattern STATIC_EXT = java.util.regex.Pattern.compile(
			".*\\.(css|js|png|jpg|jpeg|gif|ico|svg|woff|woff2|ttf|eot|map|webp)$",
			java.util.regex.Pattern.CASE_INSENSITIVE);

	@Override
	public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
			throws IOException, ServletException {

		// 1. Đặt character encoding cho request (TRƯỚC khi đọc parameter)
		if (request.getCharacterEncoding() == null) {
			request.setCharacterEncoding(encoding);
		}

		// 2. Đặt charset cho response
		response.setCharacterEncoding(encoding);

		// 3. Chỉ set Content-Type text/html cho dynamic requests (JSP/Servlet)
		// Static files (.css .js .png …): để Tomcat DefaultServlet tự xử lý MIME type
		String uri = ((HttpServletRequest) request).getRequestURI();
		boolean isStaticFile = STATIC_EXT.matcher(uri).matches();
		if (!isStaticFile && response.getContentType() == null) {
			response.setContentType("text/html;charset=UTF-8");
		}

		chain.doFilter(request, response);
	}

	@Override
	public void destroy() {
	}
}
