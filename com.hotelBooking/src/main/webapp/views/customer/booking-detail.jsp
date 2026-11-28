<%@ page contentType="text/html;charset=UTF-8" language="java" %>
	<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
		<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
			<!DOCTYPE html>
			<html lang="vi">

			<head>
				<%@ include file="/views/common/head.jsp" %>
					<title>Đơn đặt phòng #${booking.id} – HotelBook</title>
					<%@ include file="/views/customer/customer-style.jspf" %>
			</head>

			<body>
				<jsp:include page="/views/common/navbar.jsp" />

				<div class="hd-breadcrumb">
					<div class="hd-breadcrumb__inner">
						<a href="${pageContext.request.contextPath}/hotels"><i class="fa-solid fa-house"></i> Trang
							chủ</a>
						<span class="hd-breadcrumb__sep"><i class="fa-solid fa-chevron-right"></i></span>
						<a href="${pageContext.request.contextPath}/customer/booking/history">Lịch sử đặt phòng</a>
						<span class="hd-breadcrumb__sep"><i class="fa-solid fa-chevron-right"></i></span>
						<span class="hd-breadcrumb__current">Đơn #
							<c:out value="${booking.id}" />
						</span>
					</div>
				</div>

				<div class="bd-page" id="bookingDetailPage">
					<div class="bd-page__inner">

						<c:if test="${not empty param.msg}">
							<div class="bh-alert bh-alert--success"><i class="fa-solid fa-circle-check"></i>
								<c:out value="${param.msg}" />
							</div>
						</c:if>
						<c:if test="${not empty param.error}">
							<div class="bh-alert bh-alert--danger"><i class="fa-solid fa-circle-exclamation"></i>
								<c:out value="${param.error}" />
							</div>
						</c:if>

						<div class="bd-layout">

							<%-- ── LEFT: Booking Info ── --%>
								<div class="bd-main">

									<%-- Header --%>
										<div class="bd-card" id="bdHeader">
											<div class="bd-card__head">
												<h1 class="bd-title">
													<i class="fa-solid fa-receipt"></i>
													Đơn đặt phòng #
													<c:out value="${booking.id}" />
												</h1>
												<div class="bh-card__badges"> <span
														class="bh-status-badge                             <c:choose>                                 <c:when test='${booking.statusStr==\"
														PENDING\"}'>bh-status--pending</c:when>
														<c:when test='${booking.statusStr==\"CONFIRMED\"}'>
															bh-status--confirmed</c:when>
														<c:when test='${booking.statusStr==\"CHECKED_IN\"}'>
															bh-status--checkin</c:when>
														<c:when test='${booking.statusStr==\"COMPLETED\"}'>
															bh-status--completed</c:when>
														<c:when test='${booking.statusStr==\"CANCELLED\"}'>
															bh-status--cancelled</c:when>
														<c:otherwise>bh-status--rejected</c:otherwise>
														</c:choose>"> <c:choose>
															<c:when test="${booking.statusStr=='PENDING'}"><i
																	class="fa-solid fa-hourglass-half"></i> Ch&#7901;
																x&#225;c nh&#7853;n</c:when>
															<c:when test="${booking.statusStr=='CONFIRMED'}"><i
																	class="fa-solid fa-circle-check"></i> &#272;&#227;
																x&#225;c nh&#7853;n</c:when>
															<c:when test="${booking.statusStr=='CHECKED_IN'}"><i
																	class="fa-solid fa-door-open"></i> &#272;ang
																l&#432;u tr&#250;</c:when>
															<c:when test="${booking.statusStr=='COMPLETED'}"><i
																	class="fa-solid fa-star"></i> Ho&#224;n th&#224;nh
															</c:when>
															<c:when test="${booking.statusStr=='CANCELLED'}"><i
																	class="fa-solid fa-ban"></i> &#272;&#227; h&#7911;y
															</c:when>
															<c:otherwise><i class="fa-solid fa-circle-xmark"></i>
																B&#7883; t&#7915; ch&#7889;i</c:otherwise>
														</c:choose>
													</span>
													<c:choose>
														<c:when test="${booking.payment.statusStr=='PAID'}"> <span
																class="bh-pay-badge bh-pay--paid"> <i
																	class="fa-solid fa-circle-check"></i> &#272;&#227;
																thanh to&#225;n </span> </c:when>
														<c:when
															test="${booking.payment.statusStr=='REFUNDED' || booking.payment.statusStr=='PARTIALLY_REFUNDED'}">
															<span class="bh-pay-badge bh-pay--refunded"> <i
																	class="fa-solid fa-rotate-left"></i> Ho&#224;n
																ti&#7873;n </span>
														</c:when>
														<c:when
															test="${booking.statusStr=='CONFIRMED' || booking.statusStr=='CHECKED_IN'}">
															<span class="bh-pay-badge bh-pay--unpaid"> <i
																	class="fa-solid fa-clock"></i> Ch&#432;a thanh
																to&#225;n </span>
														</c:when>
													</c:choose>
												</div>
											</div>

											<%-- Hotel info --%>
												<div class="bd-card" id="bdHotelInfo">
													<h2 class="bd-card__title"><i class="fa-solid fa-hotel"></i> Thông
														tin khách sạn</h2>
													<div class="bd-info-row">
														<span class="bd-info-label">Khách sạn</span>
														<span class="bd-info-val"><strong>
																<c:out value="${booking.hotelName}" default="—" />
															</strong></span>
													</div>
													<div class="bd-info-row">
														<span class="bd-info-label"><i
																class="fa-solid fa-location-dot"></i> Địa chỉ</span>
														<span class="bd-info-val">
															<c:out value="${booking.hotelAddress}" default="—" />
														</span>
													</div>
													<div class="bd-info-row">
														<span class="bd-info-label"><i class="fa-solid fa-bed"></i> Loại
															phòng</span>
														<span class="bd-info-val">
															<c:out value="${booking.roomTypeName}" default="—" />
														</span>
													</div>
													<c:if test="${not empty assignedRoomNumber}">
														<div class="bd-info-row">
															<span class="bd-info-label"><i
																	class="fa-solid fa-door-open"></i> Phòng số</span>
															<span class="bd-info-val"
																style="font-weight:700; color:var(--primary);">
																<i class="fa-solid fa-key"
																	style="margin-right:4px;"></i>
																<c:out value="${assignedRoomNumber}" />
															</span>
														</div>
													</c:if>
													<%-- Thông tin liên hệ owner --%>
														<c:if
															test="${not empty booking.ownerPhone or not empty booking.ownerEmail}">
															<hr style="margin:10px 0;">
															<div
																style="font-size:.78rem; font-weight:700; color:#15803d; margin-bottom:8px;">
																<i class="fa-solid fa-user-tie"></i> Liên hệ khách sạn
															</div>
															<c:if test="${not empty booking.ownerPhone}">
																<div class="bd-info-row">
																	<span class="bd-info-label"><i
																			class="fa-solid fa-phone"></i> Điện
																		thoại</span>
																	<a href="tel:${booking.ownerPhone}"
																		class="bd-info-val"
																		style="color:#16a34a; font-weight:600;">
																		<c:out value="${booking.ownerPhone}" />
																	</a>
																</div>
															</c:if>
															<c:if test="${not empty booking.ownerEmail}">
																<div class="bd-info-row">
																	<span class="bd-info-label"><i
																			class="fa-solid fa-envelope"></i>
																		Email</span>
																	<a href="mailto:${booking.ownerEmail}"
																		class="bd-info-val"
																		style="color:#16a34a; font-size:.85rem;">
																		<c:out value="${booking.ownerEmail}" />
																	</a>
																</div>
															</c:if>
														</c:if>
												</div>

												<%-- Booking details --%>
													<div class="bd-card" id="bdDetails">
														<h2 class="bd-card__title"><i
																class="fa-solid fa-calendar-days"></i> Chi tiết đặt
															phòng</h2>

														<div class="bd-dates-display">
															<div class="bd-date-block">
																<div class="bd-date-block__label"><i
																		class="fa-solid fa-plane-arrival"></i> Nhận
																	phòng</div>
																<div class="bd-date-block__val">
																	<c:out value="${booking.checkIn}" default="—" />
																</div>
															</div>
															<div class="bd-date-block__arrow">
																<i class="fa-solid fa-arrow-right-long"></i>
																<c:if test="${booking.nights > 0}">
																	<span class="bd-nights-pill">
																		<c:out value="${booking.nights}" /> đêm
																	</span>
																</c:if>
															</div>
															<div class="bd-date-block">
																<div class="bd-date-block__label"><i
																		class="fa-solid fa-plane-departure"></i> Trả
																	phòng</div>
																<div class="bd-date-block__val">
																	<c:out value="${booking.checkOut}" default="—" />
																</div>
															</div>
														</div>

														<div class="bd-info-grid">
															<div class="bd-info-row">
																<span class="bd-info-label">Ngày đặt</span>
																<span class="bd-info-val">
																	<c:out value="${booking.createdAt}" default="—" />
																</span>
															</div>
															<div class="bd-info-row">
																<span class="bd-info-label">Số phòng</span>
																<span class="bd-info-val">
																	<c:out value="${booking.numRooms}" default="1" />
																	phòng
																</span>
															</div>
															<div class="bd-info-row">
																<span class="bd-info-label">Số khách</span>
																<span class="bd-info-val">
																	<c:out value="${booking.numGuests}" default="—" />
																	người
																</span>
															</div>
															<c:if test="${not empty booking.specialRequest}">
																<div class="bd-info-row bd-info-row--full">
																	<span class="bd-info-label">Yêu cầu đặc biệt</span>
																	<span class="bd-info-val">
																		<c:out value="${booking.specialRequest}" />
																	</span>
																</div>
															</c:if>
														</div>
													</div>

													<%-- Cancel reason --%>
														<c:if test="${not empty booking.cancelReason}">
															<div class="bd-card bd-card--warning" id="bdCancelReason">
																<i class="fa-solid fa-circle-info"
																	style="color:var(--warning)"></i>
																<strong>Lý do:</strong>
																<c:out value="${booking.cancelReason}" />
															</div>
														</c:if>

														<%-- Actions --%>
															<div class="bd-actions" id="bdActions">
																<a href="${pageContext.request.contextPath}/customer/booking/history"
																	class="bh-btn bh-btn--outline">
																	<i class="fa-solid fa-arrow-left"></i> Quay lại
																</a>

																<%-- ✅ NÚT CHECK-IN ONLINE --%>
																	<c:set var="isPartiallyPaid"
																		value="${not empty booking.payment and booking.payment.statusStr == 'PAID' and booking.payment.amount < booking.totalPrice}" />
																	<c:if
																		test="${booking.statusStr=='CONFIRMED' and canCheckIn}">
																		<c:choose>
																			<c:when test="${isPartiallyPaid}">
																				<span
																					style="font-size:.82rem; color:#b45309; font-weight:600; padding:10px 0; display:block;">
																					<i
																						class="fa-solid fa-triangle-exclamation"></i>
																					Vui lòng thanh toán phần tiền còn
																					lại tại quầy trước khi Check-in
																				</span>
																			</c:when>
																			<c:otherwise>
																				<form method="post"
																					action="${pageContext.request.contextPath}/customer/booking/checkin"
																					style="display:inline;"
																					onsubmit="return confirm('Xác nhận check-in online cho đơn #${booking.id}?')">
																					<input type="hidden"
																						name="bookingId"
																						value="${booking.id}">
																					<button type="submit" style="background:linear-gradient(135deg,#0057b8,#003580);color:#fff;border:none;
                                               padding:10px 20px;border-radius:10px;font-size:.9rem;font-weight:700;
                                               cursor:pointer;display:inline-flex;align-items:center;gap:7px;
                                               box-shadow:0 2px 12px rgba(0,53,128,.3);" id="btnCheckIn">
																						<i
																							class="fa-solid fa-door-open"></i>
																						Check-in Online
																					</button>
																				</form>
																			</c:otherwise>
																		</c:choose>
																	</c:if>
																	<%-- Thông báo nếu chưa đến ngày --%>
																		<c:if
																			test="${booking.statusStr=='CONFIRMED' and !canCheckIn}">
																			<span
																				style="font-size:.82rem; color:#6b7280; font-style:italic; padding:10px 0; display:block;">
																				<i class="fa-solid fa-clock"></i>
																				Check-in online khả dụng vào ngày nhận
																				phòng
																			</span>
																		</c:if>

																		<c:if
																			test="${(booking.statusStr=='PENDING' || booking.statusStr=='CONFIRMED') && booking.payment.statusStr!='PAID' && booking.payment.statusStr!='PARTIALLY_REFUNDED'}">
																			<form method="post"
																				action="${pageContext.request.contextPath}/customer/booking/cancel"
																				id="cancelForm"
																				onsubmit="return confirm('Bạn có chắc muốn hủy đơn đặt phòng này không?')">
																				<input type="hidden" name="bookingId"
																					value="${booking.id}">
																				<div class="bd-cancel-field">
																					<label for="reason">Lý do hủy (tùy
																						chọn)</label>
																					<input type="text" id="reason"
																						name="reason"
																						class="bd-cancel-input"
																						placeholder="Thay đổi kế hoạch...">
																				</div>
																				<button type="submit"
																					class="bh-btn bh-btn--danger">
																					<i class="fa-solid fa-ban"></i> Hủy
																					đặt phòng
																				</button>
																			</form>
																		</c:if>
																		<c:if
																			test="${(booking.statusStr=='PENDING' || booking.statusStr=='CONFIRMED') && (booking.payment.statusStr=='PAID' || booking.payment.statusStr=='PARTIALLY_REFUNDED')}">
																			<p class="text-muted small">Đơn đã thanh toán. Vui lòng liên hệ khách sạn để xử lý yêu cầu hủy và hoàn tiền.</p>
																		</c:if>

																		<c:if test="${booking.statusStr=='COMPLETED'}">
																			<a href="${pageContext.request.contextPath}/customer/review/write?bookingId=${booking.id}"
																				class="bh-btn bh-btn--review">
																				<i class="fa-solid fa-star"></i> Viết
																				đánh giá
																			</a>
																		</c:if>

																		<%-- Nút Gửi Khiếu nại --%>
																			<c:if test="${(booking.statusStr=='CONFIRMED' || booking.statusStr=='CHECKED_IN' || booking.statusStr=='COMPLETED')
                              && !hasComplaint}">
																				<a href="${pageContext.request.contextPath}/customer/complaints/submit?bookingId=${booking.id}"
																					class="bh-btn bh-btn--complaint"
																					id="btnComplaint">
																					<i
																						class="fa-solid fa-triangle-exclamation"></i>
																					Gửi khiếu nại
																				</a>
																			</c:if>

																			<c:if test="${hasComplaint}">
																				<span class="bh-badge-complaint"
																					id="badgeComplaint">
																					<i
																						class="fa-solid fa-circle-check"></i>
																					Đã gửi khiếu nại
																				</span>
																			</c:if>
															</div>


										</div>
										<%-- /bd-main --%>

											<%-- ── RIGHT: Price Summary ── --%>
												<aside class="bd-sidebar" id="bdSidebar">
													<div class="bd-price-card" id="bdPriceCard">
														<div class="bd-price-card__header">
															<i class="fa-solid fa-receipt"></i> Tóm tắt thanh toán
														</div>
														<div class="bd-price-card__body">
															<div class="bd-price-row">
																<span>Giá phòng / đêm</span>
																<span>
																	<c:if
																		test="${booking.nights > 0 && booking.totalPrice > 0}">
																		<fmt:formatNumber
																			value="${booking.totalPrice / booking.nights}"
																			type="number" groupingUsed="true"
																			maxFractionDigits="0" />đ
																	</c:if>
																</span>
															</div>
															<c:if test="${booking.nights > 0}">
																<div class="bd-price-row">
																	<span>Số đêm</span>
																	<span>
																		<c:out value="${booking.nights}" /> đêm
																	</span>
																</div>
															</c:if>
															<c:if test="${booking.numRooms > 1}">
																<div class="bd-price-row">
																	<span>Số phòng</span>
																	<span>
																		<c:out value="${booking.numRooms}" /> phòng
																	</span>
																</div>
															</c:if>
															<div class="bd-price-total">
																<span>Tổng cộng</span>
																<span class="bd-price-total__val">
																	<fmt:formatNumber value="${booking.totalPrice}"
																		type="number" groupingUsed="true" />đ
																</span>
															</div>
															<p class="bd-price-note">Đã bao gồm thuế &amp; phí dịch vụ
															</p>
														</div>
													</div>

													<%-- Pay Now button --%>
														<c:if test="${(booking.statusStr=='CONFIRMED')
                          && (empty booking.payment || booking.payment.statusStr=='PENDING'
                              || booking.payment.statusStr=='FAILED')}">
															<a href="${pageContext.request.contextPath}/customer/payment/process?bookingId=${booking.id}"
																class="bh-btn form-submit-btn" id="btnPayNow"
																style="display:block;text-align:center;margin-top:1rem;padding:.75rem;">
																<i class="fa-solid fa-credit-card"></i> Thanh toán ngay
															</a>
														</c:if>
														<c:if test="${booking.statusStr=='PENDING'}">
															<div style="margin-top:1rem;padding:.7rem 1rem;background:#fef3c7;border:1px solid #fde68a;
                            border-radius:8px;color:#d97706;font-size:.85rem;text-align:center;">
																<i class="fa-solid fa-hourglass-half"></i> Vui lòng chờ
																khách sạn xác nhận để có thể thanh toán.
															</div>
														</c:if>
														<c:if
															test="${not empty booking.payment && booking.payment.statusStr=='PAID'}">
															<div style="margin-top:1rem;padding:.7rem 1rem;background:#f0fdf4;border:1px solid #bbf7d0;
                            border-radius:8px;color:#16a34a;font-size:.85rem;text-align:center;">
																<div style="font-weight:700;">
																	<i class="fa-solid fa-circle-check"></i> Đã thanh
																	toán:
																	<fmt:formatNumber value="${booking.payment.amount}"
																		type="number" groupingUsed="true" />đ
																</div>
																<c:if
																	test="${booking.totalPrice > booking.payment.amount}">
																	<div
																		style="margin-top:0.4rem;font-size:0.82rem;color:#15803d;border-top:1px dashed #bbf7d0;padding-top:0.4rem;">
																		Còn lại <strong style="color:#b45309;">
																			<fmt:formatNumber
																				value="${booking.totalPrice - booking.payment.amount}"
																				type="number" groupingUsed="true" />đ
																		</strong> thanh toán khi Check-in
																	</div>
																</c:if>
															</div>
														</c:if>

														<div class="bd-help-card" id="bdHelpCard">
															<div class="hd-trust-item"><i
																	class="fa-solid fa-headset"></i> <span>Hỗ trợ
																	24/7</span></div>
															<div class="hd-trust-item"><i
																	class="fa-solid fa-shield-halved"></i> <span>Thanh
																	toán bảo mật</span></div>
														</div>
												</aside>

								</div>
						</div>
					</div>

					<jsp:include page="/views/common/footer.jsp" />
			</body>

			</html>