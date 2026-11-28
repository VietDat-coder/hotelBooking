package com.hotelBooking.util;

import java.util.List;
import java.util.concurrent.Executors;
import java.util.concurrent.ScheduledExecutorService;
import java.util.concurrent.TimeUnit;
import java.util.logging.Logger;

import javax.servlet.ServletContextEvent;
import javax.servlet.ServletContextListener;
import javax.servlet.annotation.WebListener;

import com.hotelBooking.dao.BookingDAO;
import com.hotelBooking.dao.NotificationDAO;
import com.hotelBooking.model.Booking;

/**
 * AppContextListener – chạy khi Tomcat deploy ứng dụng. Dùng để test kết nối DB
 * ngay khi khởi động thay vì chờ request đầu tiên mới phát hiện lỗi.
 */
@WebListener
public class AppContextListener implements ServletContextListener {

	private static final Logger LOGGER = Logger.getLogger(AppContextListener.class.getName());
	private ScheduledExecutorService scheduler;

	@Override
	public void contextInitialized(ServletContextEvent sce) {
		LOGGER.info("=== Hotel Booking Application Starting ===");

		// Test kết nối database
		boolean dbOk = DBConnection.testConnection();
		if (dbOk) {
			LOGGER.info("Database connection: OK");
		} else {
			LOGGER.severe("!!! Database connection FAILED – kiểm tra db.properties !!!");
		}

		// Khởi chạy tác vụ chạy ngầm mỗi 12 tiếng để gửi nhắc nhở check-in
		scheduler = Executors.newSingleThreadScheduledExecutor();
		scheduler.scheduleAtFixedRate(() -> {
			try {
				LOGGER.info("Running Check-In Reminder Task...");
				BookingDAO bookingDAO = new BookingDAO();
				NotificationDAO notifDAO = new NotificationDAO();
				List<Booking> tomorrowBookings = bookingDAO.findCheckInsTomorrow();
				for (Booking b : tomorrowBookings) {
					notifDAO.create(b.getCustomerId(), "⏰ Nhắc nhở: Sắp đến giờ nhận phòng", "Khách sạn "
							+ b.getHotelName()
							+ " đang chờ đón bạn vào ngày mai! Vui lòng chuẩn bị giấy tờ để làm thủ tục nhận phòng.",
							"/hotelBooking/customer/booking/detail?id=" + b.getId());
				}
				LOGGER.info("Sent " + tomorrowBookings.size() + " check-in reminders.");
			} catch (Exception e) {
				LOGGER.severe("Error running check-in reminder task: " + e.getMessage());
			}
		}, 0, 12, TimeUnit.HOURS); // Chạy ngay lập tức, sau đó cứ 12 tiếng chạy 1 lần

		// Khởi chạy tác vụ báo cáo doanh thu tự động cho Owner (Chạy mỗi 24 tiếng)
		scheduler.scheduleAtFixedRate(() -> {
			try {
				LOGGER.info("Running Daily Revenue Report Task...");
				BookingDAO bookingDAO = new BookingDAO();
				NotificationDAO notifDAO = new NotificationDAO();
				List<java.util.Map<String, Object>> reports = bookingDAO.getDailyRevenueSummary();
				for (java.util.Map<String, Object> r : reports) {
					int ownerId = (Integer) r.get("ownerId");
					String hotelName = (String) r.get("hotelName");
					int totalBookings = (Integer) r.get("totalBookings");
					java.math.BigDecimal totalRev = (java.math.BigDecimal) r.get("totalRevenue");

					String msg = "Báo cáo doanh thu hôm nay cho khách sạn <b>" + hotelName + "</b>:<br>"
							+ "- Số lượng đơn đặt phòng mới: <b>" + totalBookings + " đơn</b><br>"
							+ "- Tổng doanh thu ước tính: <b style=\"color: #10b981; font-size: 18px;\">"
							+ java.text.NumberFormat.getInstance(new java.util.Locale("vi", "VN")).format(totalRev)
							+ " VNĐ</b><br>" + "<br><i>Vui lòng đăng nhập vào hệ thống để xem chi tiết.</i>";

					notifDAO.create(ownerId, "📊 Báo cáo doanh thu hàng ngày - " + hotelName, msg,
							"/hotelBooking/owner/dashboard");
				}
				LOGGER.info("Sent " + reports.size() + " revenue reports.");
			} catch (Exception e) {
				LOGGER.severe("Error running revenue report task: " + e.getMessage());
			}
		}, 0, 24, TimeUnit.HOURS);

		LOGGER.info("=== Application Started ===");
	}

	@Override
	public void contextDestroyed(ServletContextEvent sce) {
		if (scheduler != null && !scheduler.isShutdown()) {
			scheduler.shutdownNow();
		}
		LOGGER.info("=== Hotel Booking Application Stopped ===");
	}
}
