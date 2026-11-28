<%@ page pageEncoding="UTF-8" %>

	<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
		<!DOCTYPE html>
		<html lang="vi">

		<head>
			<%@ include file="/views/common/head.jsp" %>
				<title>Thông báo – HotelBook</title>
				<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/notifications.css">
				<%@ include file="/views/customer/customer-style.jspf" %>
		</head>

		<body>
			<%@ include file="/views/common/navbar.jsp" %>

				<div class="notif-page">
					<div class="notif-page__header">
						<h1 class="notif-page__title">
							<i class="fa-solid fa-bell"></i>
							Thông báo
							<c:if test="${unreadNotifCount > 0}">
								<span class="badge-unread">${unreadNotifCount} mới</span>
							</c:if>
						</h1>
						<c:if test="${unreadNotifCount > 0}">
							<form method="post" action="${pageContext.request.contextPath}/customer/notifications"
								style="margin:0;">
								<input type="hidden" name="action" value="markAll">
								<button type="submit" class="btn-markall">
									<i class="fa-solid fa-check-double"></i> Đánh dấu tất cả đã đọc
								</button>
							</form>
						</c:if>
					</div>

					<c:choose>
						<c:when test="${empty notifications}">
							<div class="empty-state">
								<i class="fa-solid fa-bell-slash"></i>
								<p>Bạn chưa có thông báo nào.</p>
							</div>
						</c:when>
						<c:otherwise>
							<div class="notif-list">
								<c:forEach var="n" items="${notifications}">
									<c:choose>
										<c:when test="${not empty n.linkUrl}">
											<a href="${n.linkUrl}"
												class="notif-card ${n.isRead ? '' : 'notif-card--unread'}">
												<div class="notif-card__icon"><i class="fa-solid fa-bell"></i></div>
												<div class="notif-card__body">
													<div class="notif-card__title">
														<c:out value="${n.title}" />
													</div>
													<div class="notif-card__msg">
														<c:out value="${n.message}" />
													</div>
													<div class="notif-card__time">
														<i class="fa-regular fa-clock"></i> ${n.createdAt}
													</div>
												</div>
												<div class="notif-card__dot"></div>
											</a>
										</c:when>
										<c:otherwise>
											<div class="notif-card ${n.isRead ? '' : 'notif-card--unread'}">
												<div class="notif-card__icon"><i class="fa-solid fa-bell"></i></div>
												<div class="notif-card__body">
													<div class="notif-card__title">
														<c:out value="${n.title}" />
													</div>
													<div class="notif-card__msg">
														<c:out value="${n.message}" />
													</div>
													<div class="notif-card__time">
														<i class="fa-regular fa-clock"></i> ${n.createdAt}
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