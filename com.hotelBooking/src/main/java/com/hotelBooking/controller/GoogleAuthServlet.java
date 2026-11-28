package com.hotelBooking.controller;

import java.io.IOException;
import java.io.InputStreamReader;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.util.Base64;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.google.gson.Gson;
import com.google.gson.JsonObject;
import com.hotelBooking.dao.UserDAO;
import com.hotelBooking.model.User;
import com.hotelBooking.util.AppConfig;
import com.hotelBooking.util.MessageUtil;

@WebServlet(name = "GoogleAuthServlet", urlPatterns = { "/auth/google", "/auth/google/callback" })
public class GoogleAuthServlet extends HttpServlet {


	private static final String CLIENT_ID = AppConfig.get("HOTELBOOK_GOOGLE_CLIENT_ID", "");
	private static final String CLIENT_SECRET = AppConfig.get("HOTELBOOK_GOOGLE_CLIENT_SECRET", "");
	private static final String REDIRECT_URI = AppConfig.get("HOTELBOOK_GOOGLE_REDIRECT_URI", "");
	private static final String REDIRECT_URI_PATH = "/auth/google/callback";
	private static final String STATE_ATTRIBUTE = GoogleAuthServlet.class.getName() + ".oauthState";
	private static final SecureRandom RANDOM = new SecureRandom();

	private final UserDAO userDAO = new UserDAO();

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		String uri = req.getRequestURI();

		String redirectUri = getBaseUrl(req) + req.getContextPath() + REDIRECT_URI_PATH;

