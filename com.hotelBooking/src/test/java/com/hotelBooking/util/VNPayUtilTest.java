package com.hotelBooking.util;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertThrows;

import java.math.BigDecimal;

import org.junit.Test;

public class VNPayUtilTest {

	@Test
	public void parsesGatewayAmountFromHundredths() {
		assertEquals(new BigDecimal("12345"), VNPayUtil.parseScaledAmount("1234500"));
	}

	@Test
	public void rejectsMalformedOrNonVndGatewayAmounts() {
		assertThrows(IllegalArgumentException.class, () -> VNPayUtil.parseScaledAmount("123451"));
		assertThrows(IllegalArgumentException.class, () -> VNPayUtil.parseScaledAmount("invalid"));
		assertThrows(IllegalArgumentException.class, () -> VNPayUtil.parseScaledAmount("0"));
	}

	@Test
	public void roundsToAnIntegerVndAmountAndRejectsNonPositiveAmounts() {
		assertEquals(31L, VNPayUtil.toGatewayAmount(new BigDecimal("30.5")));
		assertThrows(IllegalArgumentException.class, () -> VNPayUtil.toGatewayAmount(BigDecimal.ZERO));
	}
}
