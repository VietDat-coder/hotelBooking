<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
	<%@ include file="/views/common/head.jsp" %>
	<title>Quản lý đặt phòng – Owner Portal</title>
	<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/booking-list.css?v=2">
</head>
<body>
	<%@ include file="/views/common/navbar-owner.jsp" %>

	<main class="booking-page">
		<header class="booking-page__header">
			<div>
				<p class="booking-eyebrow"><span aria-hidden="true"></span> VẬN HÀNH · ĐẶT PHÒNG</p>
				<h1>Quản lý đặt phòng</h1>
				<p class="booking-page__intro">Theo dõi khách lưu trú, lịch nhận phòng và trạng thái thanh toán.</p>
			</div>
			<a class="booking-primary-btn" href="${pageContext.request.contextPath}/owner/booking/new">
				<i class="fa-solid fa-plus" aria-hidden="true"></i>
				Tạo đơn đặt phòng
			</a>
		</header>

		<c:if test="${not empty param.msg}">
			<div class="booking-alert booking-alert--success" role="status">
				<i class="fa-solid fa-circle-check" aria-hidden="true"></i>
				<c:out value="${param.msg}" />
			</div>
		</c:if>
		<c:if test="${not empty param.error}">
			<div class="booking-alert booking-alert--error" role="alert">
				<i class="fa-solid fa-circle-exclamation" aria-hidden="true"></i>
				<c:out value="${param.error}" />
			</div>
		</c:if>

		<section class="booking-overview" aria-label="Tổng quan đơn đặt phòng">
			<div class="booking-metric">
				<span class="booking-metric__icon booking-metric__icon--blue">
					<i class="fa-solid fa-calendar-days" aria-hidden="true"></i>
				</span>
				<div>
					<p>Đơn theo bộ lọc</p>
					<strong><fmt:formatNumber value="${total}" groupingUsed="true" /></strong>
				</div>
			</div>
			<div class="booking-metric">
				<span class="booking-metric__icon booking-metric__icon--amber">
					<i class="fa-solid fa-hourglass-half" aria-hidden="true"></i>
				</span>
				<div>
					<p>Chờ duyệt</p>
					<strong><fmt:formatNumber value="${pendingCount}" groupingUsed="true" /></strong>
				</div>
				<span class="booking-metric__note">Tất cả khách sạn</span>
			</div>
			<div class="booking-overview__aside">
				<i class="fa-solid fa-shield-halved" aria-hidden="true"></i>
				Đơn có tài khoản được liên kết với hồ sơ khách hàng
			</div>
		</section>

		<section class="booking-filters" aria-label="Lọc đơn đặt phòng">
			<div class="booking-filters__top">
				<div>
					<h2>Lọc danh sách</h2>
					<p>Chọn khách sạn hoặc trạng thái cần theo dõi.</p>
				</div>
				<c:if test="${selectedHotelId > 0 or not empty statusFilter}">
					<a class="booking-clear-filter"
						href="${pageContext.request.contextPath}/owner/bookings">
						<i class="fa-solid fa-rotate-left" aria-hidden="true"></i> Xóa bộ lọc
					</a>
				</c:if>
			</div>

			<div class="booking-filter-controls">
				<form class="booking-hotel-filter" method="get"
					action="${pageContext.request.contextPath}/owner/bookings">
					<label for="bookingHotelFilter">Khách sạn</label>
					<select id="bookingHotelFilter" name="hotelId" onchange="this.form.submit()">
						<option value="">Tất cả khách sạn</option>
						<c:forEach var="h" items="${hotels}">
							<option value="${h.id}" ${h.id == selectedHotelId ? 'selected' : ''}>
								<c:out value="${h.name}" />
							</option>
						</c:forEach>
					</select>
					<c:if test="${not empty statusFilter}">
						<input type="hidden" name="status" value="${statusFilter}">
					</c:if>
				</form>

				<nav class="booking-status-nav" aria-label="Lọc theo trạng thái">
					<a href="${pageContext.request.contextPath}/owner/bookings?hotelId=${selectedHotelId}"
						class="booking-status-link ${empty statusFilter ? 'is-active' : ''}"
						${empty statusFilter ? 'aria-current="page"' : ''}>Tất cả</a>
					<a href="${pageContext.request.contextPath}/owner/bookings?hotelId=${selectedHotelId}&amp;status=PENDING"
						class="booking-status-link ${statusFilter == 'PENDING' ? 'is-active' : ''}"
						${statusFilter == 'PENDING' ? 'aria-current="page"' : ''}>Chờ duyệt</a>
					<a href="${pageContext.request.contextPath}/owner/bookings?hotelId=${selectedHotelId}&amp;status=CONFIRMED"
						class="booking-status-link ${statusFilter == 'CONFIRMED' ? 'is-active' : ''}"
						${statusFilter == 'CONFIRMED' ? 'aria-current="page"' : ''}>Đã xác nhận</a>
					<a href="${pageContext.request.contextPath}/owner/bookings?hotelId=${selectedHotelId}&amp;status=CHECKED_IN"
						class="booking-status-link ${statusFilter == 'CHECKED_IN' ? 'is-active' : ''}"
						${statusFilter == 'CHECKED_IN' ? 'aria-current="page"' : ''}>Đang lưu trú</a>
					<a href="${pageContext.request.contextPath}/owner/bookings?hotelId=${selectedHotelId}&amp;status=COMPLETED"
						class="booking-status-link ${statusFilter == 'COMPLETED' ? 'is-active' : ''}"
						${statusFilter == 'COMPLETED' ? 'aria-current="page"' : ''}>Hoàn thành</a>
					<a href="${pageContext.request.contextPath}/owner/bookings?hotelId=${selectedHotelId}&amp;status=CANCELLED"
						class="booking-status-link ${statusFilter == 'CANCELLED' ? 'is-active' : ''}"
						${statusFilter == 'CANCELLED' ? 'aria-current="page"' : ''}>Đã hủy</a>
					<a href="${pageContext.request.contextPath}/owner/bookings?hotelId=${selectedHotelId}&amp;status=REJECTED"
						class="booking-status-link ${statusFilter == 'REJECTED' ? 'is-active' : ''}"
						${statusFilter == 'REJECTED' ? 'aria-current="page"' : ''}>Từ chối</a>
				</nav>
			</div>
		</section>

		<section class="booking-results" aria-labelledby="bookingResultsTitle">
			<div class="booking-results__header">
				<div>
					<h2 id="bookingResultsTitle">Danh sách đơn</h2>
					<p>
						<c:choose>
							<c:when test="${total > 0}">
								Đang hiển thị ${((currentPage - 1) * pageSize) + 1}
								– ${(currentPage - 1) * pageSize + fn:length(bookings)}
								trong ${total} đơn
							</c:when>
							<c:otherwise>Không có đơn đặt phòng phù hợp</c:otherwise>
						</c:choose>
					</p>
				</div>
			</div>

			<c:choose>
				<c:when test="${empty bookings}">
					<div class="booking-empty-state">
						<span><i class="fa-regular fa-calendar-xmark" aria-hidden="true"></i></span>
						<h3>Chưa tìm thấy đơn đặt phòng</h3>
						<p>Thử đổi trạng thái hoặc khách sạn để xem các đơn khác.</p>
						<c:if test="${selectedHotelId > 0 or not empty statusFilter}">
							<a href="${pageContext.request.contextPath}/owner/bookings">Xóa bộ lọc</a>
						</c:if>
					</div>
				</c:when>
				<c:otherwise>
					<div class="booking-table-scroll">
						<table class="booking-table">
							<caption class="visually-hidden">Các đơn đặt phòng của khách sạn</caption>
							<thead>
								<tr>
									<th scope="col">Đơn đặt / khách</th>
									<th scope="col">Khách sạn / phòng</th>
									<th scope="col">Thời gian lưu trú</th>
									<th scope="col">Tổng tiền / thanh toán</th>
									<th scope="col">Trạng thái</th>
									<th scope="col">Thao tác</th>
								</tr>
							</thead>
							<tbody>
								<c:forEach var="b" items="${bookings}">
									<c:set var="isOwnerBooked"
										value="${not empty b.specialRequest and fn:indexOf(b.specialRequest, '[Đặt bởi Owner') == 0}" />
									<c:set var="guestDisplayName"
										value="${not empty b.guestName ? b.guestName : b.customerName}" />
									<c:set var="guestDisplayPhone"
										value="${not empty b.guestPhone ? b.guestPhone : b.customerPhone}" />
									<c:if test="${isOwnerBooked and fn:contains(b.specialRequest, 'Khách: ')}">
										<c:set var="ownerGuestName"
											value="${fn:substringAfter(b.specialRequest, 'Khách: ')}" />
										<c:set var="guestDisplayName"
											value="${fn:contains(ownerGuestName, ' | ') ? fn:substringBefore(ownerGuestName, ' | ') : fn:substringBefore(ownerGuestName, ']')}" />
									</c:if>
									<c:if test="${isOwnerBooked and fn:contains(b.specialRequest, 'SĐT: ')}">
										<c:set var="ownerGuestPhone"
											value="${fn:substringAfter(b.specialRequest, 'SĐT: ')}" />
										<c:set var="guestDisplayPhone"
											value="${fn:contains(ownerGuestPhone, ' | ') ? fn:substringBefore(ownerGuestPhone, ' | ') : fn:substringBefore(ownerGuestPhone, ']')}" />
									</c:if>
									<tr>
										<td data-label="Đơn đặt / khách">
											<div class="booking-guest">
												<a class="booking-id"
													href="${pageContext.request.contextPath}/owner/bookings/detail?id=${b.id}">
													#${b.id}
												</a>
												<strong>
													<c:out value="${empty guestDisplayName ? 'Khách lưu trú' : guestDisplayName}" />
													<c:if test="${isOwnerBooked}">
														<span class="booking-owner-tag">Owner đặt</span>
													</c:if>
												</strong>
												<c:if test="${not empty guestDisplayPhone}">
													<span class="booking-muted">
														<i class="fa-solid fa-phone" aria-hidden="true"></i>
														<c:out value="${guestDisplayPhone}" />
													</span>
												</c:if>
											</div>
										</td>
										<td data-label="Khách sạn / phòng">
											<div class="booking-hotel">
												<strong><c:out value="${b.hotelName}" /></strong>
												<span><c:out value="${b.roomTypeName}" /></span>
												<small>${b.numRooms} phòng <span aria-hidden="true">·</span> ${b.numGuests} khách</small>
											</div>
										</td>
										<td data-label="Thời gian lưu trú">
											<div class="booking-dates">
												<span><i class="fa-regular fa-calendar-check" aria-hidden="true"></i>
													<c:out value="${b.checkIn}" /></span>
												<span><i class="fa-regular fa-calendar" aria-hidden="true"></i>
													<c:out value="${b.checkOut}" /></span>
												<small>${b.nights} đêm</small>
											</div>
										</td>
										<td data-label="Tổng tiền / thanh toán">
											<div class="booking-payment">
												<strong>
													<fmt:formatNumber value="${b.totalPrice}" type="number" groupingUsed="true" /> ₫
												</strong>
												<c:choose>
													<c:when test="${not empty b.payment and b.payment.statusStr == 'PAID'}">
														<c:choose>
															<c:when test="${b.totalPrice > b.payment.amount}">
																<span class="booking-pay-badge booking-pay-badge--partial">
																	<i class="fa-solid fa-coins" aria-hidden="true"></i> Đã cọc
																</span>
															</c:when>
															<c:otherwise>
																<span class="booking-pay-badge booking-pay-badge--paid">
																	<i class="fa-solid fa-circle-check" aria-hidden="true"></i> Đã thanh toán
																</span>
															</c:otherwise>
														</c:choose>
													</c:when>
													<c:when test="${not empty b.payment}">
														<span class="booking-pay-badge booking-pay-badge--pending">
															<i class="fa-solid fa-clock" aria-hidden="true"></i> Chờ thanh toán
														</span>
													</c:when>
													<c:otherwise>
														<span class="booking-pay-badge booking-pay-badge--none">
															<i class="fa-solid fa-minus" aria-hidden="true"></i> Chưa có
														</span>
													</c:otherwise>
												</c:choose>
											</div>
										</td>
										<td data-label="Trạng thái">
											<span class="booking-status booking-status--${b.statusStr}">
												<c:choose>
													<c:when test="${b.statusStr == 'PENDING'}"><i class="fa-solid fa-clock" aria-hidden="true"></i> Chờ duyệt</c:when>
													<c:when test="${b.statusStr == 'CONFIRMED'}"><i class="fa-solid fa-check" aria-hidden="true"></i> Đã xác nhận</c:when>
													<c:when test="${b.statusStr == 'CHECKED_IN'}"><i class="fa-solid fa-door-open" aria-hidden="true"></i> Đang lưu trú</c:when>
													<c:when test="${b.statusStr == 'COMPLETED'}"><i class="fa-solid fa-flag-checkered" aria-hidden="true"></i> Hoàn thành</c:when>
													<c:when test="${b.statusStr == 'CANCELLED'}"><i class="fa-solid fa-xmark" aria-hidden="true"></i> Đã hủy</c:when>
													<c:when test="${b.statusStr == 'REJECTED'}"><i class="fa-solid fa-ban" aria-hidden="true"></i> Từ chối</c:when>
													<c:otherwise><c:out value="${b.statusStr}" /></c:otherwise>
												</c:choose>
											</span>
										</td>
										<td data-label="Thao tác">
											<div class="booking-actions">
												<a class="booking-icon-btn"
													href="${pageContext.request.contextPath}/owner/bookings/detail?id=${b.id}"
													aria-label="Xem chi tiết đơn #${b.id}" title="Xem chi tiết">
													<i class="fa-solid fa-eye" aria-hidden="true"></i>
												</a>

												<c:if test="${(b.statusStr == 'PENDING' or b.statusStr == 'CONFIRMED') and (empty b.payment or b.payment.statusStr == 'PENDING' or b.payment.statusStr == 'FAILED')}">
													<a class="booking-action-btn booking-action-btn--edit"
														href="${pageContext.request.contextPath}/owner/bookings/edit?id=${b.id}">
														<i class="fa-solid fa-pen" aria-hidden="true"></i> Sửa
													</a>
													<form method="post" action="${pageContext.request.contextPath}/owner/bookings/cancel">
														<input type="hidden" name="bookingId" value="${b.id}">
														<input type="hidden" name="reason" value="Chủ khách sạn hủy đơn">
														<button type="submit" class="booking-action-btn booking-action-btn--danger"
															onclick="return confirm('Hủy đơn đặt phòng #${b.id}? Đơn sẽ được giữ trong lịch sử khách hàng.')">
															<i class="fa-solid fa-ban" aria-hidden="true"></i> Hủy
														</button>
													</form>
												</c:if>

												<c:if test="${b.statusStr == 'PENDING'}">
													<form method="post" action="${pageContext.request.contextPath}/owner/bookings/confirm">
														<input type="hidden" name="bookingId" value="${b.id}">
														<input type="hidden" name="hotelId" value="${selectedHotelId}">
														<button type="submit" class="booking-action-btn booking-action-btn--approve"
															onclick="return confirm('Xác nhận đặt phòng #${b.id}?')">
															<i class="fa-solid fa-check" aria-hidden="true"></i> Duyệt
														</button>
													</form>
													<form method="post" action="${pageContext.request.contextPath}/owner/bookings/reject"
														onsubmit="var r=prompt('Lý do từ chối:'); if(!r) return false; this.querySelector('[name=reason]').value=r; return true;">
														<input type="hidden" name="bookingId" value="${b.id}">
														<input type="hidden" name="hotelId" value="${selectedHotelId}">
														<input type="hidden" name="reason" value="">
														<button type="submit" class="booking-action-btn booking-action-btn--danger">
															<i class="fa-solid fa-xmark" aria-hidden="true"></i> Từ chối
														</button>
													</form>
												</c:if>

												<c:if test="${b.statusStr == 'CONFIRMED'}">
													<c:choose>
														<c:when test="${empty b.payment or b.payment.statusStr != 'PAID'}">
															<a class="booking-action-btn booking-action-btn--collect"
																href="${pageContext.request.contextPath}/owner/bookings/detail?id=${b.id}"
																title="Khách cần đặt cọc trước khi check-in">
																<i class="fa-solid fa-coins" aria-hidden="true"></i> Thu cọc
															</a>
														</c:when>
														<c:otherwise>
															<form method="post" action="${pageContext.request.contextPath}/owner/bookings/checkin">
																<input type="hidden" name="bookingId" value="${b.id}">
																<input type="hidden" name="redirectOwner" value="true">
																<button type="submit" class="booking-action-btn booking-action-btn--checkin"
																	onclick="return confirm('Xác nhận check-in cho đơn #${b.id}?')">
																	<i class="fa-solid fa-door-open" aria-hidden="true"></i> Check-in
																</button>
															</form>
														</c:otherwise>
													</c:choose>
												</c:if>

												<c:if test="${b.statusStr == 'CHECKED_IN'}">
													<form method="post" action="${pageContext.request.contextPath}/owner/bookings/checkout">
														<input type="hidden" name="bookingId" value="${b.id}">
														<input type="hidden" name="hotelId" value="${selectedHotelId}">
														<button type="submit" class="booking-action-btn booking-action-btn--checkout"
															onclick="return confirm('Xác nhận check-out cho đơn #${b.id}? Đơn sẽ chuyển sang Hoàn thành.')">
															<i class="fa-solid fa-right-from-bracket" aria-hidden="true"></i> Check-out
														</button>
													</form>
												</c:if>

												<c:if test="${not empty b.specialRequest}">
													<span class="booking-note" title="<c:out value='${b.specialRequest}'/>"
														aria-label="Đơn có ghi chú">
														<i class="fa-solid fa-note-sticky" aria-hidden="true"></i>
													</span>
												</c:if>
											</div>
										</td>
									</tr>
								</c:forEach>
							</tbody>
						</table>
					</div>
				</c:otherwise>
			</c:choose>
		</section>

		<c:if test="${totalPages > 1}">
			<c:set var="pageWindowStart" value="${currentPage - 2 > 1 ? currentPage - 2 : 1}" />
			<c:set var="pageWindowEnd" value="${currentPage + 2 < totalPages ? currentPage + 2 : totalPages}" />
			<nav class="booking-pagination" aria-label="Phân trang danh sách đơn">
				<p>Trang ${currentPage} / ${totalPages}</p>
				<div class="booking-pagination__links">
					<c:choose>
						<c:when test="${currentPage > 1}">
							<a href="${pageContext.request.contextPath}/owner/bookings?hotelId=${selectedHotelId}&amp;status=${statusFilter}&amp;page=${currentPage - 1}"
								aria-label="Trang trước"><i class="fa-solid fa-chevron-left" aria-hidden="true"></i></a>
						</c:when>
						<c:otherwise>
							<span class="is-disabled" aria-disabled="true"><i class="fa-solid fa-chevron-left" aria-hidden="true"></i></span>
						</c:otherwise>
					</c:choose>
					<c:forEach begin="${pageWindowStart}" end="${pageWindowEnd}" var="p">
						<c:choose>
							<c:when test="${p == currentPage}">
								<span class="is-current" aria-current="page">${p}</span>
							</c:when>
							<c:otherwise>
								<a href="${pageContext.request.contextPath}/owner/bookings?hotelId=${selectedHotelId}&amp;status=${statusFilter}&amp;page=${p}">${p}</a>
							</c:otherwise>
						</c:choose>
					</c:forEach>
					<c:choose>
						<c:when test="${currentPage < totalPages}">
							<a href="${pageContext.request.contextPath}/owner/bookings?hotelId=${selectedHotelId}&amp;status=${statusFilter}&amp;page=${currentPage + 1}"
								aria-label="Trang sau"><i class="fa-solid fa-chevron-right" aria-hidden="true"></i></a>
						</c:when>
						<c:otherwise>
							<span class="is-disabled" aria-disabled="true"><i class="fa-solid fa-chevron-right" aria-hidden="true"></i></span>
						</c:otherwise>
					</c:choose>
				</div>
			</nav>
		</c:if>
	</main>

	<%@ include file="/views/common/footer.jsp" %>
</body>
</html>
