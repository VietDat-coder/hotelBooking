<%@ page contentType="text/html;charset=UTF-8" language="java" %>
	<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
		<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
			<!DOCTYPE html>
			<html lang="vi">

			<head>
				<%@ include file="/views/common/head.jsp" %>
					<title>Viết đánh giá –
						<c:out value="${booking.hotelName}" default="HotelBook" />
					</title>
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
						<span class="hd-breadcrumb__current">Viết đánh giá</span>
					</div>
				</div>

				<div class="form-page" id="reviewWritePage">
					<div class="form-page__inner">

						<div class="form-card" id="reviewCard">
							<div class="form-card__header">
								<div class="form-card__header-icon">
									<i class="fa-solid fa-star"></i>
								</div>
								<div>
									<h1 class="form-card__title">Viết đánh giá</h1>
									<p class="form-card__sub">Chia sẻ trải nghiệm của bạn để giúp những khách hàng khác
									</p>
								</div>
							</div>

							<%-- Error --%>
								<c:if test="${not empty param.error}">
									<div class="bh-alert bh-alert--danger" id="alertError">
										<i class="fa-solid fa-circle-exclamation"></i>
										<c:out value="${param.error}" />
									</div>
								</c:if>

								<%-- Booking reference --%>
									<div class="form-ref-card" id="bookingRef">
										<div class="form-ref-card__icon"><i class="fa-solid fa-hotel"></i></div>
										<div class="form-ref-card__info">
											<h3>
												<c:out value="${booking.hotelName}" default="Khách sạn" />
											</h3>
											<p>
												<i class="fa-solid fa-bed"></i>
												<c:out value="${booking.roomTypeName}" default="Phòng" />
												&nbsp;·&nbsp;
												<i class="fa-solid fa-calendar"></i>
												<c:out value="${booking.checkIn}" /> →
												<c:out value="${booking.checkOut}" />
											</p>
										</div>
									</div>

									<form method="post"
										action="${pageContext.request.contextPath}/customer/review/write"
										id="reviewForm" class="form-body">
										<input type="hidden" name="bookingId" value="${booking.id}">

										<%-- Star rating --%>
											<div class="form-group" id="fgRating">
												<label class="form-label">
													<i class="fa-solid fa-star"></i> Đánh giá của bạn *
												</label>
												<div class="star-picker" id="starPicker">
													<input type="radio" id="s5" name="rating" value="5">
													<label for="s5" title="Tuyệt vời"><i
															class="fa-solid fa-star"></i></label>
													<input type="radio" id="s4" name="rating" value="4">
													<label for="s4" title="Tốt"><i class="fa-solid fa-star"></i></label>
													<input type="radio" id="s3" name="rating" value="3">
													<label for="s3" title="Bình thường"><i
															class="fa-solid fa-star"></i></label>
													<input type="radio" id="s2" name="rating" value="2">
													<label for="s2" title="Kém"><i class="fa-solid fa-star"></i></label>
													<input type="radio" id="s1" name="rating" value="1">
													<label for="s1" title="Rất tệ"><i
															class="fa-solid fa-star"></i></label>
												</div>
												<span class="star-label" id="ratingText"></span>
											</div>

											<%-- Comment --%>
												<div class="form-group" id="fgComment">
													<label class="form-label" for="comment">
														<i class="fa-solid fa-comment-dots"></i> Nhận xét chi tiết
													</label>
													<textarea id="comment" name="comment" class="form-textarea" rows="5"
														placeholder="Phòng sạch, nhân viên thân thiện, vị trí thuận tiện..."></textarea>
													<div class="form-char-count" id="charCount">0 / 1000 ký tự</div>
												</div>

												<div class="form-actions">
													<a href="${pageContext.request.contextPath}/customer/booking/detail?id=${booking.id}"
														class="bh-btn bh-btn--outline" id="btnCancel">
														<i class="fa-solid fa-arrow-left"></i> Hủy
													</a>
													<button type="submit" class="bh-btn form-submit-btn" id="btnSubmit">
														<i class="fa-solid fa-paper-plane"></i> Gửi đánh giá
													</button>
												</div>
									</form>
						</div>

					</div>
				</div>

				<jsp:include page="/views/common/footer.jsp" />

				<script>
					(function () {
						var labels = ['', 'Rất tệ', 'Kém', 'Bình thường', 'Tốt', 'Tuyệt vời'];
						var colors = ['', '#dc2626', '#d97706', '#2563eb', '#16a34a', '#16a34a'];
						var ratingText = document.getElementById('ratingText');

						document.querySelectorAll('.star-picker input').forEach(function (r) {
							r.addEventListener('change', function () {
								if (ratingText) {
									ratingText.textContent = labels[this.value] || '';
									ratingText.style.color = colors[this.value] || '';
								}
							});
						});

						/* Char counter */
						var textarea = document.getElementById('comment');
						var counter = document.getElementById('charCount');
						if (textarea && counter) {
							textarea.addEventListener('input', function () {
								var len = this.value.length;
								counter.textContent = len + ' / 1000 ký tự';
								counter.style.color = len > 900 ? 'var(--danger)' : 'var(--text-muted)';
							});
						}

						/* Validate rating selected */
						document.getElementById('reviewForm').addEventListener('submit', function (e) {
							var checked = document.querySelector('.star-picker input:checked');
							if (!checked) {
								e.preventDefault();
								alert('Vui lòng chọn số sao đánh giá!');
							}
						});
					})();
				</script>
			</body>

			</html>