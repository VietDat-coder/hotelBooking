package com.hotelBooking.util;

import java.net.URLEncoder;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.nio.charset.StandardCharsets;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.Map;
import java.util.TreeMap;

import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;


public final class VNPayUtil {

	private static final String VNP_PAY_URL = AppConfig.get("HOTELBOOK_VNPAY_URL",
			"https://sandbox.vnpayment.vn/paymentv2/vpcpay.html");
	private static final String VNP_TMN_CODE = AppConfig.get("HOTELBOOK_VNPAY_TMN_CODE", "");
	private static final String VNP_HASH_SECRET = AppConfig.get("HOTELBOOK_VNPAY_HASH_SECRET", "");
	private static final String VNP_RETURN_URL = AppConfig.get("HOTELBOOK_VNPAY_RETURN_URL", "");
	private static final String VNP_VERSION = "2.1.0";
	private static final String VNP_COMMAND = "pay";
	private static final String VNP_CURR_CODE = "VND";
	private static final String VNP_LOCALE = "vn";
	
	private VNPayUtil() {
	}

	public static BigDecimal parseScaledAmount(String scaledAmount) {
		try {
			long value = Long.parseLong(scaledAmount);
			if (value <= 0 || value % 100 != 0) {
				throw new IllegalArgumentException("Invalid VNPay amount.");
			}
			return BigDecimal.valueOf(value / 100);
		} catch (NumberFormatException e) {
			throw new IllegalArgumentException("Invalid VNPay amount.", e);
		}
	}

	public static long toGatewayAmount(BigDecimal amount) {
		if (amount == null || amount.signum() <= 0) {
			throw new IllegalArgumentException("Payment amount must be positive.");
		}
		long value = amount.setScale(0, RoundingMode.HALF_UP).longValueExact();
		if (value <= 0 || value > Long.MAX_VALUE / 100) {
			throw new IllegalArgumentException("Payment amount is out of range.");
		}
		return value;
	}


	public static String buildPaymentUrl(int bookingId, long amount, String orderInfo, String ipAddr) throws Exception {
		if (VNP_RETURN_URL.isEmpty()) {
			throw new IllegalStateException("VNPay return URL is not configured.");
		}
		return buildPaymentUrl(bookingId, amount, orderInfo, ipAddr, VNP_RETURN_URL);
	}

	public static String getConfiguredReturnUrl(javax.servlet.http.HttpServletRequest request) {
		if (!VNP_RETURN_URL.isEmpty()) {
			return VNP_RETURN_URL;
		}
		int port = request.getServerPort();
		String authority = request.getServerName();
		if (!(("http".equalsIgnoreCase(request.getScheme()) && port == 80)
				|| ("https".equalsIgnoreCase(request.getScheme()) && port == 443))) {
			authority += ":" + port;
		}
		return request.getScheme() + "://" + authority + request.getContextPath()
				+ "/customer/payment/vnpay-return";
	}

	public static String buildPaymentUrl(int bookingId, long amount, String orderInfo, String ipAddr, String returnUrl)
			throws Exception {
		return createPaymentRequest(bookingId, amount, orderInfo, ipAddr, returnUrl).getUrl();
	}

	public static PaymentRequest createPaymentRequest(int bookingId, long amount, String orderInfo, String ipAddr,
			String returnUrl) throws Exception {
		if (VNP_TMN_CODE.isEmpty() || VNP_HASH_SECRET.isEmpty()) {
			throw new IllegalStateException("VNPay credentials are not configured.");
		}
		if (amount <= 0 || amount > Long.MAX_VALUE / 100) {
			throw new IllegalArgumentException("Payment amount must be positive.");
		}


		String txnRef = bookingId + "-" + System.currentTimeMillis();

		String createDate = LocalDateTime.now().format(DateTimeFormatter.ofPattern("yyyyMMddHHmmss"));

		Map<String, String> params = new TreeMap<>();
		params.put("vnp_Version", VNP_VERSION);
		params.put("vnp_Command", VNP_COMMAND);
		params.put("vnp_TmnCode", VNP_TMN_CODE);
		params.put("vnp_Amount", String.valueOf(amount * 100)); 
		params.put("vnp_CurrCode", VNP_CURR_CODE);
		params.put("vnp_TxnRef", txnRef);
		params.put("vnp_OrderInfo", orderInfo);
		params.put("vnp_OrderType", "other");
		params.put("vnp_Locale", VNP_LOCALE);
		params.put("vnp_ReturnUrl", returnUrl);
		params.put("vnp_IpAddr", ipAddr);
		params.put("vnp_CreateDate", createDate);


		String hashData = buildHashData(params);


		String secureHash = hmacSHA512(VNP_HASH_SECRET, hashData);

		String queryString = buildQueryString(params);
		return new PaymentRequest(txnRef, VNP_PAY_URL + "?" + queryString + "&vnp_SecureHash=" + secureHash);
	}

