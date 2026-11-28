package com.hotelBooking.util;

import java.util.Locale;

public final class AppConfig {

	private AppConfig() {
	}

	public static String get(String environmentVariable, String fallback) {
		String propertyName = environmentVariable.startsWith("HOTELBOOK_")
				? environmentVariable.substring("HOTELBOOK_".length())
				: environmentVariable;
		String systemProperty = "hotelbook." + propertyName.toLowerCase(Locale.ROOT).replace('_', '.');
		String value = System.getProperty(systemProperty);
		if (value == null || value.trim().isEmpty()) {
			value = System.getenv(environmentVariable);
		}
		if (value == null || value.trim().isEmpty()) {
			return fallback;
		}
		return value.trim();
	}
}
