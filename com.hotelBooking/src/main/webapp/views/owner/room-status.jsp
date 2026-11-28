<%@ page contentType="text/html;charset=UTF-8" language="java" %>
	<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
		<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
			<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
				<!DOCTYPE html>
				<html lang="vi">

				<head>
					<%@ include file="/views/common/head.jsp" %>
						<title>Trạng thái phòng hôm nay – Owner Portal</title>
						<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/room-status.css">
				</head>

				<body>
					<%@ include file="/views/common/navbar-owner.jsp" %>

						<div class="rs-page" id="roomStatusPage">
							<div class="rs-container">

								<%-- Header --%>
									<div class="rs-page-header">
										<div>
											<h1 class="rs-page-title">
												<i class="fa-solid fa-hotel"></i> Trạng thái phòng hôm nay
											</h1>
											<p class="rs-page-sub">Ngày: <strong id="todayDate"></strong></p>
										</div>
										<div style="display:flex;align-items:center;gap:1rem;flex-wrap:wrap;">
											<a href="${pageContext.request.contextPath}/owner/booking/new?hotelId=${selectedHotelId}"
												style="display:inline-flex;align-items:center;gap:.45rem;padding:.6rem 1.2rem;
                          background:linear-gradient(135deg,#003580,#0057b8);color:#fff;border-radius:10px;
                          font-size:.85rem;font-weight:700;text-decoration:none;
                          box-shadow:0 3px 10px rgba(0,53,128,.25);transition:all .2s;" id="btnOwnerBook"
												onmouseover="this.style.transform='translateY(-2px)'"
												onmouseout="this.style.transform=''">
												<i class="fa-solid fa-calendar-plus"></i> Đặt phòng cho khách
											</a>
											<div class="rs-legend" id="rsLegend">
												<span class="rs-legend-item rs-legend-item--available"><i
														class="fa-solid fa-circle"></i> Trống</span>
												<span class="rs-legend-item rs-legend-item--booked"><i
														class="fa-solid fa-circle"></i> Đã đặt</span>
												<span class="rs-legend-item rs-legend-item--checkin"><i
														class="fa-solid fa-circle"></i> Check-in</span>
												<span class="rs-legend-item rs-legend-item--completed"><i
														class="fa-solid fa-circle"></i> Check-out</span>
												<span class="rs-legend-item rs-legend-item--pending"><i
														class="fa-solid fa-circle"></i> Chờ duyệt</span>
											</div>
										</div>
									</div>

									<%-- Messages --%>
										<c:if test="${not empty param.msg}">
											<div class="rs-alert rs-alert--success"><i
													class="fa-solid fa-check-circle"></i> ${param.msg}</div>
										</c:if>
										<c:if test="${not empty param.error}">
											<div class="rs-alert rs-alert--danger"><i
													class="fa-solid fa-exclamation-circle"></i> ${param.error}</div>
										</c:if>

										<%-- Hotel Selector Tabs --%>
											<c:if test="${empty hotels}">
												<div class="rs-empty-state">
													<i class="fa-solid fa-hotel"></i>
													<h3>Bạn chưa có khách sạn nào</h3>
													<a href="${pageContext.request.contextPath}/owner/hotels/add"
														class="rs-btn rs-btn--primary">
														<i class="fa-solid fa-plus"></i> Thêm khách sạn
													</a>
												</div>
											</c:if>

											<c:if test="${not empty hotels}">
												<%-- Hotel selector tabs --%>
													<div class="rs-hotel-tabs" id="rsHotelTabs">
														<c:forEach var="h" items="${hotels}" varStatus="st">
															<button
																class="rs-hotel-tab ${h.id == selectedHotelId ? 'rs-hotel-tab--active' : ''}"
																onclick="location.href='?hotelId=${h.id}'"
																id="tabHotel${h.id}">
																<i class="fa-solid fa-hotel"></i>
																<span>
																	<c:out value="${h.name}" />
																</span>
																<c:if test="${h.id == selectedHotelId}">
																	<span class="rs-hotel-tab-rooms">
																		<c:out value="${fn:length(roomTypes)}" /> loại
																		phòng
																	</span>
																</c:if>
															</button>
														</c:forEach>
													</div>

													<%-- Room Status Board --%>
														<c:if test="${not empty selectedHotel}">
															<div class="rs-hotel-info" id="rsHotelInfo">
																<h2 class="rs-hotel-name">
																	<c:out value="${selectedHotel.name}" />
																</h2>
																<span class="rs-hotel-addr"><i
																		class="fa-solid fa-location-dot"></i>
																	<c:out value="${selectedHotel.address}" />
																</span>
															</div>

															<c:if test="${empty roomTypes}">
																<div class="rs-empty-state">
																	<i class="fa-solid fa-bed"></i>
																	<p>Khách sạn này chưa có loại phòng nào.</p>
																	<a href="${pageContext.request.contextPath}/owner/rooms/add?hotelId=${selectedHotelId}"
																		class="rs-btn rs-btn--primary">
																		<i class="fa-solid fa-plus"></i> Thêm phòng
																	</a>
																</div>
															</c:if>

															<c:if test="${not empty roomTypes}">
																<div class="rs-board" id="rsBoard">
																	<c:forEach var="rt" items="${roomTypes}">
																		<div class="rs-room-group" id="group${rt.id}">
																			<div class="rs-room-group__header">
																				<div class="rs-room-group__title">
																					<i class="fa-solid fa-bed"></i>
																					<span>
																						<c:out value="${rt.name}" />
																					</span>
																					<c:if
																						test="${not empty rt.bedType}">
																						<span
																							class="rs-room-group__bed">
																							<c:out
																								value="${rt.bedType}" />
																						</span>
																					</c:if>
																				</div>
																				<div class="rs-room-group__meta">
																					<span class="rs-room-group__price">
																						<fmt:formatNumber
																							value="${rt.basePrice}"
																							type="number"
																							groupingUsed="true" />đ/đêm
																					</span>
																					<span
																						class="rs-room-group__avail ${rt.availableRooms <= 0 ? 'rs-room-group__avail--zero' : ''}">
																						${rt.availableRooms}/${rt.totalRooms}
																						trống
																					</span>
																				</div>
																			</div>

																			<%-- Room buttons grid --%>
																				<div class="rs-rooms-grid"
																					id="grid${rt.id}">
																					<c:set var="bookedCount"
																						value="${rt.totalRooms - rt.availableRooms}" />

																					<%-- BOOKED / CHECKED_IN rooms (chưa
																						có roomId) --%>
																						<c:forEach var="bk"
																							items="${todayBookings}">
																							<c:if
																								test="${bk.roomTypeId == rt.id and bk.roomId <= 0}">
																								<c:set var="safeReq"
																									value="${fn:replace(fn:replace(bk.specialRequest, &quot;&apos;&quot;, &apos; &apos;), &apos;&quot;&apos;, &apos; &apos;)}" />
																								<div class="rs-room-btn ${bk.statusStr == 'CHECKED_IN' ? 'rs-room-btn--checkin' : bk.statusStr == 'COMPLETED' ? 'rs-room-btn--completed' : bk.statusStr == 'PENDING' ? 'rs-room-btn--pending' : 'rs-room-btn--booked'}"
																									id="roomBtn_bk${bk.id}"
																									onclick="showBookingModal(${bk.id}, '${bk.customerName}', '${bk.checkIn}', '${bk.checkOut}', '${bk.statusStr}', '${bk.totalPrice}', '${bk.roomTypeName}', '${safeReq}')"
																									title="Chưa xếp phòng | Đặt bởi ${bk.customerName} | ${bk.checkIn} → ${bk.checkOut}">
																									<div
																										class="rs-room-btn__icon">
																										<c:if
																											test="${bk.statusStr == 'CHECKED_IN'}">
																											<i
																												class="fa-solid fa-door-open"></i>
																										</c:if>
																										<c:if
																											test="${bk.statusStr == 'COMPLETED'}">
																											<i
																												class="fa-solid fa-broom"></i>
																										</c:if>
																										<c:if
																											test="${bk.statusStr == 'PENDING'}">
																											<i
																												class="fa-solid fa-clock"></i>
																										</c:if>
																										<c:if
																											test="${bk.statusStr != 'CHECKED_IN' and bk.statusStr != 'COMPLETED' and bk.statusStr != 'PENDING'}">
																											<i
																												class="fa-solid fa-user-check"></i>
																										</c:if>
																									</div>
																									<div
																										class="rs-room-btn__label">
																										<c:if
																											test="${bk.statusStr == 'CHECKED_IN'}">
																											Check-in
																										</c:if>
																										<c:if
																											test="${bk.statusStr == 'COMPLETED'}">
																											Check-out
																										</c:if>
																										<c:if
																											test="${bk.statusStr == 'PENDING'}">
																											Chờ duyệt
																										</c:if>
																										<c:if
																											test="${bk.statusStr != 'CHECKED_IN' and bk.statusStr != 'COMPLETED' and bk.statusStr != 'PENDING'}">
																											Đã đặt
																										</c:if>
																									</div>
																									<div
																										class="rs-room-btn__guest">
																										<c:out
																											value="${bk.customerName}" />
																									</div>
																								</div>
																							</c:if>
																						</c:forEach>

																						<%-- Phòng vật lý từ DB: phân
																							biệt AVAILABLE / OCCUPIED /
																							MAINTENANCE --%>
																							<c:set var="physRooms"
																								value="${physicalRoomsMap[rt.id]}" />
																							<c:choose>
																								<c:when
																									test="${not empty physRooms}">
																									<c:forEach var="pr"
																										items="${physRooms}">
																										<c:set
																											var="assignedBk"
																											value="" />
																										<c:forEach
																											var="bk"
																											items="${todayBookings}">
																											<c:if
																												test="${bk.roomId == pr['id']}">
																												<c:set
																													var="assignedBk"
																													value="${bk}" />
																											</c:if>
																										</c:forEach>

																										<c:choose>
																											<c:when
																												test="${not empty assignedBk}">
																												<c:set
																													var="bk"
																													value="${assignedBk}" />
																												<c:set
																													var="safeReq"
																													value="${fn:replace(fn:replace(bk.specialRequest, &quot;&apos;&quot;, &apos; &apos;), &apos;&quot;&apos;, &apos; &apos;)}" />
																												<div class="rs-room-btn ${bk.statusStr == 'CHECKED_IN' ? 'rs-room-btn--checkin' : bk.statusStr == 'COMPLETED' ? 'rs-room-btn--completed' : bk.statusStr == 'PENDING' ? 'rs-room-btn--pending' : 'rs-room-btn--booked'}"
																													id="roomBtn_bk${bk.id}"
																													onclick="showBookingModal(${bk.id}, '${bk.customerName}', '${bk.checkIn}', '${bk.checkOut}', '${bk.statusStr}', '${bk.totalPrice}', '${bk.roomTypeName}', '${safeReq}')"
																													title="Phòng ${pr['roomNumber']} | Đặt bởi ${bk.customerName} | ${bk.checkIn} → ${bk.checkOut}">
																													<div
																														class="rs-room-btn__icon">
																														<c:if
																															test="${bk.statusStr == 'CHECKED_IN'}">
																															<i
																																class="fa-solid fa-door-open"></i>
																														</c:if>
																														<c:if
																															test="${bk.statusStr == 'COMPLETED'}">
																															<i
																																class="fa-solid fa-broom"></i>
																														</c:if>
																														<c:if
																															test="${bk.statusStr == 'PENDING'}">
																															<i
																																class="fa-solid fa-clock"></i>
																														</c:if>
																														<c:if
																															test="${bk.statusStr != 'CHECKED_IN' and bk.statusStr != 'COMPLETED' and bk.statusStr != 'PENDING'}">
																															<i
																																class="fa-solid fa-user-check"></i>
																														</c:if>
																													</div>
																													<div
																														class="rs-room-btn__label">
																														${pr['roomNumber']}
																													</div>
																													<div
																														class="rs-room-btn__guest">
																														<c:out
																															value="${bk.customerName}" />
																													</div>
																												</div>
																											</c:when>
																											<c:when
																												test="${pr['status'] == 'AVAILABLE'}">
																												<div class="rs-room-btn rs-room-btn--available"
																													id="availRoom_${pr['id']}"
																													onclick="bookRoom(${pr['id']}, ${rt.id}, '${rt.name}', '${pr['roomNumber']}')"
																													title="Phòng ${pr['roomNumber']} – Trống – Click để đặt">
																													<div
																														class="rs-room-btn__icon">
																														<i
																															class="fa-solid fa-door-open"></i>
																													</div>
																													<div
																														class="rs-room-btn__label">
																														${pr['roomNumber']}
																													</div>
																													<div
																														class="rs-room-btn__guest">
																														Ấn
																														để
																														đặt
																													</div>
																												</div>
																											</c:when>
																											<c:when
																												test="${pr['status'] == 'MAINTENANCE'}">
																												<div class="rs-room-btn rs-room-btn--maintenance"
																													id="maintRoom_${pr['id']}"
																													title="Phòng ${pr['roomNumber']} – Đang bảo trì">
																													<div
																														class="rs-room-btn__icon">
																														<i
																															class="fa-solid fa-wrench"></i>
																													</div>
																													<div
																														class="rs-room-btn__label">
																														${pr['roomNumber']}
																													</div>
																													<div
																														class="rs-room-btn__guest">
																														Bảo
																														trì
																													</div>
																												</div>
																											</c:when>
																											<c:otherwise>
																												<%-- OCCUPIED
																													nhưng
																													không
																													tìm
																													thấy
																													booking
																													--%>
																													<div class="rs-room-btn rs-room-btn--booked"
																														id="occRoom_${pr['id']}"
																														title="Phòng ${pr['roomNumber']} – Đã có khách / Đang sử dụng">
																														<div
																															class="rs-room-btn__icon">
																															<i
																																class="fa-solid fa-user-check"></i>
																														</div>
																														<div
																															class="rs-room-btn__label">
																															${pr['roomNumber']}
																														</div>
																														<div
																															class="rs-room-btn__guest">
																															Đang
																															sử
																															dụng
																														</div>
																													</div>
																											</c:otherwise>
																										</c:choose>
																									</c:forEach>
																								</c:when>
																								<c:otherwise>
																									<div
																										style="padding:20px; color:#94a3b8; font-size:.85rem;">
																										Chưa cấu hình
																										phòng vật lý.
																										<a
																											href="${pageContext.request.contextPath}/owner/rooms?hotelId=${selectedHotelId}">Cấu
																											hình
																											ngay</a>
																									</div>
																								</c:otherwise>
																							</c:choose>
																				</div>
																		</div>
																	</c:forEach>
																</div>
															</c:if>
														</c:if>
											</c:if>

							</div>
						</div>

						<%-- ═══ BOOKING MODAL ═══ --%>
							<div class="rs-modal-overlay" id="rsModal" onclick="closeModal()" style="display:none;">
								<div class="rs-modal" id="rsModalCard" onclick="event.stopPropagation()">
									<div class="rs-modal-header">
										<h3 id="modalTitle"><i class="fa-solid fa-file-invoice"></i> Chi tiết đặt phòng
										</h3>
										<button class="rs-modal-close" onclick="closeModal()"><i
												class="fa-solid fa-xmark"></i></button>
									</div>
									<div class="rs-modal-body" id="modalBody">
										<%-- Filled by JS --%>
									</div>
									<div class="rs-modal-footer" id="modalFooter">
										<a id="modalDetailLink" href="#" class="rs-btn rs-btn--primary">
											<i class="fa-solid fa-eye"></i> Xem chi tiết
										</a>
										<%-- Check-in form (hiện khi CONFIRMED) --%>
											<form id="modalCheckinForm" method="post"
												action="${pageContext.request.contextPath}/owner/bookings/checkin"
												style="display:none; margin:0;">
												<input type="hidden" name="bookingId" id="modalCheckinId">
												<input type="hidden" name="hotelId" value="${selectedHotelId}">
												<button type="submit" class="rs-btn"
													style="background:#16a34a;color:#fff;"
													onclick="return confirm('Xác nhận check-in?')">
													<i class="fa-solid fa-door-open"></i> Check-in
												</button>
											</form>
											<%-- Check-out form (hiện khi CHECKED_IN) --%>
												<form id="modalCheckoutForm" method="post"
													action="${pageContext.request.contextPath}/owner/bookings/checkout"
													style="display:none; margin:0;">
													<input type="hidden" name="bookingId" id="modalCheckoutId">
													<input type="hidden" name="hotelId" value="${selectedHotelId}">
													<button type="submit" class="rs-btn"
														style="background:#7c3aed;color:#fff;"
														onclick="return confirm('Xác nhận check-out và hoàn tất đơn?')">
														<i class="fa-solid fa-right-from-bracket"></i> Check-out
													</button>
												</form>
												<button class="rs-btn rs-btn--outline" onclick="closeModal()">
													<i class="fa-solid fa-xmark"></i> Đóng
												</button>
									</div>
								</div>
							</div>

							<%@ include file="/views/common/footer.jsp" %>

								<script>
									var CTX = '${pageContext.request.contextPath}';

									// Today date
									document.getElementById('todayDate').textContent = new Date().toLocaleDateString('vi-VN', {weekday: 'long', year: 'numeric', month: 'long', day: 'numeric'});

									function showBookingModal(id, customer, checkIn, checkOut, status, total, roomType, specialReq) {
										var statusLabel = {
											'PENDING': '<span style="color:#d97706;background:#fef3c7;padding:3px 10px;border-radius:999px;font-size:.8rem;font-weight:700;">⏳ Chờ duyệt</span>',
											'CONFIRMED': '<span style="color:#0057b8;background:#dbeafe;padding:3px 10px;border-radius:999px;font-size:.8rem;font-weight:700;">✅ Đã xác nhận</span>',
											'CHECKED_IN': '<span style="color:#16a34a;background:#dcfce7;padding:3px 10px;border-radius:999px;font-size:.8rem;font-weight:700;">🏨 Check-in</span>',
											'COMPLETED': '<span style="color:#7c3aed;background:#f3e8ff;padding:3px 10px;border-radius:999px;font-size:.8rem;font-weight:700;">🎉 Hoàn thành</span>',
											'CANCELLED': '<span style="color:#dc2626;background:#fee2e2;padding:3px 10px;border-radius:999px;font-size:.8rem;font-weight:700;">❌ Đã hủy</span>'
										}[status] || status;

										var totalFmt = Number(total).toLocaleString('vi-VN');

										// Parse tên khách thật từ special request (khi owner đặt thay)
										var displayName = customer;
										var guestNote = '';
										var isOwnerBooked = false;
										if (specialReq && specialReq.indexOf('[Đặt bởi Owner') === 0) {
											isOwnerBooked = true;
											var guestMatch = specialReq.match(/Khách:\s*([^|\]]+)/);
											var phoneMatch = specialReq.match(/SĐT:\s*([^|\]]+)/);
											if (guestMatch) displayName = guestMatch[1].trim();
											if (phoneMatch) guestNote += ' <span style="color:#6b7280;font-weight:400;">📞 ' + phoneMatch[1].trim() + '</span>';
											guestNote = '<span style="display:inline-block;margin-left:6px;padding:1px 8px;background:#fef3c7;color:#92400e;border-radius:20px;font-size:.72rem;font-weight:600;">🏷️ Owner đặt</span>' + guestNote;
										}

										document.getElementById('modalBody').innerHTML = `
        <div class="rs-modal-info-row"><span>Khách hàng</span><strong>\${displayName}</strong>\${guestNote}</div>
        <div class="rs-modal-info-row"><span>Loại phòng</span><strong>\${roomType}</strong></div>
        <div class="rs-modal-info-row"><span>Check-in</span><strong>\${checkIn}</strong></div>
        <div class="rs-modal-info-row"><span>Check-out</span><strong>\${checkOut}</strong></div>
        <div class="rs-modal-info-row"><span>Trạng thái</span>\${statusLabel}</div>
        <div class="rs-modal-info-row"><span>Tổng tiền</span><strong style="color:#003580;">\${totalFmt}₫</strong></div>
    `;

										document.getElementById('modalDetailLink').href = CTX + '/owner/bookings/detail?id=' + id;

										// Check-in/out buttons
										var ciForm = document.getElementById('modalCheckinForm');
										var coForm = document.getElementById('modalCheckoutForm');
										if (ciForm) {
											document.getElementById('modalCheckinId').value = id;
											ciForm.style.display = (status === 'CONFIRMED') ? 'inline-block' : 'none';
										}
										if (coForm) {
											document.getElementById('modalCheckoutId').value = id;
											coForm.style.display = (status === 'CHECKED_IN') ? 'inline-block' : 'none';
										}

										document.getElementById('rsModal').style.display = 'flex';
										setTimeout(function () {document.getElementById('rsModalCard').classList.add('rs-modal--show');}, 10);
									}

									function bookRoom(roomId, roomTypeId, roomName, roomNumber) {
										location.href = CTX + '/owner/booking/quick?hotelId=${selectedHotelId}&roomId=' + roomId;
									}

									function closeModal() {
										document.getElementById('rsModalCard').classList.remove('rs-modal--show');
										setTimeout(function () {document.getElementById('rsModal').style.display = 'none';}, 200);
									}

									// Keyboard close
									document.addEventListener('keydown', function (e) {if (e.key === 'Escape') closeModal();});
								</script>
				</body>

				</html>