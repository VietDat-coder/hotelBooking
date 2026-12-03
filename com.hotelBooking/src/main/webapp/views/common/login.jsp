<%@ page contentType="text/html;charset=UTF-8" language="java" %>
	<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
		<!DOCTYPE html>
		<html lang="vi">

		<head>
			<%@ include file="/views/common/head.jsp" %>
				<title>Đăng nhập – HotelBook</title>
				<meta name="description"
					content="Đăng nhập vào HotelBook để đặt phòng khách sạn nhanh chóng và dễ dàng.">
				<%@ include file="/views/customer/customer-style.jspf" %>
		</head>

		<body class="auth-page" id="loginPage">

			<div class="auth-container">

				<%-- Decorative left panel --%>
					<div class="auth-panel" id="authPanel">
						<div class="auth-panel__content">
							<div class="auth-panel__logo">
								<i class="fa-solid fa-hotel"></i>
							</div>
							<h2 class="auth-panel__title">HotelBook</h2>
							<p class="auth-panel__sub">Hàng trăm khách sạn tốt nhất với giá không thể tốt hơn</p>
							<div class="auth-panel__features">
								<div class="auth-feat"><i class="fa-solid fa-shield-halved"></i> Thanh toán bảo mật 100%
								</div>
								<div class="auth-feat"><i class="fa-solid fa-headset"></i> Hỗ trợ 24/7</div>
								<div class="auth-feat"><i class="fa-solid fa-star"></i> Đánh giá thực từ khách hàng
								</div>
								<div class="auth-feat"><i class="fa-solid fa-tag"></i> Giá tốt nhất đảm bảo</div>
							</div>
						</div>
					</div>

					<%-- Auth form panel --%>
						<div class="auth-form-panel" id="authFormPanel">
							<div class="auth-card" id="loginCard">

								<%-- Logo mobile --%>
									<div class="auth-card__logo">
										<a href="${pageContext.request.contextPath}/hotels" id="authLogoLink">
											<i class="fa-solid fa-hotel"></i>
											<span>HotelBook</span>
										</a>
									</div>

									<h1 class="auth-card__title">Chào mừng trở lại!</h1>
									<p class="auth-card__sub">Đăng nhập để tiếp tục đặt phòng</p>

									<%-- Success message --%>
										<c:if test="${not empty param.msg}">
											<div class="auth-alert auth-alert--success" id="alertSuccess">
												<i class="fa-solid fa-circle-check"></i>
												<c:out value="${param.msg}" />
											</div>
										</c:if>

										<%-- Error message --%>
											<c:if test="${not empty error}">
												<div class="auth-alert auth-alert--danger" id="alertError">
													<i class="fa-solid fa-circle-exclamation"></i>
													<c:out value="${error}" />
												</div>
											</c:if>

											<form method="post" action="${pageContext.request.contextPath}/auth/login"
												novalidate id="loginForm" class="auth-form">

												<input type="hidden" name="_csrf" value="<c:out value='${csrfToken}'/>">
												<input type="hidden" name="csrfToken" value="<c:out value='${csrfToken}'/>">

												<c:if test="${not empty param.redirect}">
													<input type="hidden" name="redirect" value="${param.redirect}">
												</c:if>

												<div class="auth-field" id="fieldEmail">
													<label class="auth-field__label" for="email">
														<i class="fa-solid fa-envelope"></i> Email
													</label>
													<input type="email" id="email" name="email"
														class="auth-field__input" value="<c:out value='${email}'/>"
														placeholder="your@email.com" required autofocus>
												</div>

												<div class="auth-field" id="fieldPassword">
													<label class="auth-field__label" for="password">
														<i class="fa-solid fa-lock"></i> Mật khẩu
													</label>
													<div class="auth-field__pass-wrap">
														<input type="password" id="password" name="password"
															class="auth-field__input" placeholder="••••••••" required>
														<button type="button" class="auth-field__toggle"
															id="togglePassword" aria-label="Hiện/ẩn mật khẩu">
															<i class="fa-solid fa-eye" id="eyeIcon"></i>
														</button>
													</div>
												</div>

												<button type="submit" class="auth-btn" id="btnLogin">
													<i class="fa-solid fa-right-to-bracket"></i>
													Đăng nhập
												</button>
											</form>

											<div class="auth-divider"><span>hoặc</span></div>

											<a href="${pageContext.request.contextPath}/auth/google"
												class="auth-btn auth-btn--google"
												style="background-color: white; color: #757575; border: 1px solid #ddd; margin-bottom: 20px; display: flex; align-items: center; justify-content: center; gap: 10px; font-weight: 500;">
												<img src="${pageContext.request.contextPath}/static/images/google-g-logo.png"
													alt="Google logo" style="width: 20px; height: 20px;">
												Đăng nhập bằng Google
											</a>

											<p class="auth-switch" id="switchToRegister">
												Chưa có tài khoản?
												<a href="${pageContext.request.contextPath}/auth/register">
													<strong>Đăng ký ngay</strong>
													<i class="fa-solid fa-arrow-right"></i>
												</a>
											</p>

											<p class="auth-back" id="backToHome">
												<a href="${pageContext.request.contextPath}/hotels">
													<i class="fa-solid fa-arrow-left"></i> Về trang chủ
												</a>
											</p>
							</div>
						</div>

			</div>

			<script>
				(function () {
					/* Toggle password visibility */
					var toggleBtn = document.getElementById('togglePassword');
					var pwInput = document.getElementById('password');
					var eyeIcon = document.getElementById('eyeIcon');

					if (toggleBtn && pwInput) {
						toggleBtn.addEventListener('click', function () {
							var show = pwInput.type === 'password';
							pwInput.type = show ? 'text' : 'password';
							eyeIcon.className = show ? 'fa-solid fa-eye-slash' : 'fa-solid fa-eye';
						});
					}

					/* Input focus highlight */
					document.querySelectorAll('.auth-field__input').forEach(function (inp) {
						inp.addEventListener('focus', function () {
							this.closest('.auth-field').classList.add('auth-field--focused');
						});
						inp.addEventListener('blur', function () {
							this.closest('.auth-field').classList.remove('auth-field--focused');
						});
					});
				})();
			</script>
		</body>

		</html>