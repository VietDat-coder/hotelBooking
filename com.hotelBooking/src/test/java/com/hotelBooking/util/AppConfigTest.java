package com.hotelBooking.util;

import static org.junit.Assert.assertEquals;

import org.junit.Test;

public class AppConfigTest {

	@Test
	public void systemPropertyUsesHotelbookPrefixAndOverridesFallback() {
		String propertyName = "hotelbook.db.username";
		String previousValue = System.getProperty(propertyName);
		try {
			System.setProperty(propertyName, "test-user");
			assertEquals("test-user", AppConfig.get("HOTELBOOK_DB_USERNAME", "fallback-user"));
		} finally {
			if (previousValue == null) {
				System.clearProperty(propertyName);
			} else {
				System.setProperty(propertyName, previousValue);
			}
		}
	}
}
