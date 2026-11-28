<%@ page contentType="text/html;charset=UTF-8" language="java" %>
	<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
		<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
			<!DOCTYPE html>
			<html lang="vi">

			<head>
				<%@ include file="/views/common/head.jsp" %>
					<title>Doanh thu hệ thống – Admin</title>
					<style>
						/* ═══════════════════════════════════════════
   REVENUE PAGE STYLES
   ═══════════════════════════════════════════ */
						.rv-page {
							padding: 2rem 1.5rem 4rem;
						}

						.rv-inner {
							max-width: 1200px;
							margin: 0 auto;
						}

						/* Header */
						.rv-header {
							display: flex;
							align-items: center;
							justify-content: space-between;
							flex-wrap: wrap;
							gap: 1rem;
							margin-bottom: 2rem;
						}

						.rv-title {
							font-size: 1.5rem;
							font-weight: 800;
							color: #1e293b;
							display: flex;
							align-items: center;
							gap: .6rem;
						}

						.rv-title i {
							color: #16a34a;
						}

						.rv-subtitle {
							font-size: .85rem;
							color: #64748b;
							margin-top: .15rem;
						}

						.rv-badge {
							display: inline-flex;
							align-items: center;
							gap: .4rem;
							background: #f0fdf4;
							border: 1px solid #86efac;
							color: #15803d;
							padding: .35rem .85rem;
							border-radius: 20px;
							font-size: .8rem;
							font-weight: 700;
						}

						/* Stat Cards Grid */
						.rv-stats {
							display: grid;
							grid-template-columns: repeat(4, 1fr);
							gap: 1.25rem;
							margin-bottom: 2rem;
						}

						.rv-stat {
							background: #fff;
							border-radius: 16px;
							border: 1px solid #e2e8f0;
							box-shadow: 0 2px 12px rgba(0, 0, 0, .04);
							padding: 1.4rem 1.5rem;
							position: relative;
							overflow: hidden;
							transition: transform .2s, box-shadow .2s;
						}

						.rv-stat:hover {
							transform: translateY(-3px);
							box-shadow: 0 8px 24px rgba(0, 0, 0, .08);
						}

						.rv-stat::before {
							content: '';
							position: absolute;
							top: 0;
							left: 0;
							right: 0;
							height: 3px;
						}

						.rv-stat--green::before {
							background: linear-gradient(90deg, #16a34a, #4ade80);
						}

						.rv-stat--blue::before {
							background: linear-gradient(90deg, #2563eb, #60a5fa);
						}

						.rv-stat--amber::before {
							background: linear-gradient(90deg, #d97706, #fbbf24);
						}

						.rv-stat--purple::before {
							background: linear-gradient(90deg, #7c3aed, #a78bfa);
						}

						.rv-stat__head {
							display: flex;
							align-items: center;
							justify-content: space-between;
							margin-bottom: .8rem;
						}

						.rv-stat__label {
							font-size: .78rem;
							font-weight: 700;
							color: #94a3b8;
							text-transform: uppercase;
							letter-spacing: .3px;
						}

						.rv-stat__icon {
							width: 40px;
							height: 40px;
							border-radius: 10px;
							display: flex;
							align-items: center;
							justify-content: center;
							font-size: 1.1rem;
						}

						.rv-stat__icon--green {
							background: #dcfce7;
							color: #16a34a;
						}

						.rv-stat__icon--blue {
							background: #dbeafe;
							color: #2563eb;
						}

						.rv-stat__icon--amber {
							background: #fef3c7;
							color: #d97706;
						}

						.rv-stat__icon--purple {
							background: #ede9fe;
							color: #7c3aed;
						}

						.rv-stat__val {
							font-size: 1.6rem;
							font-weight: 800;
							color: #1e293b;
							line-height: 1;
							margin-bottom: .3rem;
						}

						.rv-stat__val--green {
							color: #16a34a;
						}

						.rv-stat__val--blue {
							color: #2563eb;
						}

						.rv-stat__val--amber {
							color: #d97706;
						}

						.rv-stat__val--purple {
							color: #7c3aed;
						}

						.rv-stat__unit {
							font-size: .75rem;
							color: #94a3b8;
						}

						.rv-stat__sub {
							font-size: .78rem;
							color: #64748b;
							margin-top: .4rem;
						}

						/* Fee highlight box */
						.rv-fee-box {
							background: linear-gradient(135deg, #dcfce7, #f0fdf4);
							border: 2px solid #86efac;
							border-radius: 16px;
							padding: 1.5rem 2rem;
							margin-bottom: 2rem;
							display: flex;
							align-items: center;
							gap: 2rem;
							flex-wrap: wrap;
						}

						.rv-fee-box__icon {
							width: 64px;
							height: 64px;
							background: #16a34a;
							border-radius: 16px;
							display: flex;
							align-items: center;
							justify-content: center;
							font-size: 2rem;
							color: #fff;
							flex-shrink: 0;
							box-shadow: 0 4px 16px rgba(22, 163, 74, .3);
						}

						.rv-fee-box__main {
							flex: 1;
							min-width: 200px;
						}

						.rv-fee-box__main h2 {
							font-size: 2.2rem;
							font-weight: 900;
							color: #15803d;
							margin: 0 0 .2rem;
						}

						.rv-fee-box__main p {
							font-size: .9rem;
							color: #166534;
							margin: 0;
						}

						.rv-fee-box__detail {
							display: flex;
							gap: 2rem;
							flex-wrap: wrap;
						}

						.rv-fee-detail-item {
							text-align: center;
						}

						.rv-fee-detail-item__val {
							font-size: 1.3rem;
							font-weight: 800;
							color: #15803d;
						}

						.rv-fee-detail-item__lbl {
							font-size: .75rem;
							color: #4ade80;
							font-weight: 600;
							text-transform: uppercase;
						}

						/* Cards */
						.rv-grid {
							display: grid;
							grid-template-columns: 2fr 1fr;
							gap: 1.5rem;
							margin-bottom: 1.5rem;
						}

						.rv-card {
							background: #fff;
							border-radius: 16px;
							border: 1px solid #e2e8f0;
							box-shadow: 0 2px 12px rgba(0, 0, 0, .04);
							overflow: hidden;
						}

						.rv-card-hdr {
							display: flex;
							align-items: center;
							justify-content: space-between;
							padding: 1rem 1.4rem;
							border-bottom: 1px solid #f1f5f9;
							font-weight: 700;
							font-size: .9rem;
							color: #1e293b;
						}

						.rv-card-hdr i {
							color: #16a34a;
							margin-right: .4rem;
						}

						.rv-card-body {
							padding: 1.25rem 1.4rem;
						}

						/* Chart */
						canvas {
							display: block;
							width: 100% !important;
						}

						/* Table */
						.rv-table {
							width: 100%;
							border-collapse: collapse;
							font-size: .87rem;
						}

						.rv-table th {
							padding: .6rem 1rem;
							text-align: left;
							font-size: .72rem;
							font-weight: 700;
							color: #64748b;
							text-transform: uppercase;
							letter-spacing: .3px;
							border-bottom: 2px solid #f1f5f9;
							background: #f8fafc;
						}

						.rv-table td {
							padding: .7rem 1rem;
							border-bottom: 1px solid #f1f5f9;
							vertical-align: middle;
						}

						.rv-table tr:last-child td {
							border-bottom: none;
						}

						.rv-table tr:hover td {
							background: #f8fafc;
						}

						.rv-rank {
							display: inline-flex;
							width: 26px;
							height: 26px;
							border-radius: 50%;
							background: #e2e8f0;
							color: #475569;
							font-weight: 800;
							font-size: .72rem;
							align-items: center;
							justify-content: center;
						}

						.rv-rank--1 {
							background: #fef3c7;
							color: #92400e;
						}

						.rv-rank--2 {
							background: #e2e8f0;
							color: #475569;
						}

						.rv-rank--3 {
							background: #fde8d0;
							color: #7c2d12;
						}

						.rv-bar-wrap {
							background: #f1f5f9;
							border-radius: 4px;
							height: 6px;
							overflow: hidden;
							margin-top: .3rem;
						}

						.rv-bar-fill {
							height: 100%;
							border-radius: 4px;
							background: linear-gradient(90deg, #16a34a, #4ade80);
						}

						.rv-fee-col {
							font-weight: 700;
							color: #16a34a;
						}

						/* Info note */
						.rv-note {
							display: flex;
							align-items: flex-start;
							gap: .75rem;
							background: #f0fdf4;
							border: 1px solid #bbf7d0;
							border-radius: 12px;
							padding: 1rem 1.25rem;
							font-size: .84rem;
							color: #166534;
							margin-bottom: 1.5rem;
						}

						.rv-note i {
							flex-shrink: 0;
							margin-top: 2px;
							color: #16a34a;
						}

						/* Responsive */
						@media(max-width: 900px) {
							.rv-stats {
								grid-template-columns: repeat(2, 1fr);
							}

							.rv-grid {
								grid-template-columns: 1fr;
							}
						}

						@media(max-width: 580px) {
							.rv-stats {
								grid-template-columns: 1fr 1fr;
							}

							.rv-fee-box {
								flex-direction: column;
								gap: 1rem;
							}
						}
					</style>
			</head>

			<body>
				<%@ include file="/views/common/navbar-admin.jsp" %>

					<div class="rv-page" id="adminRevenuePage">
						<div class="rv-inner">

							<%-- Header --%>
								<div class="rv-header">
									<div>
										<h1 class="rv-title">
											<i class="fa-solid fa-sack-dollar"></i>
											Doanh thu hệ thống
										</h1>
										<p class="rv-subtitle">Phí nền tảng 10% thu từ các giao dịch đặt phòng thành
											công</p>
									</div>
									<span class="rv-badge">
										<i class="fa-solid fa-circle-check"></i>
										Phí nền tảng: 10% / đặt phòng
									</span>
								</div>

								<%-- Info Note --%>
									<div class="rv-note" id="revenueNote">
										<i class="fa-solid fa-circle-info"></i>
										<span>
											Mỗi khi khách hàng thanh toán thành công qua VNPay hoặc Owner xác nhận thanh
											toán tiền mặt,
											hệ thống tự động ghi nhận <strong>10%</strong> tổng giá trị đơn đặt phòng
											như phí dịch vụ nền tảng.
											Số tiền này được cộng vào ví Admin theo thời gian thực.
										</span>
									</div>

									<%-- Highlight: Tổng phí đã thu --%>
										<div class="rv-fee-box" id="totalFeeBox">
											<div class="rv-fee-box__icon">
												<i class="fa-solid fa-coins"></i>
											</div>
											<div class="rv-fee-box__main">
												<h2 id="totalFeeVal">
													<fmt:formatNumber value="${totalPlatformFee}" type="number"
														maxFractionDigits="0" />đ
												</h2>
												<p>Tổng phí nền tảng đã thu từ trước đến nay</p>
											</div>
											<div class="rv-fee-box__detail">
												<div class="rv-fee-detail-item" id="monthlyFeeItem">
													<div class="rv-fee-detail-item__val">
														<fmt:formatNumber value="${monthlyFee}" type="number"
															maxFractionDigits="0" />đ
													</div>
													<div class="rv-fee-detail-item__lbl">Tháng này</div>
												</div>
												<div class="rv-fee-detail-item" id="paidBookingsItem">
													<div class="rv-fee-detail-item__val">${totalPaidBookings}</div>
													<div class="rv-fee-detail-item__lbl">Đơn đã thu phí</div>
												</div>
											</div>
										</div>

										<%-- Stat Cards --%>
											<div class="rv-stats" id="revenueStats">

												<div class="rv-stat rv-stat--green" id="statGross">
													<div class="rv-stat__head">
														<span class="rv-stat__label">Tổng doanh thu booking</span>
														<div class="rv-stat__icon rv-stat__icon--green"><i
																class="fa-solid fa-hotel"></i></div>
													</div>
													<div class="rv-stat__val rv-stat__val--green">
														<fmt:formatNumber value="${totalGrossRevenue}" type="number"
															maxFractionDigits="0" />
													</div>
													<div class="rv-stat__unit">VNĐ (giá trị 100% booking đã PAID)</div>
												</div>

												<div class="rv-stat rv-stat--blue" id="statFee">
													<div class="rv-stat__head">
														<span class="rv-stat__label">Phí nền tảng (10%)</span>
														<div class="rv-stat__icon rv-stat__icon--blue"><i
																class="fa-solid fa-percent"></i></div>
													</div>
													<div class="rv-stat__val rv-stat__val--blue">
														<fmt:formatNumber value="${totalPlatformFee}" type="number"
															maxFractionDigits="0" />
													</div>
													<div class="rv-stat__unit">VNĐ vào ví Admin</div>
												</div>

												<div class="rv-stat rv-stat--amber" id="statBookings">
													<div class="rv-stat__head">
														<span class="rv-stat__label">Tổng đặt phòng</span>
														<div class="rv-stat__icon rv-stat__icon--amber"><i
																class="fa-solid fa-calendar-check"></i></div>
													</div>
													<div class="rv-stat__val rv-stat__val--amber">${totalBookings}</div>
													<div class="rv-stat__unit">đơn (mọi trạng thái)</div>
													<div class="rv-stat__sub">${totalPaidBookings} đơn đã thanh toán
													</div>
												</div>

												<div class="rv-stat rv-stat--purple" id="statBookingRevenue">
													<div class="rv-stat__head">
														<span class="rv-stat__label">Doanh thu booking tổng</span>
														<div class="rv-stat__icon rv-stat__icon--purple"><i
																class="fa-solid fa-chart-column"></i></div>
													</div>
													<div class="rv-stat__val rv-stat__val--purple">
														<fmt:formatNumber value="${totalBookingRevenue}" type="number"
															maxFractionDigits="0" />
													</div>
													<div class="rv-stat__unit">VNĐ (kể cả chưa thanh toán)</div>
												</div>

											</div>

											<%-- Chart + Top Hotels --%>
												<div class="rv-grid" id="revenueGrid">

													<%-- Revenue Chart --%>
														<div class="rv-card" id="cardChart">
															<div class="rv-card-hdr">
																<span><i class="fa-solid fa-chart-bar"></i> Doanh thu 12
																	tháng gần nhất</span>
																<span
																	style="font-size:.75rem;color:#94a3b8;font-weight:400;">Đơn
																	CONFIRMED/CHECKED_IN/COMPLETED</span>
															</div>
															<div class="rv-card-body">
																<canvas id="revenueChart" height="240"></canvas>
															</div>
														</div>

														<%-- Breakdown --%>
															<div class="rv-card" id="cardBreakdown">
																<div class="rv-card-hdr">
																	<span><i class="fa-solid fa-scale-balanced"></i>
																		Phân bổ doanh thu</span>
																</div>
																<div class="rv-card-body">
																	<div
																		style="text-align:center; margin-bottom:1.25rem;">
																		<canvas id="donutChart" height="180"></canvas>
																	</div>
																	<div
																		style="display:flex;flex-direction:column;gap:.6rem;font-size:.85rem;">
																		<div
																			style="display:flex;justify-content:space-between;align-items:center;">
																			<span
																				style="display:flex;align-items:center;gap:.5rem;">
																				<span
																					style="width:10px;height:10px;background:#16a34a;border-radius:2px;display:inline-block;"></span>
																				Phí nền tảng (10%)
																			</span>
																			<strong style="color:#16a34a;">
																				<fmt:formatNumber
																					value="${totalPlatformFee}"
																					type="number"
																					maxFractionDigits="0" />đ
																			</strong>
																		</div>
																		<div
																			style="display:flex;justify-content:space-between;align-items:center;">
																			<span
																				style="display:flex;align-items:center;gap:.5rem;">
																				<span
																					style="width:10px;height:10px;background:#60a5fa;border-radius:2px;display:inline-block;"></span>
																				Về chủ KS (90%)
																			</span>
																			<strong style="color:#2563eb;">
																				<fmt:formatNumber
																					value="${totalGrossRevenue - totalPlatformFee}"
																					type="number"
																					maxFractionDigits="0" />đ
																			</strong>
																		</div>
																		<hr
																			style="border:none;border-top:1px solid #f1f5f9;margin:.4rem 0;">
																		<div
																			style="display:flex;justify-content:space-between;align-items:center;">
																			<strong>Tổng cộng</strong>
																			<strong>
																				<fmt:formatNumber
																					value="${totalGrossRevenue}"
																					type="number"
																					maxFractionDigits="0" />đ
																			</strong>
																		</div>
																	</div>
																</div>
															</div>

												</div>

												<%-- Top Hotels by Revenue --%>
													<div class="rv-card" id="cardTopHotels">
														<div class="rv-card-hdr">
															<span><i class="fa-solid fa-trophy"></i> Top khách sạn đóng
																góp doanh thu</span>
															<a href="${pageContext.request.contextPath}/admin/analytics"
																style="font-size:.78rem;font-weight:500;color:#16a34a;text-decoration:none;">
																Xem Analytics →
															</a>
														</div>
														<div class="rv-card-body" style="padding:0;">
															<c:choose>
																<c:when test="${empty topHotels}">
																	<div
																		style="text-align:center;padding:3rem;color:#94a3b8;">
																		<i class="fa-solid fa-database"
																			style="font-size:2rem;margin-bottom:.75rem;display:block;"></i>
																		Chưa có dữ liệu
																	</div>
																</c:when>
																<c:otherwise>
																	<c:set var="maxRev"
																		value="${topHotels[0].totalRevenue}" />
																	<table class="rv-table" id="topHotelsTable">
																		<thead>
																			<tr>
																				<th style="width:40px;">#</th>
																				<th>Khách sạn</th>
																				<th>Lượt đặt</th>
																				<th>Doanh thu (100%)</th>
																				<th>Phí nền tảng (10%)</th>
																			</tr>
																		</thead>
																		<tbody>
																			<c:forEach var="h" items="${topHotels}"
																				varStatus="st">
																				<tr id="topHotelRow${h.hotelId}">
																					<td>
																						<span
																							class="rv-rank rv-rank--${st.index+1}">${st.index+1}</span>
																					</td>
																					<td
																						style="font-weight:700;color:#1e293b;">
																						<a href="${pageContext.request.contextPath}/admin/hotels/detail?id=${h.hotelId}"
																							style="color:inherit;text-decoration:none;">
																							<c:out
																								value="${h.hotelName}" />
																						</a>
																					</td>
																					<td>
																						<span
																							style="font-weight:700;color:#7c3aed;">${h.bookingCount}</span>
																					</td>
																					<td style="font-weight:700;">
																						<fmt:formatNumber
																							value="${h.totalRevenue}"
																							type="number"
																							maxFractionDigits="0" />đ
																						<div class="rv-bar-wrap">
																							<div class="rv-bar-fill"
																								style="width:${maxRev > 0 ? h.totalRevenue * 100 / maxRev : 0}%">
																							</div>
																						</div>
																					</td>
																					<td class="rv-fee-col">
																						<i class="fa-solid fa-coins"
																							style="font-size:.75rem;"></i>
																						<fmt:formatNumber
																							value="${h.totalRevenue * 0.1}"
																							type="number"
																							maxFractionDigits="0" />đ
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

					<%-- Chart JS Library --%>
						<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
						<script>
							document.addEventListener("DOMContentLoaded", function () {
								var months = [<c:forEach var="r" items="${revenueByMonth}" varStatus="s">'${r.month}'<c:if test="${!s.last}">,</c:if></c:forEach>];
								var revenues = [<c:forEach var="r" items="${revenueByMonth}" varStatus="s">${r.revenue}<c:if test="${!s.last}">,</c:if></c:forEach>];
								var fees = revenues.map(function (v) {return v * 0.1;});

								// Format currency
								const formatVND = (value) => new Intl.NumberFormat('vi-VN', {style: 'currency', currency: 'VND'}).format(value);

								/* ── Bar chart: Doanh thu & Phí 12 tháng ── */
								var ctxBar = document.getElementById('revenueChart');
								if (ctxBar && months.length > 0) {
									new Chart(ctxBar, {
										type: 'bar',
										data: {
											labels: months.map(m => m.substring(5)), // Convert YYYY-MM to MM
											datasets: [
												{
													label: 'Doanh thu booking',
													data: revenues,
													backgroundColor: 'rgba(59, 130, 246, 0.85)', // Blue
													hoverBackgroundColor: '#2563eb',
													borderRadius: 6,
													borderSkipped: false,
													barPercentage: 0.6,
													categoryPercentage: 0.8
												},
												{
													label: 'Phí nền tảng (10%)',
													data: fees,
													backgroundColor: 'rgba(34, 197, 94, 0.85)', // Green
													hoverBackgroundColor: '#16a34a',
													borderRadius: 6,
													borderSkipped: false,
													barPercentage: 0.6,
													categoryPercentage: 0.8
												}
											]
										},
										options: {
											responsive: true,
											maintainAspectRatio: false,
											interaction: {
												mode: 'index',
												intersect: false,
											},
											plugins: {
												legend: {
													position: 'top',
													align: 'end',
													labels: {
														usePointStyle: true,
														boxWidth: 8,
														font: {family: 'Inter', size: 12, weight: '500'},
														color: '#475569'
													}
												},
												tooltip: {
													backgroundColor: 'rgba(15, 23, 42, 0.9)',
													titleFont: {family: 'Inter', size: 13},
													bodyFont: {family: 'Inter', size: 13},
													padding: 12,
													cornerRadius: 8,
													callbacks: {
														label: function (context) {
															return context.dataset.label + ': ' + formatVND(context.raw);
														}
													}
												}
											},
											scales: {
												x: {
													grid: {display: false},
													ticks: {font: {family: 'Inter', size: 11}, color: '#64748b'}
												},
												y: {
													grid: {
														color: '#f1f5f9',
														drawBorder: false
													},
													ticks: {
														font: {family: 'Inter', size: 11},
														color: '#94a3b8',
														callback: function (value) {
															if (value >= 1000000) return (value / 1000000) + 'M';
															if (value >= 1000) return (value / 1000) + 'K';
															return value;
														}
													}
												}
											}
										}
									});
								}

								/* ── Donut chart: Phân bổ ── */
								var fee = ${totalPlatformFee != null ? totalPlatformFee : 0
							};
							var owner = ${totalGrossRevenue != null ? totalGrossRevenue - totalPlatformFee : 0};
							var ctxDonut = document.getElementById('donutChart');

							if (ctxDonut && (fee + owner) > 0) {
								new Chart(ctxDonut, {
									type: 'doughnut',
									data: {
										labels: ['Phí nền tảng (10%)', 'Chủ khách sạn (90%)'],
										datasets: [{
											data: [fee, owner],
											backgroundColor: [
												'#16a34a', // Green
												'#60a5fa'  // Blue
											],
											borderWidth: 0,
											hoverOffset: 4
										}]
									},
									options: {
										responsive: true,
										maintainAspectRatio: false,
										cutout: '70%',
										plugins: {
											legend: {display: false},
											tooltip: {
												backgroundColor: 'rgba(15, 23, 42, 0.9)',
												bodyFont: {family: 'Inter', size: 13},
												padding: 12,
												cornerRadius: 8,
												callbacks: {
													label: function (context) {
														return context.label + ': ' + formatVND(context.raw);
													}
												}
											}
										}
									},
									plugins: [{
										id: 'centerText',
										beforeDraw: function (chart) {
											var width = chart.width,
												height = chart.height,
												ctx = chart.ctx;

											ctx.restore();
											var fontSize = (height / 114).toFixed(2);
											ctx.font = "bold " + fontSize + "em Inter, sans-serif";
											ctx.textBaseline = "middle";
											ctx.fillStyle = "#16a34a";

											var text = "10%",
												textX = Math.round((width - ctx.measureText(text).width) / 2),
												textY = height / 2 - 5;

											ctx.fillText(text, textX, textY);

											ctx.font = "500 " + (fontSize * 0.4) + "em Inter, sans-serif";
											ctx.fillStyle = "#64748b";
											var subText = "Phí Admin",
												subTextX = Math.round((width - ctx.measureText(subText).width) / 2),
												subTextY = height / 2 + 15;
											ctx.fillText(subText, subTextX, subTextY);

											ctx.save();
										}
									}]
								});
							}
});
						</script>

						<%@ include file="/views/common/footer.jsp" %>
			</body>

			</html>