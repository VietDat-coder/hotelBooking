package com.hotelBooking.controller;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertFalse;
import static org.junit.Assert.assertNotNull;
import static org.junit.Assert.assertNull;
import static org.junit.Assert.assertTrue;

import java.math.BigDecimal;
import java.time.LocalDate;

import org.junit.Test;

public class HotelServletTest {

	@Test
	public void parseFilterIntegerUsesDefaultOnlyForBlankValues() {
		assertEquals(0, HotelServlet.parseFilterInteger(" ", 0));
		assertEquals(5, HotelServlet.parseFilterInteger(" 5 ", 0));
	}

	@Test(expected = IllegalArgumentException.class)
	public void parseFilterIntegerRejectsMalformedValues() {
		HotelServlet.parseFilterInteger("abc", 0);
	}

	@Test
	public void parseFilterPriceAcceptsBlankAndNonNegativeValues() {
		assertNull(HotelServlet.parseFilterPrice(" "));
		assertEquals(new BigDecimal("125000.50"), HotelServlet.parseFilterPrice(" 125000.50 "));
	}

	@Test(expected = NumberFormatException.class)
	public void parseFilterPriceRejectsMalformedValues() {
		HotelServlet.parseFilterPrice("not-a-price");
	}

	@Test(expected = IllegalArgumentException.class)
	public void parseFilterPriceRejectsNegativeValues() {
		HotelServlet.parseFilterPrice("-1");
	}

	@Test
	public void priceRangeAllowsOpenBoundsAndRejectsInvertedRanges() {
		assertTrue(HotelServlet.isValidPriceRange(null, new BigDecimal("500000")));
		assertTrue(HotelServlet.isValidPriceRange(new BigDecimal("500000"), null));
		assertTrue(HotelServlet.isValidPriceRange(new BigDecimal("500000"), BigDecimal.ZERO));
		assertTrue(HotelServlet.isValidPriceRange(new BigDecimal("500000"), new BigDecimal("500000")));
		assertFalse(HotelServlet.isValidPriceRange(new BigDecimal("500001"), new BigDecimal("500000")));
	}

	@Test
	public void filterOptionsAreRestrictedToSupportedValues() {
		assertTrue(HotelServlet.isAllowedThreshold(0));
		assertTrue(HotelServlet.isAllowedThreshold(1));
		assertTrue(HotelServlet.isAllowedThreshold(2));
		assertTrue(HotelServlet.isAllowedThreshold(3));
		assertTrue(HotelServlet.isAllowedThreshold(4));
		assertTrue(HotelServlet.isAllowedThreshold(5));
		assertFalse(HotelServlet.isAllowedThreshold(6));
		assertTrue(HotelServlet.isAllowedRatingThreshold(0));
		assertTrue(HotelServlet.isAllowedRatingThreshold(2));
		assertTrue(HotelServlet.isAllowedRatingThreshold(3));
		assertTrue(HotelServlet.isAllowedRatingThreshold(4));
		assertTrue(HotelServlet.isAllowedRatingThreshold(5));
		assertFalse(HotelServlet.isAllowedRatingThreshold(1));
		assertTrue(HotelServlet.isAllowedSortOption(""));
		assertTrue(HotelServlet.isAllowedSortOption("price_asc"));
		assertFalse(HotelServlet.isAllowedSortOption("unexpected"));
	}

	@Test
	public void stayDatesRequireAValidFutureRange() {
		LocalDate today = LocalDate.of(2026, 12, 10);
		assertNull(HotelServlet.validateStayDates("", "", today));
		assertNull(HotelServlet.validateStayDates("2026-12-10", "2026-12-11", today));
		assertNotNull(HotelServlet.validateStayDates("2026-12-10", "", today));
		assertNotNull(HotelServlet.validateStayDates("invalid", "2026-12-11", today));
		assertNotNull(HotelServlet.validateStayDates("2026-12-09", "2026-12-11", today));
		assertNotNull(HotelServlet.validateStayDates("2026-12-10", "2026-12-10", today));
	}
}
