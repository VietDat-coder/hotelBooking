<%@ page contentType="text/html;charset=UTF-8" language="java" %>
	<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
		<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
			<!DOCTYPE html>
			<html lang="vi">

			<head>
				<%@ include file="/views/common/head.jsp" %>
					<title>Báo cáo doanh thu – Owner Portal</title>
					<script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.2/dist/chart.umd.min.js"></script>
					<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/revenue-report.css?v=3">
			</head>

			<body>
				<%@ include file="/views/common/navbar-owner.jsp" %>

					<div class="rr-page">
						<div class="rr-inner">

							<%-- Topbar --%>
								<div class="rr-topbar">
									<h1 class="rr-title">
										<i class="fa-solid fa-chart-bar"></i> Báo cáo doanh thu
									</h1>
									<form method="get" class="rr-year-form" id="yearForm">
										<label class="rr-year-label" for="yearSelect">Năm:</label>
										<select name="year" class="rr-year-select" id="yearSelect">
											<c:forEach begin="${currentYear - 4}" end="${currentYear}" var="y">
												<option value="${y}" ${y==selectedYear ? 'selected' : '' }>${y}</option>
											</c:forEach>
										</select>
										<button type="submit" class="rr-year-btn">
											<i class="fa-solid fa-search"></i> Xem
										</button>
									</form>
								</div>

								<%-- Upcoming check-ins (từ injectOwnerNotif) --%>
									<c:if test="${not empty upcomingCheckIns}">
										<div class="rr-upcoming" id="upcomingSection">
											<div class="rr-upcoming__title">
												<i class="fa-solid fa-calendar-day" style="color:#d97706;"></i>
												Sắp check-in trong 3 ngày tới (${upcomingCheckIns.size()} đơn)
											</div>
											<c:forEach var="uc" items="${upcomingCheckIns}">
												<div class="rr-upcoming__item">
													<i class="fa-solid fa-user" style="color:#d97706;"></i>
													<span><strong>
															<c:out value="${uc.customerName}" />
														</strong> –
														<c:out value="${uc.hotelName}" /> /
														<c:out value="${uc.roomTypeName}" />
													</span>
													<span style="margin-left:auto;font-weight:700;color:#92400e;">
														📅 ${uc.checkIn} → ${uc.checkOut}
													</span>
													<a href="${pageContext.request.contextPath}/owner/bookings/detail?id=${uc.bookingId}"
														style="color:#003580;font-size:.78rem;font-weight:700;text-decoration:none;white-space:nowrap;">
														Xem chi tiết →
													</a>
												</div>
											</c:forEach>
										</div>
									</c:if>

									<%-- Tính max revenue để vẽ progress bar --%>
										<c:set var="maxRevenue" value="1" />
										<c:forEach var="m" items="${monthlyData}">
											<c:if test="${m.revenue > maxRevenue}">
												<c:set var="maxRevenue" value="${m.revenue}" />
											</c:if>
										</c:forEach>

										<%-- Tính tổng số booking --%>
											<c:set var="totalBookings" value="0" />
											<c:forEach var="m" items="${monthlyData}">
												<c:set var="totalBookings" value="${totalBookings + m.bookingCount}" />
											</c:forEach>

											<%-- Summary stats --%>
												<div class="rr-stats">
													<div class="rr-stat">
														<div class="rr-stat__icon" style="background:#f0fdf4;">
															<i class="fa-solid fa-sack-dollar"
																style="color:#16a34a;"></i>
														</div>
														<div>
															<div class="rr-stat__val">
																<fmt:formatNumber value="${yearTotal}" type="number"
																	groupingUsed="true" maxFractionDigits="0" />đ
															</div>
															<div class="rr-stat__lbl">Tổng doanh thu năm ${selectedYear}
															</div>
														</div>
													</div>
													<div class="rr-stat">
														<div class="rr-stat__icon" style="background:#eff6ff;">
															<i class="fa-solid fa-calendar-check"
																style="color:#2563eb;"></i>
														</div>
														<div>
															<div class="rr-stat__val">${totalBookings}</div>
															<div class="rr-stat__lbl">Tổng đơn hoàn thành</div>
														</div>
													</div>
													<div class="rr-stat">
														<div class="rr-stat__icon" style="background:#fff7ed;">
															<i class="fa-solid fa-calculator"
																style="color:#ea580c;"></i>
														</div>
														<div>
															<div class="rr-stat__val">
																<c:choose>
																	<c:when test="${totalBookings > 0}">
																		<fmt:formatNumber
																			value="${yearTotal / totalBookings}"
																			type="number" groupingUsed="true"
																			maxFractionDigits="0" />đ
																	</c:when>
																	<c:otherwise>–</c:otherwise>
																</c:choose>
															</div>
															<div class="rr-stat__lbl">TB doanh thu/đơn</div>
														</div>
													</div>
												</div>

												<%-- Biểu đồ cột --%>
													<div class="rr-chart-card">
														<div class="rr-chart-title">
															<i class="fa-solid fa-chart-column"
																style="color:#10b981;"></i>
															Biểu đồ doanh thu theo tháng – Năm ${selectedYear}
														</div>
														<div class="rr-chart-wrap">
															<canvas id="revenueChart"></canvas>
														</div>
													</div>

													<%-- Bảng chi tiết --%>
														<div class="rr-table-card">
															<div class="rr-table-head">
																<i class="fa-solid fa-table-list"
																	style="color:#003580;"></i>
																<span class="rr-table-head-title">Chi tiết từng
																	tháng</span>
															</div>
															<div style="overflow-x:auto;">
																<table class="rr-tbl" id="revenueTable">
																	<thead>
																		<tr>
																			<th>Tháng</th>
																			<th>Doanh thu</th>
																			<th>Số đơn</th>
																			<th style="min-width:150px;">Tỷ lệ</th>
																		</tr>
																	</thead>
																	<tbody>
																		<c:set var="MONTH_NAMES"
																			value="Tháng 1,Tháng 2,Tháng 3,Tháng 4,Tháng 5,Tháng 6,Tháng 7,Tháng 8,Tháng 9,Tháng 10,Tháng 11,Tháng 12" />
																		<c:forEach var="m" items="${monthlyData}"
																			varStatus="st">
																			<tr>
																				<td class="rr-month-name">
																					<i class="fa-regular fa-calendar"
																						style="color:#003580;margin-right:.35rem;"></i>
																					Tháng ${m.month} / ${selectedYear}
																				</td>
																				<td>
																					<c:choose>
																						<c:when test="${m.revenue > 0}">
																							<span
																								class="rr-revenue-val">
																								<fmt:formatNumber
																									value="${m.revenue}"
																									type="number"
																									groupingUsed="true"
																									maxFractionDigits="0" />
																								đ
																							</span>
																						</c:when>
																						<c:otherwise><span
																								class="rr-revenue-zero">–</span>
																						</c:otherwise>
																					</c:choose>
																				</td>
																				<td>
																					<c:if test="${m.bookingCount > 0}">
																						<span
																							class="rr-badge-count">${m.bookingCount}
																							đơn</span>
																					</c:if>
																					<c:if test="${m.bookingCount == 0}">
																						<span
																							class="rr-revenue-zero">0</span>
																					</c:if>
																				</td>
																				<td>
																					<div
																						style="display:flex;align-items:center;gap:.6rem;">
																						<div class="rr-progress">
																							<div class="rr-progress-fill"
																								style="width:${maxRevenue > 0 ? (m.revenue * 100 / maxRevenue) : 0}%;">
																							</div>
																						</div>
																						<span
																							style="font-size:.75rem;color:#6b7280;min-width:36px;">
																							<fmt:formatNumber
																								value="${maxRevenue > 0 ? (m.revenue * 100 / maxRevenue) : 0}"
																								maxFractionDigits="0" />
																							%
																						</span>
																					</div>
																				</td>
																			</tr>
																		</c:forEach>
																	</tbody>
																	<tfoot>
																		<tr class="rr-total-row">
																			<td>Tổng cộng</td>
																			<td>
																				<fmt:formatNumber value="${yearTotal}"
																					type="number" groupingUsed="true"
																					maxFractionDigits="0" />đ
																			</td>
																			<td><span
																					class="rr-badge-count">${totalBookings}
																					đơn</span></td>
																			<td>100%</td>
																		</tr>
																	</tfoot>
																</table>
															</div>
														</div>

						</div>
					</div>

					<%@ include file="/views/common/footer.jsp" %>

						<%-- Chart.js data --%>
							<script>
								(function () {
									var labels = [<c:forEach var="m" items="${monthlyData}" varStatus="st">'T${m.month}'<c:if test="${!st.last}">,</c:if></c:forEach>];
									var revenues = [<c:forEach var="m" items="${monthlyData}" varStatus="st">${m.revenue}<c:if test="${!st.last}">,</c:if></c:forEach>];
									var counts = [<c:forEach var="m" items="${monthlyData}" varStatus="st">${m.bookingCount}<c:if test="${!st.last}">,</c:if></c:forEach>];

									var ctx = document.getElementById('revenueChart').getContext('2d');
									new Chart(ctx, {
										type: 'bar',
										data: {
											labels: labels,
											datasets: [{
												label: 'Doanh thu (VNĐ)',
												data: revenues,
												backgroundColor: revenues.map(function (v) {
													return v > 0 ? 'rgba(16,185,129,0.7)' : 'rgba(209,213,219,0.5)';
												}),
												borderColor: revenues.map(function (v) {
													return v > 0 ? '#059669' : '#d1d5db';
												}),
												borderWidth: 2,
												borderRadius: 8,
												yAxisID: 'y'
											}, {
												label: 'Số đơn',
												data: counts,
												type: 'line',
												borderColor: '#2563eb',
												backgroundColor: 'rgba(37,99,235,0.1)',
												borderWidth: 2.5,
												pointBackgroundColor: '#2563eb',
												pointRadius: 5,
												fill: false,
												tension: 0.3,
												yAxisID: 'y2'
											}]
										},
										options: {
											responsive: true, maintainAspectRatio: false,
											interaction: {mode: 'index', intersect: false},
											plugins: {
												legend: {position: 'top', labels: {font: {weight: '600'}}},
												tooltip: {
													callbacks: {
														label: function (ctx) {
															if (ctx.datasetIndex === 0) {
																return ' Doanh thu: ' + ctx.raw.toLocaleString('vi-VN') + 'đ';
															}
															return ' Số đơn: ' + ctx.raw;
														}
													}
												}
											},
											scales: {
												y: {
													position: 'left', beginAtZero: true,
													ticks: {
														callback: function (v) {return (v / 1000000).toFixed(0) + 'M';},
														font: {size: 11}
													},
													grid: {color: 'rgba(0,0,0,0.06)'}
												},
												y2: {
													position: 'right', beginAtZero: true,
													ticks: {stepSize: 1, font: {size: 11}},
													grid: {drawOnChartArea: false}
												}
											}
										}
									});
								})();
							</script>
			</body>

			</html>