	public static final class PaymentRequest {
		private final String transactionReference;
		private final String url;

		private PaymentRequest(String transactionReference, String url) {
			this.transactionReference = transactionReference;
			this.url = url;
		}

		public String getTransactionReference() {
			return transactionReference;
		}

		public String getUrl() {
			return url;
		}
	}


	public static boolean verifyReturnSignature(Map<String, String[]> params) {
		String receivedHash = getSingle(params, "vnp_SecureHash");
		if (receivedHash == null || receivedHash.isEmpty()) {
			return false;
		}

		Map<String, String> fields = new TreeMap<>();
		for (Map.Entry<String, String[]> e : params.entrySet()) {
			String key = e.getKey();
			if ("vnp_SecureHash".equals(key) || "vnp_SecureHashType".equals(key)) {
				continue;
			}
			String val = (e.getValue() != null && e.getValue().length > 0) ? e.getValue()[0] : "";
			fields.put(key, val);
		}

		try {
			String hashData = buildHashData(fields);
			String computedHash = hmacSHA512(VNP_HASH_SECRET, hashData);
			return computedHash.equalsIgnoreCase(receivedHash);
		} catch (Exception e) {
			return false;
		}
	}


	public static String getResponseCode(Map<String, String[]> params) {
		return getSingle(params, "vnp_ResponseCode");
	}

	public static String getTransactionNo(Map<String, String[]> params) {
		return getSingle(params, "vnp_TransactionNo");
	}

	public static String getTxnRef(Map<String, String[]> params) {
		return getSingle(params, "vnp_TxnRef");
	}

	public static int extractBookingId(String txnRef) {
		if (txnRef == null) {
			return 0;
		}
		try {
			return Integer.parseInt(txnRef.split("-")[0]);
		} catch (Exception e) {
			return 0;
		}
	}



	public static String getClientIp(javax.servlet.http.HttpServletRequest req) {
		String ip = req.getHeader("X-Forwarded-For");
		if (ip == null || ip.isEmpty() || "unknown".equalsIgnoreCase(ip)) {
			ip = req.getHeader("Proxy-Client-IP");
		}
		if (ip == null || ip.isEmpty() || "unknown".equalsIgnoreCase(ip)) {
			ip = req.getHeader("WL-Proxy-Client-IP");
		}
		if (ip == null || ip.isEmpty() || "unknown".equalsIgnoreCase(ip)) {
			ip = req.getRemoteAddr();
		}
		if (ip != null && ip.contains(",")) {
			ip = ip.split(",")[0].trim();
		}
		return ip != null ? ip : "127.0.0.1";
	}

	// ── Private helpers ───────────────────────────────────────


	private static String buildHashData(Map<String, String> params) throws Exception {
		StringBuilder sb = new StringBuilder();
		for (Map.Entry<String, String> e : params.entrySet()) {
			String key = e.getKey();
			String val = e.getValue();
			if (val != null && !val.isEmpty()) {
				if (sb.length() > 0) {
					sb.append('&');
				}
				sb.append(key).append('=').append(URLEncoder.encode(val, StandardCharsets.US_ASCII.name()));
			}
		}
		return sb.toString();
	}


	private static String buildQueryString(Map<String, String> params) throws Exception {
		StringBuilder sb = new StringBuilder();
		for (Map.Entry<String, String> e : params.entrySet()) {
			String key = e.getKey();
			String val = e.getValue();
			if (val != null && !val.isEmpty()) {
				if (sb.length() > 0) {
					sb.append('&');
				}
				sb.append(URLEncoder.encode(key, StandardCharsets.US_ASCII.name())).append('=')
						.append(URLEncoder.encode(val, StandardCharsets.US_ASCII.name()));
			}
		}
		return sb.toString();
	}

	private static String hmacSHA512(String key, String data) throws Exception {
		Mac mac = Mac.getInstance("HmacSHA512");
		mac.init(new SecretKeySpec(key.getBytes(StandardCharsets.UTF_8), "HmacSHA512"));
		byte[] bytes = mac.doFinal(data.getBytes(StandardCharsets.UTF_8));
		StringBuilder hex = new StringBuilder();
		for (byte b : bytes) {
			hex.append(String.format("%02x", b));
		}
		return hex.toString();
	}

	private static String getSingle(Map<String, String[]> params, String key) {
		String[] arr = params.get(key);
		return (arr != null && arr.length > 0) ? arr[0] : null;
	}
}
