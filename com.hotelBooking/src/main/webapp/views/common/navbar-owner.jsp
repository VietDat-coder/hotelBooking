<%@ page pageEncoding="UTF-8" %>
	<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
		<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>

			<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/owner-layout.css?v=3">

			<%-- SIDEBAR --%>
				<aside class="owner-sidebar" id="ownerSidebar">
					<a href="${pageContext.request.contextPath}/owner/dashboard" class="sidebar-brand">
						<span class="brand-icon"><i class="fa-solid fa-hotel"></i></span>
						<span class="brand-text">Hotel<span>Owner</span></span>
					</a>
					<div class="sidebar-menu">
						<a href="${pageContext.request.contextPath}/owner/dashboard" class="sidebar-link"
							id="navSidebarDash">
							<i class="fa-solid fa-gauge"></i> <span>Tổng quan</span>
						</a>
						<a href="${pageContext.request.contextPath}/owner/hotels" class="sidebar-link"
							id="navSidebarHotels">
							<i class="fa-solid fa-building"></i> <span>Khách sạn</span>
						</a>
						<a href="${pageContext.request.contextPath}/owner/bookings" class="sidebar-link"
							id="navSidebarBookings">
							<i class="fa-solid fa-calendar-check"></i> <span>Đặt phòng</span>
							<c:if test="${pendingCount > 0}">
								<span class="sidebar-badge">${pendingCount}</span>
							</c:if>
						</a>
						<a href="${pageContext.request.contextPath}/owner/reviews" class="sidebar-link"
							id="navSidebarReviews">
							<i class="fa-solid fa-star"></i> <span>Đánh giá</span>
						</a>
						<a href="${pageContext.request.contextPath}/owner/room-status" class="sidebar-link"
							id="navSidebarRoomStatus">
							<i class="fa-solid fa-table-cells"></i> <span>Trạng thái phòng</span>
						</a>
						<a href="${pageContext.request.contextPath}/owner/supplies" class="sidebar-link"
							id="navSidebarSupplies">
							<i class="fa-solid fa-boxes-stacked"></i> <span>Vật tư</span>
						</a>
						<a href="${pageContext.request.contextPath}/owner/revenue" class="sidebar-link"
							id="navSidebarRevenue">
							<i class="fa-solid fa-chart-bar"></i> <span>Doanh thu</span>
						</a>
					</div>
				</aside>

				<%-- TOPBAR --%>
					<header class="owner-topbar" id="ownerTopbar">
						<div class="topbar-left">
							<button id="sidebarToggle" class="topbar-btn" title="Thu gọn/Mở rộng Menu"><i
									class="fa-solid fa-bars"></i></button>
						</div>
						<div class="topbar-right">
							<!-- Add Hotel Quick Link -->
							<a href="${pageContext.request.contextPath}/owner/hotels/add" class="topbar-btn"
								title="Thêm khách sạn">
								<i class="fa-solid fa-plus"></i>
							</a>

							<!-- View Site -->
							<a href="${pageContext.request.contextPath}/hotels" target="_blank" class="topbar-btn"
								title="Xem trang khách hàng">
								<i class="fa-solid fa-eye"></i>
							</a>

							<!-- Notifications -->
							<a href="${pageContext.request.contextPath}/owner/notifications"
								class="topbar-btn notif-btn" title="Thông báo">
								<i class="fa-solid fa-bell"></i>
								<c:if test="${unreadNotifCount > 0}">
									<span class="notif-badge">${unreadNotifCount}</span>
								</c:if>
							</a>

							<!-- Profile Dropdown -->
							<c:if test="${not empty sessionScope.loggedUser}">
								<div class="topbar-profile" id="ownerProfileDropdown">
									<button class="profile-toggle" id="profileToggleBtn">
										<div class="profile-avatar">
											${not empty sessionScope.loggedUser.fullName ?
											fn:substring(sessionScope.loggedUser.fullName, 0, 1) : 'O'}
										</div>
										<span class="profile-name">
											<c:out value="${sessionScope.loggedUser.fullName}" />
										</span>
										<i class="fa-solid fa-chevron-down"></i>
									</button>
									<div class="profile-menu" id="profileMenu">
										<div class="profile-header">
											<div class="profile-avatar-lg">
												${not empty sessionScope.loggedUser.fullName ?
												fn:substring(sessionScope.loggedUser.fullName, 0, 1) : 'O'}
											</div>
											<div class="profile-info">
												<strong>
													<c:out value="${sessionScope.loggedUser.fullName}" />
												</strong>
												<span>
													<c:out value="${sessionScope.loggedUser.email}" />
												</span>
											</div>
										</div>
										<hr>
										<a href="${pageContext.request.contextPath}/auth/logout"
											class="profile-item text-danger">
											<i class="fa-solid fa-right-from-bracket"></i> Đăng xuất
										</a>
									</div>
								</div>
							</c:if>
						</div>
					</header>

					<script>
						// Apply owner-portal-body class to body immediately to prevent layout shifts
						document.body.classList.add("owner-portal-body");

						document.addEventListener("DOMContentLoaded", function () {
							const body = document.body;
							const toggleBtn = document.getElementById("sidebarToggle");
							if (toggleBtn) {
								toggleBtn.addEventListener("click", function () {
									body.classList.toggle("sidebar-collapsed");
								});
							}

							const profileToggle = document.getElementById("profileToggleBtn");
							const profileMenu = document.getElementById("profileMenu");
							if (profileToggle && profileMenu) {
								profileToggle.addEventListener("click", function (e) {
									e.stopPropagation();
									profileMenu.classList.toggle("show");
								});

								document.addEventListener("click", function (e) {
									if (!profileToggle.contains(e.target) && !profileMenu.contains(e.target)) {
										profileMenu.classList.remove("show");
									}
								});
							}

							// Highlight active sidebar link
							const currentPath = window.location.pathname;
							const links = document.querySelectorAll('.sidebar-link');
							links.forEach(link => {
								if (link.getAttribute('href') === currentPath ||
									(currentPath.includes('/owner/hotels') && link.id === 'navSidebarHotels') ||
									(currentPath.includes('/owner/rooms') && link.id === 'navSidebarHotels')) {
									link.classList.add('active');
								}
							});
						});
					</script>