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

							<c:if test="${not empty param.error or not empty bookingFormError}">
								<div class="obc-alert obc-alert--danger" role="alert">
									<i class="fa-solid fa-circle-exclamation" aria-hidden="true"></i>
									<c:out value="${not empty bookingFormError ? bookingFormError : param.error}" />
								</div>
							</c:if>

							<c:choose>
								<c:when test="${empty hotels}">
									<div class="obc-alert obc-alert--info" role="status">
										<i class="fa-solid fa-circle-info" aria-hidden="true"></i>
										<span>Chưa có khách sạn nào được Admin duyệt để nhận đặt phòng. Bạn có thể tiếp tục sau khi khách sạn được duyệt.</span>
										<a href="${pageContext.request.contextPath}/owner/hotels">Quản lý khách sạn</a>
									</div>
								</c:when>
								<c:otherwise>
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
									id="ownerBookingForm" novalidate>
									<input type="hidden" name="hotelId" id="hidHotelId" value="${selectedHotelId}">
									<input type="hidden" name="roomTypeId" id="hidRoomTypeId">
									<input type="hidden" name="numRooms" id="hidNumRooms" value="1">
									<input type="hidden" name="selectedRoomIds" id="hidSelectedRoomIds">
									<input type="hidden" name="paymentMethod" id="hidPayMethod" value="CASH">
									<div id="ownerBookingError" class="obc-alert obc-alert--danger hidden" role="alert"
										aria-live="assertive" tabindex="-1"></div>

									<%-- ═══ BƯỚC 1: CHỌN KHÁCH SẠN ═══ --%>
										<div class="obc-card" id="step1">
											<div class="obc-card__head"><span class="obc-step-badge">1</span> Chọn khách
												sạn</div>
											<div class="obc-field">
												<label for="hotelSelector">Khách sạn <span class="req">*</span></label>
												<select id="hotelSelector" class="obc-select" required>
													<c:if test="${selectedHotelId == 0}">
														<option value="" selected disabled>Chọn khách sạn đã được Admin duyệt</option>
													</c:if>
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
														<label for="checkIn">Ngày check-in <span class="req">*</span></label>
														<input type="date" id="checkIn" name="checkIn"
															value="<c:out value='${param.checkIn}'/>" required>
													</div>
													<div class="obc-field">
														<label for="checkOut">Ngày check-out <span class="req">*</span></label>
														<input type="date" id="checkOut" name="checkOut"
															value="<c:out value='${param.checkOut}'/>" required>
													</div>
												</div>
												<div id="dateInfo" class="obc-date-info hidden" role="status" aria-live="polite"></div>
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
													<div id="roomLoadingMsg" class="obc-loading hidden" role="status" aria-live="polite"><i
															class="fa-solid fa-spinner fa-spin"></i> Đang tải phòng
														trống...</div>
													<div id="noRoomMsg" class="obc-no-room hidden" role="alert" aria-live="assertive"><i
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
																<label for="guestName">Tên khách <span class="req">*</span></label>
																<input type="text" name="guestName" id="guestName"
																	required maxlength="150" placeholder="Nguyễn Văn A">
															</div>
															<div class="obc-field">
																<label for="guestPhone">Số điện thoại</label>
																<input type="tel" name="guestPhone" id="guestPhone"
																	maxlength="20" pattern="(0|\+84)[3-9][0-9]{8}"
																	title="Nhập số điện thoại Việt Nam hợp lệ, ví dụ 0901234567 hoặc +84901234567"
																	placeholder="0901234567">
															</div>
															<div class="obc-field">
																<label for="guestEmail">Email tài khoản (nếu có)</label>
																<input type="email" name="guestEmail" id="guestEmail"
																	maxlength="191" placeholder="khach@example.com">
															</div>
															<div class="obc-field obc-span2">
																<small class="obc-hint">Email hoặc số điện thoại sẽ
																	được dùng để liên kết đơn với tài khoản khách hàng
																	đã đăng ký. Khách chưa có tài khoản vẫn có thể đặt
																	phòng như khách vãng lai.</small>
															</div>
															<div class="obc-field">
																<label for="numGuests">Số khách <span class="req">*</span></label>
																<input type="number" name="numGuests" id="numGuests"
																	min="1" max="20" value="2" required>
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
								</c:otherwise>
							</c:choose>
						</div>
					</div>

					<%@ include file="/views/common/footer.jsp" %>

					<c:if test="${not empty hotels}">
						<script>
							var CTX = '${pageContext.request.contextPath}';

							var currentStep = 1;
							var selectedRoomTypeId = null;
							var selectedRoomTypeName = '';
							var selectedRoomTypePricePerNight = 0;
							var selectedRoomTypeMaxGuests = 1;
							var availableRoomsData = [];
							var selectedRoomIds = [];
							var qty = 1;
							var hotelSelector = document.getElementById('hotelSelector');
							var ownerBookingForm = document.getElementById('ownerBookingForm');
							var errorSummary = document.getElementById('ownerBookingError');
							var paymentMethods = ['CASH', 'BANK_TRANSFER', 'CREDIT_CARD', 'VNPAY'];

							function localDateString(date) {
								var localDate = new Date(date.getTime() - date.getTimezoneOffset() * 60000);
								return localDate.toISOString().slice(0, 10);
							}

							function nextDateString(dateValue) {
								var date = new Date(dateValue + 'T00:00:00');
								date.setDate(date.getDate() + 1);
								return localDateString(date);
							}

							function clearFormError() {
								errorSummary.classList.add('hidden');
								errorSummary.textContent = '';
								ownerBookingForm.querySelectorAll('[aria-invalid="true"]').forEach(function (field) {
									field.removeAttribute('aria-invalid');
								});
							}

							function showFormError(message, step, fieldId) {
								if (step) showStep(step);
								var field = fieldId ? document.getElementById(fieldId) : null;
								if (field) field.setAttribute('aria-invalid', 'true');
								errorSummary.textContent = message;
								if (field) {
									var link = document.createElement('a');
									link.href = '#' + fieldId;
									link.textContent = ' Sửa trường này';
									errorSummary.appendChild(link);
								}
								errorSummary.classList.remove('hidden');
								errorSummary.focus();
							}

							// ── STEP NAV ──────────────────────────────────────────────
							function goStep(n) {
								if (n === 3) return; // step 3 only via loadRoomsAndGoStep3
								clearFormError();
								if (n === 2 && !hotelSelector.value) {
									showFormError('Vui lòng chọn khách sạn đã được Admin duyệt.', 1, 'hotelSelector');
									return;
								}
								if (n === 4 && !selectedRoomTypeId) {
									showFormError('Vui lòng chọn loại phòng.', 3);
									return;
								}
								if (n === 5 && !validateGuestInfo()) return;
								if (n === 5) updateSummary();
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
								clearFormError();
								if (!hotelSelector.value) {
									showFormError('Vui lòng chọn khách sạn đã được Admin duyệt.', 1, 'hotelSelector');
									return;
								}
								var ci = document.getElementById('checkIn').value;
								var co = document.getElementById('checkOut').value;
								var today = localDateString(new Date());
								if (!ci || ci < today) {
									showFormError('Ngày nhận phòng phải từ hôm nay trở đi.', 2, 'checkIn');
									return;
								}
								if (!co || co <= ci) {
									showFormError('Ngày trả phòng phải sau ngày nhận phòng.', 2, 'checkOut');
									return;
								}

								// date info
								var nights = Math.round((Date.parse(co + 'T00:00:00') - Date.parse(ci + 'T00:00:00')) / 86400000);
								var info = document.getElementById('dateInfo');
								info.textContent = nights + ' đêm: ' + ci + ' → ' + co;
								info.classList.remove('hidden');

								showStep(3);
								var hotelId = hotelSelector.value;
								document.getElementById('hidHotelId').value = hotelId;
								var nextButton = document.getElementById('btnStep2Next');
								nextButton.disabled = true;
								document.getElementById('roomLoadingMsg').classList.remove('hidden');
								document.getElementById('noRoomMsg').classList.add('hidden');
								document.getElementById('roomTypeGrid').innerHTML = '';
								document.getElementById('roomDetailPanel').classList.add('hidden');
								selectedRoomTypeId = null;
								document.getElementById('hidRoomTypeId').value = '';

								fetch(CTX + '/owner/booking/available-rooms?hotelId=' + hotelId + '&checkIn=' + ci + '&checkOut=' + co)
									.then(function (response) {
										return response.json().catch(function () {return {};}).then(function (data) {
											if (!response.ok) {
												throw new Error(data.error || 'Không thể tải tình trạng phòng. Vui lòng thử lại.');
											}
											return data;
										});
									})
									.then(function (data) {
										nextButton.disabled = false;
										document.getElementById('roomLoadingMsg').classList.add('hidden');
										if (!Array.isArray(data)) {
											document.getElementById('noRoomMsg').textContent =
												data && data.error ? data.error : 'Không thể tải tình trạng phòng. Vui lòng thử lại.';
											document.getElementById('noRoomMsg').classList.remove('hidden');
											return;
										}
										if (data.length === 0) {
											document.getElementById('noRoomMsg').textContent =
												'Không có phòng trống trong khoảng thời gian này.';
											document.getElementById('noRoomMsg').classList.remove('hidden');
											return;
										}
										availableRoomsData = data;
										renderRoomTypes(data);
									})
									.catch(function (error) {
										nextButton.disabled = false;
										document.getElementById('roomLoadingMsg').classList.add('hidden');
										document.getElementById('noRoomMsg').textContent =
											error.message || 'Không thể tải tình trạng phòng. Vui lòng thử lại.';
										document.getElementById('noRoomMsg').classList.remove('hidden');
									});
							}

							function renderRoomTypes(data) {
								var grid = document.getElementById('roomTypeGrid');
								grid.innerHTML = '';
								data.forEach(function (rt) {
									var card = document.createElement('button');
									card.type = 'button';
									card.className = 'obc-rt-card';
									card.id = 'rt_' + rt.id;
									card.setAttribute('aria-pressed', 'false');
									var name = document.createElement('div');
									name.className = 'obc-rt-name';
									name.textContent = rt.name;
									card.appendChild(name);

									var price = document.createElement('div');
									price.className = 'obc-rt-price';
									price.appendChild(document.createTextNode(
										(Number(rt.pricePerNight) || 0).toLocaleString('vi-VN') + 'đ'));
									var perNight = document.createElement('span');
									perNight.textContent = '/đêm';
									price.appendChild(perNight);
									card.appendChild(price);

									var meta = document.createElement('div');
									meta.className = 'obc-rt-meta';
									[
										['fa-solid fa-bed', rt.bedType || '–', ''],
										['fa-solid fa-user-group', rt.maxGuests + ' khách', ''],
										['fa-solid fa-door-open', rt.availableCount + ' phòng trống', 'avail']
									].forEach(function (item) {
										var detail = document.createElement('span');
										detail.className = item[2];
										var icon = document.createElement('i');
										icon.className = item[0];
										icon.setAttribute('aria-hidden', 'true');
										detail.appendChild(icon);
										detail.appendChild(document.createTextNode(' ' + item[1]));
										meta.appendChild(detail);
									});
									card.appendChild(meta);
									card.onclick = function () {selectRoomType(rt);};
									grid.appendChild(card);
								});
							}

							function selectRoomType(rt) {
								document.querySelectorAll('.obc-rt-card').forEach(function (c) {
									c.classList.remove('selected');
									c.setAttribute('aria-pressed', 'false');
								});
								var selectedCard = document.getElementById('rt_' + rt.id);
								selectedCard.classList.add('selected');
								selectedCard.setAttribute('aria-pressed', 'true');
								selectedRoomTypeId = rt.id;
								selectedRoomTypeName = rt.name;
								selectedRoomTypePricePerNight = rt.pricePerNight;
								selectedRoomTypeMaxGuests = rt.maxGuests;
								qty = 1;
								document.getElementById('qtyDisplay').textContent = 1;
								document.getElementById('hidRoomTypeId').value = rt.id;
								document.getElementById('hidNumRooms').value = 1;
								updateGuestLimit();
								selectedRoomIds = [];
								document.getElementById('hidSelectedRoomIds').value = '';
								document.getElementById('roomDetailPanel').classList.remove('hidden');
								renderSpecificRooms(rt);
							}

							function renderSpecificRooms(rt) {
								var grid = document.getElementById('specificRoomsGrid');
								var panel = document.getElementById('specificRoomsPanel');
								grid.innerHTML = '';
								var rooms = Array.isArray(rt.rooms) ? rt.rooms : [];
								panel.classList.toggle('hidden', rooms.length === 0);
								rooms.forEach(function (r) {
									var btn = document.createElement('button');
									btn.type = 'button';
									btn.className = 'obc-room-chip';
									btn.id = 'room_' + r.id;
									btn.setAttribute('aria-pressed', 'false');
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
									document.getElementById('room_' + roomId).setAttribute('aria-pressed', 'false');
								} else {
									if (selectedRoomIds.length >= qty) {
										showFormError('Bạn chỉ đặt ' + qty + ' phòng. Bỏ chọn một phòng trước.', 3);
										return;
									}
									selectedRoomIds.push(roomId);
									document.getElementById('room_' + roomId).classList.add('selected');
									document.getElementById('room_' + roomId).setAttribute('aria-pressed', 'true');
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
								document.querySelectorAll('.obc-room-chip').forEach(function (c) {
									c.classList.remove('selected');
									c.setAttribute('aria-pressed', 'false');
								});
								updateGuestLimit();
								updateRoomsHint(rt);
							}

							function confirmRoom() {
								clearFormError();
								var rt = availableRoomsData.find(function (r) {return r.id === selectedRoomTypeId;});
								if (!rt || qty < 1 || qty > rt.availableCount) {
									showFormError('Vui lòng chọn loại phòng và số lượng phòng còn trống hợp lệ.', 3);
									return;
								}
								if (selectedRoomIds.length > 0 && selectedRoomIds.length !== qty) {
									showFormError('Hãy chọn đủ số phòng cụ thể hoặc bỏ chọn để hệ thống tự sắp xếp.', 3);
									return;
								}
								showStep(4);
							}

							function updateGuestLimit() {
								var guests = document.getElementById('numGuests');
								var maxGuests = Math.min(20, selectedRoomTypeMaxGuests * qty);
								guests.max = Math.max(1, maxGuests);
								if (Number(guests.value) > maxGuests) guests.value = maxGuests;
							}

							function validateGuestInfo() {
								var name = document.getElementById('guestName').value.trim();
								var phone = document.getElementById('guestPhone').value.trim();
								var email = document.getElementById('guestEmail').value.trim();
								var guests = Number(document.getElementById('numGuests').value);
								var maxGuests = Math.min(20, selectedRoomTypeMaxGuests * qty);
								if (!name || name.length > 150) {
									showFormError('Tên khách là bắt buộc và không được vượt quá 150 ký tự.', 4, 'guestName');
									return false;
								}
								if (phone && !/^(0|\+84)[3-9][0-9]{8}$/.test(phone)) {
									showFormError('Số điện thoại phải là số Việt Nam hợp lệ, ví dụ 0901234567.', 4, 'guestPhone');
									return false;
								}
								if (email && !/^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$/.test(email)) {
									showFormError('Email khách hàng chưa đúng định dạng.', 4, 'guestEmail');
									return false;
								}
								if (!Number.isInteger(guests) || guests < 1 || guests > maxGuests) {
									showFormError('Số khách phải từ 1 đến ' + maxGuests + ' theo sức chứa phòng đã chọn.', 4, 'numGuests');
									return false;
								}
								return true;
							}

							// ── PAYMENT ───────────────────────────────────────────────
							function selectPay(label, method) {
								document.querySelectorAll('.obc-pay-opt').forEach(function (l) {l.classList.remove('selected');});
								label.classList.add('selected');
								document.getElementById('hidPayMethod').value = method;
							}

							// ── SUMMARY ───────────────────────────────────────────────
							function updateSummary() {
								var ci = document.getElementById('checkIn').value;
								var co = document.getElementById('checkOut').value;
								var nights = ci && co ? Math.round((Date.parse(co + 'T00:00:00') - Date.parse(ci + 'T00:00:00')) / 86400000) : 0;
								var total = selectedRoomTypePricePerNight * nights * qty;
								document.getElementById('sumHotel').textContent =
									hotelSelector.options[hotelSelector.selectedIndex].textContent || '–';
								document.getElementById('sumRoom').textContent = selectedRoomTypeName || '–';
								document.getElementById('sumCheckIn').textContent = ci || '–';
								document.getElementById('sumCheckOut').textContent = co || '–';
								document.getElementById('sumNights').textContent = nights > 0 ? nights + ' đêm' : '–';
								document.getElementById('sumQty').textContent = qty + ' phòng';
								document.getElementById('sumSpecific').textContent = selectedRoomIds.length > 0 ? selectedRoomIds.length + ' phòng đã chọn cụ thể' : 'Hệ thống tự gán';
								document.getElementById('sumTotal').textContent = total > 0 ? total.toLocaleString('vi-VN') + 'đ' : '–';
							}

							function resetRoomSelection() {
								selectedRoomTypeId = null;
								selectedRoomTypeName = '';
								selectedRoomTypePricePerNight = 0;
								selectedRoomTypeMaxGuests = 1;
								availableRoomsData = [];
								selectedRoomIds = [];
								qty = 1;
								document.getElementById('hidRoomTypeId').value = '';
								document.getElementById('hidNumRooms').value = '1';
								document.getElementById('hidSelectedRoomIds').value = '';
								document.getElementById('roomTypeGrid').innerHTML = '';
								document.getElementById('roomDetailPanel').classList.add('hidden');
							}

							// ── INIT ──────────────────────────────────────────────────
							window.addEventListener('DOMContentLoaded', function () {
								var checkIn = document.getElementById('checkIn');
								var checkOut = document.getElementById('checkOut');
								var today = localDateString(new Date());
								checkIn.min = today;
								checkOut.min = nextDateString(today);
								checkIn.addEventListener('change', function () {
									checkOut.min = this.value ? nextDateString(this.value) : nextDateString(today);
									if (checkOut.value && checkOut.value <= this.value) checkOut.value = '';
									clearFormError();
								});
								checkOut.addEventListener('change', clearFormError);
								hotelSelector.addEventListener('change', function () {
									document.getElementById('hidHotelId').value = this.value;
									resetRoomSelection();
									clearFormError();
								});
								['guestName', 'guestPhone', 'guestEmail', 'numGuests'].forEach(function (id) {
									var field = document.getElementById(id);
									field.addEventListener('input', clearFormError);
									field.addEventListener('change', clearFormError);
								});
							});

							// ── SUBMIT VALIDATE ───────────────────────────────────────
							ownerBookingForm.addEventListener('submit', function (e) {
								clearFormError();
								var hotelId = hotelSelector.value;
								var checkIn = document.getElementById('checkIn').value;
								var checkOut = document.getElementById('checkOut').value;
								var today = localDateString(new Date());
								var room = availableRoomsData.find(function (rt) {return rt.id === selectedRoomTypeId;});
								var method = document.getElementById('hidPayMethod').value;

								if (!hotelId) {
									e.preventDefault();
									showFormError('Vui lòng chọn khách sạn đã được Admin duyệt.', 1, 'hotelSelector');
									return;
								}
								if (!checkIn || checkIn < today) {
									e.preventDefault();
									showFormError('Ngày nhận phòng phải từ hôm nay trở đi.', 2, 'checkIn');
									return;
								}
								if (!checkOut || checkOut <= checkIn) {
									e.preventDefault();
									showFormError('Ngày trả phòng phải sau ngày nhận phòng.', 2, 'checkOut');
									return;
								}
								if (!room || qty < 1 || qty > room.availableCount) {
									e.preventDefault();
									showFormError('Vui lòng chọn loại phòng và số lượng phòng còn trống hợp lệ.', 3);
									return;
								}
								if (selectedRoomIds.length > 0 && selectedRoomIds.length !== qty) {
									e.preventDefault();
									showFormError('Hãy chọn đủ số phòng cụ thể hoặc bỏ chọn để hệ thống tự sắp xếp.', 3);
									return;
								}
								if (!validateGuestInfo()) {
									e.preventDefault();
									return;
								}
								if (paymentMethods.indexOf(method) < 0) {
									e.preventDefault();
									showFormError('Vui lòng chọn phương thức thanh toán hợp lệ.', 5);
									return;
								}

								document.getElementById('hidHotelId').value = hotelId;
								document.getElementById('hidRoomTypeId').value = selectedRoomTypeId;
								document.getElementById('hidNumRooms').value = qty;
							});
						</script>
					</c:if>
			</body>

			</html>