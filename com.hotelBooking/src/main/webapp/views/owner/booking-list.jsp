<%@ page contentType="text/html;charset=UTF-8" language="java" %>
	<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
		<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
			<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
				<!DOCTYPE html>
				<html lang="vi">

				<head>
					<%@ include file="/views/common/head.jsp" %>
						<title>Quản lý đặt phòng – Owner Portal</title>
						<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/booking-list.css">
				</head>

				<body>
					<%@ include file="/views/common/navbar-owner.jsp" %>

						<div class="container">

							<div class="page-header">
								<h2>
									<i class="fa-solid fa-calendar-check" style="color: #003580;"></i>
									Quản lý đặt phòng
								</h2>
							</div>

							<c:if test="${not empty param.msg}">
								<div class="alert alert-success" style="border-radius: 10px; margin-bottom: 16px;">
									<i class="fa-solid fa-check-circle"></i> ${param.msg}
								</div>
							</c:if>
							<c:if test="${not empty param.error}">
								<div class="alert alert-danger" style="border-radius: 10px; margin-bottom: 16px;">
									<i class="fa-solid fa-exclamation-circle"></i> ${param.error}
								</div>
							</c:if>

							<%-- ═══ FORM ĐẶT PHÒNG NHANH (dành cho Owner) ═══ --%>
								<div class="owner-book-section" id="ownerBookSection"
									style="background:#f0fdf4;border:1.5px solid #86efac;border-radius:14px;padding:1.25rem 1.5rem;margin-bottom:1.5rem;">
									<div style="font-weight:700;color:#166534;margin-bottom:.75rem;font-size:.95rem;">
										<i class="fa-solid fa-calendar-plus" style="color:#16a34a;"></i> Đặt phòng mới
										(cho khách)
									</div>
									<form method="get" action="${pageContext.request.contextPath}/owner/room-status"
										class="owner-book-form" id="ownerBookForm"
										style="display:flex;gap:.75rem;flex-wrap:wrap;align-items:flex-end;">
										<div style="display:flex;flex-direction:column;gap:.25rem;">
											<label style="font-size:.78rem;font-weight:600;color:#374151;">Khách
												sạn</label>
											<select name="hotelId" class="hotel-select" id="bookHotelId"
												style="min-width:180px;">
												<c:forEach var="h" items="${hotels}">
													<option value="${h.id}" ${h.id==selectedHotelId ? 'selected' : '' }>
														${h.name}</option>
												</c:forEach>
											</select>
										</div>
										<div style="display:flex;flex-direction:column;gap:.25rem;">
											<label style="font-size:.78rem;font-weight:600;color:#374151;">Nhận
												phòng</label>
											<input type="date" name="checkIn" id="bookCheckIn" value="${param.checkIn}"
												style="border:1.5px solid #d1d5db;border-radius:8px;padding:.5rem .75rem;font-size:.85rem;background:#f9fafb;">
										</div>
										<div style="display:flex;flex-direction:column;gap:.25rem;">
											<label style="font-size:.78rem;font-weight:600;color:#374151;">Trả
												phòng</label>
											<input type="date" name="checkOut" id="bookCheckOut"
												value="${param.checkOut}"
												style="border:1.5px solid #d1d5db;border-radius:8px;padding:.5rem .75rem;font-size:.85rem;background:#f9fafb;">
										</div>
										<div style="display:flex;flex-direction:column;gap:.25rem;">
											<label style="font-size:.78rem;font-weight:600;color:#374151;">Số
												phòng</label>
											<input type="number" name="numRooms" id="bookNumRooms" value="1" min="1"
												style="border:1.5px solid #d1d5db;border-radius:8px;padding:.5rem .75rem;font-size:.85rem;background:#f9fafb;width:80px;">
										</div>
										<button type="submit"
											style="background:#16a34a;color:#fff;border:none;border-radius:8px;padding:.55rem 1.1rem;font-weight:700;font-size:.85rem;cursor:pointer;display:flex;align-items:center;gap:.4rem;">
											<i class="fa-solid fa-search"></i> Xem phòng trống
										</button>
									</form>
									<div style="font-size:.75rem;color:#6b7280;margin-top:.5rem;">
										<i class="fa-solid fa-info-circle"></i> Chọn ngày rồi nhấn để xem phòng trống và
										đặt phòng cho khách
									</div>
								</div>

								<%-- Filter bar --%>
									<div class="filter-bar">
										<form method="get" action="" style="margin: 0;">
											<select name="hotelId" class="hotel-select" onchange="this.form.submit()">
												<option value="">-- Tất cả khách sạn --</option>
												<c:forEach var="h" items="${hotels}">
													<option value="${h.id}" ${h.id==selectedHotelId ? 'selected' : '' }>
														${h.name}</option>
												</c:forEach>
											</select>
										</form>

										<div class="filter-tabs">
											<a href="?hotelId=${selectedHotelId}"
												class="tab ${empty statusFilter ? 'active' : ''}">Tất cả</a> <a
												href="?hotelId=${selectedHotelId}&status=PENDING"
												class="tab ${statusFilter=='PENDING'    ? 'active' : ''}">Chờ
												duyệt</a> <a href="?hotelId=${selectedHotelId}&status=CONFIRMED"
												class="tab ${statusFilter=='CONFIRMED'  ? 'active' : ''}"> Xác
												nhận</a> <a href="?hotelId=${selectedHotelId}&status=CHECKED_IN"
												class="tab ${statusFilter=='CHECKED_IN' ? 'active' : ''}">Check-in</a>
											<a href="?hotelId=${selectedHotelId}&status=COMPLETED"
												class="tab ${statusFilter=='COMPLETED'  ? 'active' : ''}"> Hoàn
												thành</a> <a href="?hotelId=${selectedHotelId}&status=CANCELLED"
												class="tab ${statusFilter=='CANCELLED'  ? 'active' : ''}"> Đã
												hủy</a>
										</div>
									</div>

									<%-- Banner cảnh báo khi tab PENDING mà không có booking --%>
										<c:if test="${statusFilter == 'PENDING' and empty bookings}">

											<div
												style="background: #fffbeb; border: 1.5px solid #fde68a; border-radius: 12px; padding: 20px 24px; margin-bottom: 20px; display: flex; gap: 16px; align-items: flex-start;">

												<i class="fa-solid fa-triangle-exclamation"
													style="color: #d97706; font-size: 1.4rem; margin-top: 2px;"></i>

												<div>
													<div style="font-weight: 700; color: #92400e; margin-bottom: 6px;">

														Không có đơn nào chờ duyệt</div>

												</div>
											</div>

										</c:if>

										<c:choose>
											<c:when test="${empty bookings and statusFilter != 'PENDING'}">
												<div class="empty-state">
													<i class="fa-solid fa-calendar-xmark"></i> Không có đơn đặt phòng
													nào phù hợp.
												</div>
											</c:when>
											<c:otherwise>
												<div style="overflow-x: auto;">
													<table class="data-table">
														<thead>
															<tr>
																<th>#</th>
																<th>Khách sạn</th>
																<th>Khách hàng</th>
																<th>Loại phòng</th>
																<th>Check-in</th>
																<th>Check-out</th>
																<th>Tổng tiền</th>
																<th>Đặt phòng</th>
																<th>Thanh toán</th>
																<th>Thao tác</th>
															</tr>
														</thead>
														<tbody>
															<c:forEach var="b" items="${bookings}">
																<tr>
																	<td style="font-weight: 700; color: #003580;">
																		#${b.id}</td>
																	<td style="max-width: 130px; overflow: hidden; text-overflow: ellipsis; white-space: nowrap;"
																		title="${b.hotelName}">
																		<c:out value="${b.hotelName}" />
																	</td>
																	<td>
																		<c:set var="isOwnerBooked"
																			value="${not empty b.specialRequest and fn:indexOf(b.specialRequest, '[Đặt bởi Owner') == 0}" />
																		<c:choose>
																			<c:when test="${isOwnerBooked}">
																				<c:set var="sr"
																					value="${b.specialRequest}" />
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
																								value="${b.customerName}" />
																						</c:otherwise>
																					</c:choose>
																				</c:set>
																				<c:set var="guestPhoneNum">
																					<c:if
																						test="${fn:contains(sr, 'SĐT: ')}">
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
																				<div
																					style="font-weight: 600; color: #1f2937;">
																					<c:out value="${guestLabel}" />
																					<span
																						style="font-size:10px;background:#fef3c7;color:#92400e;padding:1px 4px;border-radius:4px;">Owner
																						đặt</span>
																				</div>
																				<c:if
																					test="${not empty guestPhoneNum and guestPhoneNum != ''}">
																					<div
																						style="font-size: .78rem; color: #6b7280;">
																						<i class="fa-solid fa-phone"
																							style="font-size: .7rem;"></i>
																						${guestPhoneNum}
																					</div>
																				</c:if>
																			</c:when>
																			<c:otherwise>
																				<div
																					style="font-weight: 600; color: #1f2937;">
																					<c:out value="${b.customerName}" />
																				</div>
																				<c:if
																					test="${not empty b.customerPhone}">
																					<div
																						style="font-size: .78rem; color: #6b7280;">
																						<i class="fa-solid fa-phone"
																							style="font-size: .7rem;"></i>
																						${b.customerPhone}
																					</div>
																				</c:if>
																			</c:otherwise>
																		</c:choose>
																	</td>
																	<td>
																		<c:out value="${b.roomTypeName}" />
																		<div style="font-size: .78rem; color: #6b7280;">
																			${b.numRooms} phòng · ${b.numGuests} khách
																		</div>
																	</td>
																	<td style="white-space: nowrap;">${b.checkIn}</td>
																	<td style="white-space: nowrap;">${b.checkOut}</td>
																	<td
																		style="font-weight: 700; color: #003580; white-space: nowrap;">
																		<fmt:formatNumber value="${b.totalPrice}"
																			type="number" groupingUsed="true" /> ₫
																	</td>
																	<td><span class="badge badge-${b.statusStr}">
																			<c:choose>
																				<c:when
																					test="${b.statusStr == 'PENDING'}">
																					<i class="fa-solid fa-clock"></i>
																					Chờ duyệt
																				</c:when>
																				<c:when
																					test="${b.statusStr == 'CONFIRMED'}">
																					<i class="fa-solid fa-check"></i>
																					Xác nhận
																				</c:when>
																				<c:when
																					test="${b.statusStr == 'CHECKED_IN'}">
																					<i
																						class="fa-solid fa-door-open"></i>
																					Check-in
																				</c:when>
																				<c:when
																					test="${b.statusStr == 'COMPLETED'}">
																					<i
																						class="fa-solid fa-flag-checkered"></i>
																					Hoàn thành
																				</c:when>
																				<c:when
																					test="${b.statusStr == 'CANCELLED'}">
																					<i class="fa-solid fa-xmark"></i> Đã
																					hủy
																				</c:when>
																				<c:when
																					test="${b.statusStr == 'REJECTED'}">
																					<i class="fa-solid fa-ban"></i> Từ
																					chối
																				</c:when>
																				<c:otherwise>${b.statusStr}
																				</c:otherwise>
																			</c:choose>
																		</span></td>
																	<td>
																		<c:choose>
																			<c:when
																				test="${not empty b.payment and b.payment.statusStr == 'PAID'}">
																				<c:choose>
																					<c:when
																						test="${b.totalPrice > b.payment.amount}">
																						<span class="pay-badge"
																							style="background:#fef9c3;color:#b45309;"><i
																								class="fa-solid fa-coins"></i>
																							Đã cọc</span>
																					</c:when>
																					<c:otherwise>
																						<span
																							class="pay-badge pay-paid"><i
																								class="fa-solid fa-circle-check"></i>
																							Đã TT</span>
																					</c:otherwise>
																				</c:choose>
																			</c:when>
																			<c:when test="${not empty b.payment}">
																				<span class="pay-badge pay-pending"><i
																						class="fa-solid fa-clock"></i>
																					Chờ TT</span>
																			</c:when>
																			<c:otherwise>
																				<span class="pay-badge pay-none"><i
																						class="fa-solid fa-minus"></i>
																					Chưa có</span>
																			</c:otherwise>
																		</c:choose>
																	</td>
																	<td
																		style="white-space: nowrap; display: flex; gap: 6px; align-items: center; flex-wrap: wrap;">
																		<%-- Icon xem chi tiết --%> <a
																				href="${pageContext.request.contextPath}/owner/bookings/detail?id=${b.id}"
																				class="btn-eye" title="Xem chi tiết"> <i
																					class="fa-solid fa-eye"></i>
																			</a> <%-- Xác nhận / từ chối nếu PENDING
																				--%>
																				<c:if
																					test="${b.statusStr == 'PENDING'}">
																					<form method="post"
																						action="${pageContext.request.contextPath}/owner/bookings/confirm"
																						style="margin: 0;">
																						<input type="hidden"
																							name="bookingId"
																							value="${b.id}">
																						<input type="hidden"
																							name="hotelId"
																							value="${selectedHotelId}">
																						<button type="submit"
																							class="btn-sm-action btn-confirm"
																							onclick="return confirm('Xác nhận đặt phòng #${b.id}?')">
																							<i
																								class="fa-solid fa-check"></i>
																							Duyệt
																						</button>
																					</form>
																					<form method="post"
																						action="${pageContext.request.contextPath}/owner/bookings/reject"
																						style="margin: 0;"
																						onsubmit="var r=prompt('Lý do từ chối:'); if(!r) return false; this.querySelector('[name=reason]').value=r; return true;">
																						<input type="hidden"
																							name="bookingId"
																							value="${b.id}">
																						<input type="hidden"
																							name="hotelId"
																							value="${selectedHotelId}">
																						<input type="hidden"
																							name="reason" value="">
																						<button type="submit"
																							class="btn-sm-action btn-reject">
																							<i
																								class="fa-solid fa-xmark"></i>
																							Từ chối
																						</button>
																					</form>
																				</c:if>
																				<%-- Check-in khi đến ngày và đã
																					CONFIRMED --%>
																					<c:if
																						test="${b.statusStr == 'CONFIRMED'}">
																						<c:choose>
																							<c:when
																								test="${empty b.payment or b.payment.statusStr != 'PAID'}">
																								<a href="${pageContext.request.contextPath}/owner/bookings/detail?id=${b.id}"
																									class="btn-sm-action"
																									style="background:#f59e0b;color:#fff;text-decoration:none;"
																									title="Khách cần đặt cọc trước khi Check-in">
																									<i
																										class="fa-solid fa-coins"></i>
																									Thu cọc / TT
																								</a>
																							</c:when>
																							<c:otherwise>
																								<form method="post"
																									action="${pageContext.request.contextPath}/owner/bookings/checkin"
																									style="margin:0;">
																									<input type="hidden"
																										name="bookingId"
																										value="${b.id}">
																									<input type="hidden"
																										name="redirectOwner"
																										value="true">
																									<button
																										type="submit"
																										class="btn-sm-action"
																										style="background:#0284c7;color:#fff;"
																										onclick="return confirm('Xác nhận check-in cho đơn #${b.id}?')">
																										<i
																											class="fa-solid fa-door-open"></i>
																										Check-in
																									</button>
																								</form>
																							</c:otherwise>
																						</c:choose>
																					</c:if>
																					<%-- Check-out khi đang CHECKED_IN
																						--%>
																						<c:if
																							test="${b.statusStr == 'CHECKED_IN'}">
																							<form method="post"
																								action="${pageContext.request.contextPath}/owner/bookings/checkout"
																								style="margin:0;">
																								<input type="hidden"
																									name="bookingId"
																									value="${b.id}">
																								<input type="hidden"
																									name="hotelId"
																									value="${selectedHotelId}">
																								<button type="submit"
																									class="btn-sm-action"
																									style="background:#7c3aed;color:#fff;"
																									onclick="return confirm('Xác nhận check-out cho đơn #${b.id}? Đơn sẽ chuyển sang Hoàn thành.')">
																									<i
																										class="fa-solid fa-right-from-bracket"></i>
																									Check-out
																								</button>
																							</form>
																						</c:if>
																						<c:if
																							test="${not empty b.specialRequest}">
																							<span
																								title="${b.specialRequest}"
																								style="cursor: help; color: #f59e0b;">
																								<i
																									class="fa-solid fa-note-sticky"></i>
																							</span>
																						</c:if>
																	</td>
																</tr>
															</c:forEach>
														</tbody>
													</table>
												</div>
											</c:otherwise>
										</c:choose>

						</div>
						<%-- /container --%>

							<%@ include file="/views/common/footer.jsp" %>
								<script>
									// Validate ngày đặt phòng nhanh
									var today = new Date().toISOString().split('T')[0];
									var ci = document.getElementById('bookCheckIn');
									var co = document.getElementById('bookCheckOut');
									if (ci) {ci.min = today; if (!ci.value) ci.value = today;}
									if (co) {
										var tom = new Date(); tom.setDate(tom.getDate() + 1);
										co.min = today;
										if (!co.value) co.value = tom.toISOString().split('T')[0];
									}
									document.getElementById('ownerBookForm').addEventListener('submit', function (e) {
										if (ci && co && ci.value && co.value && ci.value >= co.value) {
											alert('Ngày trả phòng phải sau ngày nhận phòng!');
											co.focus();
											e.preventDefault();
										}
									});
								</script>
				</body>

				</html>