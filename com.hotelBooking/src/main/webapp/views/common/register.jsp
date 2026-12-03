<%@ page contentType="text/html;charset=UTF-8" language="java" %>
	<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
		<!DOCTYPE html>
		<html lang="vi">

		<head>
			<%@ include file="/views/common/head.jsp" %>
				<title>Đăng ký – HotelBook</title>
				<meta name="description"
					content="Tạo tài khoản HotelBook để đặt phòng khách sạn nhanh chóng, nhận ưu đãi độc quyền.">
				<%@ include file="/views/customer/customer-style.jspf" %>
		</head>

		<body class="auth-page" id="registerPage">

			<div class="auth-container">

				<%-- Decorative left panel --%>
					<div class="auth-panel" id="authPanel">
						<div class="auth-panel__content">
							<div class="auth-panel__logo">
								<i class="fa-solid fa-hotel"></i>
							</div>
							<h2 class="auth-panel__title">Tham gia HotelBook</h2>
							<p class="auth-panel__sub">Đăng ký miễn phí và bắt đầu khám phá hàng trăm khách sạn tuyệt
								vời</p>
							<div class="auth-panel__features">
								<div class="auth-feat"><i class="fa-solid fa-gift"></i> Ưu đãi đặc biệt cho thành viên
									mới</div>
								<div class="auth-feat"><i class="fa-solid fa-history"></i> Xem lịch sử đặt phòng dễ dàng
								</div>
								<div class="auth-feat"><i class="fa-solid fa-bell"></i> Nhận thông báo khuyến mãi</div>
								<div class="auth-feat"><i class="fa-solid fa-heart"></i> Lưu khách sạn yêu thích</div>
							</div>
						</div>
					</div>

					<%-- Register form panel --%>
						<div class="auth-form-panel" id="authFormPanel">
							<div class="auth-card auth-card--wide" id="registerCard">

								<%-- Logo mobile --%>
									<div class="auth-card__logo">
										<a href="${pageContext.request.contextPath}/hotels" id="authLogoLink">
											<i class="fa-solid fa-hotel"></i>
											<span>HotelBook</span>
										</a>
									</div>

									<h1 class="auth-card__title">Tạo tài khoản</h1>
									<p class="auth-card__sub">Điền thông tin bên dưới để bắt đầu</p>

									<%-- Error --%>
										<c:if test="${not empty error}">
											<div class="auth-alert auth-alert--danger" id="alertError">
												<i class="fa-solid fa-circle-exclamation"></i>
												<c:out value="${error}" />
											</div>
										</c:if>

										<form method="post" action="${pageContext.request.contextPath}/auth/register"
											novalidate id="registerForm" class="auth-form">

											<input type="hidden" name="_csrf" value="<c:out value='${csrfToken}'/>">
											<input type="hidden" name="csrfToken" value="<c:out value='${csrfToken}'/>">

											<%-- Two-col grid for name + email --%>
												<div class="auth-form__grid">

													<div class="auth-field auth-field--full" id="fieldFullName">
														<label class="auth-field__label" for="fullName">
															<i class="fa-solid fa-user"></i> Họ và tên *
														</label>
														<input type="text" id="fullName" name="fullName"
															class="auth-field__input"
															value="<c:out value='${fullName}'/>"
															placeholder="Nguyễn Văn A" required>
													</div>

													<div class="auth-field" id="fieldEmail">
														<label class="auth-field__label" for="email">
															<i class="fa-solid fa-envelope"></i> Email *
														</label>
														<input type="email" id="email" name="email"
															class="auth-field__input" value="<c:out value='${email}'/>"
															placeholder="your@email.com" required>
													</div>

													<div class="auth-field" id="fieldPhone">
														<label class="auth-field__label" for="phone">
															<i class="fa-solid fa-phone"></i> Số điện thoại
														</label>
														<input type="tel" id="phone" name="phone"
															class="auth-field__input" value="<c:out value='${phone}'/>"
															placeholder="0901 234 567">
													</div>

													<div class="auth-field" id="fieldPassword">
														<label class="auth-field__label" for="password">
															<i class="fa-solid fa-lock"></i> Mật khẩu *
															<small>(≥ 8 ký tự, có chữ và số)</small>
														</label>
														<div class="auth-field__pass-wrap">
															<input type="password" id="password" name="password"
																class="auth-field__input" placeholder="••••••••"
																required minlength="8">
															<button type="button" class="auth-field__toggle"
																id="togglePw" aria-label="Hiện/ẩn">
																<i class="fa-solid fa-eye" id="eyePw"></i>
															</button>
														</div>
														<%-- Password strength bar --%>
															<div class="auth-pw-strength" id="pwStrengthBar">
																<div class="auth-pw-strength__bar" id="pwBar"></div>
															</div>
															<span class="auth-pw-strength__label" id="pwLabel"></span>
													</div>

													<div class="auth-field" id="fieldConfirm">
														<label class="auth-field__label" for="confirmPassword">
															<i class="fa-solid fa-lock-open"></i> Xác nhận mật khẩu *
														</label>
														<div class="auth-field__pass-wrap">
															<input type="password" id="confirmPassword"
																name="confirmPassword" class="auth-field__input"
																placeholder="••••••••" required>
															<button type="button" class="auth-field__toggle"
																id="toggleCp" aria-label="Hiện/ẩn">
																<i class="fa-solid fa-eye" id="eyeCp"></i>
															</button>
														</div>
														<span class="auth-match" id="pwMatch"></span>
													</div>

												</div>
												<%-- /grid --%>

													<%-- Account type --%>
														<div class="auth-field auth-field--full" id="fieldRole">
															<label class="auth-field__label">
																<i class="fa-solid fa-user-tag"></i> Loại tài khoản *
															</label>
															<div class="auth-role-group" id="roleGroup">
																<label class="auth-role-opt auth-role-opt--active"
																	id="roleCustomer">
																	<input type="radio" name="role" value="CUSTOMER"
																		checked>
																	<i class="fa-solid fa-person-walking-luggage"></i>
																	<div>
																		<strong>Khách đặt phòng</strong>
																		<span>Tìm và đặt phòng khách sạn</span>
																	</div>
																</label>
																<label class="auth-role-opt" id="roleOwner">
																	<input type="radio" name="role" value="HOTEL_OWNER">
																	<i class="fa-solid fa-building-user"></i>
																	<div>
																		<strong>Chủ khách sạn</strong>
																		<span>Đăng ký và quản lý khách sạn</span>
																	</div>
																</label>
															</div>
														</div>

														<%-- Commission notice – only shown when HOTEL_OWNER is selected
															--%>
															<div id="ownerCommissionNotice" style="display:none;"
																class="auth-field auth-field--full">
																<div style="background: linear-gradient(135deg, #fff7ed, #fef3c7);
                                border: 1.5px solid #f59e0b;
                                border-radius: 12px;
                                padding: 16px 18px;
                                display: flex;
                                gap: 14px;
                                align-items: flex-start;">
																	<div style="flex-shrink:0; width:42px; height:42px;
                                    background: #fbbf24; border-radius: 10px;
                                    display:flex; align-items:center; justify-content:center;
                                    font-size:1.3rem; color:#fff;">
																		<i class="fa-solid fa-percent"></i>
																	</div>
																	<div style="flex:1;">
																		<p
																			style="font-size:.95rem; font-weight:700; color:#92400e; margin:0 0 6px;">
																			<i class="fa-solid fa-circle-info"
																				style="margin-right:5px;"></i>
																			Chính sách phí nền tảng
																		</p>
																		<p
																			style="font-size:.875rem; color:#78350f; line-height:1.65; margin:0 0 10px;">
																			Khi đăng ký vai trò <strong>Chủ khách
																				sạn</strong>, bạn đồng ý rằng
																			<span
																				style="background:#fde68a; padding:1px 6px; border-radius:4px; font-weight:700; color:#78350f;">
																				10% doanh thu
																			</span>
																			từ mỗi đặt phòng qua nền tảng sẽ được thu tự
																			động như phí dịch vụ.
																		</p>
																		<ul
																			style="font-size:.84rem; color:#92400e; margin:0 0 12px; padding-left:1.2rem; line-height:1.8;">
																			<li>Phí dịch vụ <strong>10%</strong> tính
																				trên tổng giá trị đặt phòng.</li>
																			<li>Phí được khấu trừ tự động khi hệ thống
																				chi trả cho chủ khách sạn.</li>
																			<li>Bạn có thể xem chi tiết doanh thu tại
																				trang Quản lý.</li>
																		</ul>
																		<label style="display:flex; align-items:center; gap:8px;
                                         font-size:.875rem; font-weight:600; color:#92400e;
                                         cursor:pointer;">
																			<input type="checkbox" id="chkOwnerAgreed"
																				style="width:16px; height:16px; accent-color:#f59e0b;">
																			Tôi đã đọc và đồng ý với chính sách phí 10%
																			này
																		</label>
																	</div>
																</div>
															</div>

															<button type="submit" class="auth-btn auth-field--full"
																id="btnRegister">
																<i class="fa-solid fa-user-plus"></i>
																Tạo tài khoản
															</button>

										</form>

										<div class="auth-divider auth-field--full"><span>hoặc</span></div>

										<a href="${pageContext.request.contextPath}/auth/google"
											class="auth-btn auth-btn--google auth-field--full"
											style="background-color: white; color: #757575; border: 1px solid #ddd; margin-bottom: 20px; display: flex; align-items: center; justify-content: center; gap: 10px; font-weight: 500;">
											<img src="${pageContext.request.contextPath}/static/images/google-g-logo.png"
												alt="Google logo" style="width: 20px; height: 20px;">
											Đăng ký bằng Google
										</a>

										<p class="auth-switch auth-field--full" id="switchToLogin">
											Đã có tài khoản?
											<a href="${pageContext.request.contextPath}/auth/login">
												<strong>Đăng nhập</strong>
												<i class="fa-solid fa-arrow-right"></i>
											</a>
										</p>

							</div>
						</div>

			</div>

			<script>
				(function () {

					/* ── Toggle password visibility ── */
					function toggleVis(btnId, inputId, iconId) {
						var btn = document.getElementById(btnId);
						var inp = document.getElementById(inputId);
						var icon = document.getElementById(iconId);
						if (!btn || !inp) return;
						btn.addEventListener('click', function () {
							var show = inp.type === 'password';
							inp.type = show ? 'text' : 'password';
							icon.className = show ? 'fa-solid fa-eye-slash' : 'fa-solid fa-eye';
						});
					}
					toggleVis('togglePw', 'password', 'eyePw');
					toggleVis('toggleCp', 'confirmPassword', 'eyeCp');

					/* ── Password strength ── */
					var pwInput = document.getElementById('password');
					var pwBar = document.getElementById('pwBar');
					var pwLabel = document.getElementById('pwLabel');

					function getStrength(v) {
						var s = 0;
						if (v.length >= 8) s++;
						if (/[A-Z]/.test(v)) s++;
						if (/[0-9]/.test(v)) s++;
						if (/[^A-Za-z0-9]/.test(v)) s++;
						return s;
					}

					var labels = ['', 'Yếu', 'Trung bình', 'Mạnh', 'Rất mạnh'];
					var colors = ['', '#dc2626', '#d97706', '#2563eb', '#16a34a'];

					if (pwInput && pwBar) {
						pwInput.addEventListener('input', function () {
							var s = getStrength(this.value);
							pwBar.style.width = (this.value.length ? (s * 25) : 0) + '%';
							pwBar.style.background = colors[s] || '';
							if (pwLabel) {
								pwLabel.textContent = this.value.length ? labels[s] : '';
								pwLabel.style.color = colors[s] || '';
							}
						});
					}

					/* ── Password match indicator ── */
					var cpInput = document.getElementById('confirmPassword');
					var matchEl = document.getElementById('pwMatch');

					if (cpInput && pwInput && matchEl) {
						function checkMatch() {
							if (!cpInput.value) {matchEl.textContent = ''; return;}
							if (cpInput.value === pwInput.value) {
								matchEl.textContent = '✓ Mật khẩu khớp';
								matchEl.style.color = '#16a34a';
							} else {
								matchEl.textContent = '✗ Mật khẩu không khớp';
								matchEl.style.color = '#dc2626';
							}
						}
						cpInput.addEventListener('input', checkMatch);
						pwInput.addEventListener('input', checkMatch);
					}

					/* ── Role option highlight + Commission notice ── */
					var ownerNotice = document.getElementById('ownerCommissionNotice');
					document.querySelectorAll('.auth-role-opt input[type="radio"]').forEach(function (r) {
						r.addEventListener('change', function () {
							document.querySelectorAll('.auth-role-opt').forEach(function (opt) {
								opt.classList.remove('auth-role-opt--active');
							});
							this.closest('.auth-role-opt').classList.add('auth-role-opt--active');
							// Show/hide owner commission notice
							if (ownerNotice) {
								ownerNotice.style.display = (this.value === 'HOTEL_OWNER') ? 'block' : 'none';
								var chk = document.getElementById('chkOwnerAgreed');
								if (chk && this.value !== 'HOTEL_OWNER') chk.checked = false;
							}
						});
					});

					/* ── Focus states ── */
					document.querySelectorAll('.auth-field__input').forEach(function (inp) {
						inp.addEventListener('focus', function () {
							var f = this.closest('.auth-field');
							if (f) f.classList.add('auth-field--focused');
						});
						inp.addEventListener('blur', function () {
							var f = this.closest('.auth-field');
							if (f) f.classList.remove('auth-field--focused');
						});
					});

					/* ── Client-side confirm validation ── */
					var form = document.getElementById('registerForm');
					if (form) {
						form.addEventListener('submit', function (e) {
							var pw = document.getElementById('password').value;
							var cp = document.getElementById('confirmPassword').value;
							if (pw !== cp) {
								e.preventDefault();
								alert('Mật khẩu xác nhận không khớp!');
								document.getElementById('confirmPassword').focus();
								return;
							}
							// Check owner agreement
							var ownerRadio = document.querySelector('input[name="role"][value="HOTEL_OWNER"]');
							if (ownerRadio && ownerRadio.checked) {
								var chk = document.getElementById('chkOwnerAgreed');
								if (chk && !chk.checked) {
									e.preventDefault();
									alert('Bạn phải xác nhận đồng ý với chính sách phí 10% để tiếp tục!');
									document.getElementById('chkOwnerAgreed').focus();
								}
							}
						});
					}

				})();
			</script>
		</body>

		</html>