<%@ page pageEncoding="UTF-8" %>

	<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
		<!DOCTYPE html>
		<html lang="vi">

		<head>
			<%@ include file="/views/common/head.jsp" %>
				<title>Thông báo – Admin Portal</title>
				<style>
					.notif-page {
						max-width: 720px;
						margin: 32px auto;
						padding: 0 16px 48px;
					}

					.notif-page__header {
						display: flex;
						align-items: center;
						justify-content: space-between;
						margin-bottom: 24px;
						flex-wrap: wrap;
						gap: 12px;
					}

					.notif-page__title {
						font-size: 1.5rem;
						font-weight: 800;
						color: #1f2937;
						display: flex;
						align-items: center;
						gap: 10px;
						margin: 0;
					}

					.notif-page__title i {
						color: #003580;
					}

					.btn-markall {
						background: linear-gradient(135deg, #003580, #0057b8);
						color: #fff;
						border: none;
						padding: 9px 18px;
						border-radius: 10px;
						font-size: .85rem;
						font-weight: 700;
						cursor: pointer;
						display: inline-flex;
						align-items: center;
						gap: 7px;
						text-decoration: none;
						transition: all .18s;
					}

					.btn-markall:hover {
						transform: translateY(-1px);
						box-shadow: 0 4px 14px rgba(0, 53, 128, .3);
						color: #fff;
						text-decoration: none;
					}

					.notif-list {
						display: flex;
						flex-direction: column;
						gap: 10px;
					}

					.notif-card {
						background: #fff;
						border-radius: 14px;
						padding: 18px 20px;
						box-shadow: 0 2px 12px rgba(0, 53, 128, .07);
						border: 1.5px solid #e5e7eb;
						display: flex;
						gap: 14px;
						align-items: flex-start;
						transition: all .18s;
						text-decoration: none;
						color: inherit;
					}

					.notif-card:hover {
						border-color: #bfdbfe;
						box-shadow: 0 4px 20px rgba(0, 53, 128, .12);
						transform: translateY(-1px);
						text-decoration: none;
					}

					.notif-card--unread {
						border-color: #bfdbfe;
						background: linear-gradient(135deg, #eff6ff, #fff);
					}

					.notif-card__dot {
						width: 10px;
						height: 10px;
						border-radius: 50%;
						background: #93c5fd;
						flex-shrink: 0;
						margin-top: 5px;
					}

					.notif-card--unread .notif-card__dot {
						background: #2563eb;
						box-shadow: 0 0 0 3px rgba(37, 99, 235, .2);
					}

					.notif-card__body {
						flex: 1;
						min-width: 0;
					}

					.notif-card__title {
						font-size: .95rem;
						font-weight: 700;
						color: #1f2937;
						margin-bottom: 4px;
					}

					.notif-card--unread .notif-card__title {
						color: #1d4ed8;
					}

					.notif-card__msg {
						font-size: .87rem;
						color: #6b7280;
						line-height: 1.55;
						margin-bottom: 6px;
					}

					.notif-card__time {
						font-size: .75rem;
						color: #9ca3af;
						display: flex;
						align-items: center;
						gap: 5px;
					}

					.notif-card__icon {
						width: 40px;
						height: 40px;
						border-radius: 10px;
						background: #eff6ff;
						display: flex;
						align-items: center;
						justify-content: center;
						font-size: 1rem;
						color: #2563eb;
						flex-shrink: 0;
					}

					.notif-card--unread .notif-card__icon {
						background: #dbeafe;
					}

					.empty-state {
						text-align: center;
						padding: 64px 24px;
						background: #fff;
						border-radius: 16px;
						box-shadow: 0 2px 12px rgba(0, 53, 128, .07);
					}

					.empty-state i {
						font-size: 3rem;
						color: #d1d5db;
						display: block;
						margin-bottom: 16px;
					}

					.empty-state p {
						color: #9ca3af;
						font-size: 1rem;
						margin: 0;
					}

					.badge-unread {
						background: #2563eb;
						color: #fff;
						font-size: .7rem;
						font-weight: 800;
						padding: 2px 8px;
						border-radius: 20px;
						margin-left: 8px;
					}
				</style>
		</head>

		<body>
			<%@ include file="/views/common/navbar-admin.jsp" %>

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
							<form method="post" action="${pageContext.request.contextPath}/admin/notifications"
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
								<p>Chưa có thông báo nào.</p>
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
													<div class="notif-card__time"><i class="fa-regular fa-clock"></i>
														${n.createdAt}</div>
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
													<div class="notif-card__time"><i class="fa-regular fa-clock"></i>
														${n.createdAt}</div>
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