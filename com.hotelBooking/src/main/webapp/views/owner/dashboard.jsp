<%@ page contentType="text/html;charset=UTF-8" language="java" %>
	<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
		<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
			<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
				<!DOCTYPE html>
				<html lang="vi">

				<head>
					<%@ include file="/views/common/head.jsp" %>
						<title>Tổng quan – Owner Portal</title>
						<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/dashboard.css?v=2">
						<!-- Chart.js -->
						<script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.2/dist/chart.umd.min.js"></script>
				</head>

				<body>
					<%@ include file="/views/common/navbar-owner.jsp" %>

						<div class="od-page" id="ownerDashPage">
							<div class="od-inner">

								<%-- Page header --%>
									<div class="od-header" id="dashHeader">
										<div class="od-header__avatar" id="ownerInitial">
											<c:choose>
												<c:when test="${not empty ownerUser.fullName}">
													${fn:substring(ownerUser.fullName, 0, 1)}
												</c:when>
												<c:otherwise>O</c:otherwise>
											</c:choose>
										</div>
										<div>
											<p class="od-header__title">
												Xin chào,
												<c:out value="${ownerUser.fullName}" default="Owner" />!
											</p>
											<p class="od-header__sub">
												Hôm nay là
												<script>document.write(new Date().toLocaleDateString('vi-VN', {weekday: 'long', year: 'numeric', month: 'long', day: 'numeric'}))</script>
											</p>
										</div>
									</div>

									<%-- Alert pending --%>
										<c:if test="${pendingCount > 0}">
											<div class="od-alert od-alert--warn" id="alertPending">
												<i class="fa-solid fa-bell"></i> Có <strong>${pendingCount}</strong> yêu
												cầu đặt phòng đang chờ bạn xác nhận.
												<a href="${pageContext.request.contextPath}/owner/bookings?status=PENDING"
													style="margin-left: .5rem; font-weight: 700; color: #b45309;">Xem
													ngay →</a>
											</div>
										</c:if>

										<%--=================HÀNG 1: GÓC NHÌN NHANH=================--%>
											<div class="od-stats" id="statsRow">
												<div class="od-stat"
													onclick="window.location.href='${pageContext.request.contextPath}/owner/revenue'"
													style="cursor: pointer;">
													<div class="od-stat__icon od-stat__icon--green"><i
															class="fa-solid fa-sack-dollar"></i></div>
													<div>
														<div class="od-stat__val">
															<fmt:formatNumber value="${totalRevenue}" type="number"
																maxFractionDigits="0" />
														</div>
														<div class="od-stat__label">Tổng doanh thu (VNĐ)</div>
													</div>
												</div>
												<div class="od-stat"
													onclick="window.location.href='${pageContext.request.contextPath}/owner/bookings'"
													style="cursor: pointer;">
													<div class="od-stat__icon od-stat__icon--purple"><i
															class="fa-solid fa-calendar-check"></i></div>
													<div>
														<div class="od-stat__val">${totalBookings}</div>
														<div class="od-stat__label">Tổng đơn đặt phòng</div>
													</div>
												</div>
												<div class="od-stat"
													onclick="window.location.href='${pageContext.request.contextPath}/owner/bookings?status=PENDING'"
													style="cursor: pointer;">
													<div class="od-stat__icon od-stat__icon--yellow"><i
															class="fa-solid fa-hourglass-half"></i></div>
													<div>
														<div class="od-stat__val">${pendingCount}</div>
														<div class="od-stat__label">Đơn chờ duyệt</div>
													</div>
												</div>
												<div class="od-stat"
													onclick="window.location.href='${pageContext.request.contextPath}/owner/hotels'"
													style="cursor: pointer;">
													<div class="od-stat__icon od-stat__icon--blue"><i
															class="fa-solid fa-hotel"></i></div>
													<div>
														<div class="od-stat__val">${fn:length(hotels)}</div>
														<div class="od-stat__label">Khách sạn đang quản lý</div>
													</div>
												</div>
											</div>

											<%--=================HÀNG 2: GÓC NHÌN PHÂN TÍCH=================--%>
												<div class="od-grid-2">
													<%-- Biểu đồ doanh thu --%>
														<div class="od-card">
															<div class="od-card__header">
																<span><i class="fa-solid fa-chart-line"></i> Biểu đồ
																	doanh thu 7 ngày qua</span>
															</div>
															<div class="od-card__body">
																<canvas id="revenueChart" height="250"></canvas>
															</div>
														</div>
														<%-- Biểu đồ trạng thái phòng --%>
															<div class="od-card">
																<div class="od-card__header">
																	<span><i class="fa-solid fa-chart-pie"></i> Tỷ lệ
																		trạng thái phòng hiện tại</span>
																</div>
																<div class="od-card__body"
																	style="display: flex; justify-content: center; align-items: center;">
																	<div style="width: 250px; height: 250px;">
																		<canvas id="roomStatusChart"></canvas>
																		<div id="roomStatusEmpty"
																			style="display:none;height:250px;align-items:center;justify-content:center;text-align:center;color:#9ca3af;">
																			<span>Chưa có dữ liệu trạng thái phòng</span>
																		</div>
																	</div>
																</div>
															</div>
												</div>

												<%--=================HÀNG 3: HÀNH ĐỘNG KHẨN CẤP=================--%>
													<div class="od-card">
														<div class="od-card__header">
															<span><i class="fa-solid fa-bolt"
																	style="color: #f59e0b;"></i> Cần xử lý hôm nay
																(Check-in / Check-out)</span>
														</div>
														<div class="od-card__body" style="padding: 0;">
															<c:choose>
																<c:when test="${empty todayActions}">
																	<div
																		style="text-align: center; color: #9ca3af; padding: 2rem;">
																		<i class="fa-solid fa-mug-hot"
																			style="font-size: 2rem; color: #f59e0b;"></i>
																		<p>Không có đơn nào cần Check-in hay Check-out
																			trong hôm nay.</p>
																	</div>
																</c:when>
																<c:otherwise>
																	<table class="od-table">
																		<thead>
																			<tr>
																				<th>Khách hàng</th>
																				<th>Khách sạn</th>
																				<th>Loại hành động</th>
																				<th>Thanh toán</th>
																				<th>Thao tác</th>
																			</tr>
																		</thead>
																		<tbody>
																			<c:forEach var="act"
																				items="${todayActions}">
																				<c:set var="isOwnerBooked"
																					value="${not empty act.specialRequest and fn:indexOf(act.specialRequest, '[Đặt bởi Owner') == 0}" />
																				<c:set var="guestLabel"
																					value="${act.customerName}" />
																				<c:set var="guestPhoneNum"
																					value="${act.customerPhone}" />
																				<c:if test="${isOwnerBooked}">
																					<c:set var="sr"
																						value="${act.specialRequest}" />
																					<c:if
																						test="${fn:contains(sr, 'Khách: ')}">
																						<c:set var="afterKhach"
																							value="${fn:substringAfter(sr, 'Khách: ')}" />
																						<c:set var="guestLabel"
																							value="${fn:contains(afterKhach, ' | ') ? fn:substringBefore(afterKhach, ' | ') : fn:substringBefore(afterKhach, ']')}" />
																					</c:if>
																					<c:if
																						test="${fn:contains(sr, 'SĐT: ')}">
																						<c:set var="afterSdt"
																							value="${fn:substringAfter(sr, 'SĐT: ')}" />
																						<c:set var="guestPhoneNum"
																							value="${fn:contains(afterSdt, ' | ') ? fn:substringBefore(afterSdt, ' | ') : fn:substringBefore(afterSdt, ']')}" />
																					</c:if>
																				</c:if>

																				<tr>
																					<td>
																						<strong>
																							<c:out
																								value="${guestLabel}" />
																						</strong>
																						<c:if test="${isOwnerBooked}">
																							<span
																								style="font-size:10px;background:#fef3c7;color:#92400e;padding:1px 4px;border-radius:4px;">Owner
																								đặt</span>
																						</c:if><br>
																						<span
																							style="color:#6b7280; font-size:.8rem;">
																							<c:out
																								value="${guestPhoneNum}" />
																						</span>
																					</td>
																					<td>
																						<c:out
																							value="${act.hotelName}" />
																					</td>
																					<td>
																						<c:choose>
																							<c:when
																								test="${act.statusStr == 'CONFIRMED'}">
																								<span class="badge"
																									style="background:#dcfce7; color:#16a34a;"><i
																										class="fa-solid fa-door-open"></i>
																									Check-in</span>
																							</c:when>
																							<c:when
																								test="${act.statusStr == 'CHECKED_IN'}">
																								<span class="badge"
																									style="background:#fee2e2; color:#dc2626;"><i
																										class="fa-solid fa-right-from-bracket"></i>
																									Check-out</span>
																							</c:when>
																						</c:choose>
																					</td>
																					<td>
																						<c:choose>
																							<c:when
																								test="${not empty act.payment and act.payment.statusStr == 'PAID'}">
																								<c:choose>
																									<c:when
																										test="${act.totalPrice > act.payment.amount}">
																										<span
																											style="color:#b45309;font-weight:600;font-size:0.85rem;"><i
																												class="fa-solid fa-coins"></i>
																											Đã
																											cọc</span>
																									</c:when>
																									<c:otherwise>
																										<span
																											style="color:#16a34a;font-weight:600;font-size:0.85rem;"><i
																												class="fa-solid fa-circle-check"></i>
																											Đã thanh
																											toán</span>
																									</c:otherwise>
																								</c:choose>
																							</c:when>
																							<c:otherwise>
																								<span
																									style="color:#dc2626;font-weight:600;font-size:0.85rem;"><i
																										class="fa-solid fa-clock"></i>
																									Chưa TT</span>
																							</c:otherwise>
																						</c:choose>
																					</td>
																					<td>
																						<a href="${pageContext.request.contextPath}/owner/bookings/detail?id=${act.id}"
																							class="sp-btn sp-btn--sm sp-btn--outline"
																							style="text-decoration: none;">Xử
																							lý</a>
																					</td>
																				</tr>
																			</c:forEach>
																		</tbody>
																	</table>
																</c:otherwise>
															</c:choose>
														</div>
													</div>

													<%--=================HÀNG 4: LỊCH SỬ & PHẢN HỒI=================--%>
														<div class="od-card">
															<div class="od-card__header">
																<span><i class="fa-solid fa-clock-rotate-left"></i> Đơn
																	đặt phòng chờ duyệt mới nhất</span>
																<a href="${pageContext.request.contextPath}/owner/bookings?status=PENDING"
																	style="font-size: .78rem; font-weight: 700; color: #10b981; text-decoration: none;">
																	Xem tất cả →
																</a>
															</div>
															<div class="od-card__body" style="padding: 0;">
																<c:choose>
																	<c:when test="${empty pendingBookings}">
																		<div
																			style="text-align: center; color: #9ca3af; padding: 2rem;">
																			<i class="fa-solid fa-check-circle"
																				style="font-size: 2rem; color: #10b981;"></i>
																			<p>Tuyệt vời! Bạn không có đơn đặt phòng nào
																				đang chờ duyệt.</p>
																		</div>
																	</c:when>
																	<c:otherwise>
																		<table class="od-table">
																			<thead>
																				<tr>
																					<th>Mã Đơn</th>
																					<th>Khách hàng</th>
																					<th>Ngày đặt</th>
																					<th>Thành tiền</th>
																					<th>Thao tác</th>
																				</tr>
																			</thead>
																			<tbody>
																				<c:forEach var="bk"
																					items="${pendingBookings}">
																					<tr>
																						<td><strong>#${bk.id}</strong>
																						</td>
																						<td>
																							<strong>
																								<c:out
																									value="${bk.customerName}" />
																							</strong>
																							<div
																								style="font-size:.75rem; color:#6b7280;">
																								<c:out
																									value="${bk.customerPhone}" />
																							</div>
																						</td>
																						<td>
																							<c:out
																								value="${fn:replace(fn:substring(bk.createdAt, 0, 16), 'T', ' ')}" />
																						</td>
																						<td>
																							<strong
																								style="color: #b45309;">
																								<fmt:formatNumber
																									value="${bk.totalPrice}"
																									type="number"
																									groupingUsed="true" />
																								₫
																							</strong>
																						</td>
																						<td>
																							<a href="${pageContext.request.contextPath}/owner/bookings/detail?id=${bk.id}"
																								class="sp-btn sp-btn--sm sp-btn--outline">Chi
																								tiết</a>
																						</td>
																					</tr>
																				</c:forEach>
																			</tbody>
																		</table>
																	</c:otherwise>
																</c:choose>
															</div>
														</div>

							</div>
						</div>

						<script>
							document.addEventListener("DOMContentLoaded", function () {
								// ── CHARTS INITIALIZATION ──
								const ctxRevenue = document.getElementById('revenueChart');
								if (ctxRevenue) {
									new Chart(ctxRevenue, {
										type: 'line',
										data: {
											labels: [
												<c:forEach var="day" items="${revenue7Days}" varStatus="st">
													'<c:out value="${day.label}" />'<c:if test="${!st.last}">,</c:if>
												</c:forEach>
											],
											datasets: [{
												label: 'Doanh thu (Triệu VNĐ)',
												data: [
													<c:forEach var="day" items="${revenue7Days}" varStatus="st">
														${day.revenueMillions}<c:if test="${!st.last}">,</c:if>
													</c:forEach>
												],
												borderColor: '#10b981',
												backgroundColor: 'rgba(16, 185, 129, 0.1)',
												borderWidth: 2,
												fill: true,
												tension: 0.4
											}]
										},
										options: {
											responsive: true,
											maintainAspectRatio: false,
											plugins: {
												legend: {display: false}
											},
											scales: {
												y: {beginAtZero: true}
											}
										}
									});
								}

								const ctxRoom = document.getElementById('roomStatusChart');
								if (ctxRoom) {
									const roomStatusData = [
										${roomStatusCounts.available},
										${roomStatusCounts.occupied},
										${roomStatusCounts.maintenance}
									];
									if (roomStatusData.reduce((sum, value) => sum + value, 0) === 0) {
										ctxRoom.style.display = 'none';
										document.getElementById('roomStatusEmpty').style.display = 'flex';
										return;
									}
									new Chart(ctxRoom, {
										type: 'doughnut',
										data: {
											labels: ['Trống', 'Có khách', 'Bảo trì'],
											datasets: [{
												data: roomStatusData,
												backgroundColor: [
													'#10b981', // Trống (Green)
													'#3b82f6', // Có khách (Blue)
													'#ef4444'  // Bảo trì (Red)
												],
												borderWidth: 0
											}]
										},
										options: {
											responsive: true,
											maintainAspectRatio: false,
											plugins: {
												legend: {position: 'bottom'}
											}
										}
									});
								}
							});
						</script>

				</body>

				</html>