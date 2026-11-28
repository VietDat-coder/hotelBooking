<%@ page contentType="text/html;charset=UTF-8" language="java" %>
	<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
		<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
			<!DOCTYPE html>
			<html lang="vi">

			<head>
				<%@ include file="/views/common/head.jsp" %>
					<title>Đặt phòng nhanh – Owner Portal</title>
					<style>
						.qb-page {
							padding: 2rem 1rem 4rem;
							min-height: calc(100vh - 70px);
							background: #f1f5f9;
						}

						.qb-inner {
							max-width: 600px;
							margin: 0 auto;
							background: #fff;
							border-radius: 16px;
							padding: 2rem;
							box-shadow: 0 4px 20px rgba(0, 0, 0, .05);
						}

						.qb-header {
							border-bottom: 2px solid #eff6ff;
							padding-bottom: 1rem;
							margin-bottom: 1.5rem;
						}

						.qb-title {
							font-size: 1.4rem;
							font-weight: 700;
							color: #003580;
							margin: 0;
							display: flex;
							align-items: center;
							gap: .5rem;
						}

						.qb-subtitle {
							font-size: .9rem;
							color: #64748b;
							margin-top: .4rem;
						}

						.qb-room-info {
							display: flex;
							align-items: center;
							gap: 1rem;
							padding: 1rem;
							background: #f8fafc;
							border: 1px solid #e2e8f0;
							border-radius: 12px;
							margin-bottom: 1.5rem;
						}

						.qb-room-icon {
							width: 48px;
							height: 48px;
							background: #dbeafe;
							color: #1d4ed8;
							border-radius: 12px;
							display: flex;
							align-items: center;
							justify-content: center;
							font-size: 1.5rem;
						}

						.qb-room-details strong {
							font-size: 1.1rem;
							color: #0f172a;
							display: block;
						}

						.qb-room-details span {
							font-size: .85rem;
							color: #64748b;
						}

						.qb-form-group {
							margin-bottom: 1.2rem;
						}

						.qb-form-group label {
							display: block;
							font-size: .9rem;
							font-weight: 600;
							color: #374151;
							margin-bottom: .4rem;
						}

						.qb-form-group .req {
							color: #ef4444;
						}

						.qb-input {
							width: 100%;
							padding: .7rem 1rem;
							border: 1.5px solid #d1d5db;
							border-radius: 10px;
							font-size: .95rem;
							background: #f8fafc;
							transition: all .2s;
						}

						.qb-input:focus {
							border-color: #003580;
							outline: none;
							background: #fff;
							box-shadow: 0 0 0 3px #dbeafe;
						}

						.qb-grid {
							display: grid;
							grid-template-columns: 1fr 1fr;
							gap: 1rem;
						}

						.qb-pay-methods {
							display: grid;
							grid-template-columns: 1fr 1fr;
							gap: 1rem;
						}

						.qb-pay-opt {
							border: 2px solid #e2e8f0;
							border-radius: 12px;
							padding: 1rem;
							text-align: center;
							cursor: pointer;
							transition: all .2s;
						}

						.qb-pay-opt:hover {
							border-color: #93c5fd;
							background: #f0f9ff;
						}

						.qb-pay-opt.selected {
							border-color: #003580;
							background: #eff6ff;
						}

						.qb-pay-opt input {
							display: none;
						}

						.qb-summary {
							background: #f8fafc;
							border: 1.5px solid #e2e8f0;
							border-radius: 12px;
							padding: 1rem;
							margin-top: 1.5rem;
						}

						.qb-summary-row {
							display: flex;
							justify-content: space-between;
							font-size: .9rem;
							color: #64748b;
							margin-bottom: .5rem;
						}

						.qb-summary-total {
							display: flex;
							justify-content: space-between;
							font-size: 1.1rem;
							font-weight: 700;
							color: #0f172a;
							padding-top: .5rem;
							border-top: 1px solid #e2e8f0;
						}

						.qb-summary-total span:last-child {
							color: #003580;
						}

						.qb-actions {
							display: flex;
							gap: 1rem;
							margin-top: 2rem;
						}

						.qb-btn {
							flex: 1;
							padding: .8rem;
							border-radius: 10px;
							font-weight: 600;
							font-size: 1rem;
							cursor: pointer;
							text-align: center;
							border: none;
							transition: all .2s;
						}

						.qb-btn-cancel {
							background: #f1f5f9;
							color: #475569;
						}

						.qb-btn-cancel:hover {
							background: #e2e8f0;
						}

						.qb-btn-submit {
							background: #16a34a;
							color: #fff;
							box-shadow: 0 4px 12px rgba(22, 163, 74, .3);
						}

						.qb-btn-submit:hover {
							transform: translateY(-2px);
							box-shadow: 0 6px 16px rgba(22, 163, 74, .4);
						}

						.qb-alert {
							padding: 1rem;
							border-radius: 10px;
							margin-bottom: 1rem;
							font-size: .9rem;
							font-weight: 600;
						}

						.qb-alert-danger {
							background: #fef2f2;
							border: 1px solid #fca5a5;
							color: #dc2626;
						}
					</style>
			</head>

			<body>
				<%@ include file="/views/common/navbar-owner.jsp" %>

					<div class="qb-page">
						<div class="qb-inner">
							<div class="qb-header">
								<h1 class="qb-title"><i class="fa-solid fa-bolt"></i> Đặt phòng nhanh</h1>
								<div class="qb-subtitle">Khách sạn: <strong>
										<c:out value="${hotel.name}" />
									</strong></div>
							</div>

							<c:if test="${not empty param.error}">
								<div class="qb-alert qb-alert-danger"><i class="fa-solid fa-circle-exclamation"></i>
									<c:out value="${param.error}" />
								</div>
							</c:if>

							<div class="qb-room-info">
								<div class="qb-room-icon"><i class="fa-solid fa-door-open"></i></div>
								<div class="qb-room-details">
									<strong>Phòng
										<c:out value="${physRoom.roomNumber}" />
									</strong>
									<span>Loại:
										<c:out value="${roomType.name}" /> |
										<fmt:formatNumber value="${roomType.basePrice}" pattern="#,###" />₫/đêm
									</span>
								</div>
							</div>

							<form method="post" action="${pageContext.request.contextPath}/owner/booking/quick-create">
								<input type="hidden" name="hotelId" value="${hotel.id}">
								<input type="hidden" name="roomTypeId" value="${roomType.id}">
								<input type="hidden" name="roomId" value="${physRoom.id}">
								<input type="hidden" name="numGuests" value="1">

								<div class="qb-grid">
									<div class="qb-form-group">
										<label>Ngày Check-in <span class="req">*</span></label>
										<input type="date" name="checkIn" id="checkIn" class="qb-input" required>
									</div>
									<div class="qb-form-group">
										<label>Ngày Check-out <span class="req">*</span></label>
										<input type="date" name="checkOut" id="checkOut" class="qb-input" required>
									</div>
								</div>

								<div class="qb-form-group">
									<label>Tên khách hàng <span class="req">*</span></label>
									<input type="text" name="guestName" class="qb-input" placeholder="Nhập tên khách..."
										required>
								</div>

								<div class="qb-form-group">
									<label>Số điện thoại</label>
									<input type="tel" name="guestPhone" class="qb-input" placeholder="09xxxx...">
								</div>

								<div class="qb-form-group">
									<label>Ghi chú thêm</label>
									<textarea name="specialRequest" class="qb-input" rows="2"
										placeholder="Yêu cầu riêng..."></textarea>
								</div>

								<div class="qb-form-group">
									<label>Phương thức thanh toán <span class="req">*</span></label>
									<div class="qb-pay-methods">
										<label class="qb-pay-opt selected" id="optCash">
											<input type="radio" name="paymentMethod" value="CASH" checked
												onchange="updatePayUI(this)">
											<div style="font-size: 1.5rem; color: #16a34a; margin-bottom: .5rem;"><i
													class="fa-solid fa-money-bill-wave"></i></div>
											<strong>Tiền mặt</strong>
										</label>
										<label class="qb-pay-opt" id="optVnpay">
											<input type="radio" name="paymentMethod" value="VNPAY"
												onchange="updatePayUI(this)">
											<div style="font-size: 1.5rem; color: #0057b8; margin-bottom: .5rem;"><i
													class="fa-solid fa-credit-card"></i></div>
											<strong>VNPAY</strong>
										</label>
									</div>
								</div>

								<div class="qb-summary">
									<div class="qb-summary-row"><span>Số đêm</span><strong id="sumNights">0</strong>
									</div>
									<div class="qb-summary-total"><span>Tổng cộng</span><strong
											id="sumTotal">0₫</strong></div>
								</div>

								<div class="qb-actions">
									<button type="button" class="qb-btn qb-btn-cancel"
										onclick="history.back()">Hủy</button>
									<button type="submit" class="qb-btn qb-btn-submit"><i class="fa-solid fa-check"></i>
										Xác nhận đặt phòng</button>
								</div>
							</form>
						</div>
					</div>

					<%@ include file="/views/common/footer.jsp" %>
						<script>
							var basePrice = ${roomType.basePrice};

							function updatePayUI(radio) {
								document.querySelectorAll('.qb-pay-opt').forEach(el => el.classList.remove('selected'));
								radio.closest('.qb-pay-opt').classList.add('selected');
							}

							function calculateTotal() {
								var ci = document.getElementById('checkIn').value;
								var co = document.getElementById('checkOut').value;
								if (ci && co) {
									var d1 = new Date(ci);
									var d2 = new Date(co);
									var diffTime = d2.getTime() - d1.getTime();
									var diffDays = Math.ceil(diffTime / (1000 * 60 * 60 * 24));
									if (diffDays > 0) {
										document.getElementById('sumNights').innerText = diffDays;
										var total = diffDays * basePrice;
										document.getElementById('sumTotal').innerText = total.toLocaleString('vi-VN') + '₫';
										return;
									}
								}
								document.getElementById('sumNights').innerText = '0';
								document.getElementById('sumTotal').innerText = '0₫';
							}

							document.getElementById('checkIn').addEventListener('change', function () {
								var ci = new Date(this.value);
								if (!isNaN(ci)) {
									ci.setDate(ci.getDate() + 1);
									var minCo = ci.toISOString().split('T')[0];
									document.getElementById('checkOut').setAttribute('min', minCo);
									if (document.getElementById('checkOut').value < minCo) {
										document.getElementById('checkOut').value = minCo;
									}
								}
								calculateTotal();
							});

							document.getElementById('checkOut').addEventListener('change', calculateTotal);

							// Init dates
							var today = new Date();
							var tomorrow = new Date(today);
							tomorrow.setDate(tomorrow.getDate() + 1);

							var ciStr = today.toISOString().split('T')[0];
							var coStr = tomorrow.toISOString().split('T')[0];

							document.getElementById('checkIn').value = ciStr;
							document.getElementById('checkIn').setAttribute('min', ciStr);
							document.getElementById('checkOut').value = coStr;
							document.getElementById('checkOut').setAttribute('min', coStr);
							calculateTotal();
						</script>
			</body>

			</html>