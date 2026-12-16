package com.hotelBooking.controller;

import java.io.IOException;
import java.io.InputStreamReader;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.google.gson.JsonArray;
import com.google.gson.JsonObject;
import com.google.gson.JsonParser;
import com.hotelBooking.dao.HotelDAO;
import com.hotelBooking.util.AppConfig;

@WebServlet("/api/chatbot/ask")
public class ChatbotServlet extends HttpServlet {


	private static final String MODEL = AppConfig.get("HOTELBOOK_GROQ_MODEL", "llama-3.1-8b-instant");

	private static final String API_URL = "https://api.groq.com/openai/v1/chat/completions";

	private volatile String cachedHotelContext = null;
	private volatile long contextLoadedAt = 0;
	private static final long CACHE_DURATION_MS = 10 * 60 * 1000;

	private final HotelDAO hotelDAO = new HotelDAO();


	private String getHotelContext() {
		long now = System.currentTimeMillis();
		if (cachedHotelContext == null || (now - contextLoadedAt) > CACHE_DURATION_MS) {
			cachedHotelContext = hotelDAO.getChatbotContext();
			contextLoadedAt = now;
		}
		return cachedHotelContext;
	}

	@Override
	protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		req.setCharacterEncoding("UTF-8");
		resp.setContentType("application/json");
		resp.setCharacterEncoding("UTF-8");

		String userMessage = req.getParameter("message");
		if (userMessage == null || userMessage.trim().isEmpty()) {
			resp.getWriter().write("{\"error\": \"Tin nhắn trống\"}");
			return;
		}
		String groqApiKey = AppConfig.get("HOTELBOOK_GROQ_API_KEY", "");
		if (groqApiKey.isEmpty()) {
			resp.setStatus(HttpServletResponse.SC_SERVICE_UNAVAILABLE);
			resp.getWriter().write("{\"error\": \"Trợ lý AI hiện chưa được cấu hình.\"}");
			return;
		}

		try {

			String hotelContext = getHotelContext();


			String systemPrompt = "Bạn là trợ lý ảo AI tên là HotelBook Assistant của hệ thống đặt phòng khách sạn HotelBook. \n"
					+ "Nhiệm vụ: tư vấn khách hàng về khách sạn, loại phòng, giá cả và hỗ trợ đặt phòng.\n"
					+ "Quy tắc:\n" + "- Luôn trả lời bằng tiếng Việt, thân thiện và ngắn gọn.\n"
					+ "- Chỉ dựa vào dữ liệu khách sạn được cung cấp bên dưới để trả lời.\n"
					+ "- Nếu khách hỏi về khách sạn/phòng không có trong danh sách, hãy nói thật là không có.\n"
					+ "- Khi giới thiệu giá phòng, hãy định dạng số có dấu phẩy (ví dụ: 500,000 VNĐ/đêm).\n"
					+ "- Nếu khách muốn đặt phòng, hướng dẫn họ vào trang chi tiết khách sạn và bấm nút 'Đặt phòng'.\n\n"
					+ "=== DỮ LIỆU KHÁCH SẠN THỰC TẾ ===\n" + hotelContext;


			JsonObject payload = new JsonObject();
			payload.addProperty("model", MODEL);
			payload.addProperty("temperature", 0.5);

			JsonArray messages = new JsonArray();

			JsonObject systemMsg = new JsonObject();
			systemMsg.addProperty("role", "system");
			systemMsg.addProperty("content", systemPrompt);
			messages.add(systemMsg);

			JsonObject userMsg = new JsonObject();
			userMsg.addProperty("role", "user");
			userMsg.addProperty("content", userMessage);
			messages.add(userMsg);

			payload.add("messages", messages);

			URL url = new URL(API_URL);
			HttpURLConnection conn = (HttpURLConnection) url.openConnection();
			conn.setRequestMethod("POST");
			conn.setRequestProperty("Content-Type", "application/json");
			conn.setRequestProperty("Authorization", "Bearer " + groqApiKey);
			conn.setConnectTimeout(5000);
			conn.setReadTimeout(15000);
			conn.setDoOutput(true);

			try (OutputStream os = conn.getOutputStream()) {
				byte[] input = payload.toString().getBytes("utf-8");
				os.write(input, 0, input.length);
			}

			int responseCode = conn.getResponseCode();
			if (responseCode == HttpURLConnection.HTTP_OK) {
				JsonObject jsonResponse = JsonParser.parseReader(new InputStreamReader(conn.getInputStream(), "utf-8"))
						.getAsJsonObject();

				String botReply = jsonResponse.getAsJsonArray("choices").get(0).getAsJsonObject()
						.getAsJsonObject("message").get("content").getAsString();


				botReply = botReply.replaceAll("\\*\\*(.*?)\\*\\*", "<b>$1</b>").replace("\n", "<br>");

				JsonObject result = new JsonObject();
				result.addProperty("reply", botReply);
				resp.getWriter().write(result.toString());

			} else {
				java.io.InputStream errorStream = conn.getErrorStream();
				if (errorStream != null) {
					try (java.util.Scanner scanner = new java.util.Scanner(errorStream, "utf-8")) {
						String errorBody = scanner.useDelimiter("\\A").hasNext() ? scanner.next() : "";
						System.err.println("Groq API Error: " + responseCode + " - " + errorBody);
					}
				}
				resp.getWriter().write("{\"error\": \"Lỗi kết nối AI: " + responseCode + "\"}");
			}

		} catch (Exception e) {
			e.printStackTrace();
			resp.getWriter().write("{\"error\": \"Lỗi máy chủ khi xử lý tin nhắn.\"}");
		}
	}
}
