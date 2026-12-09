<%@ page pageEncoding="UTF-8" %>
	<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
		<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>

			<nav class="hb-navbar" id="mainNavbar">
				<div class="hb-navbar__inner">

					<%-- LOGO --%>
						<a href="${pageContext.request.contextPath}/home" class="hb-navbar__brand" id="navBrand">
							<span class="hb-navbar__brand-icon"><i class="fa-solid fa-hotel"></i></span>
							<span class="hb-navbar__brand-text">Hotel<span
									class="hb-navbar__brand-accent">Book</span></span>
						</a>

						<%-- DESKTOP NAV LINKS --%>
							<div class="hb-navbar__nav" id="navLinks">
								<a href="${pageContext.request.contextPath}/home"
									class="hb-navbar__nav-link ${fn:endsWith(pageContext.request.requestURI, '/home.jsp') ? 'hb-navbar__nav-link--active' : ''}" id="navHome">
									<i class="fa-solid fa-house"></i>
									<span>Trang chủ</span>
								</a>
								<a href="${pageContext.request.contextPath}/hotels"
									class="hb-navbar__nav-link ${!fn:endsWith(pageContext.request.requestURI, '/home.jsp') ? 'hb-navbar__nav-link--active' : ''}" id="navHotels">
									<i class="fa-solid fa-bed"></i>
									<span>Khách sạn</span>
								</a>
							</div>

							<%-- AUTH AREA --%>
								<div class="hb-navbar__auth" id="navAuth">
									<c:choose>
										<c:when test="${not empty sessionScope.loggedUser}">
											<%-- LOGGED IN --%>
												<a href="${pageContext.request.contextPath}/customer/booking/history"
													class="hb-navbar__quick-link" id="navMyBookings"
													title="Đơn đặt phòng của tôi">
													<i class="fa-solid fa-suitcase-rolling"></i>
													<span class="hb-navbar__quick-link-text">Đơn của tôi</span>
												</a>

												<%-- 🔔 NOTIFICATION BELL – link tới trang thông báo riêng --%>
													<a href="${pageContext.request.contextPath}/customer/notifications"
														style="position:relative; text-decoration:none; display:inline-flex; align-items:center; justify-content:center;
                              width:40px; height:40px; border-radius:50%; color:#1f2937; font-size:1.05rem;"
														id="navNotifLink" title="Thông báo">
														<i class="fa-solid fa-bell"></i>
														<c:if test="${unreadNotifCount > 0}">
															<span style="position:absolute; top:2px; right:2px; background:#dc2626; color:#fff;
                                         font-size:.6rem; font-weight:800; width:16px; height:16px; border-radius:50%;
                                         display:flex; align-items:center; justify-content:center; line-height:1;">
																${unreadNotifCount}
															</span>
														</c:if>
													</a>

													<%-- Avatar Dropdown --%>
														<div class="hb-navbar__user-dropdown" id="navUserDropdown">
															<button class="hb-navbar__user-btn" id="userDropdownToggle"
																type="button" aria-haspopup="true" aria-expanded="false"
																aria-controls="userDropdownMenu">
																<div class="hb-navbar__avatar" id="navAvatar">
																	<c:choose>
																		<c:when
																			test="${not empty sessionScope.loggedUser.fullName}">
																			${fn:substring(sessionScope.loggedUser.fullName,
																			0, 1)}
																		</c:when>
																		<c:otherwise>U</c:otherwise>
																	</c:choose>
																</div>
																<span class="hb-navbar__user-name" id="navUserName">
																	<c:out
																		value="${sessionScope.loggedUser.fullName}" />
																</span>
																<i class="fa-solid fa-chevron-down hb-navbar__chevron"
																	id="navChevron"></i>
															</button>

															<div class="hb-navbar__dropdown-menu" id="userDropdownMenu">
																<div class="hb-navbar__dropdown-header"
																	id="dropdownHeader">
																	<div class="hb-navbar__dropdown-avatar"
																		id="dropdownAvatar">
																		<c:choose>
																			<c:when
																				test="${not empty sessionScope.loggedUser.fullName}">
																				${fn:substring(sessionScope.loggedUser.fullName,
																				0, 1)}
																			</c:when>
																			<c:otherwise>U</c:otherwise>
																		</c:choose>
																	</div>
																	<div>
																		<div class="hb-navbar__dropdown-name"
																			id="dropdownUserName">
																			<c:out
																				value="${sessionScope.loggedUser.fullName}" />
																		</div>
																		<div class="hb-navbar__dropdown-email"
																			id="dropdownEmail">
																			<c:out
																				value="${sessionScope.loggedUser.email}" />
																		</div>
																	</div>
																</div>

																<div class="hb-navbar__dropdown-divider"></div>

																<a href="${pageContext.request.contextPath}/customer/profile"
																	class="hb-navbar__dropdown-item"
																	id="dropdownProfile">
																	<i class="fa-solid fa-circle-user"></i>
																	Hồ sơ cá nhân
																</a>

																<a href="${pageContext.request.contextPath}/customer/booking/history"
																	class="hb-navbar__dropdown-item"
																	id="dropdownBookings">
																	<i class="fa-solid fa-suitcase-rolling"></i>
																	Đặt phòng &amp; Chuyến đi
																</a>

																<a href="${pageContext.request.contextPath}/customer/notifications"
																	class="hb-navbar__dropdown-item"
																	id="dropdownNotifications">
																	<i class="fa-solid fa-bell"></i>
																	Thông báo
																	<c:if test="${unreadNotifCount > 0}">
																		<span
																			style="background:#dc2626;color:#fff;font-size:.65rem;font-weight:800;
                                                 padding:1px 6px;border-radius:10px;margin-left:auto;">${unreadNotifCount}</span>
																	</c:if>
																</a>

																<a href="${pageContext.request.contextPath}/customer/complaints"
																	class="hb-navbar__dropdown-item"
																	id="dropdownComplaints">
																	<i class="fa-solid fa-comment-dots"></i>
																	Khiếu nại
																</a>

																<div class="hb-navbar__dropdown-divider"></div>

																<a href="${pageContext.request.contextPath}/auth/logout"
																	class="hb-navbar__dropdown-item hb-navbar__dropdown-item--danger"
																	id="dropdownLogout">
																	<i class="fa-solid fa-right-from-bracket"></i>
																	Đăng xuất
																</a>
															</div>
														</div>
										</c:when>

										<c:otherwise>
											<%-- GUEST --%>
												<a href="${pageContext.request.contextPath}/auth/login"
													class="hb-navbar__btn hb-navbar__btn--outline" id="navLoginBtn">
													Đăng nhập
												</a>
												<a href="${pageContext.request.contextPath}/auth/register"
													class="hb-navbar__btn hb-navbar__btn--accent" id="navRegisterBtn">
													Đăng ký
												</a>
										</c:otherwise>
									</c:choose>
								</div>

								<%-- MOBILE HAMBURGER --%>
									<button class="hb-navbar__hamburger" id="navHamburger" type="button"
										aria-label="Mở menu điều hướng" aria-expanded="false"
										aria-controls="navMobileMenu">
										<span></span>
										<span></span>
										<span></span>
									</button>
				</div>

				<%-- MOBILE MENU --%>
					<div class="hb-navbar__mobile-menu" id="navMobileMenu">
						<a href="${pageContext.request.contextPath}/hotels" class="hb-navbar__mobile-link"
							id="mobileNavHotels">
							<i class="fa-solid fa-bed"></i> Lưu trú
						</a>
						<c:choose>
							<c:when test="${not empty sessionScope.loggedUser}">
								<a href="${pageContext.request.contextPath}/customer/profile"
									class="hb-navbar__mobile-link" id="mobileNavProfile">
									<i class="fa-solid fa-circle-user"></i> Hồ sơ cá nhân
								</a>
								<a href="${pageContext.request.contextPath}/customer/booking/history"
									class="hb-navbar__mobile-link" id="mobileNavBookings">
									<i class="fa-solid fa-suitcase-rolling"></i> Đơn đặt phòng
								</a>
								<a href="${pageContext.request.contextPath}/customer/notifications"
									class="hb-navbar__mobile-link" id="mobileNavNotif">
									<i class="fa-solid fa-bell"></i> Thông báo
									<c:if test="${unreadNotifCount > 0}">
										<span
											style="background:#dc2626;color:#fff;font-size:.65rem;padding:1px 6px;border-radius:10px;">${unreadNotifCount}</span>
									</c:if>
								</a>
								<a href="${pageContext.request.contextPath}/customer/complaints"
									class="hb-navbar__mobile-link" id="mobileNavComplaints">
									<i class="fa-solid fa-comment-dots"></i> Khiếu nại
								</a>
								<a href="${pageContext.request.contextPath}/auth/logout"
									class="hb-navbar__mobile-link hb-navbar__mobile-link--danger" id="mobileNavLogout">
									<i class="fa-solid fa-right-from-bracket"></i> Đăng xuất
								</a>
							</c:when>
							<c:otherwise>
								<a href="${pageContext.request.contextPath}/auth/login" class="hb-navbar__mobile-link"
									id="mobileNavLogin">
									<i class="fa-solid fa-right-to-bracket"></i> Đăng nhập
								</a>
								<a href="${pageContext.request.contextPath}/auth/register"
									class="hb-navbar__mobile-link" id="mobileNavRegister">
									<i class="fa-solid fa-user-plus"></i> Đăng ký
								</a>
							</c:otherwise>
						</c:choose>
					</div>
			</nav>

			<script>
				(function () {
					// ── Owner Preview Mode ────────────────────────────────────
					// Lưu trạng thái previewMode vào sessionStorage để giữ qua navigation
					var urlParams = new URLSearchParams(window.location.search);
					if (urlParams.get('previewMode') === 'owner') {
						sessionStorage.setItem('ownerPreviewMode', '1');
					}
					var isOwnerPreview = sessionStorage.getItem('ownerPreviewMode') === '1';

					function buildOwnerBackItem(isMobile) {
						var a = document.createElement('a');
						a.href = 'javascript:void(0)';
						a.id = isMobile ? 'mobileNavBackOwner' : 'dropdownBackOwner';
						a.style.cssText = 'color:#7c3aed; font-weight:700; display:flex; align-items:center; gap:.45rem;' +
							(isMobile ? ' padding:.65rem 1.25rem; font-size:.9rem;' : ' padding:.55rem 1rem; font-size:.85rem;');
						if (!isMobile) {a.className = 'hb-navbar__dropdown-item';}
						else {a.className = 'hb-navbar__mobile-link';}
						a.innerHTML = '<i class="fa-solid fa-arrow-left" style="color:#7c3aed;"></i> Quay lại Owner Portal';
						a.addEventListener('click', function () {
							sessionStorage.removeItem('ownerPreviewMode');
							window.close();
							// fallback nếu tab không được opener mở
							setTimeout(function () {window.history.back();}, 100);
						});
						return a;
					}

					function buildDivider() {
						var d = document.createElement('div');
						d.className = 'hb-navbar__dropdown-divider';
						return d;
					}

					if (isOwnerPreview) {
						// Desktop: chèn trước nút Đăng xuất trong dropdown
						var logoutDesktop = document.getElementById('dropdownLogout');
						if (logoutDesktop && logoutDesktop.parentNode) {
							var dividerBefore = buildDivider();
							logoutDesktop.parentNode.insertBefore(buildOwnerBackItem(false), logoutDesktop);
							logoutDesktop.parentNode.insertBefore(dividerBefore, logoutDesktop);
						}
						// Mobile: chèn trước nút Đăng xuất trong mobile menu
						var logoutMobile = document.getElementById('mobileNavLogout');
						if (logoutMobile && logoutMobile.parentNode) {
							logoutMobile.parentNode.insertBefore(buildOwnerBackItem(true), logoutMobile);
						}
					}

					// ── Avatar Dropdown ───────────────────────────────────────
					var toggle = document.getElementById('userDropdownToggle');
					var menu = document.getElementById('userDropdownMenu');
					var chevron = document.getElementById('navChevron');
					if (toggle && menu) {
						toggle.addEventListener('click', function (e) {
							e.stopPropagation();
							var open = menu.classList.toggle('hb-navbar__dropdown-menu--open');
							toggle.setAttribute('aria-expanded', open);
							if (chevron) chevron.style.transform = open ? 'rotate(180deg)' : '';
						});
						document.addEventListener('click', function () {
							menu.classList.remove('hb-navbar__dropdown-menu--open');
							toggle.setAttribute('aria-expanded', 'false');
							if (chevron) chevron.style.transform = '';
						});
					}

					// Hamburger
					var hamburger = document.getElementById('navHamburger');
					var mobileMenu = document.getElementById('navMobileMenu');
					if (hamburger && mobileMenu) {
						hamburger.addEventListener('click', function () {
							var open = mobileMenu.classList.toggle('hb-navbar__mobile-menu--open');
							hamburger.classList.toggle('hb-navbar__hamburger--open', open);
							hamburger.setAttribute('aria-expanded', open);
						});
					}

					// Sticky shadow
					var navbar = document.getElementById('mainNavbar');
					if (navbar) {
						window.addEventListener('scroll', function () {
							navbar.classList.toggle('hb-navbar--scrolled', window.scrollY > 10);
						});
					}
				})();
			</script>