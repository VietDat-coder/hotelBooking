<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
	<%@ include file="/views/common/head.jsp" %>
	<title>Sửa đơn đặt phòng – Owner Portal</title>
	<style>
		.booking-edit { max-width: 860px; margin: 32px auto; padding: 0 16px; }
		.booking-edit__card { background: #fff; border: 1px solid #e5e7eb; border-radius: 14px; padding: 24px; }
		.booking-edit__grid { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 18px; }
		.booking-edit__field { display: flex; flex-direction: column; gap: 7px; }
		.booking-edit__field--wide { grid-column: 1 / -1; }
		.booking-edit__field label { color: #374151; font-weight: 600; }
		.booking-edit__field input, .booking-edit__field select, .booking-edit__field textarea {
			width: 100%; padding: 10px 12px; border: 1px solid #d1d5db; border-radius: 8px; font: inherit;
		}
		.booking-edit__field textarea { min-height: 100px; resize: vertical; }
		.booking-edit__actions { display: flex; gap: 10px; justify-content: flex-end; margin-top: 22px; }
		.booking-edit__actions a, .booking-edit__actions button { padding: 10px 16px; border: 0; border-radius: 8px; text-decoration: none; font: inherit; cursor: pointer; }
		.booking-edit__cancel { background: #f3f4f6; color: #374151; }
		.booking-edit__save { background: #003580; color: #fff; }
		@media (max-width: 600px) {
			.booking-edit__grid { grid-template-columns: 1fr; }
			.booking-edit__field--wide { grid-column: auto; }
		}
	</style>
</head>
<body>
	<%@ include file="/views/common/navbar-owner.jsp" %>
	<main class="booking-edit">
		<p><a href="${pageContext.request.contextPath}/owner/bookings">← Quản lý đặt phòng</a></p>
		<h1>Sửa đơn đặt phòng #${booking.id}</h1>

		<c:if test="${not empty editError}">
			<div class="alert alert-danger" role="alert"><c:out value="${editError}" /></div>
		</c:if>
		<c:if test="${not empty param.msg}">
			<div class="alert alert-success" role="status"><c:out value="${param.msg}" /></div>
		</c:if>

		<div class="booking-edit__card">
			<p>
				<strong>Khách hàng:</strong> <c:out value="${booking.customerName}" />
				<c:if test="${not empty booking.customerEmail}"> · <c:out value="${booking.customerEmail}" /></c:if>
				<c:if test="${not empty booking.customerPhone}"> · <c:out value="${booking.customerPhone}" /></c:if>
			</p>
			<p><strong>Trạng thái:</strong> <c:out value="${booking.statusStr}" /></p>
			<c:choose>
				<c:when test="${(booking.statusStr == 'PENDING' or booking.statusStr == 'CONFIRMED') and (empty booking.payment or booking.payment.statusStr == 'PENDING' or booking.payment.statusStr == 'FAILED')}">
					<form method="post" action="${pageContext.request.contextPath}/owner/bookings/edit">
						<input type="hidden" name="bookingId" value="${booking.id}">
						<div class="booking-edit__grid">
							<div class="booking-edit__field">
								<label for="checkIn">Ngày nhận phòng</label>
								<c:choose><c:when test="${formSubmitted}"><input type="date" id="checkIn" name="checkIn" required value="${formCheckIn}"></c:when><c:otherwise><input type="date" id="checkIn" name="checkIn" required value="${booking.checkIn}"></c:otherwise></c:choose>
							</div>
							<div class="booking-edit__field">
								<label for="checkOut">Ngày trả phòng</label>
								<c:choose><c:when test="${formSubmitted}"><input type="date" id="checkOut" name="checkOut" required value="${formCheckOut}"></c:when><c:otherwise><input type="date" id="checkOut" name="checkOut" required value="${booking.checkOut}"></c:otherwise></c:choose>
							</div>
							<div class="booking-edit__field">
								<label for="roomTypeId">Loại phòng</label>
								<select id="roomTypeId" name="roomTypeId" required>
									<c:forEach var="roomType" items="${roomTypes}">
										<c:if test="${roomType.active}">
											<option value="${roomType.id}" ${formSubmitted ? (formRoomTypeId == roomType.id ? 'selected' : '') : (booking.roomTypeId == roomType.id ? 'selected' : '')}>
												<c:out value="${roomType.name}" /> · tối đa ${roomType.maxGuests} khách/phòng
											</option>
										</c:if>
									</c:forEach>
								</select>
							</div>
							<div class="booking-edit__field">
								<label for="numRooms">Số phòng</label>
								<c:choose><c:when test="${formSubmitted}"><input type="number" id="numRooms" name="numRooms" min="1" required value="${formNumRooms}"></c:when><c:otherwise><input type="number" id="numRooms" name="numRooms" min="1" required value="${booking.numRooms}"></c:otherwise></c:choose>
							</div>
							<div class="booking-edit__field">
								<label for="numGuests">Số khách</label>
								<c:choose><c:when test="${formSubmitted}"><input type="number" id="numGuests" name="numGuests" min="1" required value="${formNumGuests}"></c:when><c:otherwise><input type="number" id="numGuests" name="numGuests" min="1" required value="${booking.numGuests}"></c:otherwise></c:choose>
							</div>
							<div class="booking-edit__field booking-edit__field--wide">
								<label for="specialRequest">Ghi chú / yêu cầu đặc biệt</label>
								<c:choose><c:when test="${formSubmitted}"><textarea id="specialRequest" name="specialRequest"><c:out value="${formSpecialRequest}" /></textarea></c:when><c:otherwise><textarea id="specialRequest" name="specialRequest"><c:out value="${booking.specialRequest}" /></textarea></c:otherwise></c:choose>
							</div>
						</div>
						<p>Giá được tính lại theo loại phòng, ngày ở và số phòng mới. Đơn đã thanh toán, có giao dịch hoàn tiền hoặc đã gán phòng cụ thể không thể sửa.</p>
						<div class="booking-edit__actions">
							<a class="booking-edit__cancel" href="${pageContext.request.contextPath}/owner/bookings">Quay lại</a>
							<button class="booking-edit__save" type="submit">Lưu thay đổi</button>
						</div>
					</form>
				</c:when>
				<c:otherwise>
					<p role="status">Đơn này không còn ở trạng thái có thể chỉnh sửa hoặc đã thanh toán.</p>
					<div class="booking-edit__actions"><a class="booking-edit__cancel" href="${pageContext.request.contextPath}/owner/bookings">Quay lại</a></div>
				</c:otherwise>
			</c:choose>
		</div>
	</main>
	<%@ include file="/views/common/footer.jsp" %>
</body>
</html>
