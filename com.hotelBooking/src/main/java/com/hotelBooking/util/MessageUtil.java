package com.hotelBooking.util;

import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;

public class MessageUtil {

	public static String encode(String message) {
		if (message == null) {
			return "";
		}
		try {
			return URLEncoder.encode(message, StandardCharsets.UTF_8.toString());
		} catch (Exception e) {
			return "";
		}
	}
}