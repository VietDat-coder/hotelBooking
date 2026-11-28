package com.hotelBooking.util;

import java.time.LocalDate;
import java.time.format.DateTimeParseException;
import java.util.regex.Pattern;


public class ValidationUtil {

	private static final Pattern EMAIL_PATTERN = Pattern.compile("^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$");

	private static final Pattern PHONE_PATTERN = Pattern.compile("^(0|\\+84)[3-9]\\d{8}$");

	private ValidationUtil() {
	}

	public static boolean notBlank(String s) {
		return s != null && !s.trim().isEmpty();
	}

	/** Email hợp lệ */
	public static boolean isValidEmail(String email) {
		return notBlank(email) && EMAIL_PATTERN.matcher(email.trim()).matches();
	}

	/** Số điện thoại Việt Nam */
	public static boolean isValidPhone(String phone) {
		return notBlank(phone) && PHONE_PATTERN.matcher(phone.trim()).matches();
	}

	/** Password tối thiểu 8 ký tự, có chữ và số */
	public static boolean isValidPassword(String password) {
		if (!notBlank(password) || password.length() < 8) {
			return false;
		}
		boolean hasLetter = false, hasDigit = false;
		for (char c : password.toCharArray()) {
			if (Character.isLetter(c)) {
				hasLetter = true;
			}
			if (Character.isDigit(c)) {
				hasDigit = true;
			}
		}
		return hasLetter && hasDigit;
	}


	public static LocalDate parseDate(String dateStr) {
		if (!notBlank(dateStr)) {
			return null;
		}
		try {
			return LocalDate.parse(dateStr.trim());
		} catch (DateTimeParseException e) {
			return null;
		}
	}


	public static int parseInt(String s, int defaultValue) {
		if (!notBlank(s)) {
			return defaultValue;
		}
		try {
			return Integer.parseInt(s.trim());
		} catch (NumberFormatException e) {
			return defaultValue;
		}
	}

	/** Chuỗi không null, không rỗng và không vượt quá maxLength */
	public static boolean isValidLength(String s, int maxLength) {
		return notBlank(s) && s.trim().length() <= maxLength;
	}

	/** XSS-safe: escape HTML entity cơ bản trước khi render */
	public static String escapeHtml(String input) {
		if (input == null) {
			return "";
		}
		return input.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;")
				.replace("'", "&#x27;");
	}
}
