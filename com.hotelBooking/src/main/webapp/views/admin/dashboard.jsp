<%@ page contentType="text/html;charset=UTF-8" language="java" %>
	<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
		<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
			<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
				<!DOCTYPE html>
				<html lang="vi">

				<head>
					<%@ include file="/views/common/head.jsp" %>
						<title>Dashboard – Admin Panel</title>
						<style>
							/* ── Layout ── */
							.ad-page {
								padding: 2rem 1.5rem 4rem;
								min-height: 100vh
							}

							.ad-inner {
								max-width: 1200px;
								margin: 0 auto
							}

							/* ── Header ── */
							.ad-header {
								display: flex;
								align-items: center;
								justify-content: space-between;
								margin-bottom: 1.75rem;
								flex-wrap: wrap;
								gap: .75rem
							}

							.ad-header__left h1 {
								font-size: 1.5rem;
								font-weight: 800;
								color: #1f2937;
								margin: 0
							}

							.ad-header__left p {
								font-size: .85rem;
								color: #6b7280;
								margin: .25rem 0 0
							}

							.ad-header__right {
								display: flex;
								gap: .5rem
							}

							.ad-quick-btn {
								display: inline-flex;
								align-items: center;
								gap: .4rem;
								padding: .5rem 1rem;
								border-radius: 8px;
								font-size: .82rem;
								font-weight: 700;
								text-decoration: none;
								transition: all .15s
							}

							.ad-quick-btn--purple {
								background: #7c3aed;
								color: #fff
							}

							.ad-quick-btn--purple:hover {
								background: #6d28d9
							}

							.ad-quick-btn--outline {
								background: #fff;
								color: #374151;
								border: 1.5px solid #e5e7eb
							}

							.ad-quick-btn--outline:hover {
								background: #f3f4f6
							}

							/* ── Alert banner ── */
							.ad-alert {
								padding: .75rem 1.25rem;
								border-radius: 10px;
								margin-bottom: 1.25rem;
								display: flex;
								align-items: center;
								gap: .6rem;
								font-size: .88rem
							}

							.ad-alert--warn {
								background: #fef9c3;
								border: 1px solid #fde68a;
								color: #92400e
							}

							.ad-alert--danger {
								background: #fee2e2;
								border: 1px solid #fecaca;
								color: #991b1b
							}

							/* ── Stat Cards ── */
							.ad-stats {
								display: grid;
								grid-template-columns: repeat(4, 1fr);
								gap: 1rem;
								margin-bottom: 1.75rem
							}

							.ad-stat {
								background: #fff;
								border-radius: 14px;
								border: 1px solid #e5e7eb;
								box-shadow: 0 1px 8px rgba(0, 0, 0, .05);
								padding: 1.25rem 1.4rem;
								display: flex;
								align-items: center;
								gap: 1rem;
								text-decoration: none;
								transition: box-shadow .2s
							}

							.ad-stat:hover {
								box-shadow: 0 4px 16px rgba(0, 0, 0, .1)
							}

							.ad-stat__icon {
								width: 46px;
								height: 46px;
								border-radius: 12px;
								display: flex;
								align-items: center;
								justify-content: center;
								font-size: 1.15rem;
								flex-shrink: 0
							}

							.i-blue {
								background: #dbeafe;
								color: #2563eb
							}

							.i-purple {
								background: #ede9fe;
								color: #7c3aed
							}

							.i-green {
								background: #dcfce7;
								color: #16a34a
							}

							.i-amber {
								background: #fef9c3;
								color: #d97706
							}

							.i-red {
								background: #fee2e2;
								color: #dc2626
							}

							.i-teal {
								background: #ccfbf1;
								color: #0f766e
							}

							.ad-stat__val {
								font-size: 1.6rem;
								font-weight: 800;
								color: #1f2937;
								line-height: 1
							}

							.ad-stat__lbl {
								font-size: .75rem;
								color: #6b7280;
								margin-top: .2rem
							}

							.ad-stat__delta {
								font-size: .72rem;
								font-weight: 700;
								margin-top: .15rem
							}

							.delta-warn {
								color: #d97706
							}

							.delta-danger {
								color: #dc2626
							}

							.delta-ok {
								color: #16a34a
							}

							/* ── Grid 2 col ── */
							.ad-grid2 {
								display: grid;
								grid-template-columns: 1fr 1fr;
								gap: 1.25rem;
								margin-bottom: 1.25rem
							}

							/* ── Cards ── */
							.ad-card {
								background: #fff;
								border-radius: 14px;
								border: 1px solid #e5e7eb;
								box-shadow: 0 1px 6px rgba(0, 0, 0, .04);
								overflow: hidden
							}

							.ad-card-hdr {
								display: flex;
								align-items: center;
								justify-content: space-between;
								padding: .9rem 1.25rem;
								border-bottom: 1px solid #f3f4f6
							}

							.ad-card-hdr__title {
								font-weight: 700;
								font-size: .9rem;
								color: #1f2937;
								display: flex;
								align-items: center;
								gap: .4rem
							}

							.ad-card-hdr__title i {
								color: #7c3aed
							}

							.ad-card-hdr__link {
								font-size: .78rem;
								font-weight: 700;
								color: #7c3aed;
								text-decoration: none
							}

							.ad-card-hdr__link:hover {
								text-decoration: underline
							}

							/* ── Row lists ── */
							.ad-list-row {
								display: flex;
								align-items: center;
								justify-content: space-between;
								padding: .75rem 1.25rem;
								border-bottom: 1px solid #f9fafb;
								gap: .5rem;
								flex-wrap: wrap
							}

							.ad-list-row:last-child {
								border-bottom: none
							}

							.ad-list-row:hover {
								background: #f8fafc
							}

							.ad-list-name {
								font-weight: 700;
								font-size: .88rem;
								color: #1f2937
							}

							.ad-list-sub {
								font-size: .75rem;
								color: #6b7280;
								margin-top: .1rem
							}

							.ad-list-actions {
								display: flex;
								gap: .4rem;
								flex-shrink: 0
							}

							.ad-action-btn {
								padding: .3rem .75rem;
								border: none;
								border-radius: 6px;
								font-size: .75rem;
								font-weight: 700;
								cursor: pointer;
								transition: all .15s
							}

							.btn-approve {
								background: #dcfce7;
								color: #16a34a
							}

							.btn-approve:hover {
								background: #bbf7d0
							}

							.btn-reject {
								background: #fee2e2;
								color: #dc2626
							}

							.btn-reject:hover {
								background: #fecaca
							}

							.btn-view {
								background: #ede9fe;
								color: #7c3aed;
								text-decoration: none;
								display: inline-flex;
								align-items: center;
								gap: .3rem;
								padding: .3rem .7rem;
								border-radius: 6px;
								font-size: .75rem;
								font-weight: 700
							}

							/* ── Badge ── */
							.ad-badge {
								display: inline-block;
								padding: .18rem .6rem;
								border-radius: 20px;
								font-size: .7rem;
								font-weight: 700
							}

							.b-pending {
								background: #fef9c3;
								color: #b45309
							}

							.b-confirmed {
								background: #dbeafe;
								color: #2563eb
							}

							.b-completed {
								background: #ede9fe;
								color: #7c3aed
							}

							.b-cancelled {
								background: #f3f4f6;
								color: #6b7280
							}

							.b-rejected {
								background: #fee2e2;
								color: #dc2626
							}

							.b-checkin {
								background: #dcfce7;
								color: #16a34a
							}

							/* ── Recent bookings table ── */
							.ad-mini-table {
								width: 100%;
								border-collapse: collapse;
								font-size: .82rem
							}

							.ad-mini-table th {
								padding: .55rem 1rem;
								text-align: left;
								font-size: .7rem;
								font-weight: 700;
								color: #9ca3af;
								text-transform: uppercase;
								border-bottom: 2px solid #f3f4f6;
								background: #fafafa
							}

							.ad-mini-table td {
								padding: .65rem 1rem;
								border-bottom: 1px solid #f9fafb;
								vertical-align: middle
							}

							.ad-mini-table tr:hover td {
								background: #f8fafc
							}

							/* ── User avatars ── */
							.ud-av {
								width: 34px;
								height: 34px;
								border-radius: 50%;
								background: linear-gradient(135deg, #7c3aed, #a855f7);
								display: inline-flex;
								align-items: center;
								justify-content: center;
								font-weight: 800;
								color: #fff;
								font-size: .85rem;
								flex-shrink: 0
							}

							/* ── Revenue mini bar ── */
							.rev-bar-wrap {
								background: #f3f4f6;
								border-radius: 4px;
								height: 6px;
								margin-top: .3rem;
								overflow: hidden
							}

							.rev-bar-fill {
								height: 100%;
								border-radius: 4px;
								background: linear-gradient(90deg, #7c3aed, #a855f7)
							}

							/* ── Empty ── */
							.ad-empty {
								text-align: center;
								padding: 1.5rem;
								color: #d1d5db
							}

							.ad-empty i {
								font-size: 1.75rem
							}

							@media(max-width:900px) {
								.ad-stats {
									grid-template-columns: repeat(2, 1fr)
								}
							}

							@media(max-width:640px) {
								.ad-grid2 {
									grid-template-columns: 1fr
								}

								.ad-stats {
									grid-template-columns: 1fr 1fr
								}
							}
						</style>
				</head>

				<body>
					<%@ include file="/views/common/navbar-admin.jsp" %>

						<div class="ad-page" id="adminDashPage">
							<div class="ad-inner">

								<%-- Header --%>
									<div class="ad-header" id="dashHeader">
										<div class="ad-header__left">
											<h1><i class="fa-solid fa-gauge"
													style="color:#7c3aed;font-size:1.2rem;"></i> Admin Dashboard</h1>
											<p>Tổng quan hệ thống HotelBooking · Cập nhật theo thời gian thực</p>
										</div>
										<div class="ad-header__right">
											<a href="${pageContext.request.contextPath}/admin/analytics"
												class="ad-quick-btn ad-quick-btn--outline" id="btnAnalytics">
												<i class="fa-solid fa-chart-line"></i> Analytics
											</a>
											<a href="${pageContext.request.contextPath}/admin/hotels?status=PENDING_APPROVAL"
												class="ad-quick-btn ad-quick-btn--purple" id="btnPendingHotels">
												<i class="fa-solid fa-building-circle-check"></i> Duyệt KS
												<c:if test="${stats.pendingHotels > 0}">
													<span
														style="background:rgba(255,255,255,.3);border-radius:20px;padding:0 6px;font-size:.72rem;">${stats.pendingHotels}</span>
												</c:if>
											</a>
										</div>
									</div>

									<%-- Alert banners --%>
										<c:if test="${stats.pendingHotels > 0}">
											<div class="ad-alert ad-alert--warn" id="alertHotels">
												<i class="fa-solid fa-building-circle-exclamation"></i>
												Có <strong>${stats.pendingHotels}</strong> khách sạn đang chờ phê duyệt.
												<a href="${pageContext.request.contextPath}/admin/hotels?status=PENDING_APPROVAL"
													style="margin-left:.5rem;font-weight:800;color:#92400e;">Xem ngay
													→</a>
											</div>
										</c:if>
										<c:if test="${stats.pendingComplaints > 0}">
											<div class="ad-alert ad-alert--danger" id="alertComplaints">
												<i class="fa-solid fa-comment-exclamation"></i>
												Có <strong>${stats.pendingComplaints}</strong> khiếu nại chưa được xử
												lý.
												<a href="${pageContext.request.contextPath}/admin/complaints?status=PENDING"
													style="margin-left:.5rem;font-weight:800;color:#991b1b;">Xử lý ngay
													→</a>
											</div>
										</c:if>

										<%-- Stat Cards --%>
											<div class="ad-stats" id="statCards">
												<a href="${pageContext.request.contextPath}/admin/users" class="ad-stat"
													id="stUsers">
													<div class="ad-stat__icon i-blue"><i class="fa-solid fa-users"></i>
													</div>
													<div>
														<div class="ad-stat__val">${stats.totalUsers}</div>
														<div class="ad-stat__lbl">Người dùng</div>
													</div>
												</a>
												<a href="${pageContext.request.contextPath}/admin/hotels"
													class="ad-stat" id="stHotels">
													<div class="ad-stat__icon i-purple"><i
															class="fa-solid fa-hotel"></i></div>
													<div>
														<div class="ad-stat__val">${stats.totalHotels}</div>
														<div class="ad-stat__lbl">Khách sạn</div>
														<div class="ad-stat__delta delta-warn">
															<i class="fa-solid fa-hourglass-half"></i>
															${stats.pendingHotels} chờ duyệt
														</div>
													</div>
												</a>
												<a href="${pageContext.request.contextPath}/admin/bookings"
													class="ad-stat" id="stBookings">
													<div class="ad-stat__icon i-green"><i
															class="fa-solid fa-calendar-check"></i></div>
													<div>
														<div class="ad-stat__val">${stats.totalBookings}</div>
														<div class="ad-stat__lbl">Tổng đặt phòng</div>
														<div class="ad-stat__delta delta-warn">
															<i class="fa-solid fa-clock"></i> ${stats.pendingBookings}
															chờ duyệt
														</div>
													</div>
												</a>
												<a href="${pageContext.request.contextPath}/admin/complaints"
													class="ad-stat" id="stComplaints">
													<div class="ad-stat__icon i-red"><i
															class="fa-solid fa-comment-dots"></i></div>
													<div>
														<div class="ad-stat__val">${stats.totalComplaints}</div>
														<div class="ad-stat__lbl">Tổng khiếu nại</div>
														<div class="ad-stat__delta delta-danger">
															<i class="fa-solid fa-circle-exclamation"></i>
															${stats.pendingComplaints} chưa xử lý
														</div>
													</div>
												</a>
											</div>

											<%-- Revenue stat full-width --%>
												<div style="background:linear-gradient(135deg,#7c3aed,#a855f7);border-radius:14px;
              padding:1.25rem 1.75rem;margin-bottom:1.75rem;display:flex;
              align-items:center;justify-content:space-between;flex-wrap:wrap;gap:1rem;" id="revenueBar">
													<div>
														<div
															style="font-size:.85rem;color:rgba(255,255,255,.8);margin-bottom:.3rem;">
															<i class="fa-solid fa-sack-dollar"></i> Tổng doanh thu hệ
															thống
															<small style="font-size:.75rem;">(COMPLETED /
																CHECKED_IN)</small>
														</div>
														<div style="font-size:2rem;font-weight:800;color:#fff;">
															<fmt:formatNumber value="${stats.totalRevenue}"
																type="number" maxFractionDigits="0" />
															<span style="font-size:1rem;font-weight:600;">VNĐ</span>
														</div>
													</div>
													<a href="${pageContext.request.contextPath}/admin/analytics" style="padding:.65rem 1.4rem;background:rgba(255,255,255,.2);color:#fff;border-radius:10px;
              font-weight:700;text-decoration:none;font-size:.88rem;border:1.5px solid rgba(255,255,255,.35);"
														id="btnViewAnalytics">
														<i class="fa-solid fa-chart-bar"></i> Xem biểu đồ chi tiết →
													</a>
												</div>

												<%-- Grid 2 col: Pending Hotels | Pending Complaints --%>
													<div class="ad-grid2" id="gridPending">

														<%-- Pending Hotels --%>
															<div class="ad-card" id="cardPendingHotels">
																<div class="ad-card-hdr">
																	<div class="ad-card-hdr__title">
																		<i
																			class="fa-solid fa-building-circle-check"></i>
																		Khách sạn chờ duyệt
																		<c:if test="${stats.pendingHotels > 0}">
																			<span
																				style="background:#fef9c3;color:#b45309;border-radius:20px;padding:1px 8px;font-size:.72rem;">${stats.pendingHotels}</span>
																		</c:if>
																	</div>
																	<a href="${pageContext.request.contextPath}/admin/hotels?status=PENDING_APPROVAL"
																		class="ad-card-hdr__link">Tất cả →</a>
																</div>
																<c:choose>
																	<c:when test="${empty pendingHotels}">
																		<div class="ad-empty"><i
																				class="fa-solid fa-circle-check"
																				style="color:#16a34a;"></i>
																			<p
																				style="margin:.5rem 0 0;font-size:.85rem;">
																				Không có khách sạn nào chờ duyệt.</p>
																		</div>
																	</c:when>
																	<c:otherwise>
																		<c:forEach var="hotel" items="${pendingHotels}">
																			<div class="ad-list-row"
																				id="hotelRow${hotel.id}">
																				<div>
																					<div class="ad-list-name">
																						<c:out value="${hotel.name}" />
																					</div>
																					<div class="ad-list-sub">
																						<i class="fa-solid fa-user"
																							style="font-size:.65rem;"></i>
																						<c:out
																							value="${hotel.ownerName}" />
																						&nbsp;·&nbsp;
																						<i class="fa-solid fa-map-pin"
																							style="font-size:.65rem;"></i>
																						<c:out
																							value="${hotel.areaName}" />
																					</div>
																				</div>
																				<div class="ad-list-actions">
																					<form method="post"
																						action="${pageContext.request.contextPath}/admin/hotels/approve"
																						style="display:inline;">
																						<input type="hidden"
																							name="hotelId"
																							value="${hotel.id}">
																						<button type="submit"
																							class="ad-action-btn btn-approve"
																							onclick="return confirm('Duyệt khách sạn ${hotel.name}?')"
																							id="approve${hotel.id}">
																							<i
																								class="fa-solid fa-check"></i>
																							Duyệt
																						</button>
																					</form>
																					<form method="post"
																						action="${pageContext.request.contextPath}/admin/hotels/suspend"
																						style="display:inline;">
																						<input type="hidden"
																							name="hotelId"
																							value="${hotel.id}">
																						<button type="submit"
																							class="ad-action-btn btn-reject"
																							onclick="return confirm('Từ chối ${hotel.name}?')"
																							id="reject${hotel.id}">
																							<i
																								class="fa-solid fa-xmark"></i>
																						</button>
																					</form>
																				</div>
																			</div>
																		</c:forEach>
																	</c:otherwise>
																</c:choose>
															</div>

															<%-- Pending Complaints --%>
																<div class="ad-card" id="cardPendingComplaints">
																	<div class="ad-card-hdr">
																		<div class="ad-card-hdr__title">
																			<i
																				class="fa-solid fa-comment-exclamation"></i>
																			Khiếu nại chưa xử lý
																			<c:if test="${stats.pendingComplaints > 0}">
																				<span
																					style="background:#fee2e2;color:#dc2626;border-radius:20px;padding:1px 8px;font-size:.72rem;">${stats.pendingComplaints}</span>
																			</c:if>
																		</div>
																		<a href="${pageContext.request.contextPath}/admin/complaints?status=PENDING"
																			class="ad-card-hdr__link">Tất cả →</a>
																	</div>
																	<c:choose>
																		<c:when test="${empty pendingComplaints}">
																			<div class="ad-empty"><i
																					class="fa-solid fa-circle-check"
																					style="color:#16a34a;"></i>
																				<p
																					style="margin:.5rem 0 0;font-size:.85rem;">
																					Không có khiếu nại mới.</p>
																			</div>
																		</c:when>
																		<c:otherwise>
																			<c:forEach var="cp"
																				items="${pendingComplaints}">
																				<div class="ad-list-row"
																					id="cpRow${cp.id}">
																					<div>
																						<div class="ad-list-name">
																							<c:out
																								value="${cp.title}" />
																						</div>
																						<div class="ad-list-sub">
																							<i class="fa-solid fa-user"
																								style="font-size:.65rem;"></i>
																							<c:out
																								value="${cp.customerName}" />
																							&nbsp;·&nbsp;
																							<i class="fa-solid fa-hotel"
																								style="font-size:.65rem;"></i>
																							<c:out
																								value="${cp.hotelName}" />
																						</div>
																					</div>
																					<a href="${pageContext.request.contextPath}/admin/complaints/detail?id=${cp.id}"
																						class="btn-view"
																						id="viewCp${cp.id}">
																						<i
																							class="fa-solid fa-arrow-right"></i>
																						Xử lý
																					</a>
																				</div>
																			</c:forEach>
																		</c:otherwise>
																	</c:choose>
																</div>

													</div><%-- /grid2 --%>

														<%-- Recent Bookings --%>
															<div class="ad-card" id="cardRecentBookings"
																style="margin-bottom:1.25rem;">
																<div class="ad-card-hdr">
																	<div class="ad-card-hdr__title"><i
																			class="fa-solid fa-calendar-check"></i> Đặt
																		phòng gần đây</div>
																	<a href="${pageContext.request.contextPath}/admin/bookings"
																		class="ad-card-hdr__link">Xem tất cả →</a>
																</div>
																<c:choose>
																	<c:when test="${empty recentBookings}">
																		<div class="ad-empty"><i
																				class="fa-solid fa-calendar-xmark"></i>
																			<p
																				style="margin:.5rem 0 0;font-size:.85rem;">
																				Chưa có đặt phòng nào.</p>
																		</div>
																	</c:when>
																	<c:otherwise>
																		<div style="overflow-x:auto;">
																			<table class="ad-mini-table"
																				id="recentBkTable">
																				<thead>
																					<tr>
																						<th>#</th>
																						<th>Khách hàng</th>
																						<th>Khách sạn</th>
																						<th>Check-in</th>
																						<th>Tổng tiền</th>
																						<th>Trạng thái</th>
																					</tr>
																				</thead>
																				<tbody>
																					<c:forEach var="bk"
																						items="${recentBookings}">
																						<tr id="rbk${bk.id}">
																							<td
																								style="font-weight:700;color:#7c3aed;">
																								#${bk.id}</td>
																							<td>
																								<a href="${pageContext.request.contextPath}/admin/users/detail?id=${bk.customerId}"
																									style="color:#1f2937;text-decoration:none;font-weight:600;">
																									<c:out
																										value="${bk.customerName}" />
																								</a>
																							</td>
																							<td>
																								<c:out
																									value="${bk.hotelName}" />
																							</td>
																							<td>${bk.checkIn}</td>
																							<td
																								style="font-weight:700;">
																								<fmt:formatNumber
																									value="${bk.totalPrice}"
																									type="number"
																									maxFractionDigits="0" />
																								đ
																							</td>
																							<td>
																								<span
																									class="ad-badge
                  ${bk.status=='PENDING'?'b-pending':bk.status=='CONFIRMED'?'b-confirmed':bk.status=='CHECKED_IN'?'b-checkin':bk.status=='COMPLETED'?'b-completed':bk.status=='CANCELLED'?'b-cancelled':'b-rejected'}">
																									${bk.status}
																								</span>
																							</td>
																						</tr>
																					</c:forEach>
																				</tbody>
																			</table>
																		</div>
																	</c:otherwise>
																</c:choose>
															</div>

															<%-- Recent Users --%>
																<div class="ad-card" id="cardRecentUsers">
																	<div class="ad-card-hdr">
																		<div class="ad-card-hdr__title"><i
																				class="fa-solid fa-user-plus"></i> Người
																			dùng đăng ký gần đây</div>
																		<a href="${pageContext.request.contextPath}/admin/users"
																			class="ad-card-hdr__link">Xem tất cả →</a>
																	</div>
																	<c:choose>
																		<c:when test="${empty recentUsers}">
																			<div class="ad-empty"><i
																					class="fa-solid fa-users-slash"></i>
																				<p
																					style="margin:.5rem 0 0;font-size:.85rem;">
																					Chưa có người dùng.</p>
																			</div>
																		</c:when>
																		<c:otherwise>
																			<c:forEach var="u" items="${recentUsers}">
																				<div class="ad-list-row"
																					id="uRow${u.id}">
																					<div
																						style="display:flex;align-items:center;gap:.75rem;">
																						<div class="ud-av">
																							<c:choose>
																								<c:when
																									test="${not empty u.fullName}">
																									${fn:substring(u.fullName,
																									0, 1)}</c:when>
																								<c:otherwise>?
																								</c:otherwise>
																							</c:choose>
																						</div>
																						<div>
																							<div class="ad-list-name">
																								<c:out
																									value="${u.fullName}" />
																							</div>
																							<div class="ad-list-sub">
																								<c:out
																									value="${u.email}" />
																							</div>
																						</div>
																					</div>
																					<div
																						style="display:flex;align-items:center;gap:.5rem;">
																						<span class="ad-badge
              ${u.role=='ADMIN'?'b-confirmed':u.role=='HOTEL_OWNER'?'b-checkin':'b-pending'}">
																							${u.role=='CUSTOMER'?'Customer':u.role=='HOTEL_OWNER'?'Owner':'Admin'}
																						</span>
																						<a href="${pageContext.request.contextPath}/admin/users/detail?id=${u.id}"
																							class="btn-view"
																							id="viewU${u.id}">
																							<i
																								class="fa-solid fa-eye"></i>
																						</a>
																					</div>
																				</div>
																			</c:forEach>
																		</c:otherwise>
																	</c:choose>
																</div>

							</div><%-- /inner --%>
						</div><%-- /page --%>

							<%@ include file="/views/common/footer.jsp" %>
				</body>

				</html>