		if (uri.endsWith("/auth/google")) {
			if (CLIENT_ID.isEmpty() || CLIENT_SECRET.isEmpty()) {
				resp.sendRedirect(req.getContextPath() + "/auth/login?error="
						+ MessageUtil.encode("Đăng nhập Google hiện chưa được cấu hình."));
				return;
			}
			redirectUri = REDIRECT_URI.isEmpty() ? redirectUri : REDIRECT_URI;
			byte[] stateBytes = new byte[32];
			RANDOM.nextBytes(stateBytes);
			String state = Base64.getUrlEncoder().withoutPadding().encodeToString(stateBytes);
			req.getSession(true).setAttribute(STATE_ATTRIBUTE, state);
			String googleAuthUrl = "https://accounts.google.com/o/oauth2/auth?" + "scope=email%20profile"
					+ "&redirect_uri=" + URLEncoder.encode(redirectUri, "UTF-8") + "&response_type=code" + "&client_id="
					+ URLEncoder.encode(CLIENT_ID, "UTF-8") + "&state=" + URLEncoder.encode(state, "UTF-8")
					+ "&prompt=select_account";
			resp.sendRedirect(googleAuthUrl);

		} else if (uri.endsWith("/auth/google/callback")) {
			String code = req.getParameter("code");
			String error = req.getParameter("error");

			if (error != null) {
				resp.sendRedirect(req.getContextPath() + "/auth/login?error="
						+ MessageUtil.encode("Đăng nhập Google bị hủy hoặc thất bại."));
				return;
			}

			if (code == null || code.isEmpty()) {
				resp.sendRedirect(
						req.getContextPath() + "/auth/login?error=" + MessageUtil.encode("Mã xác thực không hợp lệ."));
				return;
			}
			HttpSession oauthSession = req.getSession(false);
			String expectedState = oauthSession == null ? null : (String) oauthSession.getAttribute(STATE_ATTRIBUTE);
			if (oauthSession != null) {
				oauthSession.removeAttribute(STATE_ATTRIBUTE);
			}
			String receivedState = req.getParameter("state");
			if (expectedState == null || receivedState == null || !MessageDigest.isEqual(
					expectedState.getBytes(StandardCharsets.UTF_8), receivedState.getBytes(StandardCharsets.UTF_8))) {
				resp.sendRedirect(req.getContextPath() + "/auth/login?error="
						+ MessageUtil.encode("Phiên đăng nhập Google không hợp lệ. Vui lòng thử lại."));
				return;
			}
			redirectUri = REDIRECT_URI.isEmpty() ? redirectUri : REDIRECT_URI;

			try {
				String tokenUrl = "https://oauth2.googleapis.com/token";
				String params = "code=" + URLEncoder.encode(code, "UTF-8") + "&client_id=" + CLIENT_ID
						+ "&client_secret=" + CLIENT_SECRET + "&redirect_uri=" + URLEncoder.encode(redirectUri, "UTF-8")
						+ "&grant_type=authorization_code";

				URL url = new URL(tokenUrl);
				HttpURLConnection conn = (HttpURLConnection) url.openConnection();
				conn.setRequestMethod("POST");
				conn.setDoOutput(true);
				conn.setConnectTimeout(5000);
				conn.setReadTimeout(10000);
				conn.setRequestProperty("Content-Type", "application/x-www-form-urlencoded");

				try (OutputStream os = conn.getOutputStream()) {
					os.write(params.getBytes());
				}

				if (conn.getResponseCode() == 200) {
					Gson gson = new Gson();
					JsonObject jsonObj = gson.fromJson(new InputStreamReader(conn.getInputStream()), JsonObject.class);
					String accessToken = jsonObj.get("access_token").getAsString();

					// Get user info
					String userInfoUrl = "https://www.googleapis.com/oauth2/v2/userinfo";
					URL urlUserInfo = new URL(userInfoUrl);
					HttpURLConnection connUserInfo = (HttpURLConnection) urlUserInfo.openConnection();
					connUserInfo.setRequestProperty("Authorization", "Bearer " + accessToken);
					connUserInfo.setConnectTimeout(5000);
					connUserInfo.setReadTimeout(10000);

					if (connUserInfo.getResponseCode() == 200) {
						JsonObject userInfo = gson.fromJson(new InputStreamReader(connUserInfo.getInputStream()),
								JsonObject.class);
						String email = userInfo.has("email") ? userInfo.get("email").getAsString() : null;
						String name = userInfo.has("name") ? userInfo.get("name").getAsString() : "Người dùng Google";
						String picture = userInfo.has("picture") ? userInfo.get("picture").getAsString() : null;

						if (email != null && !email.isEmpty()) {
							User user = userDAO.findByEmail(email);
							if (user == null) {
								// Create new user if not exists
								user = new User();
								user.setEmail(email.toLowerCase());
								user.setFullName(name);
								user.setRole(User.Role.CUSTOMER); // Default role
								user.setPasswordHash("GOOGLE_LOGIN"); // We don't need real password
								user.setAvatarUrl(picture);

								int newId = userDAO.register(user);
								if (newId > 0) {
									user = userDAO.findById(newId);
								} else {
									resp.sendRedirect(req.getContextPath() + "/auth/login?error="
											+ MessageUtil.encode("Không thể tạo tài khoản từ Google."));
									return;
								}
							} else if (!user.isActive()) {
								resp.sendRedirect(req.getContextPath() + "/auth/login?error="
										+ MessageUtil.encode("Tài khoản của bạn đã bị khóa."));
								return;
							}

							// Log user in
							HttpSession oldSession = req.getSession(false);
							if (oldSession != null) {
								oldSession.invalidate();
							}
							HttpSession session = req.getSession(true);
							session.setAttribute("loggedUser", user);
							session.setMaxInactiveInterval(30 * 60);

							resp.sendRedirect(getHomeByRole(req, user));
							return;
						}
					}
				}
				resp.sendRedirect(
						req.getContextPath() + "/auth/login?error=" + MessageUtil.encode("Lỗi xác thực với Google."));
			} catch (Exception e) {
				getServletContext().log("Google OAuth failed.", e);
				resp.sendRedirect(req.getContextPath() + "/auth/login?error="
						+ MessageUtil.encode("Đã xảy ra lỗi trong quá trình xác thực."));
			}
		}
	}

	private String getBaseUrl(HttpServletRequest req) {
		String scheme = req.getScheme();
		String serverName = req.getServerName(); 
		int serverPort = req.getServerPort(); 

		StringBuilder url = new StringBuilder();
		url.append(scheme).append("://").append(serverName);

		if (serverPort != 80 && serverPort != 443) {
			url.append(":").append(serverPort);
		}
		return url.toString();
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
}
