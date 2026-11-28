<%@ page contentType="text/html;charset=UTF-8" language="java" %>
	<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
		<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
			<!DOCTYPE html>
			<html lang="vi">

			<head>
				<%@ include file="/views/common/head.jsp" %>
					<title>Xác nhận đặt phòng – HotelBook</title>
					<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/booking-confirm.css">
					<%@ include file="/views/customer/customer-style.jspf" %>
			</head>

			<body>
				<jsp:include page="/views/common/navbar.jsp" />

				<div class="hd-breadcrumb">
					<div class="hd-breadcrumb__inner">
						<a href="${pageContext.request.contextPath}/hotels"><i class="fa-solid fa-house"></i> Trang
							chủ</a>
						<span class="hd-breadcrumb__sep"><i class="fa-solid fa-chevron-right"></i></span>
						<a href="${pageContext.request.contextPath}/hotels/detail?id=${roomType.hotelId}">
							<c:out value="${roomType.hotelName}" />
						</a>
						<span class="hd-breadcrumb__sep"><i class="fa-solid fa-chevron-right"></i></span>
						<span class="hd-breadcrumb__current">Xác nhận đặt phòng</span>
					</div>
				</div>

				<div class="bill-page" id="billPage">
					<div class="bill-inner">

						<%-- Error --%>
							<c:if test="${not empty param.error}">
								<div style="background:#fee2e2;border:1px solid #fca5a5;color:#991b1b;border-radius:10px;
                    padding:.75rem 1.1rem;font-size:.88rem;margin-bottom:1.25rem;display:flex;gap:.5rem;">
									<i class="fa-solid fa-circle-exclamation"></i>
									<c:out value="${param.error}" />
								</div>
							</c:if>

							<div class="bill-layout">

								<%-- ── LEFT: FORM ── --%>
									<div>
										<div class="bill-card" id="billCard">
											<div class="bill-card__header">
												<i class="fa-solid fa-file-invoice"></i>
												Thông tin đặt phòng &amp; Thanh toán
											</div>
											<div class="bill-card__body">

												<form method="post"
													action="${pageContext.request.contextPath}/customer/booking/create"
													id="billForm">
													<input type="hidden" name="roomTypes" value="${roomTypesParam}">
													<input type="hidden" name="checkIn" value="${checkIn}">
													<input type="hidden" name="checkOut" value="${checkOut}">
													<input type="hidden" name="selectedRooms" id="selectedRoomsInput"
														value="${selectedRoomsParam}">

													<%-- Tổng số khách --%>
														<div class="bill-form-row">
															<label class="bill-label" for="numGuests">
																<i class="fa-solid fa-user-group"></i> Tổng số khách *
															</label>
															<input type="number" id="numGuests" name="numGuests"
																class="bill-input" min="${minGuests}" max="${maxGuests}"
																value="${minGuests}" required>
															<small class="text-muted">Tối đa ${maxGuests} khách theo sức chứa các phòng đã chọn.</small>
														</div>

														<%-- Phương thức thanh toán --%>
															<div class="bill-section-title"><i
																	class="fa-solid fa-credit-card"></i> Chọn hình thức
																thanh toán *</div>

															<div class="pay-options" id="payOptions">
																<%-- VNPAY --%>
																	<label class="pay-option-label" id="labelVnPay">
																		<input type="radio" name="paymentMethod"
																			value="VNPAY" id="payVnPay" checked required>
																		<div class="pay-option-icon"
																			style="background:#e0f2fe; color:#0284c7;">
																			<i class="fa-solid fa-qrcode"></i>
																		</div>
																		<div class="pay-option-info">
																			<strong>Thanh toán qua VNPay</strong>
																			<small>Quét mã QR qua ứng dụng ngân hàng
																				hoặc ví VNPay</small>
																		</div>
																		<span
																			class="pay-option-badge pay-option-badge--rec">Phổ
																			biến</span>
																	</label>

																			<%-- CASH --%>
																				<label class="pay-option-label"
																					id="labelCash">
																					<input type="radio"
																						name="paymentMethod"
																						value="CASH" id="payCash">
																					<div
																						class="pay-option-icon pay-option-icon--cash">
																						<i
																							class="fa-solid fa-money-bill-wave"></i>
																					</div>
																					<div class="pay-option-info">
																						<strong>Thanh toán tại khách sạn
																							(Tiền mặt)</strong>
																						<small>Thanh toán trực tiếp tại
																							khách sạn khi nhận phòng</small>
																					</div>
																				</label>
															</div>
															<c:if test="${multipleBookings}">
																<p class="text-muted small mt-2">Mỗi loại phòng sẽ tạo thành một đơn riêng. Bạn có thể theo dõi và thanh toán từng đơn trong Lịch sử đặt phòng.</p>
															</c:if>

															<%-- Yêu cầu đặc biệt --%>
																<div class="bill-form-row" style="margin-top:1.25rem;">
																	<label class="bill-label" for="specialRequest">
																		<i class="fa-solid fa-comment-dots"></i> Yêu cầu
																		đặc biệt
																		<span
																			style="font-weight:400;color:#9ca3af;">(tùy
																			chọn)</span>
																	</label>
																	<textarea id="specialRequest" name="specialRequest"
																		class="bill-input bill-textarea"
																		placeholder="Phòng tầng cao, không hút thuốc, đến sớm, giường phụ cho trẻ em..."></textarea>
																</div>

																<div class="bill-policy">
																	<i class="fa-solid fa-shield-halved"
																		style="margin-top:.1rem;"></i>
																	<span>Bằng cách xác nhận đặt phòng, bạn đồng ý với
																		<strong>chính sách hủy phòng</strong>
																		và <strong>điều khoản dịch vụ</strong> của khách
																		sạn.</span>
																</div>

																<div class="bill-actions">
																	<a href="javascript:history.back()"
																		class="bill-btn bill-btn--outline" id="btnBack">
																		<i class="fa-solid fa-arrow-left"></i> Quay lại
																	</a>
																	<button type="submit"
																		class="bill-btn bill-btn--primary"
																		id="btnConfirm">
																		<i class="fa-solid fa-circle-check"></i> Xác
																		nhận đặt phòng
																	</button>
																</div>
												</form>

											</div>
										</div>
									</div>

									<%-- ── RIGHT: SUMMARY SIDEBAR ── --%>
										<aside>
											<div class="bill-summary" id="billSummary">
												<div class="bill-summary__header">
													<i class="fa-solid fa-receipt"></i> Tóm tắt đơn hàng
												</div>
												<div class="bill-summary__body">

													<div class="bill-sum-row"
														style="border-bottom:1px solid #e5e7eb; padding-bottom:8px; margin-bottom:8px;">
														<span><i class="fa-solid fa-plane-arrival"></i> Check-in</span>
														<strong>
															<c:out value="${checkIn}" />
														</strong>
													</div>
													<div class="bill-sum-row"
														style="border-bottom:1px solid #e5e7eb; padding-bottom:8px; margin-bottom:16px;">
														<span><i class="fa-solid fa-plane-departure"></i>
															Check-out</span>
														<strong>
															<c:out value="${checkOut}" />
														</strong>
													</div>

													<c:forEach var="item" items="${cartItems}">
														<div
															style="background:#f8fafc; border:1px solid #e2e8f0; border-radius:10px; padding:12px; margin-bottom:12px;">
															<div
																style="font-weight:700;color:#1f2937;font-size:.95rem;margin-bottom:.25rem;">
																<c:out value="${item.roomTypeName}" default="Phòng" />
															</div>
															<div
																style="font-size:.8rem;color:#6b7280;margin-bottom:8px;">
																<i class="fa-solid fa-hotel"></i>
																<c:out value="${item.hotelName}" default="Khách sạn" />
															</div>
															<div class="bill-sum-row" style="margin-bottom:4px;">
																<span>Số phòng</span>
																<strong>
																	<c:out value="${item.numRooms}" /> phòng x
																	<c:out value="${nights}" /> đêm
																</strong>
															</div>
															<div class="bill-sum-row" style="margin-bottom:8px;">
																<span>Thành tiền</span>
																<strong style="color:#003580;">
																	<fmt:formatNumber value="${item.totalPrice}"
																		type="number" groupingUsed="true" />đ
																</strong>
															</div>

															<%-- Box số phòng dự kiến --%>
																<div class="bill-room-assign-box" style="margin:0;">
																	<div class="bill-room-assign-label"
																		style="font-size:0.8rem;">
																		<i class="fa-solid fa-key"></i>
																		<span>
																			<c:choose>
																				<c:when
																					test="${item.autoAssigned and not empty item.selectedRoomNumbers}">
																					Số phòng dự kiến</c:when>
																				<c:when
																					test="${not empty item.selectedRoomNumbers}">
																					Phòng khách chọn</c:when>
																				<c:otherwise>Số phòng</c:otherwise>
																			</c:choose>
																		</span>
																	</div>
																	<div class="bill-room-numbers"
																		style="font-size:0.85rem; padding:4px 0;">
																		<c:choose>
																			<c:when
																				test="${not empty item.selectedRoomNumbers}">
																				<c:forEach var="num"
																					items="${item.selectedRoomNumbers}"
																					varStatus="status">
																					${num}${!status.last ? ', ' : ''}
																				</c:forEach>
																			</c:when>
																			<c:otherwise>
																				<span
																					style="color:#9ca3af;font-style:italic;">Chưa
																					có phòng</span>
																			</c:otherwise>
																		</c:choose>
																	</div>
																	<c:if test="${not empty item.selectedRoomNumbers}">
																		<div class="bill-room-assign-note"
																			style="font-size:0.7rem; padding:4px 8px; ${not item.autoAssigned ? 'background:#e0f2fe; color:#0369a1;' : ''}">
																			<c:choose>
																				<c:when test="${item.autoAssigned}"><i
																						class="fa-solid fa-circle-info"></i>
																					Tự động xếp</c:when>
																				<c:otherwise><i
																						class="fa-solid fa-user-check"></i>
																					Tự chọn</c:otherwise>
																			</c:choose>
																		</div>
																	</c:if>
																</div>
														</div>
													</c:forEach>

													<div class="bill-total-row" id="totalRow" style="margin-top:16px;">
														<div class="bill-total-row__label">Tổng cộng</div>
														<div class="bill-total-row__val" id="totalVal">
															<fmt:formatNumber value="${totalGrandPrice}" type="number"
																groupingUsed="true" />đ
														</div>
													</div>

													<div class="bill-trust">
														<div class="bill-trust-item"><i
																class="fa-solid fa-shield-halved"></i> Đặt phòng bảo mật
														</div>
														<div class="bill-trust-item"><i class="fa-solid fa-headset"></i>
															Hỗ trợ 24/7</div>
														<div class="bill-trust-item"><i
																class="fa-solid fa-rotate-left"></i> Hủy linh hoạt</div>
													</div>
												</div>
											</div>
										</aside>
							</div>

					</div>
				</div>

				<jsp:include page="/views/common/footer.jsp" />

				<script>
					(function () {
						var radios = document.querySelectorAll('.pay-option-label input[type=radio]');
						radios.forEach(function (r) {
							r.addEventListener('change', function () {
								document.querySelectorAll('.pay-option-label').forEach(function (l) {
									l.classList.remove('selected');
								});
								this.closest('.pay-option-label').classList.add('selected');
							});
						});

						var firstRadio = document.querySelector('.pay-option-label input[type=radio]');
						if (firstRadio) {
							firstRadio.closest('.pay-option-label').classList.add('selected');
						}

						document.getElementById('billForm').addEventListener('submit', function (e) {
							var chosen = document.querySelector('input[name=paymentMethod]:checked');
							if (!chosen) {
								alert('Vui lòng chọn phương thức thanh toán!');
								e.preventDefault();
								return;
							}
							var guests = document.getElementById('numGuests');
							if (!guests.checkValidity()) {
								guests.reportValidity();
								e.preventDefault();
							}
						});
					})();
				</script>
			</body>

			</html>