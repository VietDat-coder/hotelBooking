<%@ page contentType="text/html;charset=UTF-8" language="java" %>
	<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
		<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
			<!DOCTYPE html>
			<html lang="vi">

			<head>
				<%@ include file="/views/common/head.jsp" %>
					<title>Quản lý phòng –
						<c:out value="${hotel.name}" />
					</title>
					<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/room-list.css?v=3">
			</head>

			<body>
				<%@ include file="/views/common/navbar-owner.jsp" %>

					<div class="rl-page">
						<div class="rl-inner">

							<%-- Breadcrumb --%>
								<div class="rl-breadcrumb">
									<a href="${pageContext.request.contextPath}/owner/hotels"><i
											class="fa-solid fa-building"></i> Khách sạn của tôi</a>
									<i class="fa-solid fa-chevron-right" style="font-size:.65rem;"></i>
									<span>
										<c:out value="${hotel.name}" />
									</span>
									<i class="fa-solid fa-chevron-right" style="font-size:.65rem;"></i>
									<span style="color:#1f2937;font-weight:600;">Quản lý phòng</span>
								</div>

								<%-- Top bar --%>
									<div class="rl-topbar">
										<h1 class="rl-title">
											<i class="fa-solid fa-bed" style="color:#003580;"></i>
											Quản lý phòng
											<span class="rl-hotel-name">/
												<c:out value="${hotel.name}" />
											</span>
										</h1>
										<a href="${pageContext.request.contextPath}/owner/rooms/add?hotelId=${hotel.id}"
											class="rl-add-btn" id="btnAddRoom">
											<i class="fa-solid fa-plus"></i> Thêm loại phòng
										</a>
									</div>

									<%-- Alerts --%>
										<c:if test="${not empty param.msg}">
											<div class="rl-alert rl-alert--success"><i
													class="fa-solid fa-circle-check"></i>
												<c:out value="${param.msg}" />
											</div>
										</c:if>
										<c:if test="${not empty param.error}">
											<div class="rl-alert rl-alert--danger"><i
													class="fa-solid fa-circle-exclamation"></i>
												<c:out value="${param.error}" />
											</div>
										</c:if>

										<%-- Stats --%>
											<c:if test="${not empty rooms}">
												<div class="rl-stats">
													<div class="rl-stat-card">
														<div class="rl-stat-icon" style="background:#eff6ff;"><i
																class="fa-solid fa-bed" style="color:#2563eb;"></i>
														</div>
														<div>
															<div class="rl-stat-val">${rooms.size()}</div>
															<div class="rl-stat-lbl">Loại phòng</div>
														</div>
													</div>
													<div class="rl-stat-card">
														<div class="rl-stat-icon" style="background:#f0fdf4;"><i
																class="fa-solid fa-door-open"
																style="color:#16a34a;"></i></div>
														<div>
															<%-- Tính tổng phòng trống --%>
																<c:set var="totalAvail" value="0" />
																<c:forEach var="r" items="${rooms}">
																	<c:set var="totalAvail"
																		value="${totalAvail + r.availableRooms}" />
																</c:forEach>
																<div class="rl-stat-val">${totalAvail}</div>
																<div class="rl-stat-lbl">Phòng trống</div>
														</div>
													</div>
													<div class="rl-stat-card">
														<div class="rl-stat-icon" style="background:#fff7ed;"><i
																class="fa-solid fa-building-user"
																style="color:#ea580c;"></i></div>
														<div>
															<c:set var="totalRms" value="0" />
															<c:forEach var="r" items="${rooms}">
																<c:set var="totalRms"
																	value="${totalRms + r.totalRooms}" />
															</c:forEach>
															<div class="rl-stat-val">${totalRms}</div>
															<div class="rl-stat-lbl">Tổng phòng</div>
														</div>
													</div>
												</div>
											</c:if>

											<%-- Room grid --%>
												<c:choose>
													<c:when test="${empty rooms}">
														<div class="rl-empty" id="emptyRooms">
															<i class="fa-solid fa-bed"></i>
															<p
																style="font-size:1.1rem;font-weight:700;margin-bottom:.5rem;">
																Chưa có loại phòng nào</p>
															<p style="font-size:.88rem;margin-bottom:1.5rem;">Hãy thêm
																loại phòng đầu tiên cho khách sạn này.</p>
															<a href="${pageContext.request.contextPath}/owner/rooms/add?hotelId=${hotel.id}"
																class="rl-add-btn">
																<i class="fa-solid fa-plus"></i> Thêm loại phòng
															</a>
														</div>
													</c:when>
													<c:otherwise>
														<div class="rl-grid" id="roomGrid">
															<c:forEach var="room" items="${rooms}" varStatus="st">
																<c:set var="pct"
																	value="${room.totalRooms > 0 ? (room.availableRooms * 100 / room.totalRooms) : 0}" />
																<div class="rl-room-card ${room.status != 'ACTIVE' ? 'rl-room-card--inactive' : ''}"
																	id="roomCard${room.id}">

																	<%-- Header --%>
																		<div class="rl-room-card__head">
																			<div>
																				<div class="rl-room-card__name">
																					<c:out value="${room.name}" />
																				</div>
																				<c:if test="${not empty room.areaSqm}">
																					<div class="rl-room-card__area"><i
																							class="fa-solid fa-vector-square"></i>
																						${room.areaSqm} m²</div>
																				</c:if>
																			</div>
																			<c:choose>
																				<c:when
																					test="${room.status == 'ACTIVE'}">
																					<span
																						class="rl-badge rl-badge--active"><i
																							class="fa-solid fa-circle-check"></i>
																						Hoạt động</span>
																				</c:when>
																				<c:otherwise>
																					<span
																						class="rl-badge rl-badge--inactive"><i
																							class="fa-solid fa-eye-slash"></i>
																						Ẩn</span>
																				</c:otherwise>
																			</c:choose>
																		</div>

																		<%-- Specs chips --%>
																			<div class="rl-room-card__specs">
																				<c:if test="${not empty room.bedType}">
																					<span class="rl-spec"><i
																							class="fa-solid fa-bed"></i>
																						<c:out
																							value="${room.bedType}" />
																					</span>
																				</c:if>
																				<c:if test="${room.maxGuests > 0}">
																					<span class="rl-spec"><i
																							class="fa-solid fa-user-group"></i>
																						Tối đa ${room.maxGuests}
																						khách</span>
																				</c:if>
																				<span class="rl-spec"><i
																						class="fa-solid fa-door-open"></i>
																					${room.availableRooms}/${room.totalRooms}
																					trống</span>
																			</div>

																			<%-- Availability bar --%>
																				<div class="rl-room-card__avail">
																					<div class="rl-room-card__avail-fill
                                ${pct == 0 ? 'rl-room-card__avail-fill--zero' : (pct <= 30 ? 'rl-room-card__avail-fill--low' : '')}"
																						style="width:${pct}%;"></div>
																				</div>
																				<div class="rl-room-card__avail-label">
																					<c:choose>
																						<c:when
																							test="${room.availableRooms == 0}">
																							🔴 Hết phòng</c:when>
																						<c:when test="${pct <= 30}">🟡
																							Còn ít phòng</c:when>
																						<c:otherwise>🟢 Còn phòng
																						</c:otherwise>
																					</c:choose>
																				</div>

																				<%-- Price --%>
																					<div class="rl-room-card__price">
																						Giá từ <strong>
																							<fmt:formatNumber
																								value="${room.basePrice}"
																								type="number"
																								groupingUsed="true" />
																						</strong> đ<small>/đêm</small>
																					</div>

																					<%-- Footer actions --%>
																						<div
																							class="rl-room-card__footer">
																							<a href="${pageContext.request.contextPath}/owner/rooms/edit?id=${room.id}&hotelId=${hotel.id}"
																								class="rl-btn rl-btn--blue"
																								id="btnEdit${room.id}">
																								<i
																									class="fa-solid fa-pen"></i>
																								Sửa
																							</a>

																							<c:set var="rNums"
																								value="${roomNumbersMap[room.id]}" />
																							<button type="button"
																								class="rl-btn rl-btn--gray"
																								onclick="showRoomNumbers('${room.name}', '${rNums}')">
																								<i
																									class="fa-solid fa-list-ol"></i>
																								DS Phòng
																							</button>
																							<form method="post"
																								action="${pageContext.request.contextPath}/owner/rooms/toggle"
																								style="margin:0;"
																								id="fmToggle${room.id}">
																								<input type="hidden"
																									name="id"
																									value="${room.id}">
																								<input type="hidden"
																									name="hotelId"
																									value="${hotel.id}">
																								<input type="hidden"
																									name="status"
																									value="${room.status == 'ACTIVE' ? 'INACTIVE' : 'ACTIVE'}">
																								<c:choose>
																									<c:when
																										test="${room.status == 'ACTIVE'}">
																										<button
																											type="submit"
																											class="rl-btn rl-btn--amber"
																											onclick="return confirm('Ẩn loại phòng ${room.name}?')"
																											id="btnToggle${room.id}">
																											<i
																												class="fa-solid fa-eye-slash"></i>
																											Ẩn
																										</button>
																									</c:when>
																									<c:otherwise>
																										<button
																											type="submit"
																											class="rl-btn rl-btn--green"
																											onclick="return confirm('Hiện lại loại phòng ${room.name}?')"
																											id="btnToggle${room.id}">
																											<i
																												class="fa-solid fa-eye"></i>
																											Hiện
																										</button>
																									</c:otherwise>
																								</c:choose>
																							</form>
																						</div>

																</div>
															</c:forEach>
														</div>
													</c:otherwise>
												</c:choose>

						</div>
					</div>

					<%-- Modal danh sách phòng --%>
						<div class="modal fade" id="roomListModal" tabindex="-1" aria-hidden="true">
							<div class="modal-dialog modal-dialog-centered">
								<div class="modal-content"
									style="border-radius: 12px; border: none; box-shadow: 0 10px 25px rgba(0,0,0,.1);">
									<div class="modal-header"
										style="border-bottom: 1px solid #f3f4f6; background-color: #f8fafc; border-radius: 12px 12px 0 0;">
										<h5 class="modal-title" style="font-weight: 700; color: #1f2937;">
											<i class="fa-solid fa-bed" style="color: #003580; margin-right: 8px;"></i>
											<span id="modalRoomTypeName">Danh sách phòng</span>
										</h5>
										<button type="button" class="btn-close" data-bs-dismiss="modal"
											aria-label="Close"></button>
									</div>
									<div class="modal-body" style="padding: 1.5rem; color: #374151; line-height: 1.6;">
										<div
											style="margin-bottom: .5rem; font-size: .85rem; color: #6b7280; font-weight: 600;">
											CÁC PHÒNG THUỘC LOẠI NÀY:</div>
										<div id="modalRoomNumbersList"
											style="font-size: 1.05rem; font-weight: 500; word-break: break-word;">
											<!-- Nội dung DS phòng được inject qua JS -->
										</div>
									</div>
									<div class="modal-footer" style="border-top: none; padding-top: 0;">
										<button type="button" class="rl-btn rl-btn--gray" data-bs-dismiss="modal"
											style="padding: .5rem 1.25rem;">Đóng</button>
									</div>
								</div>
							</div>
						</div>

						<script>
							function showRoomNumbers(roomTypeName, roomNumbersStr) {
								document.getElementById('modalRoomTypeName').innerText = roomTypeName;
								document.getElementById('modalRoomNumbersList').innerText = roomNumbersStr;

								var myModal = new bootstrap.Modal(document.getElementById('roomListModal'));
								myModal.show();
							}
						</script>

						<%@ include file="/views/common/footer.jsp" %>
			</body>

			</html>