package com.hotelBooking.util;

import java.util.Properties;
import java.util.logging.Level;
import java.util.logging.Logger;

import javax.mail.Authenticator;
import javax.mail.Message;
import javax.mail.PasswordAuthentication;
import javax.mail.Session;
import javax.mail.Transport;
import javax.mail.internet.InternetAddress;
import javax.mail.internet.MimeMessage;

public class EmailUtil {

	private static final Logger LOGGER = Logger.getLogger(EmailUtil.class.getName());
	private static final String SMTP_HOST = AppConfig.get("HOTELBOOK_SMTP_HOST", "localhost");
	private static final String SMTP_PORT = AppConfig.get("HOTELBOOK_SMTP_PORT", "587");
	private static final String SMTP_LOGIN = AppConfig.get("HOTELBOOK_SMTP_USERNAME", "");
	private static final String SENDER_EMAIL = AppConfig.get("HOTELBOOK_SMTP_FROM", "");
	private static final String SENDER_PASSWORD = AppConfig.get("HOTELBOOK_SMTP_PASSWORD", "");

	public static boolean sendEmail(String toEmail, String subject, String body) {
		if (SMTP_LOGIN.isEmpty() || SENDER_EMAIL.isEmpty() || SENDER_PASSWORD.isEmpty()) {
			LOGGER.warning("Email delivery skipped because SMTP credentials are not configured.");
			return false;
		}
		boolean isSent = false;

		Properties props = new Properties();
		props.put("mail.smtp.auth", "true");
		props.put("mail.smtp.starttls.enable", "true");
		props.put("mail.smtp.host", SMTP_HOST);
		props.put("mail.smtp.port", SMTP_PORT);

		Session session = Session.getInstance(props, new Authenticator() {
			@Override
			protected PasswordAuthentication getPasswordAuthentication() {
				return new PasswordAuthentication(SMTP_LOGIN, SENDER_PASSWORD);
			}
		});

		try {
			Message message = new MimeMessage(session);
			message.setFrom(new InternetAddress(SENDER_EMAIL, "HotelBooking System"));
			message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(toEmail));
			message.setSubject(subject);
			message.setContent(body, "text/html; charset=utf-8"); 

			Transport.send(message);
			isSent = true;
			LOGGER.info("Email sent successfully.");
		} catch (Exception e) {
			LOGGER.log(Level.SEVERE, "Error sending email.", e);
		}

