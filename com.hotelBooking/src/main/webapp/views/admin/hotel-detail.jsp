<%@ page pageEncoding="UTF-8" %>
	<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
		<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
			<!DOCTYPE html>
			<html lang="vi">

			<head>
				<title>Chi tiết khách sạn: ${hotel.name} – Admin</title>
				<%@ include file="/views/common/head.jsp" %>
					<style>
						.hotel-detail-card {
							background: #fff;
							border-radius: 14px;
							box-shadow: 0 4px 24px rgba(0, 53, 128, .09);
							overflow: hidden;
							margin-bottom: 24px;
						}

						.hotel-detail-hero {
							background: linear-gradient(135deg, #003580, #00264d);
							color: #fff;
							padding: 28px 32px;
							display: flex;
							justify-content: space-between;
							align-items: flex-start;
							flex-wrap: wrap;
							gap: 16px;
						}

						.hotel-detail-hero h1 {
							font-size: 1.45rem;
							font-weight: 700;
							margin: 0 0 6px;
						}

						.hotel-detail-body {
							padding: 32px;
						}

						.info-grid {
							display: grid;
							grid-template-columns: 1fr 1fr;
							gap: 20px;
						}

						@media(max-width:640px) {
							.info-grid {
								grid-template-columns: 1fr;
							}
						}

						.info-block {
							background: #f8fafc;
							border-radius: 10px;
							padding: 20px;
							border: 1px solid #e5e7eb;
						}

						.info-block h3 {
							font-size: .8rem;
							font-weight: 700;
							text-transform: uppercase;
							letter-spacing: .06em;
							color: #6b7280;
							margin: 0 0 14px;
							display: flex;
							align-items: center;
							gap: 7px;
						}

						.info-block h3 i {
							color: #003580;
						}

						.info-row {
							display: flex;
							justify-content: space-between;
							align-items: flex-start;
							padding: 8px 0;
							border-bottom: 1px solid #f0f0f0;
							font-size: .9rem;
							gap: 12px;
						}

						.info-row:last-child {
							border-bottom: none;
						}

						.info-label {
							color: #6b7280;
							font-weight: 500;
						}

						.info-val {
							color: #1f2937;
							font-weight: 600;
							text-align: right;
						}

						.owner-block {
							background: linear-gradient(135deg, #f0fdf4, #dcfce7);
							border-radius: 12px;
							padding: 24px;
							border: 1px solid #bbf7d0;
							margin-bottom: 24px;
						}

						.owner-block h3 {
							color: #15803d;
							margin: 0 0 16px;
							font-size: .85rem;
							font-weight: 700;
							text-transform: uppercase;
							letter-spacing: .06em;
						}

						.owner-item {
							display: flex;
							align-items: center;
							gap: 10px;
							padding: 9px 0;
							border-bottom: 1px solid rgba(187, 247, 208, .5);
							font-size: .9rem;
						}

						.owner-item:last-child {
							border-bottom: none;
						}

						.owner-item i {
							width: 20px;
							color: #16a34a;
							text-align: center;
						}

						.owner-label {
							color: #6b7280;
							font-size: .78rem;
						}

						.owner-val {
							color: #166534;
							font-weight: 600;
						}

						.status-badge {
							display: inline-flex;
							align-items: center;
							gap: 5px;
							padding: 4px 12px;
							border-radius: 20px;
							font-size: .78rem;
							font-weight: 700;
						}

						.badge-active {
							background: #dcfce7;
							color: #16a34a;
						}

						.badge-pending {
							background: #fef3c7;
							color: #d97706;
						}

						.badge-suspended {
							background: #fee2e2;
							color: #dc2626;
						}

						.action-bar {
							display: flex;
							gap: 12px;
							flex-wrap: wrap;
							margin-top: 24px;
							padding-top: 24px;
							border-top: 1px solid #e5e7eb;
						}
					</style>
			</head>

			<body>
				<%@ include file="/views/common/navbar-admin.jsp" %>

					<div class="container" style="max-width:900px; padding-top:32px; padding-bottom:48px;">

						<%-- Breadcrumb --%>
							<nav style="margin-bottom:20px; font-size:.85rem; color:#6b7280;">
								<a href="${pageContext.request.contextPath}/admin/hotels" style="color:#003580;">
									<i class="fa-solid fa-arrow-left"></i> Danh sách khách sạn
								</a>
								<span style="margin:0 8px;">/</span>
								<span>
									<c:out value="${hotel.name}" />
								</span>
							</nav>

							<div class="hotel-detail-card">
								<div class="hotel-detail-hero">
									<div>
										<h1><i class="fa-solid fa-hotel"></i>
											<c:out value="${hotel.name}" />
										</h1>
										<div style="opacity:.75; font-size:.9rem;"><i
												class="fa-solid fa-location-dot"></i>
											<c:out value="${hotel.address}" />
										</div>
										<div style="margin-top:10px;">
											<c:choose>
												<c:when test="${hotel.status == 'ACTIVE'}"><span
														class="status-badge badge-active"><i
															class="fa-solid fa-circle-check"></i> Đang hoạt động</span>
												</c:when>
												<c:when test="${hotel.status == 'PENDING_APPROVAL'}"><span
														class="status-badge badge-pending"><i
															class="fa-solid fa-clock"></i> Chờ duyệt</span></c:when>
												<c:when test="${hotel.status == 'SUSPENDED'}"><span
														class="status-badge badge-suspended"><i
															class="fa-solid fa-ban"></i> Đã khóa</span></c:when>
												<c:otherwise><span class="status-badge">
														<c:out value="${hotel.status}" />
													</span></c:otherwise>
											</c:choose>
										</div>
									</div>
									<div style="text-align:right;">
										<div style="font-size:1.5rem; font-weight:800; color:#febb02;">
											<c:if test="${hotel.starRating > 0}">
												<c:forEach begin="1" end="${hotel.starRating}" var="s">★</c:forEach>
											</c:if>
										</div>
										<div style="font-size:.85rem; opacity:.7;">${hotel.starRating} sao</div>
									</div>
								</div>
								<div class="hotel-detail-body">

									<%-- Thông tin chủ sở hữu --%>
										<c:if test="${not empty hotelOwner}">
											<div class="owner-block">
												<h3><i class="fa-solid fa-user-tie"></i> Thông tin chủ khách sạn (Owner)
												</h3>
												<div class="owner-item">
													<i class="fa-solid fa-user"></i>
													<div>
														<div class="owner-label">Họ và tên</div>
														<div class="owner-val">
															<c:out value="${hotelOwner.fullName}" />
														</div>
													</div>
												</div>
												<c:if test="${not empty hotelOwner.phone}">
													<div class="owner-item">
														<i class="fa-solid fa-phone"></i>
														<div>
															<div class="owner-label">Số điện thoại</div>
															<div class="owner-val"><a href="tel:${hotelOwner.phone}"
																	style="color:#166534;">${hotelOwner.phone}</a></div>
														</div>
													</div>
												</c:if>
												<div class="owner-item">
													<i class="fa-solid fa-envelope"></i>
													<div>
														<div class="owner-label">Email</div>
														<div class="owner-val"><a href="mailto:${hotelOwner.email}"
																style="color:#166534;">${hotelOwner.email}</a></div>
													</div>
												</div>
												<div class="owner-item">
													<i class="fa-solid fa-id-badge"></i>
													<div>
														<div class="owner-label">Trạng thái tài khoản</div>
														<div class="owner-val">
															<c:out value="${hotelOwner.status}" />
														</div>
													</div>
												</div>
											</div>
										</c:if>

										<%-- Thông tin khách sạn --%>
											<div class="info-grid">
												<div class="info-block">
													<h3><i class="fa-solid fa-hotel"></i> Chi tiết</h3>
													<div class="info-row">
														<span class="info-label">Khu vực</span>
														<span class="info-val">
															<c:out value="${hotel.areaName}" />
														</span>
													</div>
													<div class="info-row">
														<span class="info-label">Xếp hạng sao</span>
														<span class="info-val">${hotel.starRating} ★</span>
													</div>
													<div class="info-row">
														<span class="info-label">Đánh giá TB</span>
														<span class="info-val">${hotel.avgRating} / 5
															(${hotel.reviewCount} đánh giá)</span>
													</div>
													<div class="info-row">
														<span class="info-label">Tự động nhận</span>
														<span class="info-val">${hotel.autoAccept ? 'Có' :
															'Không'}</span>
													</div>
													<div class="info-row">
														<span class="info-label">Check-in</span>
														<span class="info-val">${hotel.checkInTime}</span>
													</div>
													<div class="info-row">
														<span class="info-label">Check-out</span>
														<span class="info-val">${hotel.checkOutTime}</span>
													</div>
												</div>
												<div class="info-block">
													<h3><i class="fa-solid fa-file-alt"></i> Mô tả & Chính sách</h3>
													<div
														style="font-size:.9rem; color:#374151; line-height:1.6; margin-bottom:12px;">
														<c:choose>
															<c:when test="${not empty hotel.description}">
																<c:out value="${hotel.description}" />
															</c:when>
															<c:otherwise><em style="color:#9ca3af;">Chưa có mô tả</em>
															</c:otherwise>
														</c:choose>
													</div>
													<hr>
													<div
														style="font-size:.85rem; color:#6b7280; font-weight:600; margin-bottom:6px;">
														Chính sách hủy:</div>
													<div style="font-size:.9rem; color:#374151;">
														<c:choose>
															<c:when test="${not empty hotel.cancelPolicy}">
																<c:out value="${hotel.cancelPolicy}" />
															</c:when>
															<c:otherwise><em style="color:#9ca3af;">Chưa thiết lập</em>
															</c:otherwise>
														</c:choose>
													</div>
												</div>
											</div>

											<%-- Action bar --%>
												<div class="action-bar">
													<c:if test="${hotel.status == 'PENDING_APPROVAL'}">
														<form method="post"
															action="${pageContext.request.contextPath}/admin/hotels/approve">
															<input type="hidden" name="hotelId" value="${hotel.id}">
															<button type="submit" class="btn btn-success"
																onclick="return confirm('Duyệt khách sạn này?')">
																<i class="fa-solid fa-check-circle"></i> Phê duyệt
															</button>
														</form>
													</c:if>
													<c:if test="${hotel.status != 'SUSPENDED'}">
														<form method="post"
															action="${pageContext.request.contextPath}/admin/hotels/suspend">
															<input type="hidden" name="hotelId" value="${hotel.id}">
															<button type="submit" class="btn btn-danger"
																onclick="return confirm('Khóa khách sạn này?')">
																<i class="fa-solid fa-ban"></i> Khóa
															</button>
														</form>
													</c:if>
													<a href="${pageContext.request.contextPath}/admin/hotels"
														class="btn btn-outline-secondary">
														<i class="fa-solid fa-arrow-left"></i> Quay lại
													</a>
												</div>
								</div>
							</div>
					</div>

					<%@ include file="/views/common/footer.jsp" %>
			</body>

			</html>