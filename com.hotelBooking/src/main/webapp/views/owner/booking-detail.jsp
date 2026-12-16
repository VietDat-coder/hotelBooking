<%@ page pageEncoding="UTF-8" %>
	<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
		<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
			<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
				<!DOCTYPE html>
				<html lang="vi">

				<head>
					<title>Chi tiết đặt phòng #${booking.id} – Owner</title>
					<%@ include file="/views/common/head.jsp" %>
						<link rel="stylesheet"
							href="${pageContext.request.contextPath}/static/css/booking-detail.css?v=3">

				</head>

				<body>
					<%@ include file="/views/common/navbar-owner.jsp" %>

						<div class="container" style="max-width:920px; padding-top:32px; padding-bottom:48px;">

							<%-- Breadcrumb --%>
								<nav style="margin-bottom:20px; font-size:.85rem; color:#6b7280;">
									<a href="${pageContext.request.contextPath}/owner/bookings" style="color:#003580;">
										<i class="fa-solid fa-arrow-left"></i> Quản lý đặt phòng
									</a>
									<span style="margin:0 8px;">/</span>
									<span>Chi tiết đơn #${booking.id}</span>
								</nav>

								<%-- Messages --%>
									<c:if test="${not empty param.msg}">
										<div style="background:#dcfce7;border:1px solid #86efac;border-radius:10px;padding:.8rem 1rem;
                    color:#166534;font-size:.88rem;margin-bottom:1.25rem;display:flex;align-items:center;gap:.5rem;">
											<i class="fa-solid fa-circle-check"></i>
											<c:out value="${param.msg}" />
										</div>
									</c:if>
									<c:if test="${not empty param.error}">
										<div style="background:#fee2e2;border:1px solid #fca5a5;border-radius:10px;padding:.8rem 1rem;
                    color:#991b1b;font-size:.88rem;margin-bottom:1.25rem;display:flex;align-items:center;gap:.5rem;">
											<i class="fa-solid fa-circle-exclamation"></i>
											<c:out value="${param.error}" />
										</div>
									</c:if>

									<%-- Detect owner-booked: specialRequest bắt đầu bằng [Đặt bởi Owner --%>
										<c:set var="isOwnerBooked"
											value="${not empty booking.specialRequest and fn:indexOf(booking.specialRequest, '[Đặt bởi Owner') == 0}" />

										<c:if test="${isOwnerBooked}">
											<div class="owner-booked-banner">
												<i class="fa-solid fa-user-tie"></i>
												<div>
													<strong>Đơn do chủ khách sạn đặt trực tiếp</strong>
													— Thông tin khách bên dưới được điền thủ công bởi owner.
												</div>
											</div>
										</c:if>

										<div class="booking-detail-card">
											<div class="booking-detail-header">
												<h1><i class="fa-solid fa-file-invoice"></i> Đơn đặt phòng
													#${booking.id}</h1>
												<div class="sub">Tạo ngày
													<c:out
														value="${fn:replace(fn:substring(booking.createdAt, 0, 16), 'T', ' ')}" />
												</div>
											</div>
											<div class="booking-detail-body">

												<%-- ── THÔNG TIN KHÁCH ── --%>
													<div class="contact-block" style="margin-bottom:24px;">
														<h3><i class="fa-solid fa-address-card"></i> Thông tin khách
														</h3>

														<%-- Parse tên khách thật khi owner đặt thay --%>
															<c:choose>
																<c:when test="${isOwnerBooked}">
																	<%-- Extract từ specialRequest: [Đặt bởi Owner |
																		Khách: ... | SĐT: ...] --%>
																		<c:set var="sr"
																			value="${booking.specialRequest}" />
																		<c:set var="guestLabel">
																			<c:choose>
																				<c:when
																					test="${fn:contains(sr, 'Khách: ')}">
																					<c:set var="afterKhach"
																						value="${fn:substringAfter(sr, 'Khách: ')}" />
																					<c:choose>
																						<c:when
																							test="${fn:contains(afterKhach, ' | ')}">
																							<c:out
																								value="${fn:substringBefore(afterKhach, ' | ')}" />
																						</c:when>
																						<c:otherwise>
																							<c:out
																								value="${fn:substringBefore(afterKhach, ']')}" />
																						</c:otherwise>
																					</c:choose>
																				</c:when>
																				<c:otherwise>
																					<c:out
																						value="${booking.customerName}" />
																				</c:otherwise>
																			</c:choose>
																		</c:set>
																		<c:set var="guestPhone">
																			<c:if test="${fn:contains(sr, 'SĐT: ')}">
																				<c:set var="afterSdt"
																					value="${fn:substringAfter(sr, 'SĐT: ')}" />
																				<c:choose>
																					<c:when
																						test="${fn:contains(afterSdt, ' | ')}">
																						<c:out
																							value="${fn:substringBefore(afterSdt, ' | ')}" />
																					</c:when>
																					<c:otherwise>
																						<c:out
																							value="${fn:substringBefore(afterSdt, ']')}" />
																					</c:otherwise>
																				</c:choose>
																			</c:if>
																		</c:set>

																		<div class="contact-item">
																			<i class="fa-solid fa-user"></i>
																			<div>
																				<div class="contact-label">Họ và tên
																					khách</div>
																				<div class="contact-val">
																					<c:out value="${guestLabel}" />
																					<span style="margin-left:8px;padding:2px 8px;background:#fef3c7;color:#92400e;
                                                 border-radius:20px;font-size:.72rem;font-weight:700;">
																						🏷️ Owner đặt
																					</span>
																				</div>
																			</div>
																		</div>
																		<c:if
																			test="${not empty guestPhone and guestPhone != ''}">
																			<div class="contact-item">
																				<i class="fa-solid fa-phone"></i>
																				<div>
																					<div class="contact-label">Số điện
																						thoại khách</div>
																					<div class="contact-val">
																						<a href="tel:${guestPhone}"
																							style="color:#1e40af;">${guestPhone}</a>
																					</div>
																				</div>
																			</div>
																		</c:if>
																</c:when>
																<c:otherwise>
																	<div class="contact-item">
																		<i class="fa-solid fa-user"></i>
																		<div>
																			<div class="contact-label">Họ và tên</div>
																			<div class="contact-val">
																				<c:out
																					value="${booking.customerName}" />
																			</div>
																		</div>
																	</div>
																	<c:if test="${not empty booking.customerPhone}">
																		<div class="contact-item">
																			<i class="fa-solid fa-phone"></i>
																			<div>
																				<div class="contact-label">Số điện thoại
																				</div>
																				<div class="contact-val">
																					<a href="tel:${booking.customerPhone}"
																						style="color:#1e40af;">${booking.customerPhone}</a>
																				</div>
																			</div>
																		</div>
																	</c:if>
																	<c:if test="${not empty booking.customerEmail}">
																		<div class="contact-item">
																			<i class="fa-solid fa-envelope"></i>
																			<div>
																				<div class="contact-label">Email</div>
																				<div class="contact-val">
																					<a href="mailto:${booking.customerEmail}"
																						style="color:#1e40af;">${booking.customerEmail}</a>
																				</div>
																			</div>
																		</div>
																	</c:if>
																</c:otherwise>
															</c:choose>
													</div>

													<%-- ── GRID THÔNG TIN ── --%>
														<div class="info-grid">

															<%-- Thông tin đặt phòng --%>
																<div class="info-block">
																	<h3><i class="fa-solid fa-calendar-check"></i> Thông
																		tin đặt phòng</h3>

																	<div class="info-row">
																		<span class="info-label">Khách sạn</span>
																		<span class="info-val">
																			<c:out value="${booking.hotelName}" />
																		</span>
																	</div>
																	<c:if test="${not empty booking.hotelAddress}">
																		<div class="info-row">
																			<span class="info-label"><i
																					class="fa-solid fa-location-dot"
																					style="color:#6b7280;"></i> Địa
																				chỉ</span>
																			<span class="info-val"
																				style="font-size:.85rem;color:#4b5563;">
																				<c:out
																					value="${booking.hotelAddress}" />
																			</span>
																		</div>
																	</c:if>
																	<div class="info-row">
																		<span class="info-label">Loại phòng</span>
																		<span class="info-val">
																			<c:out value="${booking.roomTypeName}" />
																		</span>
																	</div>
																	<div class="info-row">
																		<span class="info-label">Check-in</span>
																		<span class="info-val">
																			<i class="fa-regular fa-calendar"
																				style="color:#003580;"></i>
																			<fmt:parseDate value="${booking.checkIn}"
																				pattern="yyyy-MM-dd" var="ciDate"
																				type="date" />
																			<fmt:formatDate value="${ciDate}"
																				pattern="dd/MM/yyyy" type="date" />
																		</span>
																	</div>
																	<div class="info-row">
																		<span class="info-label">Check-out</span>
																		<span class="info-val">
																			<i class="fa-regular fa-calendar"
																				style="color:#003580;"></i>
																			<fmt:parseDate value="${booking.checkOut}"
																				pattern="yyyy-MM-dd" var="coDate"
																				type="date" />
																			<fmt:formatDate value="${coDate}"
																				pattern="dd/MM/yyyy" type="date" />
																		</span>
																	</div>

																	<div class="info-row">
																		<span class="info-label">Số phòng</span>
																		<span class="info-val">${booking.numRooms}
																			phòng</span>
																	</div>
																	<div class="info-row">
																		<span class="info-label">Số khách</span>
																		<span class="info-val">${booking.numGuests}
																			người</span>
																	</div>
																	<div class="info-row">
																		<span class="info-label">Tổng tiền</span>
																		<span class="info-val"
																			style="color:#003580; font-size:1.1rem; font-weight:800;">
																			<fmt:formatNumber
																				value="${booking.totalPrice}"
																				type="currency" currencySymbol="₫"
																				groupingUsed="true" />
																		</span>
																	</div>
																</div>

																<%-- Trạng thái & Thanh toán --%>
																	<div class="info-block">
																		<h3><i class="fa-solid fa-circle-info"></i>
																			Trạng thái & Thanh toán</h3>

																		<%-- Trạng thái đơn --%>
																			<div class="info-row">
																				<span class="info-label">Trạng thái
																					đơn</span>
																				<span class="info-val">
																					<c:choose>
																						<c:when
																							test="${booking.statusStr == 'CONFIRMED'}">
																							<span
																								class="status-badge badge-confirmed"><i
																									class="fa-solid fa-check"></i>
																								Đã xác nhận</span>
																						</c:when>
																						<c:when
																							test="${booking.statusStr == 'PENDING'}">
																							<span
																								class="status-badge badge-pending"><i
																									class="fa-solid fa-clock"></i>
																								Chờ xử lý</span>
																						</c:when>
																						<c:when
																							test="${booking.statusStr == 'CHECKED_IN'}">
																							<span
																								class="status-badge badge-checked_in"><i
																									class="fa-solid fa-door-open"></i>
																								Đã check-in</span>
																						</c:when>
																						<c:when
																							test="${booking.statusStr == 'COMPLETED'}">
																							<span
																								class="status-badge badge-completed"><i
																									class="fa-solid fa-flag-checkered"></i>
																								Hoàn thành</span>
																						</c:when>
																						<c:when
																							test="${booking.statusStr == 'REJECTED'}">
																							<span
																								class="status-badge badge-cancelled"><i
																									class="fa-solid fa-ban"></i>
																								Đã từ chối</span>
																						</c:when>
																						<c:otherwise><span
																								class="status-badge badge-cancelled"><i
																									class="fa-solid fa-xmark"></i>
																								${booking.statusStr}</span>
																						</c:otherwise>
																					</c:choose>
																				</span>
																			</div>

																			<%-- Trạng thái thanh toán --%>
																				<div class="info-row">
																					<span class="info-label">Thanh
																						toán</span>
																					<span class="info-val">
																						<c:choose>
																							<%-- Đã thanh toán đủ --%>
																								<c:when test="${not empty booking.payment and booking.payment.statusStr == 'PAID'
                                               and booking.payment.amount >= booking.totalPrice}">
																									<span
																										class="status-badge pay-badge-paid">
																										<i
																											class="fa-solid fa-circle-check"></i>
																										Đã thanh toán đủ
																									</span>
																								</c:when>
																								<%-- Đã đặt cọc (thanh
																									toán 1 phần) --%>
																									<c:when test="${not empty booking.payment and booking.payment.statusStr == 'PAID'
                                               and booking.payment.amount < booking.totalPrice}">
																										<span
																											class="status-badge pay-badge-deposit">
																											<i
																												class="fa-solid fa-hand-holding-dollar"></i>
																											Đã đặt cọc
																										</span>
																										<span
																											class="deposit-note">
																											(
																											<fmt:formatNumber
																												value="${booking.payment.amount}"
																												type="number"
																												groupingUsed="true" />
																											₫ /
																											<fmt:formatNumber
																												value="${booking.totalPrice}"
																												type="number"
																												groupingUsed="true" />
																											₫)
																										</span>
																									</c:when>
																									<%-- Chờ thanh toán
																										--%>
																										<c:when
																											test="${not empty booking.payment and booking.payment.statusStr == 'PENDING'}">
																											<span
																												class="status-badge pay-badge-pending">
																												<i
																													class="fa-solid fa-clock"></i>
																												Chờ
																												thanh
																												toán
																											</span>
																										</c:when>
																										<c:when test="${not empty booking.payment and booking.payment.statusStr == 'FAILED'}">
																											<span class="status-badge pay-badge-failed">
																												<i class="fa-solid fa-circle-exclamation"></i>
																												Thanh toán thất bại
																											</span>
																										</c:when>
																										<c:otherwise>
																											<span
																												class="status-badge pay-badge-none"><i
																													class="fa-solid fa-minus"></i>
																												Chưa
																												có</span>
																										</c:otherwise>
																						</c:choose>
																					</span>
																				</div>

																				<%-- Phương thức --%>
																					<c:if
																						test="${not empty booking.payment}">
																						<div class="info-row">
																							<span
																								class="info-label">Phương
																								thức</span>
																							<span class="info-val">
																								<c:choose>
																									<c:when
																										test="${booking.payment.methodStr == 'CASH'}">
																										💵 Tiền mặt
																									</c:when>
																									<c:when
																										test="${booking.payment.methodStr == 'BANK_TRANSFER'}">
																										🏦 Chuyển khoản
																									</c:when>
																									<c:when
																										test="${booking.payment.methodStr == 'CREDIT_CARD'}">
																										💳 Thẻ tín dụng
																									</c:when>
																									<c:when
																										test="${booking.payment.methodStr == 'MOMO'}">
																										📱 Ví MoMo
																									</c:when>
																									<c:when
																										test="${booking.payment.methodStr == 'VNPAY'}">
																										🔵 VNPay
																									</c:when>
																									<c:otherwise>
																										<c:out
																											value="${booking.payment.methodStr}" />
																									</c:otherwise>
																								</c:choose>
																							</span>
																						</div>
																						<c:if
																							test="${not empty booking.payment.amount}">
																							<div class="info-row">
																								<span
																									class="info-label">Số
																									tiền TT</span>
																								<span class="info-val"
																									style="font-weight:700;color:#16a34a;">
																									<fmt:formatNumber
																										value="${booking.payment.amount}"
																										type="number"
																										groupingUsed="true" />
																									₫
																								</span>
																							</div>
																						</c:if>
																						<c:if
																							test="${not empty booking.payment.paidAt}">
																							<div class="info-row">
																								<span
																									class="info-label">Thời
																									điểm TT</span>
																								<span class="info-val"
																									style="font-size:.85rem;color:#4b5563;">
																									<i
																										class="fa-regular fa-clock"></i>
																									${booking.payment.paidAt}
																								</span>
																							</div>
																						</c:if>
																					</c:if>

																					<%-- Yêu cầu đặc biệt --%>
																						<c:if
																							test="${not empty booking.specialRequest and not isOwnerBooked}">
																							<div class="info-row"
																								style="flex-direction:column; align-items:flex-start; gap:4px;">
																								<span
																									class="info-label"><i
																										class="fa-solid fa-note-sticky"></i>
																									Yêu cầu đặc
																									biệt</span>
																								<span class="info-val"
																									style="text-align:left; font-weight:400; color:#374151;">
																									<c:out
																										value="${booking.specialRequest}" />
																								</span>
																							</div>
																						</c:if>
																						<c:if
																							test="${not empty booking.specialRequest and isOwnerBooked}">
																							<%-- Lấy phần ghi chú ngoài
																								[] --%>
																								<c:set var="extraNote"
																									value="${fn:trim(fn:substringAfter(booking.specialRequest, ']'))}" />
																								<c:if
																									test="${not empty extraNote}">
																									<div class="info-row"
																										style="flex-direction:column; align-items:flex-start; gap:4px;">
																										<span
																											class="info-label"><i
																												class="fa-solid fa-note-sticky"></i>
																											Ghi chú
																											thêm</span>
																										<span
																											class="info-val"
																											style="text-align:left; font-weight:400; color:#374151;">
																											<c:out
																												value="${extraNote}" />
																										</span>
																									</div>
																								</c:if>
																						</c:if>
																	</div>
														</div>

														<%-- ── ACTION BAR ── --%>
															<div class="action-bar">

																<%-- Duyệt / Từ chối nếu PENDING --%>
																	<c:if test="${booking.statusStr == 'PENDING'}">
																		<form method="post"
																			action="${pageContext.request.contextPath}/owner/bookings/confirm">
																			<input type="hidden" name="bookingId"
																				value="${booking.id}">
																			<input type="hidden" name="hotelId"
																				value="0">
																			<button type="submit"
																				class="btn btn-success"
																				onclick="return confirm('Xác nhận đặt phòng #${booking.id}?')">
																				<i class="fa-solid fa-check"></i> Xác
																				nhận đặt phòng
																			</button>
																		</form>
																		<form method="post"
																			action="${pageContext.request.contextPath}/owner/bookings/reject"
																			onsubmit="var r=prompt('Lý do từ chối:'); if(!r) return false; this.querySelector('[name=reason]').value=r; return true;">
																			<input type="hidden" name="bookingId"
																				value="${booking.id}">
																			<input type="hidden" name="hotelId"
																				value="0">
																			<input type="hidden" name="reason" value="">
																			<button type="submit"
																				class="btn btn-danger">
																				<i class="fa-solid fa-xmark"></i> Từ
																				chối
																			</button>
																		</form>
																	</c:if>

																	<%-- Hành động thanh toán khi payment đang PENDING
																		--%>
																		<c:if test="${(booking.statusStr == 'CONFIRMED' || booking.statusStr == 'CHECKED_IN')
                              and (empty booking.payment or booking.payment.statusStr == 'PENDING' or booking.payment.statusStr == 'FAILED')}">

																			<%-- Xác nhận thu cọc (30%) --%>
																				<form method="post"
																					action="${pageContext.request.contextPath}/owner/bookings/confirm-deposit"
																					onsubmit="return confirm('Xác nhận thu cọc (30%) cho đơn #${booking.id}?')"
																					style="display:inline-block;">
																					<input type="hidden"
																						name="bookingId"
																						value="${booking.id}">
																					<button type="submit" style="background:linear-gradient(135deg,#f59e0b,#d97706);color:#fff;border:none;
                                       padding:10px 20px;border-radius:9px;font-size:.9rem;font-weight:700;
                                       cursor:pointer;display:inline-flex;align-items:center;gap:8px;
                                       box-shadow:0 2px 10px rgba(245,158,11,.3);">
																						<i
																							class="fa-solid fa-coins"></i>
																						Xác nhận thu cọc (30%)
																					</button>
																				</form>

																				<%-- Xác nhận thanh toán toàn bộ (100%)
																					--%>
																					<form method="post"
																						action="${pageContext.request.contextPath}/owner/bookings/confirm-payment"
																						onsubmit="return confirm('Xác nhận khách đã thanh toán TOÀN BỘ cho đơn #${booking.id}?')"
																						style="display:inline-block;">
																						<input type="hidden"
																							name="bookingId"
																							value="${booking.id}">
																						<button type="submit" style="background:linear-gradient(135deg,#16a34a,#15803d);color:#fff;border:none;
                                       padding:10px 20px;border-radius:9px;font-size:.9rem;font-weight:700;
                                       cursor:pointer;display:inline-flex;align-items:center;gap:8px;
                                       box-shadow:0 2px 10px rgba(22,163,74,.3);">
																							<i
																								class="fa-solid fa-circle-dollar-to-slot"></i>
																							Xác nhận thanh toán toàn bộ
																						</button>
																					</form>
																		</c:if>

																		<%-- Thu tiền check-in (còn lại) cho đơn đặt cọc
																			--%>
																			<c:if test="${(booking.statusStr == 'CONFIRMED' || booking.statusStr == 'CHECKED_IN')
                              and not empty booking.payment
                              and booking.payment.statusStr == 'PAID'
                              and booking.payment.amount < booking.totalPrice}">
																				<form method="post"
																					action="${pageContext.request.contextPath}/owner/bookings/confirm-remaining-payment"
																					onsubmit="return confirm('Xác nhận thu nốt số tiền còn lại của đơn #${booking.id}?')">
																					<input type="hidden"
																						name="bookingId"
																						value="${booking.id}">
																					<button type="submit" style="background:linear-gradient(135deg,#f59e0b,#d97706);color:#fff;border:none;
                                       padding:10px 20px;border-radius:9px;font-size:.9rem;font-weight:700;
                                       cursor:pointer;display:inline-flex;align-items:center;gap:8px;
                                       box-shadow:0 2px 10px rgba(245,158,11,.3);">
																						<i
																							class="fa-solid fa-coins"></i>
																						Thu phần tiền còn lại (
																						<fmt:formatNumber
																							value="${booking.totalPrice - booking.payment.amount}"
																							type="number"
																							groupingUsed="true" />₫)
																					</button>
																				</form>
																			</c:if>

																			<%-- Đã thanh toán banner --%>
																				<c:if
																					test="${not empty booking.payment and booking.payment.statusStr == 'PAID'}">
																					<c:choose>
																						<c:when
																							test="${booking.payment.amount >= booking.totalPrice}">
																							<div style="padding:10px 16px;background:#f0fdf4;border:1.5px solid #86efac;
                                        border-radius:9px;color:#16a34a;font-weight:700;font-size:.88rem;
                                        display:inline-flex;align-items:center;gap:8px;">
																								<i
																									class="fa-solid fa-circle-check"></i>
																								Đã thanh toán đủ
																								<c:if
																									test="${not empty booking.payment.paidAt}">
																									<span
																										style="font-weight:400;font-size:.8rem;color:#4b5563;">–
																										${booking.payment.paidAt}</span>
																								</c:if>
																							</div>
																						</c:when>
																						<c:otherwise>
																							<div style="padding:10px 16px;background:#fffbeb;border:1.5px solid #fcd34d;
                                        border-radius:9px;color:#92400e;font-weight:700;font-size:.88rem;
                                        display:inline-flex;align-items:center;gap:8px;">
																								<i
																									class="fa-solid fa-hand-holding-dollar"></i>
																								Đã đặt cọc
																								(
																								<fmt:formatNumber
																									value="${booking.payment.amount}"
																									type="number"
																									groupingUsed="true" />
																								₫)
																							</div>
																						</c:otherwise>
																					</c:choose>
																				</c:if>

																				<a href="${pageContext.request.contextPath}/owner/bookings"
																					class="btn btn-outline-secondary">
																					<i
																						class="fa-solid fa-arrow-left"></i>
																					Quay lại
																				</a>
															</div>
											</div>
										</div>
						</div>

						<%@ include file="/views/common/footer.jsp" %>
				</body>

				</html>