		return isSent;
	}


	public static String buildNotificationTemplate(String name, String title, String message, String linkUrl) {
		StringBuilder sb = new StringBuilder();
		sb.append("<!DOCTYPE html>").append("<html>").append("<head>").append("<meta charset=\"UTF-8\">")
				.append("<title>Thông báo từ HotelBook</title>").append("</head>")
				.append("<body style=\"margin: 0; padding: 0; font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; background-color: #f4f7f6; color: #333333;\">")
				.append("<table width=\"100%\" border=\"0\" cellspacing=\"0\" cellpadding=\"0\" style=\"background-color: #f4f7f6; padding: 40px 0;\">")
				.append("<tr><td align=\"center\">")
				.append("<table width=\"600\" border=\"0\" cellspacing=\"0\" cellpadding=\"0\" style=\"background-color: #ffffff; border-radius: 8px; overflow: hidden; box-shadow: 0 4px 10px rgba(0,0,0,0.05); margin: 0 auto;\">")

				// Header
				.append("<tr><td align=\"center\" style=\"background-color: #2563eb; padding: 35px 20px;\">")
				.append("<h1 style=\"color: #ffffff; margin: 0; font-size: 32px; letter-spacing: 1px;\">HotelBook</h1>")
				.append("<p style=\"color: #bfdbfe; margin: 10px 0 0 0; font-size: 16px;\">Hệ thống đặt phòng trực tuyến</p>")
				.append("</td></tr>")

				// Body
				.append("<tr><td style=\"padding: 40px 35px;\">")
				.append("<h2 style=\"margin: 0 0 25px 0; color: #1e293b; font-size: 22px;\">Xin chào ")
				.append(name != null ? name : "bạn").append(",</h2>")
				.append("<p style=\"margin: 0 0 25px 0; line-height: 1.6; font-size: 16px; color: #475569;\">")
				.append("Bạn có một thông báo mới từ hệ thống với nội dung như sau:").append("</p>")

				// Message Box
				.append("<div style=\"background-color: #f8fafc; border-left: 4px solid #2563eb; padding: 25px; border-radius: 4px; margin-bottom: 35px;\">")
				.append("<h3 style=\"margin: 0 0 10px 0; color: #0f172a; font-size: 18px;\">").append(title)
				.append("</h3>").append("<p style=\"margin: 0; line-height: 1.6; font-size: 16px; color: #334155;\">")
				.append(message).append("</p>").append("</div>");

		// Button (optional)
		if (linkUrl != null && !linkUrl.isEmpty()) {
			sb.append("<table border=\"0\" cellspacing=\"0\" cellpadding=\"0\" style=\"margin: 0 auto 35px auto;\">")
					.append("<tr><td align=\"center\" style=\"border-radius: 6px;\" bgcolor=\"#2563eb\">")
					.append("<a href=\"").append(linkUrl)
					.append("\" target=\"_blank\" style=\"font-size: 16px; font-weight: bold; color: #ffffff; text-decoration: none; padding: 14px 30px; display: inline-block; border-radius: 6px;\">")
					.append("Xem chi tiết").append("</a>").append("</td></tr>").append("</table>");
		}

		sb.append("<p style=\"margin: 0; line-height: 1.6; font-size: 16px; color: #475569;\">")
				.append("Nếu bạn có bất kỳ thắc mắc nào, vui lòng liên hệ với bộ phận CSKH của chúng tôi.<br>")
				.append("Chúc bạn một ngày tốt lành!").append("</p>").append("</td></tr>")

				// Footer
				.append("<tr><td align=\"center\" style=\"background-color: #f8fafc; padding: 25px; border-top: 1px solid #e2e8f0;\">")
				.append("<p style=\"margin: 0; font-size: 14px; color: #64748b; line-height: 1.5;\">")
				.append("&copy; 2026 HotelBook. All rights reserved.<br>")
				.append("Trải nghiệm dịch vụ đặt phòng tốt nhất tại Việt Nam.").append("</p>").append("</td></tr>")

				.append("</table>").append("</td></tr>").append("</table>").append("</body>").append("</html>");

		return sb.toString();
	}


	public static void sendInvoiceAsync(com.hotelBooking.model.Booking booking, com.hotelBooking.model.User customer) {
		if (customer == null || customer.getEmail() == null || customer.getEmail().isEmpty()) {
			return;
		}

		java.util.concurrent.CompletableFuture.runAsync(() -> {
			StringBuilder sb = new StringBuilder();
			sb.append("<!DOCTYPE html>").append("<html>")
					.append("<head><meta charset=\"UTF-8\"><title>Hóa Đơn Điện Tử</title></head>")
					.append("<body style=\"margin: 0; padding: 20px; font-family: Arial, sans-serif; background-color: #f4f7f6;\">")
					.append("<table width=\"600\" border=\"0\" cellspacing=\"0\" cellpadding=\"0\" style=\"background-color: #ffffff; padding: 30px; margin: 0 auto; border-top: 5px solid #10b981;\">")
					.append("<tr><td align=\"center\">")
					.append("<h1 style=\"color: #10b981; margin: 0;\">HÓA ĐƠN ĐIỆN TỬ</h1>")
					.append("<p style=\"color: #6b7280; font-size: 14px;\">Mã hóa đơn: #INV-").append(booking.getId())
					.append("</p>").append("</td></tr>").append("<tr><td style=\"padding-top: 20px;\">")
					.append("<h3 style=\"margin: 0; color: #374151;\">Kính gửi ").append(customer.getFullName())
					.append(",</h3>")
					.append("<p style=\"color: #4b5563; line-height: 1.5;\">Cảm ơn quý khách đã sử dụng dịch vụ tại <strong>")
					.append(booking.getHotelName())
					.append("</strong>. Dưới đây là chi tiết hóa đơn thanh toán của quý khách:</p>")
					.append("</td></tr>")

					// Invoice Details
					.append("<tr><td style=\"padding-top: 20px;\">")
					.append("<table width=\"100%\" border=\"1\" cellspacing=\"0\" cellpadding=\"10\" style=\"border-collapse: collapse; border-color: #e5e7eb; text-align: left;\">")
					.append("<tr style=\"background-color: #f9fafb;\"><th width=\"40%\">Hạng mục</th><th>Chi tiết</th></tr>")
					.append("<tr><td>Khách sạn</td><td>").append(booking.getHotelName()).append("</td></tr>")
					.append("<tr><td>Loại phòng</td><td>").append(booking.getRoomTypeName()).append(" (")
					.append(booking.getNumRooms()).append(" phòng)</td></tr>")
					.append("<tr><td>Nhận phòng (Check-in)</td><td>").append(booking.getCheckIn()).append("</td></tr>")
					.append("<tr><td>Trả phòng (Check-out)</td><td>").append(booking.getCheckOut()).append("</td></tr>")
					.append("<tr style=\"font-weight: bold; background-color: #f3f4f6;\"><td>Tổng thanh toán</td><td><span style=\"color: #ef4444;\">")
					.append(java.text.NumberFormat.getInstance(new java.util.Locale("vi", "VN"))
							.format(booking.getTotalPrice()))
					.append(" VNĐ</span></td></tr>")
					.append("<tr><td>Trạng thái</td><td><span style=\"color: #10b981; font-weight: bold;\">ĐÃ THANH TOÁN</span></td></tr>")
					.append("</table>").append("</td></tr>")

					.append("<tr><td style=\"padding-top: 30px; text-align: center;\">")
					.append("<p style=\"color: #6b7280; font-size: 14px;\">Hóa đơn này được tạo tự động bởi hệ thống HotelBook. Quý khách không cần phản hồi email này.</p>")
					.append("</td></tr>").append("</table>").append("</body>").append("</html>");

			String subject = "Hóa Đơn Điện Tử - Booking #" + booking.getId() + " - " + booking.getHotelName();
			sendEmail(customer.getEmail(), subject, sb.toString());
		});
	}
}
