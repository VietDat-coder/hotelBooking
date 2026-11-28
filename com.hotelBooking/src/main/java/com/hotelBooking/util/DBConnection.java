package com.hotelBooking.util;

import java.io.IOException;
import java.io.InputStream;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.Properties;
import java.util.logging.Level;
import java.util.logging.Logger;

public class DBConnection {

	private static final Logger LOGGER = Logger.getLogger(DBConnection.class.getName());

	// ── Config load từ WEB-INF/db.properties ─────────────────
	private static String DB_URL;
	private static String DB_USERNAME;
	private static String DB_PASSWORD;
	private static String DB_DRIVER;

	// ── Simple connection pool thủ công ─────────────────────

	static {
		loadProperties();
		loadDriver();
	}

	// ── Private constructor – class chỉ có static method ─────
	private DBConnection() {
	}

	private static void loadProperties() {
		Properties props = new Properties();
		// Thử load từ classpath (src/main/resources/db.properties)
		try (InputStream is = DBConnection.class.getClassLoader().getResourceAsStream("db.properties")) {

			if (is == null) {
				throw new RuntimeException("Không tìm thấy db.properties trong classpath. ");
			}
			props.load(is);

			DB_DRIVER = AppConfig.get("HOTELBOOK_DB_DRIVER", props.getProperty("db.driver", "com.mysql.cj.jdbc.Driver"));
			DB_URL = AppConfig.get("HOTELBOOK_DB_URL", props.getProperty("db.url"));
			DB_USERNAME = AppConfig.get("HOTELBOOK_DB_USERNAME", props.getProperty("db.username"));
			DB_PASSWORD = AppConfig.get("HOTELBOOK_DB_PASSWORD", props.getProperty("db.password"));

			if (DB_URL == null || DB_URL.trim().isEmpty() || DB_USERNAME == null || DB_USERNAME.trim().isEmpty()
					|| DB_PASSWORD == null || DB_PASSWORD.trim().isEmpty()) {
				throw new RuntimeException("db.properties thiếu url, username hoặc password");
			}

			LOGGER.info("DBConnection: đã load cấu hình database thành công.");

		} catch (IOException e) {
			LOGGER.log(Level.SEVERE, "Lỗi đọc db.properties", e);
			throw new RuntimeException("Không thể đọc cấu hình database", e);
		}
	}

	/**
	 * Load JDBC driver một lần duy nhất. MySQL Connector/J 8 tự đăng ký qua
	 * ServiceLoader, nhưng Class.forName() vẫn cần khi chạy trong môi trường cũ.
	 */
	private static void loadDriver() {
		try {
			Class.forName(DB_DRIVER);
			LOGGER.info("DBConnection: JDBC driver [" + DB_DRIVER + "] đã load.");
		} catch (ClassNotFoundException e) {
			LOGGER.log(Level.SEVERE, "Không tìm thấy JDBC driver: " + DB_DRIVER, e);
			throw new RuntimeException("JDBC driver không tồn tại trong classpath", e);
		}
	}

	/**
	 * Lấy một Connection mới từ DriverManager.
	 *
	 * @return Connection đến hotel_booking database
	 * @throws SQLException khi không thể kết nối
	 */
	public static Connection getConnection() throws SQLException {
		try {
			Connection conn = DriverManager.getConnection(DB_URL, DB_USERNAME, DB_PASSWORD);
			// Đảm bảo auto-commit bật (mặc định true).
			// DAO sẽ tự tắt khi cần transaction.
			conn.setAutoCommit(true);
			return conn;
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "Không thể kết nối database: " + DB_URL, e);
			throw e;
		}
	}

	public static void closeConnection(Connection conn) {
		if (conn != null) {
			try {
				conn.close();
			} catch (SQLException e) {
				LOGGER.log(Level.WARNING, "Lỗi khi đóng connection", e);
			}
		}
	}

	public static void rollback(Connection conn) {
		if (conn != null) {
			try {
				conn.rollback();
			} catch (SQLException e) {
				LOGGER.log(Level.WARNING, "Lỗi khi rollback transaction", e);
			}
		}
	}

	public static boolean testConnection() {
		try (Connection conn = getConnection()) {
			boolean valid = conn.isValid(5); // timeout 5 giây
			LOGGER.info("DBConnection test: " + (valid ? "OK" : "FAILED"));
			return valid;
		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "DBConnection test thất bại", e);
			return false;
		}
	}
}
