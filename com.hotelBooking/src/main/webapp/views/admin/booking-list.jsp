<%@ page contentType="text/html;charset=UTF-8" language="java" %>
	<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
		<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
			<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
				<!DOCTYPE html>
				<html lang="vi">

				<head>
					<%@ include file="/views/common/head.jsp" %>
						<title>Quản lý đặt phòng – Admin</title>
						<style>
							.ab-page {
								padding: 2rem 1rem 4rem
							}

							.ab-inner {
								max-width: 1200px;
								margin: 0 auto
							}

							.ab-title {
								font-size: 1.4rem;
								font-weight: 800;
								color: #1f2937;
								margin: 0 0 1.25rem
							}

							.ab-tabs {
								display: flex;
								gap: .5rem;
								flex-wrap: wrap;
								margin-bottom: 1rem
							}

							.ab-tab {
								padding: .35rem .85rem;
								border-radius: 20px;
								font-size: .8rem;
								font-weight: 700;
								text-decoration: none;
								border: 1.5px solid #e5e7eb;
								color: #6b7280;
								transition: all .15s
							}

							.ab-tab:hover,
							.ab-tab.active {
								background: #7c3aed;
								color: #fff;
								border-color: #7c3aed
							}

							.ab-filter {
								background: #fff;
								border-radius: 12px;
								border: 1px solid #e5e7eb;
								padding: 1rem 1.25rem;
								margin-bottom: 1.25rem;
								display: flex;
								gap: .75rem;
								flex-wrap: wrap;
								align-items: flex-end
							}

							.ab-filter label {
								font-size: .72rem;
								font-weight: 700;
								color: #6b7280;
								text-transform: uppercase;
								display: block;
								margin-bottom: .2rem
							}

							.ab-filter input,
							.ab-filter select {
								padding: .5rem .75rem;
								border: 1.5px solid #e5e7eb;
								border-radius: 8px;
								font-size: .85rem;
								min-width: 140px;
								background: #f9fafb
							}

							.ab-card {
								background: #fff;
								border-radius: 14px;
								border: 1px solid #e5e7eb;
								box-shadow: 0 1px 6px rgba(0, 0, 0, .04);
								overflow: hidden
							}

							.ab-table {
								width: 100%;
								border-collapse: collapse;
								font-size: .83rem
							}

							.ab-table th {
								padding: .6rem 1rem;
								text-align: left;
								font-size: .72rem;
								font-weight: 700;
								color: #6b7280;
								text-transform: uppercase;
								border-bottom: 2px solid #f3f4f6;
								background: #fafafa
							}

							.ab-table td {
								padding: .7rem 1rem;
								border-bottom: 1px solid #f9fafb;
								vertical-align: middle
							}

							.ab-table tr:hover td {
								background: #f8fafc
							}

							.ab-badge {
								display: inline-block;
								padding: .2rem .6rem;
								border-radius: 20px;
								font-size: .72rem;
								font-weight: 700
							}

							.ab-badge--PENDING {
								background: #fef9c3;
								color: #b45309
							}

							.ab-badge--CONFIRMED {
								background: #dbeafe;
								color: #2563eb
							}

							.ab-badge--CHECKED_IN {
								background: #dcfce7;
								color: #16a34a
							}

							.ab-badge--COMPLETED {
								background: #ede9fe;
								color: #7c3aed
							}

							.ab-badge--CANCELLED {
								background: #f3f4f6;
								color: #6b7280
							}

							.ab-badge--REJECTED {
								background: #fee2e2;
								color: #dc2626
							}

							.ab-pager {
								display: flex;
								justify-content: center;
								gap: .4rem;
								padding: 1rem;
								flex-wrap: wrap
							}

							.ab-pager a,
							.ab-pager span {
								padding: .35rem .75rem;
								border-radius: 8px;
								font-size: .82rem;
								font-weight: 600;
								text-decoration: none;
								border: 1px solid #e5e7eb;
								color: #374151
							}

							.ab-pager .cur {
								background: #7c3aed;
								color: #fff;
								border-color: #7c3aed
							}

							.ab-sum {
								display: flex;
								gap: .75rem;
								flex-wrap: wrap;
								margin-bottom: 1.25rem
							}

							.ab-sum-i {
								background: #fff;
								border: 1px solid #e5e7eb;
								border-radius: 10px;
								padding: .6rem 1rem;
								text-align: center;
								flex: 1;
								min-width: 90px
							}

							.ab-sum-v {
								font-size: 1.2rem;
								font-weight: 800;
								color: #1f2937
							}

							.ab-sum-l {
								font-size: .7rem;
								color: #6b7280
							}

							.ab-btn {
								padding: .5rem 1rem;
								background: #7c3aed;
								color: #fff;
								border: none;
								border-radius: 8px;
								font-weight: 700;
								cursor: pointer;
								font-size: .85rem
							}
						</style>
				</head>

				<body>
					<%@ include file="/views/common/navbar-admin.jsp" %>
						<div class="ab-page" id="adminBookingPage">
							<div class="ab-inner">
								<h1 class="ab-title"><i class="fa-solid fa-calendar-check" style="color:#7c3aed;"></i>
									Quản lý đặt phòng</h1>

								<div class="ab-sum" id="bkSummary">
									<div class="ab-sum-i">
										<div class="ab-sum-v">${statusSummary.PENDING}</div>
										<div class="ab-sum-l">⏳ Chờ duyệt</div>
									</div>
									<div class="ab-sum-i">
										<div class="ab-sum-v">${statusSummary.CONFIRMED}</div>
										<div class="ab-sum-l">✅ Đã xác nhận</div>
									</div>
									<div class="ab-sum-i">
										<div class="ab-sum-v">${statusSummary.CHECKED_IN}</div>
										<div class="ab-sum-l">🏨 Check-in</div>
									</div>
									<div class="ab-sum-i">
										<div class="ab-sum-v">${statusSummary.COMPLETED}</div>
										<div class="ab-sum-l">🎉 Hoàn thành</div>
									</div>
									<div class="ab-sum-i">
										<div class="ab-sum-v">${statusSummary.CANCELLED}</div>
										<div class="ab-sum-l">❌ Đã hủy</div>
									</div>
									<div class="ab-sum-i">
										<div class="ab-sum-v">${statusSummary.REJECTED}</div>
										<div class="ab-sum-l">🚫 Từ chối</div>
									</div>
								</div>

								<div class="ab-tabs" id="bkTabs">
									<a href="?" class="ab-tab ${empty statusFilter?'active':''}" id="tabAll">Tất cả</a>
									<a href="?status=PENDING" class="ab-tab ${statusFilter=='PENDING'?'active':''}"
										id="tabPending">Chờ duyệt</a>
									<a href="?status=CONFIRMED" class="ab-tab ${statusFilter=='CONFIRMED'?'active':''}"
										id="tabConf">Đã xác nhận</a>
									<a href="?status=CHECKED_IN"
										class="ab-tab ${statusFilter=='CHECKED_IN'?'active':''}" id="tabCI">Check-in</a>
									<a href="?status=COMPLETED" class="ab-tab ${statusFilter=='COMPLETED'?'active':''}"
										id="tabDone">Hoàn thành</a>
									<a href="?status=CANCELLED" class="ab-tab ${statusFilter=='CANCELLED'?'active':''}"
										id="tabCancel">Đã hủy</a>
									<a href="?status=REJECTED" class="ab-tab ${statusFilter=='REJECTED'?'active':''}"
										id="tabRej">Từ chối</a>
								</div>

								<form method="get" id="bkFilter">
									<input type="hidden" name="page" value="1">
									<c:if test="${not empty statusFilter}"><input type="hidden" name="status"
											value="${statusFilter}"></c:if>
									<div class="ab-filter">
										<div><label>Từ khóa</label><input type="text" name="keyword"
												value="<c:out value='${keyword}'/>" placeholder="Tên KH / Khách sạn..."
												id="bkKw"></div>
										<div><label>Check-in từ</label><input type="date" name="dateFrom"
												value="${dateFrom}" id="bkFrom"></div>
										<div><label>Check-in đến</label><input type="date" name="dateTo"
												value="${dateTo}" id="bkTo"></div>
										<button type="submit" class="ab-btn" id="bkBtnFilter"><i
												class="fa-solid fa-filter"></i> Lọc</button>
										<a href="?"
											style="padding:.5rem .75rem;border-radius:8px;background:#f3f4f6;color:#374151;font-size:.85rem;font-weight:600;text-decoration:none;"
											id="bkReset">Reset</a>
										<%-- Export CSV --%>
											<a href="${pageContext.request.contextPath}/admin/bookings/export?status=${statusFilter}&keyword=${keyword}&dateFrom=${dateFrom}&dateTo=${dateTo}"
												style="padding:.5rem .9rem;background:#16a34a;color:#fff;border-radius:8px;font-size:.85rem;font-weight:700;text-decoration:none;display:inline-flex;align-items:center;gap:.4rem;"
												id="bkExportBtn">
												<i class="fa-solid fa-file-csv"></i> Export CSV
											</a>
									</div>
								</form>

								<div class="ab-card" id="bkCard">
									<c:choose>
										<c:when test="${empty bookings}">
											<div style="text-align:center;padding:3rem;color:#9ca3af;">
												<i class="fa-solid fa-calendar-xmark" style="font-size:2.5rem;"></i>
												<p style="margin:.75rem 0 0;">Không có đặt phòng nào.</p>
											</div>
										</c:when>
										<c:otherwise>
											<div style="overflow-x:auto;">
												<table class="ab-table" id="bkTable">
													<thead>
														<tr>
															<th>#ID</th>
															<th>Khách hàng</th>
															<th>Khách sạn / Phòng</th>
															<th>Check-in</th>
															<th>Check-out</th>
															<th>Phòng</th>
															<th>Tổng tiền</th>
															<th>Trạng thái</th>
															<th>Ngày đặt</th>
														</tr>
													</thead>
													<tbody>
														<c:forEach var="bk" items="${bookings}">
															<tr id="bkRow${bk.id}">
																<td style="color:#7c3aed;font-weight:700;">#${bk.id}
																</td>
																<td>
																	<a href="${pageContext.request.contextPath}/admin/users/detail?id=${bk.customerId}"
																		style="color:#1f2937;text-decoration:none;font-weight:600;">
																		<c:out value="${bk.customerName}" />
																	</a>
																</td>
																<td><strong>
																		<c:out value="${bk.hotelName}" />
																	</strong><br><small style="color:#6b7280;">
																		<c:out value="${bk.roomTypeName}" />
																	</small></td>
																<td>${bk.checkIn}</td>
																<td>${bk.checkOut}</td>
																<td style="text-align:center;">${bk.numRooms}</td>
																<td style="font-weight:700;">
																	<fmt:formatNumber value="${bk.totalPrice}"
																		type="number" maxFractionDigits="0" />đ
																</td>
																<td><span
																		class="ab-badge ab-badge--${bk.status}">${bk.status}</span>
																</td>
																<td style="color:#9ca3af;font-size:.78rem;">
																	<c:if test="${not empty bk.createdAt}">
																		${fn:substring(bk.createdAt.toString(),0,10)}
																	</c:if>
																</td>
															</tr>
														</c:forEach>
													</tbody>
												</table>
											</div>
											<c:if test="${totalPages > 1}">
												<div class="ab-pager" id="bkPager">
													<c:if test="${currentPage > 1}"><a
															href="?page=${currentPage-1}&status=${statusFilter}&keyword=${keyword}&dateFrom=${dateFrom}&dateTo=${dateTo}">‹</a>
													</c:if>
													<c:forEach begin="1" end="${totalPages}" var="p">
														<c:choose>
															<c:when test="${p==currentPage}"><span
																	class="cur">${p}</span></c:when>
															<c:otherwise><a
																	href="?page=${p}&status=${statusFilter}&keyword=${keyword}&dateFrom=${dateFrom}&dateTo=${dateTo}">${p}</a>
															</c:otherwise>
														</c:choose>
													</c:forEach>
													<c:if test="${currentPage < totalPages}"><a
															href="?page=${currentPage+1}&status=${statusFilter}&keyword=${keyword}&dateFrom=${dateFrom}&dateTo=${dateTo}">›</a>
													</c:if>
												</div>
											</c:if>
										</c:otherwise>
									</c:choose>
								</div>

							</div>
						</div>
						<%@ include file="/views/common/footer.jsp" %>
				</body>

				</html>