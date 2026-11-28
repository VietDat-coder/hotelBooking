<%@ page contentType="text/html;charset=UTF-8" language="java" %>
	<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
		<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
			<!DOCTYPE html>
			<html lang="vi">

			<head>
				<%@ include file="/views/common/head.jsp" %>
					<title>Lịch sử đặt phòng – HotelBook</title>
					<%@ include file="/views/customer/customer-style.jspf" %>
			</head>

			<body>
				<jsp:include page="/views/common/navbar.jsp" />

				<div class="hd-breadcrumb">
					<div class="hd-breadcrumb__inner">
						<a href="${pageContext.request.contextPath}/hotels"><i class="fa-solid fa-house"></i> Trang
							chủ</a>
						<span class="hd-breadcrumb__sep"><i class="fa-solid fa-chevron-right"></i></span>
						<span class="hd-breadcrumb__current">Lịch sử đặt phòng</span>
					</div>
				</div>

				<div class="bh-page" id="bookingHistoryPage">
					<div class="bh-page__inner">

						<div class="bh-header" id="bhHeader">
							<div>
								<h1 class="bh-header__title"><i class="fa-solid fa-calendar-check"></i> Lịch sử đặt
									phòng</h1>
								<p class="bh-header__sub">Quản lý tất cả các đơn đặt phòng của bạn</p>
							</div>
							<a href="${pageContext.request.contextPath}/hotels" class="bh-header__cta" id="btnFindMore">
								<i class="fa-solid fa-magnifying-glass"></i> Tìm thêm khách sạn
							</a>
						</div>

						<c:if test="${not empty param.msg}">
							<div class="bh-alert bh-alert--success" id="alertSuccess">
								<i class="fa-solid fa-circle-check"></i>
								<c:out value="${param.msg}" />
							</div>
						</c:if>

						<%-- ── NOTIFICATION BANNERS ── --%>
							<c:if test="${upcomingCount > 0}">
								<div class="bh-notif bh-notif--upcoming" id="notifUpcoming">
									<i class="fa-solid fa-bell"></i>
									<span>Bạn có <strong>${upcomingCount}</strong> đặt phòng sắp đến
										trong <strong>3 ngày tới</strong>. Hãy chuẩn bị hành lý!</span>
									<a href="?status=CONFIRMED" class="bh-notif__link">Xem ngay →</a>
								</div>
							</c:if>
							<c:if test="${expiredCount > 0}">
								<div class="bh-notif bh-notif--expired" id="notifExpired">
									<i class="fa-solid fa-clock-rotate-left"></i>
									<span>Bạn có <strong>${expiredCount}</strong> đặt phòng đã quá hạn
										chưa được cập nhật trạng thái.</span>
									<a href="?status=CONFIRMED" class="bh-notif__link">Kiểm tra →</a>
								</div>
							</c:if>

							<div class="bh-tabs" id="statusTabs">
								<a href="?" class="bh-tab <c:if test='${empty statusFilter}'>bh-tab--active</c:if>"
									id="tabAll">
									<i class="fa-solid fa-list"></i> Tất cả
								</a>
								<a href="?status=PENDING" class="bh-tab <c:if test='${statusFilter==\"
									PENDING\"}'>bh-tab--active</c:if>" id="tabPending">
									<i class="fa-solid fa-hourglass-half"></i> Chờ xác nhận
								</a>
								<a href="?status=CONFIRMED" class="bh-tab <c:if test='${statusFilter==\"
									CONFIRMED\"}'>bh-tab--active</c:if>" id="tabConfirmed">
									<i class="fa-solid fa-circle-check"></i> Đã xác nhận
								</a>
								<a href="?status=CHECKED_IN" class="bh-tab <c:if test='${statusFilter==\"
									CHECKED_IN\"}'>bh-tab--active</c:if>" id="tabCheckedIn">
									<i class="fa-solid fa-door-open"></i> Đang lưu trú
								</a>
								<a href="?status=COMPLETED" class="bh-tab <c:if test='${statusFilter==\"
									COMPLETED\"}'>bh-tab--active</c:if>" id="tabCompleted">
									<i class="fa-solid fa-star"></i> Hoàn thành
								</a>
								<a href="?status=CANCELLED" class="bh-tab <c:if test='${statusFilter==\"
									CANCELLED\"}'>bh-tab--active</c:if>" id="tabCancelled">
									<i class="fa-solid fa-ban"></i> Đã hủy
								</a>
							</div>

							<c:if test="${empty bookings}">
								<div class="bh-empty" id="bhEmpty">
									<div class="bh-empty__icon"><i class="fa-solid fa-calendar-xmark"></i></div>
									<h2 class="bh-empty__title">Không có đơn đặt phòng</h2>
									<p class="bh-empty__sub">Bạn chưa có đơn nào. Hãy tìm và đặt khách sạn ngay!</p>
									<a href="${pageContext.request.contextPath}/hotels" class="bh-empty__cta"
										id="btnEmptySearch">
										<i class="fa-solid fa-hotel"></i> Tìm khách sạn ngay
									</a>
								</div>
							</c:if>

							<c:if test="${not empty bookings}">
								<div class="bh-list" id="bookingList">
									<c:forEach var="booking" items="${bookings}" varStatus="loop">
										<div class="bh-card" id="bookingCard${booking.id}">

											<div class="bh-card__head">
												<div class="bh-card__id">
													<i class="fa-solid fa-hashtag"></i> Đơn #
													<c:out value="${booking.id}" />
												</div>
												<div class="bh-card__badges">
													<span class="bh-status-badge
                                <c:choose>
                                    <c:when test='${booking.statusStr==\" PENDING\"}'>bh-status--pending</c:when>
														<c:when test='${booking.statusStr==\"CONFIRMED\"}'>
															bh-status--confirmed</c:when>
														<c:when test='${booking.statusStr==\"CHECKED_IN\"}'>
															bh-status--checkin</c:when>
														<c:when test='${booking.statusStr==\"COMPLETED\"}'>
															bh-status--completed</c:when>
														<c:when test='${booking.statusStr==\"CANCELLED\"}'>
															bh-status--cancelled</c:when>
														<c:otherwise>bh-status--rejected</c:otherwise>
														</c:choose>">
														<c:choose>
															<c:when test="${booking.statusStr=='PENDING'}"><i
																	class="fa-solid fa-hourglass-half"></i> Chờ xác nhận
															</c:when>
															<c:when test="${booking.statusStr=='CONFIRMED'}"><i
																	class="fa-solid fa-circle-check"></i> Đã xác nhận
															</c:when>
															<c:when test="${booking.statusStr=='CHECKED_IN'}"><i
																	class="fa-solid fa-door-open"></i> Đang lưu trú
															</c:when>
															<c:when test="${booking.statusStr=='COMPLETED'}"><i
																	class="fa-solid fa-star"></i> Hoàn thành</c:when>
															<c:when test="${booking.statusStr=='CANCELLED'}"><i
																	class="fa-solid fa-ban"></i> Đã hủy</c:when>
															<c:otherwise><i class="fa-solid fa-circle-xmark"></i> Bị từ
																chối</c:otherwise>
														</c:choose>
													</span>
													<%-- Badge thanh toán (chỉ hiện khi booking đã tồn tại payment) --%>
														<c:choose>
															<c:when test="${booking.payment.statusStr=='PAID'}">
																<c:choose>
																	<c:when
																		test="${booking.totalPrice > booking.payment.amount}">
																		<span class="bh-pay-badge"
																			style="background:#fef9c3;color:#b45309;border:1px solid #fde047;">
																			<i class="fa-solid fa-coins"></i> Đã đặt cọc
																		</span>
																	</c:when>
																	<c:otherwise>
																		<span class="bh-pay-badge bh-pay--paid">
																			<i class="fa-solid fa-circle-check"></i> Đã
																			thanh toán
																		</span>
																	</c:otherwise>
																</c:choose>
															</c:when>
															<c:when
																test="${booking.payment.statusStr=='REFUNDED' || booking.payment.statusStr=='PARTIALLY_REFUNDED'}">
																<span class="bh-pay-badge bh-pay--refunded">
																	<i class="fa-solid fa-rotate-left"></i> Hoàn tiền
																</span>
															</c:when>
															<c:when
																test="${booking.statusStr=='CONFIRMED' || booking.statusStr=='CHECKED_IN'}">
																<span class="bh-pay-badge bh-pay--unpaid">
																	<i class="fa-solid fa-clock"></i> Chưa thanh toán
																</span>
															</c:when>
														</c:choose>
												</div>
											</div>

											<div class="bh-card__body">
												<div class="bh-card__img">
													<c:choose>
														<c:when test="${not empty booking.roomTypePrimaryImage}">
															<img src="${pageContext.request.contextPath}/${booking.roomTypePrimaryImage}"
																alt="<c:out value='${booking.roomTypeName}'/>"
																loading="lazy">
														</c:when>
														<c:otherwise>
															<div class="bh-card__img-ph"><i
																	class="fa-solid fa-hotel"></i></div>
														</c:otherwise>
													</c:choose>
												</div>

												<div class="bh-card__info">
													<h3 class="bh-card__hotel">
														<c:out value="${booking.hotelName}" default="Khách sạn" />
													</h3>
													<p class="bh-card__location">
														<i class="fa-solid fa-location-dot"></i>
														<c:out value="${booking.hotelAddress}" default="—" />
													</p>
													<p class="bh-card__room">
														<i class="fa-solid fa-bed"></i>
														<c:out value="${booking.roomTypeName}" default="Phòng" />
													</p>
												</div>

												<div class="bh-card__dates">
													<div class="bh-date-row">
														<div class="bh-date-box">
															<div class="bh-date-box__label"><i
																	class="fa-solid fa-plane-arrival"></i> Nhận phòng
															</div>
															<div class="bh-date-box__val">
																<c:out value="${booking.checkIn}" default="—" />
															</div>
														</div>
														<div class="bh-date-arrow">
															<i class="fa-solid fa-arrow-right-long"></i>
															<c:if test="${booking.nights > 0}">
																<span class="bh-nights">
																	<c:out value="${booking.nights}" /> đêm
																</span>
															</c:if>
														</div>
														<div class="bh-date-box">
															<div class="bh-date-box__label"><i
																	class="fa-solid fa-plane-departure"></i> Trả phòng
															</div>
															<div class="bh-date-box__val">
																<c:out value="${booking.checkOut}" default="—" />
															</div>
														</div>
													</div>
													<div class="bh-card__meta-chips">
														<c:if test="${booking.numRooms > 0}">
															<span class="bh-chip"><i
																	class="fa-solid fa-door-closed"></i>
																<c:out value="${booking.numRooms}" /> phòng
															</span>
														</c:if>
														<c:if test="${booking.numGuests > 0}">
															<span class="bh-chip"><i class="fa-solid fa-user-group"></i>
																<c:out value="${booking.numGuests}" /> khách
															</span>
														</c:if>
													</div>
												</div>

												<div class="bh-card__price-col">
													<div class="bh-card__price-label">Tổng tiền</div>
													<div class="bh-card__price-val">
														<fmt:formatNumber value="${booking.totalPrice}" type="number"
															groupingUsed="true" />
														<span class="bh-card__price-unit">đ</span>
													</div>
													<div class="bh-card__actions">
														<a href="${pageContext.request.contextPath}/customer/booking/detail?id=${booking.id}"
															class="bh-btn bh-btn--outline">
															<i class="fa-solid fa-eye"></i> Chi tiết
														</a>
														<%-- Nút thanh toán khi đã xác nhận nhưng chưa thanh toán --%>
															<c:if
																test="${(booking.statusStr=='CONFIRMED' || booking.statusStr=='CHECKED_IN') && booking.payment.statusStr=='PENDING'}">
																<%-- Kiểm tra đơn có quá hạn không (checkIn đã qua mà
																	vẫn CONFIRMED, chưa check-in) --%>
																	<c:choose>
																		<c:when
																			test="${booking.statusStr=='CONFIRMED' && not empty booking.checkIn && booking.checkIn lt nowDate}">
																			<%-- Đơn quá hạn: cảnh báo thay vì cho thanh
																				toán trực tiếp --%>
																				<button type="button"
																					class="bh-btn bh-btn--pay bh-btn--expired"
																					onclick="alert('Đơn đặt phòng #${booking.id} đã quá hạn check-in.\nNgày nhận phòng (${booking.checkIn}) đã qua nhưng bạn chưa check-in.\nVui lòng liên hệ khách sạn hoặc hủy đơn này.')">
																					<i
																						class="fa-solid fa-triangle-exclamation"></i>
																					Đơn quá hạn
																				</button>
																		</c:when>
																		<c:otherwise>
																			<a href="${pageContext.request.contextPath}/customer/payment/process?bookingId=${booking.id}"
																				class="bh-btn bh-btn--pay">
																				<i class="fa-solid fa-credit-card"></i>
																				Thanh toán
																			</a>
																		</c:otherwise>
																	</c:choose>
															</c:if>
															<c:if
																test="${(booking.statusStr=='PENDING' || booking.statusStr=='CONFIRMED') && booking.payment.statusStr!='PAID' && booking.payment.statusStr!='PARTIALLY_REFUNDED'}">
																<form method="post"
																	action="${pageContext.request.contextPath}/customer/booking/cancel"
																	style="display:inline"
																	onsubmit="return confirm('Bạn có chắc muốn hủy đơn này không?')">
																	<input type="hidden" name="bookingId"
																		value="${booking.id}">
																	<input type="hidden" name="reason"
																		value="Khách hàng tự hủy">
																	<button type="submit" class="bh-btn bh-btn--danger">
																		<i class="fa-solid fa-ban"></i> Hủy
																	</button>
																</form>
															</c:if>
															<c:if test="${booking.statusStr=='COMPLETED'}">
																<a href="${pageContext.request.contextPath}/customer/review/write?bookingId=${booking.id}"
																	class="bh-btn bh-btn--review">
																	<i class="fa-solid fa-star"></i> Đánh giá
																</a>
															</c:if>
													</div>
												</div>
											</div>

										</div>
									</c:forEach>
								</div>

								<c:if test="${totalPages > 1}">
									<nav class="hl-pagination" id="bhPagination" aria-label="Phân trang">
										<ul class="hl-pagination__list">
											<c:choose>
												<c:when test="${currentPage > 1}">
													<li class="hl-pagination__item">
														<a class="hl-pagination__link"
															href="?status=${statusFilter}&page=${currentPage-1}">
															<i class="fa-solid fa-chevron-left"></i> Trước
														</a>
													</li>
												</c:when>
												<c:otherwise>
													<li class="hl-pagination__item hl-pagination__item--disabled">
														<span class="hl-pagination__link"><i
																class="fa-solid fa-chevron-left"></i> Trước</span>
													</li>
												</c:otherwise>
											</c:choose>
											<c:forEach begin="1" end="${totalPages}" var="p">
												<c:choose>
													<c:when test="${p == currentPage}">
														<li class="hl-pagination__item hl-pagination__item--active">
															<span class="hl-pagination__link">${p}</span>
														</li>
													</c:when>
													<c:when
														test="${p==1 || p==totalPages || (p>=currentPage-2 && p<=currentPage+2)}">
														<li class="hl-pagination__item">
															<a class="hl-pagination__link"
																href="?status=${statusFilter}&page=${p}">${p}</a>
														</li>
													</c:when>
												</c:choose>
											</c:forEach>
											<c:choose>
												<c:when test="${currentPage < totalPages}">
													<li class="hl-pagination__item">
														<a class="hl-pagination__link"
															href="?status=${statusFilter}&page=${currentPage+1}">
															Tiếp <i class="fa-solid fa-chevron-right"></i>
														</a>
													</li>
												</c:when>
												<c:otherwise>
													<li class="hl-pagination__item hl-pagination__item--disabled">
														<span class="hl-pagination__link">Tiếp <i
																class="fa-solid fa-chevron-right"></i></span>
													</li>
												</c:otherwise>
											</c:choose>
										</ul>
										<div class="hl-pagination__info">
											Trang <strong>
												<c:out value="${currentPage}" />
											</strong> /
											<c:out value="${totalPages}" />
										</div>
									</nav>
								</c:if>
							</c:if>

					</div>
				</div>

				<jsp:include page="/views/common/footer.jsp" />
			</body>

			</html>