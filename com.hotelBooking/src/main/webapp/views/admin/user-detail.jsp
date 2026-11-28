<%@ page contentType="text/html;charset=UTF-8" language="java" %>
	<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
		<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
			<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
				<!DOCTYPE html>
				<html lang="vi">

				<head>
					<%@ include file="/views/common/head.jsp" %>
						<title>Chi tiết người dùng – Admin</title>
						<style>
							.ud-page {
								padding: 2rem 1rem 4rem
							}

							.ud-inner {
								max-width: 960px;
								margin: 0 auto
							}

							.ud-back {
								font-size: .85rem;
								color: #7c3aed;
								text-decoration: none;
								font-weight: 700;
								display: inline-flex;
								align-items: center;
								gap: .4rem;
								margin-bottom: 1.25rem
							}

							.ud-hero {
								background: #fff;
								border-radius: 14px;
								border: 1px solid #e5e7eb;
								padding: 1.5rem;
								display: flex;
								gap: 1.25rem;
								align-items: center;
								flex-wrap: wrap;
								margin-bottom: 1.5rem;
								box-shadow: 0 1px 6px rgba(0, 0, 0, .04)
							}

							.ud-avatar {
								width: 64px;
								height: 64px;
								border-radius: 50%;
								background: linear-gradient(135deg, #7c3aed, #a855f7);
								display: flex;
								align-items: center;
								justify-content: center;
								font-size: 1.75rem;
								font-weight: 800;
								color: #fff;
								flex-shrink: 0
							}

							.ud-name {
								font-size: 1.2rem;
								font-weight: 800;
								color: #1f2937;
								margin: 0
							}

							.ud-email {
								color: #6b7280;
								font-size: .85rem;
								margin: .2rem 0
							}

							.ud-badges {
								display: flex;
								gap: .5rem;
								flex-wrap: wrap;
								margin-top: .4rem
							}

							.ud-badge {
								padding: .2rem .65rem;
								border-radius: 20px;
								font-size: .72rem;
								font-weight: 700
							}

							.ud-badge--CUSTOMER {
								background: #dbeafe;
								color: #2563eb
							}

							.ud-badge--HOTEL_OWNER {
								background: #dcfce7;
								color: #16a34a
							}

							.ud-badge--ADMIN {
								background: #ede9fe;
								color: #7c3aed
							}

							.ud-badge--ACTIVE {
								background: #dcfce7;
								color: #16a34a
							}

							.ud-badge--INACTIVE {
								background: #fef9c3;
								color: #b45309
							}

							.ud-badge--BANNED {
								background: #fee2e2;
								color: #dc2626
							}

							.ud-actions {
								margin-left: auto;
								display: flex;
								gap: .5rem;
								flex-wrap: wrap
							}

							.ud-btn {
								padding: .45rem 1rem;
								border-radius: 8px;
								font-size: .82rem;
								font-weight: 700;
								border: none;
								cursor: pointer
							}

							.ud-btn--danger {
								background: #fee2e2;
								color: #dc2626
							}

							.ud-btn--warn {
								background: #fef9c3;
								color: #b45309
							}

							.ud-btn--ok {
								background: #dcfce7;
								color: #16a34a
							}

							.ud-card {
								background: #fff;
								border-radius: 14px;
								border: 1px solid #e5e7eb;
								box-shadow: 0 1px 6px rgba(0, 0, 0, .04);
								overflow: hidden;
								margin-bottom: 1.25rem
							}

							.ud-card-hdr {
								display: flex;
								align-items: center;
								justify-content: space-between;
								padding: .9rem 1.25rem;
								border-bottom: 1px solid #f3f4f6;
								font-weight: 700;
								font-size: .9rem;
								color: #1f2937
							}

							.ud-card-hdr i {
								color: #7c3aed;
								margin-right: .4rem
							}

							.ud-table {
								width: 100%;
								border-collapse: collapse;
								font-size: .83rem
							}

							.ud-table th {
								padding: .6rem 1rem;
								text-align: left;
								font-size: .72rem;
								font-weight: 700;
								color: #6b7280;
								text-transform: uppercase;
								border-bottom: 2px solid #f3f4f6;
								background: #fafafa
							}

							.ud-table td {
								padding: .7rem 1rem;
								border-bottom: 1px solid #f9fafb;
								vertical-align: middle
							}

							.ud-table tr:hover td {
								background: #f8fafc
							}

							.ud-bk-badge {
								display: inline-block;
								padding: .15rem .55rem;
								border-radius: 20px;
								font-size: .7rem;
								font-weight: 700
							}

							.ud-bk-badge--PENDING {
								background: #fef9c3;
								color: #b45309
							}

							.ud-bk-badge--CONFIRMED {
								background: #dbeafe;
								color: #2563eb
							}

							.ud-bk-badge--COMPLETED {
								background: #ede9fe;
								color: #7c3aed
							}

							.ud-bk-badge--CANCELLED {
								background: #f3f4f6;
								color: #6b7280
							}

							.ud-bk-badge--REJECTED {
								background: #fee2e2;
								color: #dc2626
							}

							.ud-bk-badge--CHECKED_IN {
								background: #dcfce7;
								color: #16a34a
							}

							.ud-star {
								color: #f59e0b
							}

							.ud-info-grid {
								display: grid;
								grid-template-columns: 1fr 1fr;
								gap: 1rem;
								padding: 1.25rem
							}

							.ud-info-item label {
								font-size: .72rem;
								font-weight: 700;
								color: #9ca3af;
								text-transform: uppercase;
								display: block
							}

							.ud-info-item span {
								font-size: .9rem;
								color: #1f2937;
								font-weight: 600
							}

							@media(max-width:600px) {
								.ud-info-grid {
									grid-template-columns: 1fr
								}
							}
						</style>
				</head>

				<body>
					<%@ include file="/views/common/navbar-admin.jsp" %>
						<div class="ud-page" id="userDetailPage">
							<div class="ud-inner">

								<a href="${pageContext.request.contextPath}/admin/users" class="ud-back"
									id="backToUsers">
									<i class="fa-solid fa-arrow-left"></i> Danh sách người dùng
								</a>

								<%-- User Hero --%>
									<div class="ud-hero" id="userHero">
										<div class="ud-avatar" id="udAvatar">
											<c:choose>
												<c:when test="${not empty profileUser.fullName}">
													${fn:substring(profileUser.fullName, 0, 1)}</c:when>
												<c:otherwise>?</c:otherwise>
											</c:choose>
										</div>
										<div>
											<p class="ud-name">
												<c:out value="${profileUser.fullName}" />
											</p>
											<p class="ud-email"><i class="fa-solid fa-envelope"
													style="font-size:.75rem;"></i>
												<c:out value="${profileUser.email}" />
											</p>
											<c:if test="${not empty profileUser.phone}">
												<p class="ud-email"><i class="fa-solid fa-phone"
														style="font-size:.75rem;"></i>
													<c:out value="${profileUser.phone}" />
												</p>
											</c:if>
											<div class="ud-badges">
												<span
													class="ud-badge ud-badge--${profileUser.role}">${profileUser.role}</span>
												<span
													class="ud-badge ud-badge--${profileUser.status}">${profileUser.status}</span>
											</div>
										</div>
										<div class="ud-actions" id="udActions">
											<c:choose>
												<c:when test="${profileUser.status == 'ACTIVE'}">
													<form method="post"
														action="${pageContext.request.contextPath}/admin/users/status">
														<input type="hidden" name="userId" value="${profileUser.id}">
														<input type="hidden" name="status" value="INACTIVE">
														<button type="submit" class="ud-btn ud-btn--warn"
															onclick="return confirm('Khóa tài khoản này?')"
															id="btnInactive">
															<i class="fa-solid fa-user-xmark"></i> Tạm khóa
														</button>
													</form>
													<form method="post"
														action="${pageContext.request.contextPath}/admin/users/status">
														<input type="hidden" name="userId" value="${profileUser.id}">
														<input type="hidden" name="status" value="BANNED">
														<button type="submit" class="ud-btn ud-btn--danger"
															onclick="return confirm('Cấm vĩnh viễn tài khoản này?')"
															id="btnBan">
															<i class="fa-solid fa-ban"></i> Cấm
														</button>
													</form>
												</c:when>
												<c:otherwise>
													<form method="post"
														action="${pageContext.request.contextPath}/admin/users/status">
														<input type="hidden" name="userId" value="${profileUser.id}">
														<input type="hidden" name="status" value="ACTIVE">
														<button type="submit" class="ud-btn ud-btn--ok"
															onclick="return confirm('Mở khóa tài khoản này?')"
															id="btnActivate">
															<i class="fa-solid fa-user-check"></i> Mở khóa
														</button>
													</form>
												</c:otherwise>
											</c:choose>
										</div>
									</div>

									<%-- Info grid --%>
										<div class="ud-card" id="cardUserInfo">
											<div class="ud-card-hdr"><span><i class="fa-solid fa-id-card"></i> Thông tin
													tài khoản</span></div>
											<div class="ud-info-grid" id="userInfoGrid">
												<div class="ud-info-item">
													<label>ID</label><span>#${profileUser.id}</span>
												</div>
												<div class="ud-info-item"><label>Xác thực Email</label>
													<span>${profileUser.emailVerified ? '✅ Đã xác thực' : '❌ Chưa xác
														thực'}</span>
												</div>
												<div class="ud-info-item"><label>Ngày đăng ký</label>
													<span>
														<c:if test="${not empty profileUser.createdAt}">
															${fn:substring(profileUser.createdAt, 0, 10)}</c:if>
													</span>
												</div>
												<div class="ud-info-item"><label>Cập nhật lần cuối</label>
													<span>
														<c:if test="${not empty profileUser.updatedAt}">
															${fn:substring(profileUser.updatedAt, 0, 10)}</c:if>
													</span>
												</div>
												<div class="ud-info-item"><label>Tổng đặt
														phòng</label><span>${totalBookings}</span></div>
												<div class="ud-info-item"><label>Số đánh
														giá</label><span>${fn:length(userReviews)}</span></div>
											</div>
										</div>

										<%-- Booking history --%>
											<div class="ud-card" id="cardUserBookings">
												<div class="ud-card-hdr">
													<span><i class="fa-solid fa-calendar-check"></i> Lịch sử đặt phòng
														(10 gần nhất)</span>
													<span style="font-weight:400;font-size:.78rem;color:#6b7280;">Tổng:
														${totalBookings}</span>
												</div>
												<c:choose>
													<c:when test="${empty userBookings}">
														<div style="text-align:center;padding:1.5rem;color:#9ca3af;">
															Chưa có đặt phòng nào.</div>
													</c:when>
													<c:otherwise>
														<div style="overflow-x:auto;">
															<table class="ud-table" id="userBkTable">
																<thead>
																	<tr>
																		<th>#</th>
																		<th>Khách sạn</th>
																		<th>Phòng</th>
																		<th>Check-in</th>
																		<th>Check-out</th>
																		<th>Tổng tiền</th>
																		<th>Trạng thái</th>
																	</tr>
																</thead>
																<tbody>
																	<c:forEach var="bk" items="${userBookings}">
																		<tr id="ubk${bk.id}">
																			<td style="color:#7c3aed;font-weight:700;">
																				#${bk.id}</td>
																			<td>
																				<c:out value="${bk.hotelName}" />
																			</td>
																			<td>
																				<c:out value="${bk.roomTypeName}" />
																			</td>
																			<td>${bk.checkIn}</td>
																			<td>${bk.checkOut}</td>
																			<td>
																				<fmt:formatNumber
																					value="${bk.totalPrice}"
																					type="number"
																					maxFractionDigits="0" />đ
																			</td>
																			<td><span
																					class="ud-bk-badge ud-bk-badge--${bk.status}">${bk.status}</span>
																			</td>
																		</tr>
																	</c:forEach>
																</tbody>
															</table>
														</div>
													</c:otherwise>
												</c:choose>
											</div>

											<%-- Reviews --%>
												<div class="ud-card" id="cardUserReviews">
													<div class="ud-card-hdr"><span><i class="fa-solid fa-star"></i> Đánh
															giá (10 gần nhất)</span></div>
													<c:choose>
														<c:when test="${empty userReviews}">
															<div
																style="text-align:center;padding:1.5rem;color:#9ca3af;">
																Chưa có đánh giá nào.</div>
														</c:when>
														<c:otherwise>
															<div style="overflow-x:auto;">
																<table class="ud-table" id="userRvTable">
																	<thead>
																		<tr>
																			<th>Khách sạn</th>
																			<th>Sao</th>
																			<th>Nội dung</th>
																			<th>Ngày</th>
																		</tr>
																	</thead>
																	<tbody>
																		<c:forEach var="rv" items="${userReviews}">
																			<tr id="urv${rv.id}">
																				<td>
																					<c:out value="${rv.hotelName}" />
																				</td>
																				<td>
																					<span class="ud-star">
																						<c:forEach begin="1"
																							end="${rv.rating}">★
																						</c:forEach>
																					</span>
																					<small
																						style="color:#6b7280;">(${rv.rating})</small>
																				</td>
																				<td
																					style="max-width:300px;color:#374151;">
																					<c:out
																						value="${fn:length(rv.comment) > 80 ? fn:substring(rv.comment,0,80).concat('...') : rv.comment}" />
																				</td>
																				<td
																					style="color:#9ca3af;font-size:.78rem;">
																					<c:if
																						test="${not empty rv.createdAt}">
																						${fn:substring(rv.createdAt, 0,
																						10)}</c:if>
																				</td>
																			</tr>
																		</c:forEach>
																	</tbody>
																</table>
															</div>
														</c:otherwise>
													</c:choose>
												</div>

							</div>
						</div>
						<%@ include file="/views/common/footer.jsp" %>
				</body>

				</html>