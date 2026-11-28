<%@ page contentType="text/html;charset=UTF-8" language="java" %>
	<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
		<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
			<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
				<!DOCTYPE html>
				<html lang="vi">

				<head>
					<%@ include file="/views/common/head.jsp" %>
						<title>Analytics – Admin</title>
						<style>
							.an-page {
								padding: 2rem 1rem 4rem
							}

							.an-inner {
								max-width: 1100px;
								margin: 0 auto
							}

							.an-title {
								font-size: 1.4rem;
								font-weight: 800;
								color: #1f2937;
								margin: 0 0 1.5rem
							}

							.an-stats {
								display: grid;
								grid-template-columns: repeat(4, 1fr);
								gap: 1rem;
								margin-bottom: 2rem
							}

							.an-stat {
								background: #fff;
								border-radius: 14px;
								border: 1px solid #e5e7eb;
								box-shadow: 0 1px 6px rgba(0, 0, 0, .04);
								padding: 1.25rem 1.5rem;
								display: flex;
								align-items: center;
								gap: 1rem
							}

							.an-stat__icon {
								width: 44px;
								height: 44px;
								border-radius: 12px;
								display: flex;
								align-items: center;
								justify-content: center;
								font-size: 1.1rem;
								flex-shrink: 0
							}

							.an-stat__icon--blue {
								background: #dbeafe;
								color: #2563eb
							}

							.an-stat__icon--green {
								background: #dcfce7;
								color: #16a34a
							}

							.an-stat__icon--purple {
								background: #ede9fe;
								color: #7c3aed
							}

							.an-stat__icon--red {
								background: #fee2e2;
								color: #dc2626
							}

							.an-stat__val {
								font-size: 1.4rem;
								font-weight: 800;
								color: #1f2937;
								line-height: 1
							}

							.an-stat__lbl {
								font-size: .75rem;
								color: #6b7280;
								margin-top: .2rem
							}

							.an-card {
								background: #fff;
								border-radius: 14px;
								border: 1px solid #e5e7eb;
								box-shadow: 0 1px 6px rgba(0, 0, 0, .04);
								overflow: hidden;
								margin-bottom: 1.5rem
							}

							.an-card-hdr {
								display: flex;
								align-items: center;
								justify-content: space-between;
								padding: .9rem 1.25rem;
								border-bottom: 1px solid #f3f4f6;
								font-weight: 700;
								font-size: .9rem;
								color: #1f2937
							}

							.an-card-hdr i {
								color: #7c3aed;
								margin-right: .4rem
							}

							.an-card-body {
								padding: 1.25rem
							}

							.an-grid2 {
								display: grid;
								grid-template-columns: 1fr 1fr;
								gap: 1.5rem
							}

							/* Chart canvas */
							canvas {
								display: block;
								width: 100% !important
							}

							/* Top hotels table */
							.an-table {
								width: 100%;
								border-collapse: collapse;
								font-size: .85rem
							}

							.an-table th {
								padding: .55rem 1rem;
								text-align: left;
								font-size: .72rem;
								font-weight: 700;
								color: #6b7280;
								text-transform: uppercase;
								border-bottom: 2px solid #f3f4f6
							}

							.an-table td {
								padding: .65rem 1rem;
								border-bottom: 1px solid #f9fafb;
								vertical-align: middle
							}

							.an-table tr:hover td {
								background: #f8fafc
							}

							.an-rank {
								display: inline-flex;
								width: 24px;
								height: 24px;
								border-radius: 50%;
								background: #7c3aed;
								color: #fff;
								font-weight: 800;
								font-size: .72rem;
								align-items: center;
								justify-content: center
							}

							.an-rank--gold {
								background: #f59e0b
							}

							.an-rank--silver {
								background: #94a3b8
							}

							.an-rank--bronze {
								background: #b45309
							}

							.an-bar-wrap {
								background: #f3f4f6;
								border-radius: 4px;
								height: 8px;
								overflow: hidden;
								margin-top: .3rem
							}

							.an-bar-fill {
								height: 100%;
								border-radius: 4px;
								background: linear-gradient(90deg, #7c3aed, #a855f7)
							}

							@media(max-width:900px) {
								.an-stats {
									grid-template-columns: repeat(2, 1fr)
								}
							}

							@media(max-width:640px) {
								.an-grid2 {
									grid-template-columns: 1fr
								}

								.an-stats {
									grid-template-columns: 1fr 1fr
								}
							}
						</style>
				</head>

				<body>
					<%@ include file="/views/common/navbar-admin.jsp" %>
						<div class="an-page" id="adminAnalyticsPage">
							<div class="an-inner">

								<h1 class="an-title"><i class="fa-solid fa-chart-line" style="color:#7c3aed;"></i>
									Analytics Dashboard</h1>

								<%-- Stat Cards --%>
									<div class="an-stats" id="anStats">
										<div class="an-stat" id="stUsers">
											<div class="an-stat__icon an-stat__icon--blue"><i
													class="fa-solid fa-users"></i></div>
											<div>
												<div class="an-stat__val">${stats.totalUsers}</div>
												<div class="an-stat__lbl">Người dùng</div>
											</div>
										</div>
										<div class="an-stat" id="stHotels">
											<div class="an-stat__icon an-stat__icon--purple"><i
													class="fa-solid fa-hotel"></i></div>
											<div>
												<div class="an-stat__val">${stats.totalHotels}</div>
												<div class="an-stat__lbl">Khách sạn</div>
											</div>
										</div>
										<div class="an-stat" id="stBookings">
											<div class="an-stat__icon an-stat__icon--green"><i
													class="fa-solid fa-calendar-check"></i></div>
											<div>
												<div class="an-stat__val">${stats.totalBookings}</div>
												<div class="an-stat__lbl">Tổng đặt phòng</div>
											</div>
										</div>
										<div class="an-stat" id="stRevenue">
											<div class="an-stat__icon an-stat__icon--red"><i
													class="fa-solid fa-sack-dollar"></i></div>
											<div>
												<div class="an-stat__val">
													<fmt:formatNumber value="${stats.totalRevenue}" type="number"
														maxFractionDigits="0" />
												</div>
												<div class="an-stat__lbl">Doanh thu (VNĐ)</div>
											</div>
										</div>
									</div>

									<div class="an-grid2" id="anGrid">

										<%-- Revenue Chart --%>
											<div class="an-card" id="cardRevChart">
												<div class="an-card-hdr">
													<span><i class="fa-solid fa-chart-bar"></i> Doanh thu 12 tháng gần
														nhất</span>
													<span
														style="font-size:.75rem;color:#6b7280;font-weight:400;">CONFIRMED/CHECKED_IN/COMPLETED</span>
												</div>
												<div class="an-card-body">
													<canvas id="revenueChart" height="220"></canvas>
												</div>
											</div>

											<%-- Cancel Rate + Booking breakdown --%>
												<div class="an-card" id="cardCancelRate">
													<div class="an-card-hdr"><span><i class="fa-solid fa-chart-pie"></i>
															Tỷ lệ & Phân bổ booking</span></div>
													<div class="an-card-body">
														<div style="text-align:center;margin-bottom:1rem;">
															<div
																style="font-size:2.5rem;font-weight:800;color:${stats.cancelRate > 20 ? '#dc2626' : '#16a34a'}">
																<fmt:formatNumber value="${stats.cancelRate}"
																	maxFractionDigits="1" />%
															</div>
															<div style="font-size:.85rem;color:#6b7280;">Tỷ lệ hủy / từ
																chối</div>
														</div>
														<canvas id="statusChart" height="200"></canvas>
													</div>
												</div>

									</div>

									<%-- Top Hotels --%>
										<div class="an-card" id="cardTopHotels">
											<div class="an-card-hdr"><span><i class="fa-solid fa-trophy"></i> Top khách
													sạn theo lượt đặt</span></div>
											<div class="an-card-body" style="padding:0;">
												<c:choose>
													<c:when test="${empty topHotels}">
														<div style="text-align:center;padding:2rem;color:#9ca3af;">Chưa
															có dữ liệu.</div>
													</c:when>
													<c:otherwise>
														<c:set var="maxCount" value="${topHotels[0].bookingCount}" />
														<table class="an-table" id="topHotelsTable">
															<thead>
																<tr>
																	<th>#</th>
																	<th>Khách sạn</th>
																	<th>Lượt đặt</th>
																	<th>Doanh thu</th>
																</tr>
															</thead>
															<tbody>
																<c:forEach var="h" items="${topHotels}" varStatus="st">
																	<tr id="topH${h.hotelId}">
																		<td>
																			<span
																				class="an-rank ${st.index==0?'an-rank--gold':st.index==1?'an-rank--silver':st.index==2?'an-rank--bronze':''}">${st.index+1}</span>
																		</td>
																		<td style="font-weight:700;">
																			<c:out value="${h.hotelName}" />
																		</td>
																		<td>
																			<span
																				style="font-weight:800;color:#7c3aed;">${h.bookingCount}</span>
																			<div class="an-bar-wrap">
																				<div class="an-bar-fill"
																					style="width:${maxCount>0?h.bookingCount*100/maxCount:0}%">
																				</div>
																			</div>
																		</td>
																		<td style="font-weight:700;">
																			<fmt:formatNumber value="${h.totalRevenue}"
																				type="number" maxFractionDigits="0" />đ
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

						<%-- Chart data from server --%>
							<script>
								(function () {
									var months = [<c:forEach var="r" items="${revenueByMonth}" varStatus="s">'${r.month}'<c:if test="${!s.last}">,</c:if></c:forEach>];
									var revenues = [<c:forEach var="r" items="${revenueByMonth}" varStatus="s">${r.revenue}<c:if test="${!s.last}">,</c:if></c:forEach>];

									/* ── Revenue Bar Chart (vanilla canvas) ── */
									var cvs = document.getElementById('revenueChart');
									if (cvs && months.length > 0) {
										var ctx = cvs.getContext('2d');
										var W = cvs.offsetWidth || 400;
										cvs.width = W; cvs.height = 220;
										var pad = {t: 20, r: 10, b: 50, l: 60};
										var cW = W - pad.l - pad.r, cH = 220 - pad.t - pad.b;
										var maxRev = Math.max.apply(null, revenues);
										var bw = cW / months.length;

										ctx.clearRect(0, 0, W, 220);
										ctx.font = '10px Inter,sans-serif'; ctx.textAlign = 'center'; ctx.fillStyle = '#6b7280';

										revenues.forEach(function (v, i) {
											var bh = maxRev > 0 ? (v / maxRev) * cH : 0;
											var x = pad.l + i * bw + bw * 0.15, y = pad.t + cH - bh;
											var bwInner = bw * 0.7;
											var gr = ctx.createLinearGradient(0, pad.t, 0, pad.t + cH);
											gr.addColorStop(0, '#7c3aed'); gr.addColorStop(1, '#a855f7');
											ctx.fillStyle = gr;
											ctx.beginPath(); ctx.roundRect(x, y, bwInner, bh, 4); ctx.fill();
											ctx.fillStyle = '#6b7280';
											ctx.fillText(months[i].substring(5), x + bwInner / 2, 220 - pad.b + 14);
											if (v > 0) {
												ctx.fillStyle = '#7c3aed'; ctx.font = 'bold 9px Inter,sans-serif';
												var label = (v / 1e6).toFixed(1) + 'M';
												ctx.fillText(label, x + bwInner / 2, y - 4);
												ctx.font = '10px Inter,sans-serif';
											}
										});
										// Y axis label
										ctx.fillStyle = '#9ca3af'; ctx.textAlign = 'right';
										[0, 0.25, 0.5, 0.75, 1].forEach(function (f) {
											var y = pad.t + cH * (1 - f);
											ctx.fillText((maxRev * f / 1e6).toFixed(0) + 'M', pad.l - 6, y + 3);
											ctx.strokeStyle = '#f3f4f6'; ctx.beginPath(); ctx.moveTo(pad.l, y); ctx.lineTo(pad.l + cW, y); ctx.stroke();
										});
									}

									/* ── Status Donut Chart ── */
									var cvs2 = document.getElementById('statusChart');
									if (cvs2) {
										var ctx2 = cvs2.getContext('2d');
										var W2 = cvs2.offsetWidth || 300;
										cvs2.width = W2; cvs2.height = 200;
										var statuses = ['PENDING', 'CONFIRMED', 'CHECKED_IN', 'COMPLETED', 'CANCELLED', 'REJECTED'];
										var colors = ['#f59e0b', '#3b82f6', '#10b981', '#7c3aed', '#9ca3af', '#ef4444'];
										var values = [${statusSummary.PENDING}, ${statusSummary.CONFIRMED}, ${statusSummary.CHECKED_IN}, ${statusSummary.COMPLETED}, ${statusSummary.CANCELLED}, ${statusSummary.REJECTED}];
										var total2 = values.reduce(function (a, b) {return a + b}, 0);
										if (total2 === 0) {ctx2.fillStyle = '#e5e7eb'; ctx2.beginPath(); ctx2.arc(W2 / 2, 100, 80, 0, Math.PI * 2); ctx2.fill(); return;}
										var cx = W2 / 2 - 60, cy = 100, r = 75, startAngle = -Math.PI / 2;
										values.forEach(function (v, i) {
											if (v === 0) return;
											var slice = (v / total2) * Math.PI * 2;
											ctx2.beginPath(); ctx2.moveTo(cx, cy);
											ctx2.arc(cx, cy, r, startAngle, startAngle + slice);
											ctx2.fillStyle = colors[i]; ctx2.fill();
											ctx2.strokeStyle = '#fff'; ctx2.lineWidth = 2; ctx2.stroke();
											startAngle += slice;
										});
										// Hole
										ctx2.beginPath(); ctx2.arc(cx, cy, r * 0.55, 0, Math.PI * 2);
										ctx2.fillStyle = '#fff'; ctx2.fill();
										// Legend
										ctx2.font = '11px Inter,sans-serif'; ctx2.textAlign = 'left';
										var legendX = W2 - 110, legendY = 30;
										statuses.forEach(function (s, i) {
											ctx2.fillStyle = colors[i]; ctx2.fillRect(legendX, legendY + i * 22 - 8, 10, 10);
											ctx2.fillStyle = '#374151'; ctx2.fillText(s + ' (' + values[i] + ')', legendX + 14, legendY + i * 22);
										});
									}
								})();
							</script>
							<%@ include file="/views/common/footer.jsp" %>
				</body>

				</html>