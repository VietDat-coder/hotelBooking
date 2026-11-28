<%@ page contentType="text/html;charset=UTF-8" language="java" %>
	<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
		<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
			<!DOCTYPE html>
			<html lang="vi">

			<head>
				<%@ include file="/views/common/head.jsp" %>
					<title>Khách sạn của tôi – Owner Portal</title>
					<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/hotel-list-owner.css">
			</head>

			<body>
				<%@ include file="/views/common/navbar-owner.jsp" %>

					<div class="hl-page" id="hotelListPage">
						<div class="hl-inner">

							<div class="hl-topbar">
								<h1 class="hl-title">
									<i class="fa-solid fa-building" style="color:#10b981;"></i>
									Khách sạn của tôi
								</h1>
								<a href="${pageContext.request.contextPath}/owner/hotels/add" class="hl-add-btn"
									id="btnAddHotel">
									<i class="fa-solid fa-plus"></i> Thêm khách sạn
								</a>
							</div>

							<%-- Alerts --%>
								<c:if test="${not empty param.msg}">
									<div class="hl-alert hl-alert--ok" id="alertMsg">
										<i class="fa-solid fa-circle-check"></i>
										<c:out value="${param.msg}" />
									</div>
								</c:if>
								<c:if test="${not empty param.error}">
									<div class="hl-alert hl-alert--err" id="alertErr">
										<i class="fa-solid fa-circle-exclamation"></i>
										<c:out value="${param.error}" />
									</div>
								</c:if>

								<%-- Stats summary --%>
									<c:if test="${not empty hotels}">
										<div class="hl-stats">
											<div class="hl-stat-card">
												<i class="fa-solid fa-hotel" style="color:#3b82f6;"></i>
												<div>
													<div class="hl-stat-card__label">Tổng khách sạn</div>
													<div class="hl-stat-card__val">${hotels.size()}</div>
												</div>
											</div>
											<div class="hl-stat-card">
												<i class="fa-solid fa-circle-check" style="color:#10b981;"></i>
												<div>
													<div class="hl-stat-card__label">Đang hoạt động</div>
													<div class="hl-stat-card__val">
														<c:set var="activeCount" value="0" />
														<c:forEach var="h" items="${hotels}">
															<c:if test="${h.statusStr == 'ACTIVE'}">
																<c:set var="activeCount" value="${activeCount + 1}" />
															</c:if>
														</c:forEach>
														${activeCount}
													</div>
												</div>
											</div>
											<div class="hl-stat-card">
												<i class="fa-solid fa-clock" style="color:#f59e0b;"></i>
												<div>
													<div class="hl-stat-card__label">Chờ duyệt</div>
													<div class="hl-stat-card__val">
														<c:set var="pendingCount" value="0" />
														<c:forEach var="h" items="${hotels}">
															<c:if test="${h.statusStr == 'PENDING_APPROVAL'}">
																<c:set var="pendingCount" value="${pendingCount + 1}" />
															</c:if>
														</c:forEach>
														${pendingCount}
													</div>
												</div>
											</div>
										</div>
									</c:if>

									<%-- Main content --%>
										<c:choose>
											<c:when test="${empty hotels}">
												<div class="hl-table-wrap">
													<div class="hl-empty" id="emptyState">
														<i class="fa-solid fa-hotel"></i>
														<h3>Bạn chưa có khách sạn nào</h3>
														<p style="font-size:.88rem; margin-bottom:1.5rem;">Thêm khách
															sạn đầu tiên và chờ Admin phê duyệt.</p>
														<a href="${pageContext.request.contextPath}/owner/hotels/add"
															class="hl-add-btn">
															<i class="fa-solid fa-plus"></i> Thêm khách sạn đầu tiên
														</a>
													</div>
												</div>
											</c:when>
											<c:otherwise>
												<div class="hl-table-wrap">
													<table class="hl-table" id="hotelsTable">
														<thead>
															<tr>
																<th style="width:40px;">#</th>
																<th>Khách sạn</th>
																<th>Khu vực</th>
																<th>Trạng thái</th>
																<th>Đánh giá</th>
																<th>Giá từ</th>
																<th>Thao tác</th>
															</tr>
														</thead>
														<tbody>
															<c:forEach var="hotel" items="${hotels}" varStatus="st">
																<tr id="hotelRow${hotel.id}">

																	<%-- STT --%>
																		<td data-label="#">
																			<span
																				style="color:#9ca3af; font-size:.8rem;">${st.index
																				+ 1}</span>
																		</td>

																		<%-- Tên khách sạn + ảnh --%>
																			<td data-label="Khách sạn">
																				<div class="hl-hotel-row">
																					<div class="hl-hotel-thumb">
																						<c:choose>
																							<c:when
																								test="${not empty hotel.primaryImage}">
																								<img src="${pageContext.request.contextPath}${hotel.primaryImage}"
																									alt="${hotel.name}"
																									loading="lazy"
																									onerror="this.parentElement.innerHTML='<i class=\'fa-solid fa-hotel\'></i>'">
																							</c:when>
																							<c:otherwise>
																								<i
																									class="fa-solid fa-hotel"></i>
																							</c:otherwise>
																						</c:choose>
																					</div>
																					<div>
																						<div class="hl-hotel-name">
																							<c:out
																								value="${hotel.name}" />
																						</div>
																						<div class="hl-hotel-meta">
																							<span class="hl-stars">
																								<c:forEach begin="1"
																									end="${hotel.starRating}">
																									★</c:forEach>
																							</span>
																							<c:if
																								test="${not empty hotel.address}">
																								&nbsp;· <i
																									class="fa-solid fa-location-dot"
																									style="font-size:.65rem;"></i>
																								<c:out
																									value="${hotel.address}" />
																							</c:if>
																						</div>
																						<c:if
																							test="${hotel.autoAccept}">
																							<span
																								style="background:#dcfce7;color:#16a34a;font-size:.65rem;font-weight:700;
                                                         padding:1px 7px;border-radius:20px;display:inline-block;margin-top:.2rem;">
																								⚡ Auto Accept
																							</span>
																						</c:if>
																					</div>
																				</div>
																			</td>

																			<%-- Khu vực --%>
																				<td data-label="Khu vực">
																					<span
																						style="font-size:.82rem; color:#374151;">
																						<i class="fa-solid fa-map-location-dot"
																							style="color:#6b7280;"></i>
																						<c:out
																							value="${hotel.areaName}" />
																					</span>
																				</td>

																				<%-- Trạng thái --%>
																					<td data-label="Trạng thái">
																						<c:choose>
																							<c:when
																								test="${hotel.statusStr == 'ACTIVE'}">
																								<span
																									class="badge-status badge-status--active">✅
																									Hoạt động</span>
																							</c:when>
																							<c:when
																								test="${hotel.statusStr == 'PENDING_APPROVAL'}">
																								<span
																									class="badge-status badge-status--pending">⏳
																									Chờ duyệt</span>
																							</c:when>
																							<c:when
																								test="${hotel.statusStr == 'SUSPENDED'}">
																								<span
																									class="badge-status badge-status--suspended">🔴
																									Bị ngưng</span>
																							</c:when>
																							<c:otherwise>
																								<span
																									class="badge-status badge-status--closed">⚫
																									Đã đóng</span>
																							</c:otherwise>
																						</c:choose>
																					</td>

																					<%-- Đánh giá --%>
																						<td data-label="Đánh giá">
																							<c:choose>
																								<c:when
																									test="${hotel.reviewCount > 0}">
																									<div
																										class="hl-rating">
																										<span
																											class="hl-rating__score">
																											<c:out
																												value="${hotel.avgRating}" />
																										</span>
																										<span
																											class="hl-rating__count">(${hotel.reviewCount})</span>
																									</div>
																								</c:when>
																								<c:otherwise>
																									<span
																										style="color:#d1d5db; font-size:.8rem;">Chưa
																										có</span>
																								</c:otherwise>
																							</c:choose>
																						</td>

																						<%-- Giá từ --%>
																							<td data-label="Giá từ">
																								<c:choose>
																									<c:when
																										test="${not empty hotel.minPrice}">
																										<div
																											class="hl-price">
																											<fmt:formatNumber
																												value="${hotel.minPrice}"
																												type="number"
																												maxFractionDigits="0" />
																											₫
																										</div>
																										<div
																											style="font-size:.7rem; color:#9ca3af;">
																											/đêm</div>
																									</c:when>
																									<c:otherwise>
																										<span
																											style="color:#d1d5db; font-size:.8rem;">—</span>
																									</c:otherwise>
																								</c:choose>
																							</td>

																							<%-- Thao tác --%>
																								<td
																									data-label="Thao tác">
																									<div
																										class="hl-actions">
																										<%-- Sửa thông
																											tin --%>
																											<a href="${pageContext.request.contextPath}/owner/hotels/edit?id=${hotel.id}"
																												class="hl-btn hl-btn--edit"
																												id="btnEdit${hotel.id}"
																												title="Sửa thông tin">
																												<i
																													class="fa-solid fa-pen"></i>
																												Sửa
																											</a>

																											<%-- Quản lý
																												phòng
																												--%>
																												<a href="${pageContext.request.contextPath}/owner/rooms?hotelId=${hotel.id}"
																													class="hl-btn hl-btn--rooms"
																													id="btnRooms${hotel.id}"
																													title="Quản lý phòng">
																													<i
																														class="fa-solid fa-bed"></i>
																													Phòng
																												</a>

																												<%-- Booking
																													--%>
																													<a href="${pageContext.request.contextPath}/owner/bookings?hotelId=${hotel.id}"
																														class="hl-btn hl-btn--book"
																														id="btnBookings${hotel.id}"
																														title="Danh sách booking">
																														<i
																															class="fa-solid fa-calendar-check"></i>
																														Booking
																													</a>

																													<%-- Xem
																														trang
																														khách
																														hàng
																														(chỉ
																														khi
																														ACTIVE)
																														--%>
																														<c:if
																															test="${hotel.statusStr == 'ACTIVE'}">
																															<a href="${pageContext.request.contextPath}/hotels/detail?id=${hotel.id}&previewMode=owner"
																																target="_blank"
																																class="hl-btn hl-btn--view"
																																id="btnPreview${hotel.id}"
																																title="Xem trang khách hàng">
																																<i
																																	class="fa-solid fa-eye"></i>
																															</a>
																														</c:if>

																														<%-- Toggle
																															auto
																															accept
																															--%>
																															<form
																																method="post"
																																action="${pageContext.request.contextPath}/owner/hotels/toggle-auto"
																																id="fmToggle${hotel.id}"
																																style="margin:0; display:inline;">
																																<input
																																	type="hidden"
																																	name="hotelId"
																																	value="${hotel.id}">
																																<input
																																	type="hidden"
																																	name="autoAccept"
																																	value="${hotel.autoAccept ? 'false' : 'true'}">
																																<c:choose>
																																	<c:when
																																		test="${hotel.autoAccept}">
																																		<button
																																			type="submit"
																																			class="hl-btn hl-btn--auto"
																																			onclick="return confirm('Tắt tự động nhận booking?')"
																																			id="btnToggle${hotel.id}"
																																			title="Đang bật Auto – bấm để tắt">
																																			<i
																																				class="fa-solid fa-toggle-on"></i>
																																			Auto
																																		</button>
																																	</c:when>
																																	<c:otherwise>
																																		<button
																																			type="submit"
																																			class="hl-btn hl-btn--manual"
																																			onclick="return confirm('Bật tự động nhận booking?')"
																																			id="btnToggle${hotel.id}"
																																			title="Đang tắt – bấm để bật Auto">
																																			<i
																																				class="fa-solid fa-toggle-off"></i>
																																			Manual
																																		</button>
																																	</c:otherwise>
																																</c:choose>
																															</form>
																									</div>
																								</td>

																</tr>
															</c:forEach>
														</tbody>
													</table>
												</div>
											</c:otherwise>
										</c:choose>

						</div>
					</div>

					<%@ include file="/views/common/footer.jsp" %>
			</body>

			</html>