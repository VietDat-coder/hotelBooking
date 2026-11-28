<%@ page contentType="text/html;charset=UTF-8" language="java" %>
	<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
		<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
			<!DOCTYPE html>
			<html lang="vi">

			<head>
				<%@ include file="/views/common/head.jsp" %>
					<title>Đặt phòng cho khách – Owner Portal</title>
					<link rel="stylesheet"
						href="${pageContext.request.contextPath}/static/css/owner-booking-create.css">
			</head>

			<body>
				<%@ include file="/views/common/navbar-owner.jsp" %>

					<div class="obc-page">
						<div class="obc-inner">

							<div class="obc-breadcrumb">
								<a href="${pageContext.request.contextPath}/owner/dashboard"><i
										class="fa-solid fa-gauge"></i> Tổng quan</a>
								<i class="fa-solid fa-chevron-right sep"></i>
								<a href="${pageContext.request.contextPath}/owner/bookings">Đặt phòng</a>
								<i class="fa-solid fa-chevron-right sep"></i>
								<span>Tạo đơn mới</span>
							</div>

							<h1 class="obc-title"><i class="fa-solid fa-calendar-plus"></i> Đặt phòng cho khách</h1>

							<c:if test="${not empty param.error}">
								<div class="obc-alert obc-alert--danger"><i class="fa-solid fa-circle-exclamation"></i>
									<c:out value="${param.error}" />
								</div>
							</c:if>

							<%-- Progress bar --%>
								<div class="obc-progress">
									<div class="obc-step active" id="prog1"><span class="obc-step-num">1</span><span
											class="obc-step-lbl">Khách sạn</span></div>
									<div class="obc-step-line"></div>
									<div class="obc-step" id="prog2"><span class="obc-step-num">2</span><span
											class="obc-step-lbl">Thời gian</span></div>
									<div class="obc-step-line"></div>
									<div class="obc-step" id="prog3"><span class="obc-step-num">3</span><span
											class="obc-step-lbl">Chọn phòng</span></div>
									<div class="obc-step-line"></div>
									<div class="obc-step" id="prog4"><span class="obc-step-num">4</span><span
											class="obc-step-lbl">Khách hàng</span></div>
									<div class="obc-step-line"></div>
									<div class="obc-step" id="prog5"><span class="obc-step-num">5</span><span
											class="obc-step-lbl">Thanh toán</span></div>
								</div>

								<form method="post" action="${pageContext.request.contextPath}/owner/booking/create"
									id="ownerBookingForm">
									<input type="hidden" name="hotelId" id="hidHotelId" value="${selectedHotelId}">
									<input type="hidden" name="roomTypeId" id="hidRoomTypeId">
									<input type="hidden" name="numRooms" id="hidNumRooms" value="1">
									<input type="hidden" name="selectedRoomIds" id="hidSelectedRoomIds">
									<input type="hidden" name="paymentMethod" id="hidPayMethod" value="CASH">

									<%-- ═══ BƯỚC 1: CHỌN KHÁCH SẠN ═══ --%>
										<div class="obc-card" id="step1">
											<div class="obc-card__head"><span class="obc-step-badge">1</span> Chọn khách
												sạn</div>
											<div class="obc-field">
												<label>Khách sạn <span class="req">*</span></label>
												<select id="hotelSelector" class="obc-select">
													<c:forEach var="h" items="${hotels}">
														<option value="${h.id}" ${h.id==selectedHotelId ? 'selected'
															: '' }>
															<c:out value="${h.name}" />
														</option>
													</c:forEach>
												</select>
											</div>
											<div class="obc-nav-row">
												<span></span>
												<button type="button" class="obc-btn-next" onclick="goStep(2)">Tiếp theo
													<i class="fa-solid fa-arrow-right"></i></button>
											</div>
										</div>

										<%-- ═══ BƯỚC 2: CHỌN NGÀY ═══ --%>
											<div class="obc-card hidden" id="step2">
												<div class="obc-card__head"><span class="obc-step-badge">2</span> Chọn
													ngày check-in / check-out</div>
												<div class="obc-grid2">
													<div class="obc-field">
														<label>Ngày check-in <span class="req">*</span></label>
														<input type="date" id="checkIn" name="checkIn" required>
													</div>
													<div class="obc-field">
														<label>Ngày check-out <span class="req">*</span></label>
														<input type="date" id="checkOut" name="checkOut" required>
													</div>
												</div>
												<div id="dateInfo" class="obc-date-info hidden"></div>
												<div class="obc-nav-row">
													<button type="button" class="obc-btn-back" onclick="goStep(1)"><i
															class="fa-solid fa-arrow-left"></i> Quay lại</button>
													<button type="button" class="obc-btn-next" id="btnStep2Next"
														onclick="loadRoomsAndGoStep3()">Xem phòng trống <i
															class="fa-solid fa-arrow-right"></i></button>
												</div>
											</div>

											<%-- ═══ BƯỚC 3: CHỌN PHÒNG ═══ --%>
												<div class="obc-card hidden" id="step3">
													<div class="obc-card__head"><span class="obc-step-badge">3</span>
														Chọn loại phòng &amp; số phòng</div>
													<div id="roomLoadingMsg" class="obc-loading hidden"><i
															class="fa-solid fa-spinner fa-spin"></i> Đang tải phòng
														trống...</div>
													<div id="noRoomMsg" class="obc-no-room hidden"><i
															class="fa-solid fa-ban"></i> Không có phòng trống trong
														khoảng thời gian này.</div>
													<div id="roomTypeGrid" class="obc-rt-grid"></div>

													<div id="roomDetailPanel" class="hidden">
														<div class="obc-field" style="margin-top:1rem;">
															<label>Số lượng phòng <span class="req">*</span></label>
															<div class="obc-qty-row">
																<button type="button" class="obc-qty-btn"
																	onclick="changeQty(-1)">−</button>
																<span id="qtyDisplay" class="obc-qty-val">1</span>
																<button type="button" class="obc-qty-btn"
																	onclick="changeQty(1)">+</button>
															</div>
														</div>
														<div class="obc-field" id="specificRoomsPanel">
															<label>Chọn số phòng cụ thể <small
																	style="color:#6b7280">(tuỳ chọn)</small></label>
															<div id="specificRoomsGrid" class="obc-rooms-grid"></div>
															<div id="specificRoomsHint" class="obc-hint"></div>
														</div>
													</div>

													<div class="obc-nav-row">
														<button type="button" class="obc-btn-back"
															onclick="goStep(2)"><i class="fa-solid fa-arrow-left"></i>
															Quay lại</button>
														<button type="button" class="obc-btn-next"
															onclick="confirmRoom()">Tiếp theo <i
																class="fa-solid fa-arrow-right"></i></button>
													</div>
												</div>

												<%-- ═══ BƯỚC 4: THÔNG TIN KHÁCH ═══ --%>
													<div class="obc-card hidden" id="step4">
														<div class="obc-card__head"><span
																class="obc-step-badge">4</span> Thông tin khách hàng
														</div>
														<div class="obc-grid2">
															<div class="obc-field">
																<label>Tên khách <span class="req">*</span></label>
																<input type="text" name="guestName" id="guestName"
																	required placeholder="Nguyễn Văn A">
															</div>
															<div class="obc-field">
																<label>Số điện thoại</label>
																<input type="tel" name="guestPhone" id="guestPhone"
																	placeholder="0901234567">
															</div>
															<div class="obc-field">
																<label>Số khách</label>
																<input type="number" name="numGuests" id="numGuests"
																	min="1" max="20" value="2">
															</div>
															<div class="obc-field obc-span2">
																<label>Ghi chú / Yêu cầu đặc biệt</label>
																<textarea name="specialRequest" id="specialRequest"
																	placeholder="VD: Phòng tầng cao, view biển..."></textarea>
															</div>
														</div>
														<div class="obc-nav-row">
															<button type="button" class="obc-btn-back"
																onclick="goStep(3)"><i
																	class="fa-solid fa-arrow-left"></i> Quay
																lại</button>
															<button type="button" class="obc-btn-next"
																onclick="goStep(5)">Tiếp theo <i
																	class="fa-solid fa-arrow-right"></i></button>
														</div>
													</div>

													<%-- ═══ BƯỚC 5: THANH TOÁN ═══ --%>
														<div class="obc-card hidden" id="step5">
															<div class="obc-card__head"><span
																	class="obc-step-badge">5</span> Phương thức thanh
																toán</div>
															<div class="obc-pay-grid">
																<label class="obc-pay-opt selected" for="pay_CASH"
																	onclick="selectPay(this,'CASH')">
																	<input type="radio" id="pay_CASH" name="_pay"
																		checked>
																	<i class="fa-solid fa-money-bill-wave"
																		style="color:#16a34a;font-size:1.6rem;"></i>
																	<div class="obc-pay-name">Tiền mặt</div>
																	<div class="obc-pay-sub">Thu tại quầy lễ tân</div>
																</label>
																<label class="obc-pay-opt" for="pay_BANK"
																	onclick="selectPay(this,'BANK_TRANSFER')">
																	<input type="radio" id="pay_BANK" name="_pay">
																	<i class="fa-solid fa-building-columns"
																		style="color:#0057b8;font-size:1.6rem;"></i>
																	<div class="obc-pay-name">Chuyển khoản</div>
																	<div class="obc-pay-sub">Ngân hàng nội địa</div>
																</label>
																<label class="obc-pay-opt" for="pay_CREDIT"
																	onclick="selectPay(this,'CREDIT_CARD')">
																	<input type="radio" id="pay_CREDIT" name="_pay">
																	<i class="fa-solid fa-credit-card"
																		style="color:#7c3aed;font-size:1.6rem;"></i>
																	<div class="obc-pay-name">Thẻ tín dụng</div>
																	<div class="obc-pay-sub">Visa / MasterCard</div>
																</label>
																<label class="obc-pay-opt" for="pay_VNPAY"
																	onclick="selectPay(this,'VNPAY')">
																	<input type="radio" id="pay_VNPAY" name="_pay">
																	<img src="${pageContext.request.contextPath}/static/images/vnpay-logo.svg"
																		onerror="this.style.display='none';this.nextSibling.style.display='inline'"
																		alt="VNPay" style="height:28px;">
																	<i class="fa-solid fa-qrcode"
																		style="display:none;color:#e63946;font-size:1.6rem;"></i>
																	<div class="obc-pay-name">VNPay</div>
																	<div class="obc-pay-sub">Thanh toán online</div>
																</label>
															</div>

															<%-- Summary --%>
																<div class="obc-summary" id="summary">
																	<div class="obc-sum-row"><span><i
																				class="fa-solid fa-building"></i> Khách
																			sạn</span><span id="sumHotel">–</span></div>
																	<div class="obc-sum-row"><span><i
																				class="fa-solid fa-bed"></i> Loại
																			phòng</span><span id="sumRoom">–</span>
																	</div>
																	<div class="obc-sum-row"><span><i
																				class="fa-solid fa-calendar-days"></i>
																			Check-in</span><span
																			id="sumCheckIn">–</span></div>
																	<div class="obc-sum-row"><span><i
																				class="fa-solid fa-calendar-check"></i>
																			Check-out</span><span
																			id="sumCheckOut">–</span></div>
																	<div class="obc-sum-row"><span><i
																				class="fa-solid fa-moon"></i> Số
																			đêm</span><span id="sumNights">–</span>
																	</div>
																	<div class="obc-sum-row"><span><i
																				class="fa-solid fa-door-open"></i> Số
																			phòng</span><span id="sumQty">–</span></div>
																	<div class="obc-sum-row"><span><i
																				class="fa-solid fa-hashtag"></i> Số
																			phòng cụ thể</span><span
																			id="sumSpecific">–</span></div>
																	<div class="obc-sum-total"><span><i
																				class="fa-solid fa-sack-dollar"></i>
																			Tổng tiền</span><span id="sumTotal">–</span>
																	</div>
																</div>

																<div class="obc-nav-row">
																	<button type="button" class="obc-btn-back"
																		onclick="goStep(4)"><i
																			class="fa-solid fa-arrow-left"></i> Quay
																		lại</button>
																	<button type="submit" class="obc-btn-submit"
																		id="btnSubmit"><i
																			class="fa-solid fa-circle-check"></i> Xác
																		nhận đặt phòng</button>
																</div>
														</div>
								</form>
						</div>
					</div>

					<%@ include file="/views/common/footer.jsp" %>

						<script>
							var CTX = '${pageContext.request.contextPath}';
							var hotels = {};
							<c:forEach var="h" items="${hotels}">
								hotels[${h.id}] = '<c:out value="${h.name}" />';
							</c:forEach>

							var currentStep = 1;
							var selectedRoomTypeId = null;
							var selectedRoomTypeName = '';
							var selectedRoomTypePricePerNight = 0;
							var selectedRoomTypeMaxGuests = 1;
							var availableRoomsData = [];
							var selectedRoomIds = [];
							var qty = 1;

							// ── STEP NAV ──────────────────────────────────────────────
							function goStep(n) {
								if (n === 3) return; // step 3 only via loadRoomsAndGoStep3
								if (n === 4 && !selectedRoomTypeId) {alert('Vui lòng chọn loại phòng!'); return;}
								if (n === 5) {
									var gn = document.getElementById('guestName').value.trim();
									if (!gn) {alert('Vui lòng nhập tên khách!'); document.getElementById('guestName').focus(); return;}
									updateSummary();
								}
								showStep(n);
							}

							function showStep(n) {
								for (var i = 1; i <= 5; i++) {
									document.getElementById('step' + i).classList.toggle('hidden', i !== n);
									var p = document.getElementById('prog' + i);
									p.classList.toggle('active', i === n);
									p.classList.toggle('done', i < n);
								}
								currentStep = n;
							}

							// ── STEP 2 → 3: LOAD PHÒNG TRỐNG ──────────────────────────
							function loadRoomsAndGoStep3() {
								var ci = document.getElementById('checkIn').value;
								var co = document.getElementById('checkOut').value;
								if (!ci || !co) {alert('Vui lòng chọn ngày check-in và check-out!'); return;}
								if (new Date(co) <= new Date(ci)) {alert('Ngày check-out phải sau check-in!'); return;}

								// date info
								var nights = Math.round((new Date(co) - new Date(ci)) / 86400000);
								var info = document.getElementById('dateInfo');
								info.textContent = nights + ' đêm: ' + ci + ' → ' + co;
								info.classList.remove('hidden');

								showStep(3);
								var hotelId = document.getElementById('hotelSelector').value;
								document.getElementById('roomLoadingMsg').classList.remove('hidden');
								document.getElementById('noRoomMsg').classList.add('hidden');
								document.getElementById('roomTypeGrid').innerHTML = '';
								document.getElementById('roomDetailPanel').classList.add('hidden');
								selectedRoomTypeId = null;

								fetch(CTX + '/owner/booking/available-rooms?hotelId=' + hotelId + '&checkIn=' + ci + '&checkOut=' + co)
									.then(function (r) {return r.json();})
									.then(function (data) {
										document.getElementById('roomLoadingMsg').classList.add('hidden');
										if (!Array.isArray(data) || data.length === 0) {
											document.getElementById('noRoomMsg').classList.remove('hidden');
											return;
										}
										availableRoomsData = data;
										renderRoomTypes(data);
									})
									.catch(function () {document.getElementById('roomLoadingMsg').classList.add('hidden'); document.getElementById('noRoomMsg').classList.remove('hidden');});
							}

							function renderRoomTypes(data) {
								var grid = document.getElementById('roomTypeGrid');
								grid.innerHTML = '';
								data.forEach(function (rt) {
									var card = document.createElement('div');
									card.className = 'obc-rt-card';
									card.id = 'rt_' + rt.id;
									card.innerHTML =
										'<div class="obc-rt-name">' + rt.name + '</div>' +
										'<div class="obc-rt-price">' + rt.pricePerNight.toLocaleString('vi-VN') + 'đ<span>/đêm</span></div>' +
										'<div class="obc-rt-meta">' +
										'<span><i class="fa-solid fa-bed"></i> ' + (rt.bedType || '–') + '</span>' +
										'<span><i class="fa-solid fa-user-group"></i> ' + rt.maxGuests + ' khách</span>' +
										'<span class="avail"><i class="fa-solid fa-door-open"></i> ' + rt.availableCount + ' phòng trống</span>' +
										'</div>';
									card.onclick = function () {selectRoomType(rt);};
									grid.appendChild(card);
								});
							}

							function selectRoomType(rt) {
								document.querySelectorAll('.obc-rt-card').forEach(function (c) {c.classList.remove('selected');});
								document.getElementById('rt_' + rt.id).classList.add('selected');
								selectedRoomTypeId = rt.id;
								selectedRoomTypeName = rt.name;
								selectedRoomTypePricePerNight = rt.pricePerNight;
								selectedRoomTypeMaxGuests = rt.maxGuests;
								qty = 1;
								document.getElementById('qtyDisplay').textContent = 1;
								document.getElementById('hidRoomTypeId').value = rt.id;
								document.getElementById('hidNumRooms').value = 1;
								document.getElementById('roomDetailPanel').classList.remove('hidden');
								renderSpecificRooms(rt);
								selectedRoomIds = [];
								document.getElementById('hidSelectedRoomIds').value = '';
							}

							function renderSpecificRooms(rt) {
								var grid = document.getElementById('specificRoomsGrid');
								grid.innerHTML = '';
								rt.rooms.forEach(function (r) {
									var btn = document.createElement('button');
									btn.type = 'button';
									btn.className = 'obc-room-chip';
									btn.id = 'room_' + r.id;
									btn.textContent = r.roomNumber + ' (T' + r.floor + ')';
									btn.onclick = function () {toggleRoom(r.id, rt.id);};
									grid.appendChild(btn);
								});
								updateRoomsHint(rt);
							}

							function toggleRoom(roomId, rtId) {
								var idx = selectedRoomIds.indexOf(roomId);
								if (idx >= 0) {
									selectedRoomIds.splice(idx, 1);
									document.getElementById('room_' + roomId).classList.remove('selected');
								} else {
									if (selectedRoomIds.length >= qty) {
										alert('Bạn chỉ đặt ' + qty + ' phòng. Bỏ chọn 1 phòng trước!');
										return;
									}
									selectedRoomIds.push(roomId);
									document.getElementById('room_' + roomId).classList.add('selected');
								}
								document.getElementById('hidSelectedRoomIds').value = selectedRoomIds.join(',');
								var rt = availableRoomsData.find(function (r) {return r.id === rtId;});
								if (rt) updateRoomsHint(rt);
							}

							function updateRoomsHint(rt) {
								var hint = document.getElementById('specificRoomsHint');
								if (selectedRoomIds.length > 0) {
									hint.textContent = 'Đã chọn: ' + selectedRoomIds.length + '/' + qty + ' phòng.';
									hint.style.color = selectedRoomIds.length === qty ? '#16a34a' : '#f59e0b';
								} else {
									hint.textContent = 'Chọn ' + qty + ' phòng cụ thể, hoặc bỏ trống để hệ thống tự gán.';
									hint.style.color = '#6b7280';
								}
							}

							function changeQty(delta) {
								var rt = availableRoomsData.find(function (r) {return r.id === selectedRoomTypeId;});
								if (!rt) return;
								var newQty = qty + delta;
								if (newQty < 1) return;
								if (newQty > rt.availableCount) {alert('Chỉ còn ' + rt.availableCount + ' phòng trống!'); return;}
								qty = newQty;
								document.getElementById('qtyDisplay').textContent = qty;
								document.getElementById('hidNumRooms').value = qty;
								// Reset specific room selections if qty changed
								selectedRoomIds = [];
								document.getElementById('hidSelectedRoomIds').value = '';
								document.querySelectorAll('.obc-room-chip').forEach(function (c) {c.classList.remove('selected');});
								updateRoomsHint(rt);
							}

							function confirmRoom() {
								if (!selectedRoomTypeId) {alert('Vui lòng chọn loại phòng!'); return;}
								showStep(4);
							}

							// ── PAYMENT ───────────────────────────────────────────────
							function selectPay(label, method) {
								document.querySelectorAll('.obc-pay-opt').forEach(function (l) {l.classList.remove('selected');});
								label.classList.add('selected');
								document.getElementById('hidPayMethod').value = method;
							}

							// ── SUMMARY ───────────────────────────────────────────────
							function updateSummary() {
								var hotelId = document.getElementById('hotelSelector').value;
								var ci = document.getElementById('checkIn').value;
								var co = document.getElementById('checkOut').value;
								var nights = ci && co ? Math.round((new Date(co) - new Date(ci)) / 86400000) : 0;
								var total = selectedRoomTypePricePerNight * nights * qty;
								document.getElementById('sumHotel').textContent = hotels[hotelId] || '–';
								document.getElementById('sumRoom').textContent = selectedRoomTypeName || '–';
								document.getElementById('sumCheckIn').textContent = ci || '–';
								document.getElementById('sumCheckOut').textContent = co || '–';
								document.getElementById('sumNights').textContent = nights > 0 ? nights + ' đêm' : '–';
								document.getElementById('sumQty').textContent = qty + ' phòng';
								document.getElementById('sumSpecific').textContent = selectedRoomIds.length > 0 ? selectedRoomIds.length + ' phòng đã chọn cụ thể' : 'Hệ thống tự gán';
								document.getElementById('sumTotal').textContent = total > 0 ? total.toLocaleString('vi-VN') + 'đ' : '–';
							}

							// ── INIT ──────────────────────────────────────────────────
							window.addEventListener('DOMContentLoaded', function () {
								var today = new Date().toISOString().split('T')[0];
								document.getElementById('checkIn').min = today;
								document.getElementById('checkOut').min = today;
								document.getElementById('checkIn').addEventListener('change', function () {
									document.getElementById('checkOut').min = this.value;
								});
								document.getElementById('hotelSelector').addEventListener('change', function () {
									document.getElementById('hidHotelId').value = this.value;
								});
							});

							// ── SUBMIT VALIDATE ───────────────────────────────────────
							document.getElementById('ownerBookingForm').addEventListener('submit', function (e) {
								document.getElementById('hidHotelId').value = document.getElementById('hotelSelector').value;
								if (!document.getElementById('hidRoomTypeId').value) {e.preventDefault(); alert('Vui lòng chọn loại phòng!'); return;}
								var gn = document.getElementById('guestName').value.trim();
								if (!gn) {e.preventDefault(); alert('Vui lòng nhập tên khách!'); return;}
							});
						</script>
			</body>

			</html>