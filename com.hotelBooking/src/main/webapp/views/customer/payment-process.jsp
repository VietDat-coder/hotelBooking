<%@ page contentType="text/html;charset=UTF-8" language="java" %>
	<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
		<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
			<!DOCTYPE html>
			<html lang="vi">

			<head>
				<%@ include file="/views/common/head.jsp" %>
					<title>Thanh toán – HotelBook</title>
					<style>
						/* ── VNPay Payment Page ── */
						.pay-wrap {
							min-height: calc(100vh - 120px);
							display: flex;
							align-items: center;
							justify-content: center;
							padding: 2rem 1rem;
							background: linear-gradient(135deg, #f0f4ff 0%, #faf5ff 100%)
						}

						.pay-card {
							background: #fff;
							border-radius: 20px;
							box-shadow: 0 8px 40px rgba(0, 0, 0, .1);
							width: 100%;
							max-width: 520px;
							overflow: hidden
						}

						/* Header */
						.pay-header {
							background: linear-gradient(135deg, #003580, #0066cc);
							padding: 1.75rem 2rem;
							color: #fff;
							display: flex;
							align-items: center;
							gap: 1rem
						}

						.pay-header-icon {
							width: 52px;
							height: 52px;
							border-radius: 14px;
							background: rgba(255, 255, 255, .2);
							display: flex;
							align-items: center;
							justify-content: center;
							font-size: 1.4rem
						}

						.pay-header-text h1 {
							font-size: 1.2rem;
							font-weight: 800;
							margin: 0
						}

						.pay-header-text p {
							font-size: .82rem;
							color: rgba(255, 255, 255, .75);
							margin: .2rem 0 0
						}

						/* Body */
						.pay-body {
							padding: 1.75rem 2rem
						}

						/* Booking summary box */
						.pay-summary {
							background: #f8fafc;
							border: 1px solid #e5e7eb;
							border-radius: 12px;
							padding: 1rem 1.25rem;
							margin-bottom: 1.25rem
						}

						.pay-summary-row {
							display: flex;
							justify-content: space-between;
							align-items: center;
							font-size: .88rem;
							padding: .3rem 0
						}

						.pay-summary-row:not(:last-child) {
							border-bottom: 1px dashed #e5e7eb
						}

						.pay-summary-row .lbl {
							color: #6b7280
						}

						.pay-summary-row .val {
							font-weight: 600;
							color: #1f2937
						}

						/* Total amount */
						.pay-total {
							display: flex;
							justify-content: space-between;
							align-items: center;
							padding: 1rem 1.25rem;
							background: linear-gradient(135deg, #eff6ff, #eef2ff);
							border-radius: 12px;
							border: 1px solid #dbeafe;
							margin-bottom: 1.5rem
						}

						.pay-total .lbl {
							color: #374151;
							font-size: .9rem;
							font-weight: 600
						}

						.pay-total .amt {
							font-size: 1.6rem;
							font-weight: 800;
							color: #003580
						}

						/* VNPay button */
						.btn-vnpay {
							display: flex;
							align-items: center;
							justify-content: center;
							gap: .6rem;
							width: 100%;
							padding: .9rem 1.5rem;
							border: none;
							border-radius: 12px;
							cursor: pointer;
							background: linear-gradient(135deg, #003580, #0052b4);
							color: #fff;
							font-size: 1rem;
							font-weight: 700;
							text-decoration: none;
							transition: all .2s;
							box-shadow: 0 4px 15px rgba(0, 53, 128, .3)
						}

						.btn-vnpay:hover {
							background: linear-gradient(135deg, #002660, #003e8a);
							box-shadow: 0 6px 20px rgba(0, 53, 128, .4);
							transform: translateY(-1px)
						}

						.btn-vnpay:active {
							transform: translateY(0)
						}

						.btn-vnpay-logo {
							height: 22px;
							vertical-align: middle
						}

						/* Cancel button */
						.btn-cancel {
							display: flex;
							align-items: center;
							justify-content: center;
							gap: .5rem;
							width: 100%;
							padding: .75rem;
							border: 1.5px solid #e5e7eb;
							border-radius: 12px;
							background: #fff;
							color: #6b7280;
							font-size: .9rem;
							font-weight: 500;
							text-decoration: none;
							margin-top: .75rem;
							transition: all .15s
						}

						.btn-cancel:hover {
							background: #f9fafb;
							border-color: #d1d5db;
							color: #374151
						}

						/* Secure badge */
						.pay-secure {
							display: flex;
							align-items: center;
							justify-content: center;
							gap: .4rem;
							color: #6b7280;
							font-size: .78rem;
							margin-top: 1rem;
							text-align: center
						}

						.pay-secure i {
							color: #16a34a
						}

						/* VNPay info box */
						.pay-info {
							background: #fef9c3;
							border: 1px solid #fde047;
							border-radius: 10px;
							padding: .75rem 1rem;
							font-size: .82rem;
							color: #854d0e;
							display: flex;
							gap: .5rem;
							align-items: flex-start;
							margin-bottom: 1.25rem
						}

						/* Error/Success alerts */
						.pay-alert {
							border-radius: 10px;
							padding: .75rem 1rem;
							font-size: .85rem;
							margin-bottom: 1.25rem;
							display: flex;
							align-items: center;
							gap: .5rem
						}

						.pay-alert--error {
							background: #fee2e2;
							border: 1px solid #fecaca;
							color: #991b1b
						}

						.pay-alert--success {
							background: #dcfce7;
							border: 1px solid #bbf7d0;
							color: #166534
						}
					</style>
					<%@ include file="/views/customer/customer-style.jspf" %>
			</head>

			<body>
				<jsp:include page="/views/common/navbar.jsp" />

				<div class="pay-wrap" id="paymentWrap">
					<div class="pay-card" id="paymentCard">

						<%-- Header --%>
							<div class="pay-header">
								<div class="pay-header-icon"><i class="fa-solid fa-credit-card"></i></div>
								<div class="pay-header-text">
									<h1>Thanh toán đặt phòng</h1>
									<p>Được bảo mật bởi cổng thanh toán VNPay</p>
								</div>
							</div>

							<div class="pay-body">

								<%-- Error/Success message --%>
									<c:if test="${not empty param.error}">
										<div class="pay-alert pay-alert--error" id="payError">
											<i class="fa-solid fa-circle-exclamation"></i>
											<span>${param.error}</span>
										</div>
									</c:if>
									<c:if test="${not empty param.msg}">
										<div class="pay-alert pay-alert--success" id="payMsg">
											<i class="fa-solid fa-circle-check"></i>
											<span>${param.msg}</span>
										</div>
									</c:if>

									<%-- Sandbox notice --%>
										<div class="pay-info">
											<i class="fa-solid fa-flask" style="flex-shrink:0;margin-top:.1rem;"></i>
											<span>
												<strong>Môi trường Sandbox VNPay</strong> – Dùng thẻ test:<br>
												Số thẻ: <code>9704198526191432198</code> · Tên:
												<code>NGUYEN VAN A</code>
												· Ngày hiệu lực: <code>07/15</code> · OTP: <code>260703</code>
											</span>
										</div>

										<%-- Booking summary --%>
											<div class="pay-summary" id="bookingSummary">
												<div class="pay-summary-row">
													<span class="lbl"><i class="fa-solid fa-hotel"></i> Khách sạn</span>
													<span class="val">
														<c:out value="${booking.hotelName}" />
													</span>
												</div>
												<div class="pay-summary-row">
													<span class="lbl"><i class="fa-solid fa-bed"></i> Loại phòng</span>
													<span class="val">
														<c:out value="${booking.roomTypeName}" />
													</span>
												</div>
												<div class="pay-summary-row">
													<span class="lbl"><i class="fa-solid fa-calendar-check"></i>
														Check-in</span>
													<span class="val">${booking.checkIn}</span>
												</div>
												<div class="pay-summary-row">
													<span class="lbl"><i class="fa-solid fa-calendar-xmark"></i>
														Check-out</span>
													<span class="val">${booking.checkOut}</span>
												</div>
												<div class="pay-summary-row">
													<span class="lbl"><i class="fa-solid fa-hashtag"></i> Mã đơn</span>
													<span class="val"
														style="color:#0066cc;font-weight:700;">#${booking.id}</span>
												</div>
											</div>

											<%-- Total --%>
												<div class="pay-total">
													<div>
														<span class="lbl">
															<c:choose>
																<c:when test="${isDeposit}">Số tiền cần đặt cọc (30%)
																</c:when>
																<c:otherwise>Tổng thanh toán</c:otherwise>
															</c:choose>
														</span>
														<c:if test="${isDeposit}">
															<div
																style="font-size:0.8rem;color:#6b7280;margin-top:0.2rem">
																Tổng đơn:
																<fmt:formatNumber value="${booking.totalPrice}"
																	type="number" groupingUsed="true" />đ
															</div>
														</c:if>
													</div>
													<span class="amt">
														<fmt:formatNumber value="${amountToPay}" type="number"
															groupingUsed="true" />đ
													</span>
												</div>

												<%-- VNPay Submit button --%>
													<form method="post"
														action="${pageContext.request.contextPath}/customer/payment/vnpay-create"
														id="vnpayForm">
														<input type="hidden" name="bookingId" value="${booking.id}">
														<button type="submit" class="btn-vnpay" id="btnVnpay">
															<i class="fa-solid fa-lock"></i>
															Thanh toán qua
															<img src="https://sandbox.vnpayment.vn/images/ico/vnpay-logo-2.png"
																alt="VNPay" class="btn-vnpay-logo"
																onerror="this.style.display='none'">
															VNPay
														</button>
													</form>

													<%-- Cancel --%>
														<a href="${pageContext.request.contextPath}/customer/booking/detail?id=${booking.id}"
															class="btn-cancel" id="btnPayCancel">
															<i class="fa-solid fa-arrow-left"></i> Hủy, quay lại chi
															tiết đơn
														</a>

														<%-- Secure notice --%>
															<div class="pay-secure">
																<i class="fa-solid fa-shield-halved"></i>
																Giao dịch được mã hóa SSL & xác thực bởi VNPay
															</div>

							</div><%-- /.pay-body --%>
					</div><%-- /.pay-card --%>
				</div><%-- /.pay-wrap --%>

					<jsp:include page="/views/common/footer.jsp" />
			</body>

			</html>