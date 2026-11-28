<%@ page contentType="text/html;charset=UTF-8" language="java" %>
	<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
		<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
			<!DOCTYPE html>
			<html lang="vi">

			<head>
				<%@ include file="/views/common/head.jsp" %>
					<title>Gửi khiếu nại – HotelBook</title>
					<%@ include file="/views/customer/customer-style.jspf" %>
			</head>

			<body>
				<jsp:include page="/views/common/navbar.jsp" />

				<div class="hd-breadcrumb">
					<div class="hd-breadcrumb__inner">
						<a href="${pageContext.request.contextPath}/hotels"><i class="fa-solid fa-house"></i> Trang
							chủ</a>
						<span class="hd-breadcrumb__sep"><i class="fa-solid fa-chevron-right"></i></span>
						<a href="${pageContext.request.contextPath}/customer/booking/history">Lịch sử đặt phòng</a>
						<span class="hd-breadcrumb__sep"><i class="fa-solid fa-chevron-right"></i></span>
						<span class="hd-breadcrumb__current">Gửi khiếu nại</span>
					</div>
				</div>

				<div class="form-page" id="complaintPage">
					<div class="form-page__inner">

						<div class="form-card" id="complaintCard">
							<div class="form-card__header">
								<div class="form-card__header-icon form-card__header-icon--warn">
									<i class="fa-solid fa-triangle-exclamation"></i>
								</div>
								<div>
									<h1 class="form-card__title">Gửi khiếu nại</h1>
									<p class="form-card__sub">Chúng tôi luôn lắng nghe và xử lý khiếu nại trong 24–48
										giờ</p>
								</div>
							</div>

							<%-- Error --%>
								<c:if test="${not empty error}">
									<div class="bh-alert bh-alert--danger" id="alertError">
										<i class="fa-solid fa-circle-exclamation"></i>
										<c:out value="${error}" />
									</div>
								</c:if>

								<%-- Booking reference --%>
									<div class="form-ref-card" id="bookingRef">
										<div class="form-ref-card__icon form-ref-card__icon--warn">
											<i class="fa-solid fa-receipt"></i>
										</div>
										<div class="form-ref-card__info">
											<h3>
												<c:out value="${booking.hotelName}" default="Khách sạn" />
												<span class="form-ref-card__id">· Đơn #
													<c:out value="${booking.id}" />
												</span>
											</h3>
											<p>
												<i class="fa-solid fa-bed"></i>
												<c:out value="${booking.roomTypeName}" default="Phòng" />
												&nbsp;·&nbsp;
												<i class="fa-solid fa-calendar"></i>
												<c:out value="${booking.checkIn}" /> →
												<c:out value="${booking.checkOut}" />
												&nbsp;·&nbsp;
												<strong>
													<fmt:formatNumber value="${booking.totalPrice}" type="number"
														groupingUsed="true" />đ
												</strong>
											</p>
										</div>
									</div>

									<form method="post"
										action="${pageContext.request.contextPath}/customer/complaints/submit"
										id="complaintForm" class="form-body">
										<input type="hidden" name="bookingId" value="${booking.id}">

										<div class="form-group" id="fgTitle">
											<label class="form-label" for="title">
												<i class="fa-solid fa-heading"></i> Tiêu đề khiếu nại *
											</label>
											<input type="text" id="title" name="title" class="form-input"
												maxlength="255" required
												placeholder="Mô tả ngắn gọn vấn đề bạn gặp phải">
										</div>

										<div class="form-group" id="fgContent">
											<label class="form-label" for="content">
												<i class="fa-solid fa-align-left"></i> Nội dung chi tiết *
											</label>
											<textarea id="content" name="content" class="form-textarea" rows="7"
												required
												placeholder="Mô tả chi tiết sự việc, thời gian xảy ra, thiệt hại..."></textarea>
											<div class="form-char-count" id="charCount">0 / 2000 ký tự</div>
										</div>

										<div class="form-info-note">
											<i class="fa-solid fa-circle-info"></i>
											Khiếu nại của bạn sẽ được xem xét trong vòng <strong>24–48 giờ</strong>.
											Chúng tôi có thể liên hệ lại qua email để thu thập thêm thông tin.
										</div>

										<div class="form-actions">
											<a href="javascript:history.back()" class="bh-btn bh-btn--outline"
												id="btnCancel">
												<i class="fa-solid fa-arrow-left"></i> Hủy
											</a>
											<button type="submit" class="bh-btn form-submit-btn form-submit-btn--warn"
												id="btnSubmit">
												<i class="fa-solid fa-paper-plane"></i> Gửi khiếu nại
											</button>
										</div>
									</form>
						</div>

					</div>
				</div>

				<jsp:include page="/views/common/footer.jsp" />

				<script>
					(function () {
						var textarea = document.getElementById('content');
						var counter = document.getElementById('charCount');
						if (textarea && counter) {
							textarea.addEventListener('input', function () {
								var len = this.value.length;
								counter.textContent = len + ' / 2000 ký tự';
								counter.style.color = len > 1800 ? 'var(--danger)' : 'var(--text-muted)';
							});
						}
					})();
				</script>
			</body>

			</html>