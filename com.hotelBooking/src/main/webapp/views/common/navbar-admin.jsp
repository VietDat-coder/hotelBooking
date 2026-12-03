<%@ page pageEncoding="UTF-8" %>
	<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
		<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>

			<%-- Apply body class IMMEDIATELY to prevent layout flash --%>
				<script>document.body.classList.add("admin-portal-body");</script>

				<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/admin-layout.css?v=2">

				<%-- ══════════════════════════════════════ SIDEBAR (aside) ══════════════════════════════════════ --%>
					<aside class="admin-sidebar" id="adminSidebar">

						<%-- Brand / Logo --%>
							<a href="${pageContext.request.contextPath}/admin/dashboard" class="admin-sidebar-brand"
								id="adminSidebarBrand">
								<div class="admin-brand-icon">
									<i class="fa-solid fa-shield-halved"></i>
								</div>
								<span class="admin-brand-text">Hotel<span>Admin</span></span>
							</a>

							<%-- Menu --%>
								<nav class="admin-sidebar-menu" id="adminSidebarMenu">

									<%-- Nhóm: Tổng quan --%>
										<div class="admin-sidebar-section">Tổng quan</div>

										<a href="${pageContext.request.contextPath}/admin/dashboard"
											class="admin-sidebar-link" id="navAdminDash">
											<i class="fa-solid fa-gauge"></i>
											<span class="admin-link-text">Dashboard</span>
										</a>

										<a href="${pageContext.request.contextPath}/admin/analytics"
											class="admin-sidebar-link" id="navAdminAnalytics">
											<i class="fa-solid fa-chart-line"></i>
											<span class="admin-link-text">Analytics & Báo cáo</span>
										</a>

										<a href="${pageContext.request.contextPath}/admin/revenue"
											class="admin-sidebar-link" id="navAdminRevenue">
											<i class="fa-solid fa-sack-dollar"></i>
											<span class="admin-link-text">Doanh thu hệ thống</span>
										</a>

										<%-- Nhóm: Quản lý --%>
											<div class="admin-sidebar-section">Quản lý</div>

											<a href="${pageContext.request.contextPath}/admin/users"
												class="admin-sidebar-link" id="navAdminUsers">
												<i class="fa-solid fa-users"></i>
												<span class="admin-link-text">Người dùng</span>
											</a>

											<a href="${pageContext.request.contextPath}/admin/hotels"
												class="admin-sidebar-link" id="navAdminHotels">
												<i class="fa-solid fa-building"></i>
												<span class="admin-link-text">Khách sạn</span>
											</a>

											<a href="${pageContext.request.contextPath}/admin/hotels?status=PENDING_APPROVAL"
												class="admin-sidebar-link" id="navAdminApproval">
												<i class="fa-solid fa-building-circle-check"></i>
												<span class="admin-link-text">Phê duyệt KS</span>
												<c:if test="${adminPendingHotels > 0}">
													<span class="admin-sidebar-badge">${adminPendingHotels}</span>
												</c:if>
											</a>

											<a href="${pageContext.request.contextPath}/admin/bookings"
												class="admin-sidebar-link" id="navAdminBookings">
												<i class="fa-solid fa-calendar-check"></i>
												<span class="admin-link-text">Đặt phòng</span>
											</a>

											<%-- Nhóm: Hỗ trợ & Cài đặt --%>
												<div class="admin-sidebar-section">Hỗ trợ & Cài đặt</div>

												<a href="${pageContext.request.contextPath}/admin/complaints"
													class="admin-sidebar-link" id="navAdminComplaints">
													<i class="fa-solid fa-comment-dots"></i>
													<span class="admin-link-text">Khiếu nại</span>
													<c:if test="${adminPendingComplaints > 0}">
														<span
															class="admin-sidebar-badge">${adminPendingComplaints}</span>
													</c:if>
												</a>

												<a href="${pageContext.request.contextPath}/admin/areas"
													class="admin-sidebar-link" id="navAdminAreas">
													<i class="fa-solid fa-map-location-dot"></i>
													<span class="admin-link-text">Khu vực</span>
												</a>

												<div class="admin-sidebar-divider"></div>

												<%-- Nhóm: Tài khoản --%>
													<div class="admin-sidebar-footer">
														<a href="${pageContext.request.contextPath}/auth/logout"
															class="admin-sidebar-link" id="navAdminLogout"
															onclick="return confirm('Bạn chắc chắn muốn đăng xuất?');">
															<i class="fa-solid fa-right-from-bracket"
																style="color:#f87171;"></i>
															<span class="admin-link-text" style="color:#f87171;">Đăng
																xuất</span>
														</a>
													</div>

								</nav>
					</aside>

					<%-- ══════════════════════════════════════ TOPBAR (header) ══════════════════════════════════════
						--%>
						<header class="admin-topbar" id="adminTopbar">

							<div class="admin-topbar-left">
								<%-- Toggle sidebar --%>
									<button class="admin-topbar-btn" id="adminSidebarToggle"
										title="Thu gọn/Mở rộng Menu">
										<i class="fa-solid fa-bars"></i>
									</button>
							</div>

							<div class="admin-topbar-right">
								<%-- View public site --%>
									<a href="${pageContext.request.contextPath}/hotels" target="_blank"
										class="admin-topbar-btn" title="Xem trang khách hàng">
										<i class="fa-solid fa-eye"></i>
									</a>

									<%-- Notifications --%>
										<a href="${pageContext.request.contextPath}/admin/notifications"
											class="admin-topbar-btn admin-notif-wrap" id="adminTopbarNotif"
											title="Thông báo">
											<i class="fa-solid fa-bell"></i>
											<c:if test="${unreadNotifCount > 0}">
												<span class="admin-notif-badge">${unreadNotifCount}</span>
											</c:if>
										</a>

										<%-- Profile dropdown --%>
											<c:if test="${not empty sessionScope.loggedUser}">
												<div class="admin-topbar-profile" id="adminTopbarProfile">
													<button class="admin-profile-toggle" id="adminProfileToggleBtn">
														<div class="admin-profile-avatar" id="adminTopbarAvatar">
															${not empty sessionScope.loggedUser.fullName
															? fn:substring(sessionScope.loggedUser.fullName, 0, 1)
															: 'A'}
														</div>
														<span class="admin-profile-name">
															<c:out value="${sessionScope.loggedUser.fullName}" />
														</span>
														<i class="fa-solid fa-chevron-down admin-profile-chevron"
															id="adminProfileChevron"></i>
													</button>

													<div class="admin-profile-menu" id="adminProfileMenu">
														<div class="admin-profile-menu-header">
															<div class="admin-profile-avatar-lg">
																${not empty sessionScope.loggedUser.fullName
																? fn:substring(sessionScope.loggedUser.fullName, 0, 1)
																: 'A'}
															</div>
															<div class="admin-profile-menu-info">
																<strong>
																	<c:out
																		value="${sessionScope.loggedUser.fullName}" />
																</strong>
																<span>
																	<i class="fa-solid fa-shield-halved"></i>
																	Quản trị viên
																</span>
															</div>
														</div>
														<hr>
														<a href="${pageContext.request.contextPath}/admin/dashboard"
															class="admin-profile-menu-item" id="adminPmDash">
															<i class="fa-solid fa-gauge"></i> Dashboard
														</a>
														<a href="${pageContext.request.contextPath}/admin/notifications"
															class="admin-profile-menu-item" id="adminPmNotif">
															<i class="fa-solid fa-bell"></i> Thông báo
														</a>
														<hr>
														<a href="${pageContext.request.contextPath}/auth/logout"
															class="admin-profile-menu-item danger" id="adminPmLogout"
															onclick="return confirm('Bạn chắc chắn muốn đăng xuất?');">
															<i class="fa-solid fa-right-from-bracket"></i> Đăng xuất
														</a>
													</div>
												</div>
											</c:if>
							</div>
						</header>

						<%-- ══════════════════════════════════════ JAVASCRIPT ══════════════════════════════════════
							--%>
							<script>
								(function () {
									"use strict";

									document.addEventListener("DOMContentLoaded", function () {
										var body = document.body;
										var sidebar = document.getElementById("adminSidebar");
										var toggle = document.getElementById("adminSidebarToggle");

										/* ── Sidebar Toggle ── */
										if (toggle) {
											toggle.addEventListener("click", function () {
												body.classList.toggle("sidebar-collapsed");
											});
										}

										/* ── Profile Dropdown ── */
										var profileBtn = document.getElementById("adminProfileToggleBtn");
										var profileMenu = document.getElementById("adminProfileMenu");
										var chevron = document.getElementById("adminProfileChevron");

										if (profileBtn && profileMenu) {
											profileBtn.addEventListener("click", function (e) {
												e.stopPropagation();
												var isOpen = profileMenu.classList.toggle("show");
												if (chevron) chevron.style.transform = isOpen ? "rotate(180deg)" : "";
											});

											document.addEventListener("click", function (e) {
												if (!profileBtn.contains(e.target) && !profileMenu.contains(e.target)) {
													profileMenu.classList.remove("show");
													if (chevron) chevron.style.transform = "";
												}
											});
										}

										/* ── Active Sidebar Link Highlight ── */
										var currentUrl = new URL(window.location.href);
										var currentPath = currentUrl.pathname;
										var links = document.querySelectorAll(".admin-sidebar-link");

										links.forEach(function (link) {
											var href = link.getAttribute("href");
											if (!href) return;

											var linkUrl = new URL(href, currentUrl.origin);
											var linkPath = linkUrl.pathname;
											var isExactMatch = linkPath === currentPath;
											var isSubRoute = currentPath.startsWith(
												linkPath.endsWith("/") ? linkPath : linkPath + "/"
											);
											var queryMatches = Array.from(linkUrl.searchParams.entries()).every(function (entry) {
												return currentUrl.searchParams.get(entry[0]) === entry[1];
											});
											var isActive = (isExactMatch || isSubRoute) && queryMatches;

											// The hotel list and approval filter share a path; only highlight the selected view.
											if (link.id === "navAdminHotels" && isExactMatch
												&& currentUrl.searchParams.get("status") === "PENDING_APPROVAL") {
												isActive = false;
											}

											if (isActive) {
												link.classList.add("active");
											}
										});
									});
								})();
							</script>