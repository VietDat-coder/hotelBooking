<%@ page contentType="text/html;charset=UTF-8" language="java" %>
	<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
		<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
			<!DOCTYPE html>
			<html lang="vi">

			<head>
				<%@ include file="/views/common/head.jsp" %>
					<title>Khiếu nại của tôi – HotelBook</title>
					<%@ include file="/views/customer/customer-style.jspf" %>
			</head>

			<body>
				<jsp:include page="/views/common/navbar.jsp" />

				<div class="hd-breadcrumb">
					<div class="hd-breadcrumb__inner">
						<a href="${pageContext.request.contextPath}/hotels"><i class="fa-solid fa-house"></i> Trang
							chủ</a>
						<span class="hd-breadcrumb__sep"><i class="fa-solid fa-chevron-right"></i></span>
						<span class="hd-breadcrumb__current">Khiếu nại của tôi</span>
					</div>
				</div>

				<div class="bh-page" id="complaintListPage">
					<div class="bh-page__inner">

						<div class="bh-header">
							<div>
								<h1 class="bh-header__title">
									<i class="fa-solid fa-triangle-exclamation"></i> Khiếu nại của tôi
								</h1>
								<p class="bh-header__sub">Theo dõi trạng thái xử lý các khiếu nại đã gửi</p>
							</div>
						</div>

						<c:if test="${not empty param.msg}">
							<div class="bh-alert bh-alert--success">
								<i class="fa-solid fa-circle-check"></i>
								<c:out value="${param.msg}" />
							</div>
						</c:if>

						<c:if test="${empty complaints}">
							<div class="bh-empty">
								<div class="bh-empty__icon"><i class="fa-solid fa-face-smile"></i></div>
								<h2 class="bh-empty__title">Chưa có khiếu nại nào</h2>
								<p class="bh-empty__sub">Bạn chưa gửi khiếu nại nào. Nếu có vấn đề, hãy liên hệ qua
									trang đặt phòng.</p>
								<a href="${pageContext.request.contextPath}/customer/booking/history"
									class="bh-empty__cta">
									<i class="fa-solid fa-calendar-check"></i> Xem lịch sử đặt phòng
								</a>
							</div>
						</c:if>

						<c:if test="${not empty complaints}">
							<div class="bh-list" id="complaintList">
								<c:forEach var="cp" items="${complaints}" varStatus="loop">
									<div class="bh-card" id="cpCard${cp.id}">

										<div class="bh-card__head">
											<div class="bh-card__id">
												<i class="fa-solid fa-hashtag"></i> Khiếu nại #
												<c:out value="${cp.id}" />
											</div>
											<span class="bh-status-badge
                            <c:choose>
                                <c:when test='${cp.status==\" PENDING\"}'>bh-status--pending</c:when>
												<c:when test='${cp.status==\"INVESTIGATING\"}'>bh-status--checkin
												</c:when>
												<c:when test='${cp.status==\"RESOLVED\"}'>bh-status--completed</c:when>
												<c:otherwise>bh-status--rejected</c:otherwise>
												</c:choose>">
												<c:choose>
													<c:when test="${cp.status=='PENDING'}"><i
															class="fa-solid fa-hourglass-half"></i> Chờ xử lý</c:when>
													<c:when test="${cp.status=='INVESTIGATING'}"><i
															class="fa-solid fa-magnifying-glass"></i> Đang điều tra
													</c:when>
													<c:when test="${cp.status=='RESOLVED'}"><i
															class="fa-solid fa-circle-check"></i> Đã giải quyết</c:when>
													<c:otherwise><i class="fa-solid fa-circle-xmark"></i> Đã từ chối
													</c:otherwise>
												</c:choose>
											</span>
										</div>

										<div class="cp-card__body" id="cpBody${cp.id}">
											<div class="cp-card__main">
												<h3 class="cp-card__title">
													<c:out value="${cp.title}" default="Khiếu nại" />
												</h3>
												<p class="cp-card__hotel">
													<i class="fa-solid fa-hotel"></i>
													<c:out value="${cp.hotelName}" default="Khách sạn" />
												</p>
												<p class="cp-card__date">
													<i class="fa-solid fa-clock"></i>
													Ngày gửi:
													<c:out value="${cp.createdAt}" default="—" />
												</p>

												<c:if test="${not empty cp.adminNote}">
													<div class="cp-card__admin-note" id="adminNote${cp.id}">
														<div class="cp-card__admin-note-label">
															<i class="fa-solid fa-comment-dots"></i> Phản hồi từ Admin
														</div>
														<p>
															<c:out value="${cp.adminNote}" />
														</p>
													</div>
												</c:if>

												<c:if test="${cp.refundAmount > 0}">
													<div class="cp-card__refund" id="refund${cp.id}">
														<i class="fa-solid fa-rotate-left"></i>
														Hoàn tiền:
														<strong>
															<fmt:formatNumber value="${cp.refundAmount}" type="number"
																groupingUsed="true" />đ
														</strong>
													</div>
												</c:if>
											</div>
										</div>

									</div>
								</c:forEach>
							</div>
						</c:if>

					</div>
				</div>

				<jsp:include page="/views/common/footer.jsp" />
			</body>

			</html>