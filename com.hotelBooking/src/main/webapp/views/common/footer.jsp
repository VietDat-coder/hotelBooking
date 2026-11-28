<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
	<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

		<footer class="hb-footer" id="mainFooter">

			<%-- TOP WAVE DIVIDER --%>
				<div class="hb-footer__wave">
					<svg viewBox="0 0 1440 80" preserveAspectRatio="none" xmlns="http://www.w3.org/2000/svg">
						<path d="M0,40 C360,80 1080,0 1440,40 L1440,80 L0,80 Z" fill="#00264d" />
					</svg>
				</div>

				<%-- MAIN SECTION --%>
					<div class="hb-footer__main">
						<div class="hb-footer__container">
							<div class="hb-footer__grid">

								<%-- BRAND COLUMN --%>
									<div class="hb-footer__col hb-footer__col--brand">
										<a href="${pageContext.request.contextPath}/hotels" class="hb-footer__brand"
											id="footerBrand">
											<i class="fa-solid fa-hotel"></i>
											Hotel<span class="hb-footer__brand-accent">Book</span>
										</a>
										<p class="hb-footer__tagline">
											Hệ thống đặt phòng trực tuyến hàng đầu — Trải nghiệm lưu trú tuyệt vời với
											mức giá tốt nhất.
										</p>
										<div class="hb-footer__socials" id="footerSocials">
											<a href="#" class="hb-footer__social-btn" aria-label="Facebook"
												id="footerFb">
												<i class="fa-brands fa-facebook-f"></i>
											</a>
											<a href="#" class="hb-footer__social-btn" aria-label="Instagram"
												id="footerIg">
												<i class="fa-brands fa-instagram"></i>
											</a>
											<a href="#" class="hb-footer__social-btn" aria-label="Twitter"
												id="footerTw">
												<i class="fa-brands fa-x-twitter"></i>
											</a>
										</div>
									</div>

									<%-- QUICK LINKS --%>
										<div class="hb-footer__col">
											<h4 class="hb-footer__heading">Liên kết nhanh</h4>
											<ul class="hb-footer__links" id="footerQuickLinks">
												<li>
													<a href="${pageContext.request.contextPath}/hotels" id="footerHome">
														<i class="fa-solid fa-angle-right"></i> Trang chủ
													</a>
												</li>
												<li>
													<a href="${pageContext.request.contextPath}/hotels"
														id="footerHotels">
														<i class="fa-solid fa-angle-right"></i> Danh sách khách sạn
													</a>
												</li>
												<c:choose>
													<c:when test="${not empty sessionScope.loggedUser}">
														<li>
															<a href="${pageContext.request.contextPath}/customer/booking/history"
																id="footerMyBookings">
																<i class="fa-solid fa-angle-right"></i> Đơn đặt phòng
																của tôi
															</a>
														</li>
														<li>
															<a href="${pageContext.request.contextPath}/customer/complaints"
																id="footerComplaints">
																<i class="fa-solid fa-angle-right"></i> Hỗ trợ khách
																hàng
															</a>
														</li>
													</c:when>
													<c:otherwise>
														<li>
															<a href="${pageContext.request.contextPath}/auth/login"
																id="footerLogin">
																<i class="fa-solid fa-angle-right"></i> Đăng nhập
															</a>
														</li>
														<li>
															<a href="${pageContext.request.contextPath}/auth/register"
																id="footerRegister">
																<i class="fa-solid fa-angle-right"></i> Đăng ký tài
																khoản
															</a>
														</li>
													</c:otherwise>
												</c:choose>
											</ul>
										</div>

										<%-- CONTACT --%>
											<div class="hb-footer__col">
												<h4 class="hb-footer__heading">Liên hệ</h4>
												<ul class="hb-footer__contacts" id="footerContacts">
													<li id="footerAddress">
														<i class="fa-solid fa-location-dot"></i>
														<span>182 Lê Duẩn, TP. Vinh, Nghệ An</span>
													</li>
													<li id="footerPhone">
														<i class="fa-solid fa-phone"></i>
														<span>(0238) 385 5452</span>
													</li>
													<li id="footerEmail">
														<i class="fa-solid fa-envelope"></i>
														<span>contact@hotelbook.vn</span>
													</li>
													<li id="footerClock">
														<i class="fa-solid fa-clock"></i>
														<span>24/7 Hỗ trợ trực tuyến</span>
													</li>
												</ul>
											</div>

							</div>
						</div>
					</div>

					<%-- BOTTOM BAR --%>
						<div class="hb-footer__bottom" id="footerBottom">
							<div class="hb-footer__container hb-footer__bottom-inner">
								<p class="hb-footer__copyright">
									&copy; 2026 <strong>HotelBook</strong>. Bảo lưu mọi quyền.
								</p>
								<div class="hb-footer__badges" id="footerBadges">
									<span class="hb-footer__badge"><i class="fa-solid fa-shield-halved"></i> Thanh toán
										bảo mật</span>
									<span class="hb-footer__badge"><i class="fa-solid fa-lock"></i> SSL Encrypted</span>
									<span class="hb-footer__badge"><i class="fa-solid fa-star"></i> Đánh giá thực</span>
								</div>
							</div>
						</div>

						<%-- ═══════════ GEMINI AI CHATBOT WIDGET ═══════════ --%>
							<!-- Nút mở Chatbot -->
							<button class="chatbot-toggler" id="chatbotToggler" aria-label="Open AI Chat">
								<span class="chatbot-toggler-icon">
									<i class="fa-solid fa-robot"></i>
								</span>
								<span class="chatbot-toggler-close">
									<i class="fa-solid fa-xmark"></i>
								</span>
							</button>

							<!-- Hộp thoại Chatbot -->
							<div class="chatbot-window" id="chatbotWindow">
								<div class="chatbot-header">
									<div class="chatbot-title">
										<i class="fa-solid fa-wand-magic-sparkles"></i> HotelBook AI
									</div>
									<button class="chatbot-close-btn" id="chatbotCloseBtn">
										<i class="fa-solid fa-chevron-down"></i>
									</button>
								</div>
								<div class="chatbot-body" id="chatbotBody">
									<div class="chat-message bot-message">
										Xin chào! Tôi là trợ lý AI của HotelBook. Tôi có thể giúp gì cho bạn hôm nay?
									</div>
								</div>
								<div class="chatbot-footer">
									<form id="chatbotForm" class="chatbot-form">
										<input type="text" id="chatInput" placeholder="Nhập câu hỏi của bạn..."
											autocomplete="off" required>
										<button type="submit" id="chatSubmitBtn">
											<i class="fa-solid fa-paper-plane"></i>
										</button>
									</form>
								</div>
							</div>

							<!-- CSS cho Chatbot -->
							<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/chatbot.css">

							<!-- JS cho Chatbot -->
							<script>
								document.addEventListener('DOMContentLoaded', function () {
									var toggler = document.getElementById('chatbotToggler');
									var windowEl = document.getElementById('chatbotWindow');
									var closeBtn = document.getElementById('chatbotCloseBtn');
									var form = document.getElementById('chatbotForm');
									var input = document.getElementById('chatInput');
									var body = document.getElementById('chatbotBody');
									var submitBtn = document.getElementById('chatSubmitBtn');

									function toggleChat() {
										toggler.classList.toggle('chatbot-active');
										windowEl.classList.toggle('chatbot-show');
										if (windowEl.classList.contains('chatbot-show')) {
											setTimeout(function () {input.focus();}, 300);
										}
									}

									toggler.addEventListener('click', toggleChat);
									closeBtn.addEventListener('click', toggleChat);

									function appendMessage(text, isUser) {
										var div = document.createElement('div');
										div.className = 'chat-message ' + (isUser ? 'user-message' : 'bot-message');
										div.innerHTML = text;
										body.appendChild(div);
										body.scrollTop = body.scrollHeight;
									}

									function showLoading() {
										var div = document.createElement('div');
										div.className = 'chat-loading';
										div.id = 'chatLoadingBubble';
										div.innerHTML = '<span></span><span></span><span></span>';
										body.appendChild(div);
										body.scrollTop = body.scrollHeight;
									}

									function hideLoading() {
										var loading = document.getElementById('chatLoadingBubble');
										if (loading) loading.remove();
									}

									form.addEventListener('submit', function (e) {
										e.preventDefault();
										var msg = input.value.trim();
										if (!msg) return;

										appendMessage(msg, true);
										input.value = '';
										submitBtn.disabled = true;
										showLoading();

										// Call Servlet
										var formData = new URLSearchParams();
										formData.append('message', msg);

										fetch('${pageContext.request.contextPath}/api/chatbot/ask', {
											method: 'POST',
											headers: {'Content-Type': 'application/x-www-form-urlencoded'},
											body: formData.toString()
										})
											.then(function (response) {return response.json();})
											.then(function (data) {
												hideLoading();
												submitBtn.disabled = false;
												if (data.error) {
													appendMessage('<span style="color:red">Lỗi: ' + data.error + '</span>', false);
												} else {
													// Regex để thay thế markdown cơ bản
													var reply = data.reply.replace(/\*\*(.*?)\*\*/g, '<b>$1</b>').replace(/\n/g, '<br>');
													appendMessage(reply, false);
												}
											})
											.catch(function (err) {
												hideLoading();
												submitBtn.disabled = false;
												appendMessage('<span style="color:red">Lỗi kết nối đến máy chủ.</span>', false);
											});
									});
								});
							</script>

		</footer>