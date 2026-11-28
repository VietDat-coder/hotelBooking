<%@ page pageEncoding="UTF-8" %>
	<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
		<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
			<!DOCTYPE html>
			<html lang="vi">

			<head>
				<%@ include file="/views/common/head.jsp" %>
					<title>Thông báo – Owner Portal</title>
					<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/notifications.css?v=3">
			</head>

			<body>
				<%@ include file="/views/common/navbar-owner.jsp" %>

					<div class="notif-page" id="notifPage">
						<div class="notif-page__header">
							<h1 class="notif-page__title">
								<i class="fa-solid fa-bell"></i>
								Thông báo
								<c:if test="${unreadNotifCount > 0}">
									<span class="badge-unread">${unreadNotifCount} mới</span>
								</c:if>
							</h1>
							<c:if test="${unreadNotifCount > 0}">
								<form method="post"
									action="${pageContext.request.contextPath}/owner/notifications/markread"
									style="margin:0;">
									<input type="hidden" name="id" value="all">
									<input type="hidden" name="back"
										value="${pageContext.request.contextPath}/owner/notifications">
									<button type="submit" class="btn-markall" id="btnMarkAll">
										<i class="fa-solid fa-check-double"></i> Đánh dấu tất cả đã đọc
									</button>
								</form>
							</c:if>
						</div>

						<%-- Upcoming check-ins section --%>
							<c:if test="${not empty upcomingCheckIns}">
								<div class="notif-upcoming" id="upcomingSection">
									<div class="notif-upcoming__title">
										<i class="fa-solid fa-calendar-day" style="color:#d97706;"></i>
										Check-in sắp tới (trong 3 ngày tới)
									</div>
									<c:forEach var="uc" items="${upcomingCheckIns}">
										<div class="notif-upcoming__item">
											<i class="fa-solid fa-door-open" style="color:#10b981;"></i>
											<div>
												<strong>
													<c:out value="${uc.customerName}" />
												</strong>
												–
												<c:out value="${uc.hotelName}" /> /
												<c:out value="${uc.roomTypeName}" />
												<br>
												<span style="color:#d97706;font-weight:700;">
													📅 Check-in: ${uc.checkIn} &nbsp;|&nbsp; Check-out: ${uc.checkOut}
												</span>
											</div>
											<a href="${pageContext.request.contextPath}/owner/bookings/detail?id=${uc.bookingId}"
												class="notif-upcoming__link">
												Xem chi tiết <i class="fa-solid fa-arrow-right"></i>
											</a>
										</div>
									</c:forEach>
								</div>
							</c:if>

							<%-- Notification list --%>
								<c:choose>
									<c:when test="${empty notifications}">
										<div class="notif-empty" id="emptyState">
											<i class="fa-solid fa-bell-slash"></i>
											<p>Bạn chưa có thông báo nào.</p>
										</div>
									</c:when>
									<c:otherwise>
										<div class="notif-list" id="notifList">
											<c:forEach var="n" items="${notifications}" varStatus="st">
												<%-- Xác định icon dựa theo nội dung title --%>
													<c:set var="iconClass" value="notif-card__icon--default" />
													<c:set var="iconFa" value="fa-solid fa-bell" />
													<c:if
														test="${n.title.contains('đặt phòng') or n.title.contains('Đặt phòng') or n.title.contains('booking') or n.title.contains('Booking')}">
														<c:set var="iconClass" value="notif-card__icon--booking" />
														<c:set var="iconFa" value="fa-solid fa-calendar-plus" />
													</c:if>
													<c:if
														test="${n.title.contains('check-in') or n.title.contains('Check-in') or n.title.contains('check in')}">
														<c:set var="iconClass" value="notif-card__icon--checkin" />
														<c:set var="iconFa" value="fa-solid fa-door-open" />
													</c:if>
													<c:if
														test="${n.title.contains('thanh toán') or n.title.contains('Thanh toán') or n.title.contains('payment')}">
														<c:set var="iconClass" value="notif-card__icon--payment" />
														<c:set var="iconFa" value="fa-solid fa-credit-card" />
													</c:if>
													<c:if
														test="${n.title.contains('đánh giá') or n.title.contains('Đánh giá') or n.title.contains('review')}">
														<c:set var="iconClass" value="notif-card__icon--review" />
														<c:set var="iconFa" value="fa-solid fa-star" />
													</c:if>

													<c:choose>
														<c:when test="${not empty n.linkUrl}">
															<a href="${n.linkUrl}"
																class="notif-card ${n.isRead ? '' : 'notif-card--unread'}"
																id="notif${n.id}">
																<div class="notif-card__icon ${iconClass}"><i
																		class="${iconFa}"></i></div>
																<div class="notif-card__body">
																	<div class="notif-card__title">
																		<c:out value="${n.title}" />
																	</div>
																	<div class="notif-card__msg">
																		<c:out value="${n.message}" />
																	</div>
																	<div class="notif-card__footer">
																		<div class="notif-card__time">
																			<i class="fa-regular fa-clock"></i>
																			${n.createdAt}
																		</div>
																		<span class="notif-card__cta">Xem chi tiết
																			→</span>
																	</div>
																</div>
																<div class="notif-card__dot"></div>
															</a>
														</c:when>
														<c:otherwise>
															<div class="notif-card ${n.isRead ? '' : 'notif-card--unread'}"
																id="notif${n.id}">
																<div class="notif-card__icon ${iconClass}"><i
																		class="${iconFa}"></i></div>
																<div class="notif-card__body">
																	<div class="notif-card__title">
																		<c:out value="${n.title}" />
																	</div>
																	<div class="notif-card__msg">
																		<c:out value="${n.message}" />
																	</div>
																	<div class="notif-card__footer">
																		<div class="notif-card__time">
																			<i class="fa-regular fa-clock"></i>
																			${n.createdAt}
																		</div>
																	</div>
																</div>
																<div class="notif-card__dot"></div>
															</div>
														</c:otherwise>
													</c:choose>
											</c:forEach>
										</div>
									</c:otherwise>
								</c:choose>
					</div>

					<%@ include file="/views/common/footer.jsp" %>
			</body>

			</html>