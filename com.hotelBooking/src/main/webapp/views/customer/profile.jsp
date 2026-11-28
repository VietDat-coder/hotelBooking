<%@ page contentType="text/html;charset=UTF-8" language="java" %>
	<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
		<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
			<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
				<!DOCTYPE html>
				<html lang="vi">

				<head>
					<%@ include file="/views/common/head.jsp" %>
						<title>Hồ sơ cá nhân – HotelBook</title>
						<%@ include file="/views/customer/customer-style.jspf" %>
				</head>

				<body>
					<jsp:include page="/views/common/navbar.jsp" />

					<div class="hd-breadcrumb">
						<div class="hd-breadcrumb__inner">
							<a href="${pageContext.request.contextPath}/hotels"><i class="fa-solid fa-house"></i> Trang
								chủ</a>
							<span class="hd-breadcrumb__sep"><i class="fa-solid fa-chevron-right"></i></span>
							<span class="hd-breadcrumb__current">Hồ sơ cá nhân</span>
						</div>
					</div>

					<div class="profile-page" id="profilePage">
						<div class="profile-page__inner">

							<%-- ── LEFT SIDEBAR ── --%>
								<aside class="profile-sidebar" id="profileSidebar">

									<%-- Avatar card --%>
										<div class="profile-avatar-card" id="avatarCard">
											<div class="profile-avatar" id="avatarInitial">
												${fn:substring(profileUser.fullName,0,1)}
											</div>
											<div class="profile-avatar-card__name">
												<c:out value="${profileUser.fullName}" />
											</div>
											<span class="profile-avatar-card__role">
												<c:choose>
													<c:when test="${profileUser.role=='CUSTOMER'}">Khách hàng</c:when>
													<c:when test="${profileUser.role=='HOTEL_OWNER'}">Chủ khách sạn
													</c:when>
													<c:otherwise>Admin</c:otherwise>
												</c:choose>
											</span>
										</div>

										<%-- Nav links --%>
											<nav class="profile-nav" id="profileNav">
												<a href="${pageContext.request.contextPath}/customer/profile"
													class="profile-nav__item profile-nav__item--active" id="navProfile">
													<i class="fa-solid fa-user"></i> Thông tin cá nhân
												</a>
												<a href="${pageContext.request.contextPath}/customer/booking/history"
													class="profile-nav__item" id="navBookings">
													<i class="fa-solid fa-calendar-check"></i> Đặt phòng
												</a>
												<a href="${pageContext.request.contextPath}/customer/complaints"
													class="profile-nav__item" id="navComplaints">
													<i class="fa-solid fa-triangle-exclamation"></i> Khiếu nại
												</a>
											</nav>
								</aside>

								<%-- ── MAIN CONTENT ── --%>
									<main class="profile-main" id="profileMain">

										<%-- Alerts --%>
											<c:if test="${not empty param.msg}">
												<div class="bh-alert bh-alert--success" id="alertSuccess">
													<i class="fa-solid fa-circle-check"></i>
													<c:out value="${param.msg}" />
												</div>
											</c:if>
											<c:if test="${not empty param.error}">
												<div class="bh-alert bh-alert--danger" id="alertError">
													<i class="fa-solid fa-circle-exclamation"></i>
													<c:out value="${param.error}" />
												</div>
											</c:if>
											<c:if test="${not empty error}">
												<div class="bh-alert bh-alert--danger" id="alertErrorAttr">
													<i class="fa-solid fa-circle-exclamation"></i>
													<c:out value="${error}" />
												</div>
											</c:if>

											<%-- Stats row --%>
												<div class="profile-stats" id="profileStats">
													<div class="profile-stat">
														<div class="profile-stat__val">
															<c:out value="${totalBookings}" />
														</div>
														<div class="profile-stat__label">Tổng đặt phòng</div>
													</div>
													<div class="profile-stat">
														<div class="profile-stat__val">
															<c:out value="${completedCount}" />
														</div>
														<div class="profile-stat__label">Đã hoàn thành</div>
													</div>
													<div class="profile-stat">
														<div class="profile-stat__val">${fn:length(recentReviews)}</div>
														<div class="profile-stat__label">Đánh giá gần đây</div>
													</div>
												</div>

												<%-- ── CARD 1: Basic Info Form ── --%>
													<div class="profile-card" id="cardBasicInfo">
														<div class="profile-card__header">
															<i class="fa-solid fa-user-pen"></i> Thông tin cơ bản
														</div>
														<div class="profile-card__body">
															<form method="post"
																action="${pageContext.request.contextPath}/customer/profile/update"
																id="profileForm">
																<div class="profile-form-grid">

																	<div class="profile-field" id="fieldFullName">
																		<label class="profile-field__label"
																			for="fullName">
																			Họ và tên *
																		</label>
																		<input type="text" id="fullName" name="fullName"
																			class="profile-field__input"
																			value="<c:out value='${profileUser.fullName}'/>"
																			maxlength="150" required>
																	</div>

																	<div class="profile-field" id="fieldPhone">
																		<label class="profile-field__label" for="phone">
																			Số điện thoại
																		</label>
																		<input type="tel" id="phone" name="phone"
																			class="profile-field__input"
																			value="<c:out value='${profileUser.phone}'/>"
																			maxlength="20" placeholder="0912 345 678">
																	</div>

																	<div class="profile-field" id="fieldEmail">
																		<label class="profile-field__label"
																			for="email">Email</label>
																		<input type="email" id="email"
																			class="profile-field__input"
																			value="<c:out value='${profileUser.email}'/>"
																			readonly title="Email không thể thay đổi">
																	</div>

																	<div class="profile-field" id="fieldRole">
																		<label class="profile-field__label">Loại tài
																			khoản</label>
																		<div class="profile-field__val">
																			<c:choose>
																				<c:when
																					test="${profileUser.role=='CUSTOMER'}">
																					<span
																						style="color:#2563eb;font-weight:600;">
																						<i class="fa-solid fa-user"></i>
																						Khách hàng
																					</span>
																				</c:when>
																				<c:when
																					test="${profileUser.role=='HOTEL_OWNER'}">
																					<span
																						style="color:#16a34a;font-weight:600;">
																						<i
																							class="fa-solid fa-hotel"></i>
																						Chủ khách sạn
																					</span>
																				</c:when>
																			</c:choose>
																		</div>
																	</div>

																	<div class="profile-field" id="fieldJoined">
																		<label class="profile-field__label">Ngày tham
																			gia</label>
																		<div class="profile-field__val">
																			<c:choose>
																				<c:when
																					test="${not empty profileUser.createdAt}">
																					${fn:substring(profileUser.createdAt,
																					0, 10)}
																				</c:when>
																				<c:otherwise>—</c:otherwise>
																			</c:choose>
																		</div>
																	</div>

																</div>

																<div style="margin-top:1.5rem;">
																	<button type="submit" class="profile-save-btn"
																		id="btnSave">
																		<i class="fa-solid fa-floppy-disk"></i> Lưu thay
																		đổi
																	</button>
																</div>
															</form>
														</div>
													</div>

													<%-- ── CARD 2: Recent Bookings ── --%>
														<div class="profile-card" id="cardBookings">
															<div class="profile-card__header">
																<i class="fa-solid fa-calendar-check"></i> Đặt phòng gần
																đây
																<a href="${pageContext.request.contextPath}/customer/booking/history"
																	style="margin-left:auto;font-size:.8rem;font-weight:500;color:#3b82f6;">
																	Xem tất cả →
																</a>
															</div>
															<div class="profile-card__body">
																<c:choose>
																	<c:when test="${empty recentBookings}">
																		<div
																			style="text-align:center;padding:2rem;color:#9ca3af;">
																			<i class="fa-solid fa-calendar-xmark"
																				style="font-size:2rem;"></i>
																			<p style="margin-top:.5rem;">Chưa có đặt
																				phòng nào</p>
																		</div>
																	</c:when>
																	<c:otherwise>
																		<div
																			style="display:flex;flex-direction:column;gap:.75rem;">
																			<c:forEach var="bk"
																				items="${recentBookings}">
																				<div style="display:flex;justify-content:space-between;align-items:center;
                                            padding:.75rem 1rem;background:#f8fafc;border-radius:8px;
                                            border:1px solid #e5e7eb;" id="bkRow${bk.id}">
																					<div>
																						<div
																							style="font-weight:600;font-size:.9rem;">
																							<c:out
																								value="${bk.hotelName}"
																								default="—" />
																						</div>
																						<div
																							style="font-size:.8rem;color:#6b7280;">
																							<c:out
																								value="${bk.checkIn}" />
																							→
																							<c:out
																								value="${bk.checkOut}" />
																						</div>
																					</div>
																					<div style="text-align:right;">
																						<span class="bh-status-badge
                                            <c:choose>
                                                <c:when test='${bk.status==\" CONFIRMED\"}'>bh-status--confirmed
																							</c:when>
																							<c:when
																								test='${bk.status==\"COMPLETED\"}'>
																								bh-status--completed
																							</c:when>
																							<c:when
																								test='${bk.status==\"CANCELLED\"}'>
																								bh-status--cancelled
																							</c:when>
																							<c:when
																								test='${bk.status==\"PENDING\"}'>
																								bh-status--pending
																							</c:when>
																							<c:otherwise>
																								bh-status--rejected
																							</c:otherwise>
																</c:choose>">
																<c:out value="${bk.status}" />
																</span>
																<div style="margin-top:.3rem;">
																	<a href="${pageContext.request.contextPath}/customer/booking/detail?id=${bk.id}"
																		style="font-size:.78rem;color:#3b82f6;">Chi tiết
																		→</a>
																</div>
															</div>
														</div>
														</c:forEach>
						</div>
						</c:otherwise>
						</c:choose>
					</div>
					</div>

					<%-- ── CARD 3: Recent Reviews ── --%>
						<div class="profile-card" id="cardReviews">
							<div class="profile-card__header">
								<i class="fa-solid fa-star"></i> Đánh giá gần đây
							</div>
							<div class="profile-card__body">
								<c:choose>
									<c:when test="${empty recentReviews}">
										<div style="text-align:center;padding:2rem;color:#9ca3af;">
											<i class="fa-solid fa-star" style="font-size:2rem;"></i>
											<p style="margin-top:.5rem;">Chưa có đánh giá nào</p>
										</div>
									</c:when>
									<c:otherwise>
										<div style="display:flex;flex-direction:column;gap:.75rem;">
											<c:forEach var="rv" items="${recentReviews}">
												<div style="padding:.75rem 1rem;background:#f8fafc;border-radius:8px;
                                            border:1px solid #e5e7eb;" id="rvRow${rv.id}">
													<div
														style="display:flex;justify-content:space-between;margin-bottom:.3rem;">
														<span style="font-weight:600;font-size:.9rem;">
															<c:out value="${rv.hotelName}" default="—" />
														</span>
														<span style="color:#f59e0b;font-weight:700;">
															<c:forEach begin="1" end="${rv.rating}" var="s">★
															</c:forEach>
														</span>
													</div>
													<div style="font-size:.85rem;color:#6b7280;">
														<c:out value="${rv.comment}" default="Không có nội dung" />
													</div>
												</div>
											</c:forEach>
										</div>
									</c:otherwise>
								</c:choose>
							</div>
						</div>

						</main>

						</div>
						</div>

						<jsp:include page="/views/common/footer.jsp" />

						<script>
							(function () {
								// Hiển thị chữ cái đầu tên thay avatar
								var el = document.getElementById('avatarInitial');
								if (el) {
									var t = el.textContent.trim();
									el.textContent = t.charAt(0).toUpperCase() || '?';
								}
							})();
						</script>
				</body>

				</html>