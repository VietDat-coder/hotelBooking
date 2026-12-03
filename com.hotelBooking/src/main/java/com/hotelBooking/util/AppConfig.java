package com.hotelBooking.util;

import java.io.IOException;
import java.io.InputStream;
import java.util.Locale;
import java.util.Properties;

public final class AppConfig {

	private static final Properties LOCAL_CONFIG = loadLocalConfig();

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
			value = LOCAL_CONFIG.getProperty(environmentVariable);
		}
		if (value == null || value.trim().isEmpty()) {
			return fallback;
		}
		return value.trim();
	}

	private static Properties loadLocalConfig() {
		Properties properties = new Properties();
		try (InputStream input = AppConfig.class.getClassLoader().getResourceAsStream("secrets.properties")) {
			if (input != null) {
				properties.load(input);
			}
		} catch (IOException e) {
			throw new IllegalStateException("Could not read secrets.properties.", e);
		}
		return properties;
	}
}
