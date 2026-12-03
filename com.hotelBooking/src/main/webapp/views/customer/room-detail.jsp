<%@ page contentType="text/html;charset=UTF-8" language="java" %>
	<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
		<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
			<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
				<!DOCTYPE html>
				<html lang="vi">

				<head>
					<%@ include file="/views/common/head.jsp" %>
						<title>
							<c:out value="${roomType.name}" /> –
							<c:out value="${roomType.hotelName}" /> – HotelBook
						</title>
						<meta name="description"
							content="Chi tiết phòng ${roomType.name} tại ${roomType.hotelName}. Xem tiện nghi, ảnh và đặt ngay.">
						<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/room-detail.css">
						<%@ include file="/views/customer/customer-style.jspf" %>
				</head>

				<body>
					<jsp:include page="/views/common/navbar.jsp" />

					<%-- ═══ BREADCRUMB ═══ --%>
						<div class="hd-breadcrumb">
							<div class="hd-breadcrumb__inner">
								<a href="${pageContext.request.contextPath}/hotels"><i class="fa-solid fa-house"></i>
									Khách sạn</a>
								<span class="hd-breadcrumb__sep"><i class="fa-solid fa-chevron-right"></i></span>
								<a href="${pageContext.request.contextPath}/hotels/detail?id=${roomType.hotelId}">
									<c:out value="${roomType.hotelName}" />
								</a>
								<span class="hd-breadcrumb__sep"><i class="fa-solid fa-chevron-right"></i></span>
								<span class="hd-breadcrumb__current">
									<c:out value="${roomType.name}" />
								</span>
							</div>
						</div>

						<%-- ═══ MAIN PAGE ═══ --%>
							<div class="rd-page" id="roomDetailPage">
								<div class="rd-page__inner">

									<%-- ── LEFT: Main Content ── --%>
										<div class="rd-main" id="rdMain">

											<%-- ── ROOM HEADER ── --%>
												<div class="rd-header" id="rdHeader">
													<h1 class="rd-header__name" id="roomName">
														<c:out value="${roomType.name}" default="Loại phòng" />
													</h1>
													<div class="rd-header__meta" id="roomMeta">
														<c:if test="${not empty roomType.bedType}">
															<span class="rd-meta-chip"><i class="fa-solid fa-bed"></i>
																<c:out value="${roomType.bedType}" />
															</span>
														</c:if>
														<c:if test="${roomType.areaSqm > 0}">
															<span class="rd-meta-chip"><i
																	class="fa-solid fa-vector-square"></i>
																<c:out value="${roomType.areaSqm}" /> m²
															</span>
														</c:if>
														<c:if test="${roomType.maxGuests > 0}">
															<span class="rd-meta-chip"><i
																	class="fa-solid fa-user-group"></i> Tối đa
																<c:out value="${roomType.maxGuests}" /> khách
															</span>
														</c:if>
														<c:choose>
															<c:when test="${roomType.availableRooms > 0}">
																<span class="rd-meta-chip rd-meta-chip--avail"><i
																		class="fa-solid fa-door-open"></i> Còn
																	<c:out value="${roomType.availableRooms}" /> phòng
																</span>
															</c:when>
															<c:otherwise>
																<span class="rd-meta-chip rd-meta-chip--full"><i
																		class="fa-solid fa-ban"></i> Hết phòng</span>
															</c:otherwise>
														</c:choose>
													</div>
												</div>

												<%-- ── GALLERY ── --%>
													<div class="rd-gallery" id="rdGallery">
														<c:choose>
															<c:when test="${not empty roomImages}">
																<div class="rd-gallery__main" id="rdGalleryMain">
																	<img src="${pageContext.request.contextPath}${roomImages[0]['imageUrl']}"
																		alt="<c:out value='${roomType.name}'/>"
																		class="rd-gallery__main-img" id="rdMainImg"
																		onerror="this.onerror=null;this.src='${pageContext.request.contextPath}/static/images/no-image.svg'">
																	<div class="rd-gallery__count">
																		<i class="fa-solid fa-images"></i>
																		${fn:length(roomImages)} ảnh
																	</div>
																</div>
																<c:if test="${fn:length(roomImages) > 1}">
																	<div class="rd-gallery__thumbs"
																		id="rdGalleryThumbs">
																		<c:forEach var="img" items="${roomImages}"
																			varStatus="st">
																			<div class="rd-gallery__thumb ${st.index == 0 ? 'rd-gallery__thumb--active' : ''}"
																				id="thumb${st.index}"
																				onclick="selectThumb(this, '${pageContext.request.contextPath}${img['imageUrl']}')">
																				<img src="${pageContext.request.contextPath}${img['imageUrl']}"
																					alt="Ảnh ${st.index + 1}"
																					loading="lazy"
																					onerror="this.closest('.rd-gallery__thumb').style.display='none'">
																			</div>
																		</c:forEach>
																	</div>
																</c:if>
															</c:when>
															<c:when test="${not empty roomType.primaryImage}">
																<div class="rd-gallery__main" id="rdGalleryMain">
																	<img src="${pageContext.request.contextPath}${roomType.primaryImage}"
																		alt="<c:out value='${roomType.name}'/>"
																		class="rd-gallery__main-img" id="rdMainImg"
																		onerror="this.onerror=null;this.src='${pageContext.request.contextPath}/static/images/no-image.svg'">
																</div>
															</c:when>
															<c:otherwise>
																<div class="rd-gallery__placeholder"
																	id="rdGalleryPlaceholder">
																	<i class="fa-solid fa-bed"></i>
																	<span>Chưa có ảnh phòng</span>
																</div>
															</c:otherwise>
														</c:choose>
													</div>


													<%-- ── DESCRIPTION ── --%>
														<c:if test="${not empty roomType.description}">
															<div class="rd-section" id="rdDesc">
																<h2 class="rd-section__title"><i
																		class="fa-solid fa-circle-info"></i> Mô tả phòng
																</h2>
																<p class="rd-desc-text">
																	<c:out value="${roomType.description}" />
																</p>
															</div>
														</c:if>

														<%-- ── AMENITIES (lấy từ database vật tư) ── --%>
															<div class="rd-section" id="rdAmenities">
																<h2 class="rd-section__title"><i
																		class="fa-solid fa-star"></i> Tiện nghi phòng
																</h2>
																<div class="rd-amenities-grid" id="amenitiesGrid">
																	<c:choose>
																		<c:when test="${not empty roomSupplies}">
																			<%-- Hiển thị từ dữ liệu vật tư database
																				--%>
																				<c:forEach var="sp"
																					items="${roomSupplies}">
																					<div class="rd-amenity">
																						<c:choose>
																							<c:when
																								test="${sp.categoryStr == 'ELECTRONICS'}">
																								<i
																									class="fa-solid fa-plug"></i>
																							</c:when>
																							<c:when
																								test="${sp.categoryStr == 'FURNITURE'}">
																								<i
																									class="fa-solid fa-couch"></i>
																							</c:when>
																							<c:when
																								test="${sp.categoryStr == 'FOOD'}">
																								<i
																									class="fa-solid fa-utensils"></i>
																							</c:when>
																							<c:when
																								test="${sp.categoryStr == 'LINEN'}">
																								<i
																									class="fa-solid fa-shirt"></i>
																							</c:when>
																							<c:otherwise><i
																									class="fa-solid fa-box"></i>
																							</c:otherwise>
																						</c:choose>
																						<span>
																							<c:out value="${sp.name}" />
																						</span>
																					</div>
																				</c:forEach>
																		</c:when>
																		<c:otherwise>
																			<%-- Fallback: tiện nghi mặc định --%>
																				<div class="rd-amenity"><i
																						class="fa-solid fa-wifi"></i><span>Wi-Fi
																						miễn phí</span></div>
																				<div class="rd-amenity"><i
																						class="fa-solid fa-snowflake"></i><span>Điều
																						hòa</span></div>
																				<div class="rd-amenity"><i
																						class="fa-solid fa-tv"></i><span>TV
																						màn hình phẳng</span></div>
																				<div class="rd-amenity"><i
																						class="fa-solid fa-mug-hot"></i><span>Ấm
																						đun nước</span></div>
																				<div class="rd-amenity"><i
																						class="fa-solid fa-shower"></i><span>Phòng
																						tắm riêng</span></div>
																				<div class="rd-amenity"><i
																						class="fa-solid fa-shirt"></i><span>Tủ
																						quần áo</span></div>
																				<div class="rd-amenity"><i
																						class="fa-solid fa-phone"></i><span>Điện
																						thoại</span></div>
																				<div class="rd-amenity"><i
																						class="fa-solid fa-lock"></i><span>Két
																						sắt</span></div>
																		</c:otherwise>
																	</c:choose>
																</div>
															</div>

															<%-- ── DATE SELECTOR ── --%>
																<div class="rd-section rd-date-section"
																	id="rdDateSection">
																	<h2 class="rd-section__title"><i
																			class="fa-solid fa-calendar-days"></i> Chọn
																		ngày lưu trú</h2>
																	<form method="get"
																		action="${pageContext.request.contextPath}/customer/room/detail"
																		class="rd-date-form" id="rdDateForm">
																		<input type="hidden" name="id"
																			value="${roomType.id}">
																		<div class="rd-date-grid">
																			<div class="rd-date-field">
																				<label for="rdCheckIn"><i
																						class="fa-solid fa-calendar-plus"></i>
																					Nhận phòng</label>
																				<input type="date" name="checkIn"
																					id="rdCheckIn" value="${checkIn}"
																					required>
																			</div>
																			<div class="rd-date-field">
																				<label for="rdCheckOut"><i
																						class="fa-solid fa-calendar-minus"></i>
																					Trả phòng</label>
																				<input type="date" name="checkOut"
																					id="rdCheckOut" value="${checkOut}"
																					required>
																			</div>
																			<div class="rd-date-field">
																				<label for="rdNumRooms"><i
																						class="fa-solid fa-door-closed"></i>
																					Số phòng</label>
																				<input type="number" name="numRooms"
																					id="rdNumRooms" min="1"
																					max="${roomType.availableRooms}"
																					value="${numRooms > 0 ? numRooms : 1}">
																			</div>
																			<div class="rd-date-action">
																				<button type="submit"
																					class="rd-date-btn"
																					id="btnCheckAvail">
																					<i
																						class="fa-solid fa-magnifying-glass"></i>
																					Kiểm tra
																				</button>
																			</div>
																		</div>
																	</form>
																	<c:if test="${nights > 0}">
																		<div class="rd-nights-info" id="rdNightsInfo">
																			<i class="fa-solid fa-moon"></i>
																			Thời gian lưu trú: <strong>
																				<c:out value="${nights}" /> đêm
																			</strong>
																			(
																			<c:out value="${checkIn}" /> →
																			<c:out value="${checkOut}" />)
																		</div>
																	</c:if>
																</div>

																<%-- ── REVIEWS ── --%>
																	<div class="rd-section" id="rdReviews">
																		<h2 class="rd-section__title"><i
																				class="fa-solid fa-comments"></i> Đánh
																			giá khách hàng</h2>
																		<c:choose>
																			<c:when test="${not empty reviews}">
																				<div class="rd-reviews-list"
																					id="reviewsList">
																					<c:forEach var="rv"
																						items="${reviews}"
																						varStatus="st" end="4">
																						<div class="rd-review-item"
																							id="review${rv.id}">
																							<div
																								class="rd-review-header">
																								<div
																									class="rd-review-avatar">
																									<c:choose>
																										<c:when
																											test="${not empty rv.customerName}">
																											${fn:substring(rv.customerName,
																											0, 1)}
																										</c:when>
																										<c:otherwise>K
																										</c:otherwise>
																									</c:choose>
																								</div>
																								<div
																									class="rd-review-meta">
																									<div
																										class="rd-review-name">
																										<c:out
																											value="${rv.customerName}"
																											default="Khách ẩn danh" />
																									</div>
																									<div
																										class="rd-review-stars">
																										<c:forEach
																											begin="1"
																											end="${rv.rating}">
																											<i class="fa-solid fa-star"
																												style="color:#f59e0b;font-size:.8rem;"></i>
																										</c:forEach>
																										<c:forEach
																											begin="${rv.rating + 1}"
																											end="5"><i
																												class="fa-regular fa-star"
																												style="color:#d1d5db;font-size:.8rem;"></i>
																										</c:forEach>
																										<span
																											style="font-size:.75rem;color:#6b7280;margin-left:4px;">${rv.rating}/5</span>
																									</div>
																								</div>
																								<div
																									class="rd-review-date">
																									<c:out
																										value="${fn:substring(rv.createdAt, 0, 10)}" />
																								</div>
																							</div>
																							<c:if
																								test="${not empty rv.comment}">
																								<p
																									class="rd-review-comment">
																									<c:out
																										value="${rv.comment}" />
																								</p>
																							</c:if>
																							<c:if
																								test="${not empty rv.ownerReply}">
																								<div
																									class="rd-review-reply">
																									<i
																										class="fa-solid fa-reply"></i>
																									<strong>Phản hồi từ
																										khách
																										sạn:</strong>
																									<span>
																										<c:out
																											value="${rv.ownerReply}" />
																									</span>
																								</div>
																							</c:if>
																						</div>
																					</c:forEach>
																				</div>
																			</c:when>
																			<c:otherwise>
																				<div class="rd-no-reviews"
																					id="rdNoReviews">
																					<i
																						class="fa-regular fa-comment-dots"></i>
																					<p>Chưa có đánh giá nào. Hãy là
																						người đầu tiên!</p>
																				</div>
																			</c:otherwise>
																		</c:choose>
																	</div>

										</div><%-- /rd-main --%>

											<%-- ── RIGHT: Booking Sidebar ── --%>
												<aside class="rd-sidebar" id="rdSidebar">
													<div class="rd-sidebar-card" id="rdSidebarCard">

														<%-- Price --%>
															<div class="rd-sidebar-price" id="rdSidebarPrice">
																<c:if test="${not empty roomType.displayPrice}">
																	<div class="rd-price-from">Giá từ</div>
																	<div class="rd-price-val">
																		<fmt:formatNumber
																			value="${roomType.displayPrice}"
																			type="number" groupingUsed="true" />
																		<span class="rd-price-unit">đ / đêm</span>
																	</div>
																	<c:if test="${nights > 0}">
																		<div class="rd-price-total">
																			Tổng
																			<c:out value="${nights}" /> đêm ×
																			<c:out
																				value="${numRooms > 0 ? numRooms : 1}" />
																			phòng:
																			<strong>
																				<fmt:formatNumber
																					value="${roomType.displayPrice * nights * (numRooms > 0 ? numRooms : 1)}"
																					type="number" groupingUsed="true" />
																				đ
																			</strong>
																		</div>
																	</c:if>
																</c:if>
															</div>

															<%-- Dates summary --%>
																<c:if test="${nights > 0}">
																	<div class="rd-sidebar-dates" id="rdSidebarDates">
																		<div class="rd-sidebar-date-row">
																			<div class="rd-sidebar-date-box">
																				<div class="rd-sidebar-date-label"><i
																						class="fa-solid fa-plane-arrival"></i>
																					Nhận phòng</div>
																				<div class="rd-sidebar-date-val">
																					<c:out value="${checkIn}"
																						default="—" />
																				</div>
																			</div>
																			<div class="rd-sidebar-date-arrow"><i
																					class="fa-solid fa-arrow-right-long"></i>
																				<span>
																					<c:out value="${nights}" />đ
																				</span>
																			</div>
																			<div class="rd-sidebar-date-box">
																				<div class="rd-sidebar-date-label"><i
																						class="fa-solid fa-plane-departure"></i>
																					Trả phòng</div>
																				<div class="rd-sidebar-date-val">
																					<c:out value="${checkOut}"
																						default="—" />
																				</div>
																			</div>
																		</div>
																	</div>
																</c:if>

																<%-- CTA --%>
																	<div class="rd-sidebar-cta" id="rdSidebarCTA">
																		<c:choose>
																			<c:when
																				test="${roomType.availableRooms <= 0}">
																				<button
																					class="rd-cta-btn rd-cta-btn--full"
																					disabled>
																					<i class="fa-solid fa-ban"></i> Hết
																					phòng
																				</button>
																			</c:when>
																			<c:when
																				test="${not empty sessionScope.loggedUser}">
																				<c:choose>
																					<c:when test="${nights > 0}">
																						<a href="${pageContext.request.contextPath}/customer/booking/new?roomTypeId=${roomType.id}&amp;checkIn=${checkIn}&amp;checkOut=${checkOut}&amp;numRooms=${numRooms > 0 ? numRooms : 1}"
																							class="rd-cta-btn rd-cta-btn--book"
																							id="btnBookNow">
																							<i
																								class="fa-solid fa-circle-check"></i>
																							Đặt ngay
																						</a>
																					</c:when>
																					<c:otherwise>
																						<button
																							class="rd-cta-btn rd-cta-btn--date"
																							onclick="document.getElementById('rdCheckIn').focus()">
																							<i
																								class="fa-solid fa-calendar-days"></i>
																							Chọn ngày để đặt
																						</button>
																					</c:otherwise>
																				</c:choose>
																			</c:when>
																			<c:otherwise>
																				<a href="${pageContext.request.contextPath}/auth/login?redirect=/customer/room/detail?id=${roomType.id}"
																					class="rd-cta-btn rd-cta-btn--login"
																					id="btnLogin">
																					<i
																						class="fa-solid fa-right-to-bracket"></i>
																					Đăng nhập để đặt
																				</a>
																			</c:otherwise>
																		</c:choose>
																	</div>

																	<%-- Trust badges --%>
																		<div class="rd-trust-badges" id="rdTrustBadges">
																			<div class="rd-trust-item"><i
																					class="fa-solid fa-shield-halved"></i><span>Thanh
																					toán bảo mật</span></div>
																			<div class="rd-trust-item"><i
																					class="fa-solid fa-headset"></i><span>Hỗ
																					trợ 24/7</span></div>
																			<div class="rd-trust-item"><i
																					class="fa-solid fa-rotate-left"></i><span>Hủy
																					linh hoạt</span></div>
																		</div>

																		<%-- Room quick specs --%>
																			<div class="rd-sidebar-specs"
																				id="rdSidebarSpecs">
																				<div class="rd-sidebar-specs__title">
																					Thông số phòng</div>
																				<c:if
																					test="${not empty roomType.bedType}">
																					<div class="rd-spec-row"><i
																							class="fa-solid fa-bed"></i><span>Loại
																							giường: <strong>
																								<c:out
																									value="${roomType.bedType}" />
																							</strong></span></div>
																				</c:if>
																				<c:if test="${roomType.areaSqm > 0}">
																					<div class="rd-spec-row"><i
																							class="fa-solid fa-vector-square"></i><span>Diện
																							tích: <strong>
																								<c:out
																									value="${roomType.areaSqm}" />
																								m²
																							</strong></span></div>
																				</c:if>
																				<c:if test="${roomType.maxGuests > 0}">
																					<div class="rd-spec-row"><i
																							class="fa-solid fa-user-group"></i><span>Tối
																							đa: <strong>
																								<c:out
																									value="${roomType.maxGuests}" />
																								khách
																							</strong></span></div>
																				</c:if>
																				<div class="rd-spec-row">
																					<i
																						class="fa-solid fa-door-open"></i>
																					<span>Còn: <strong>
																							<c:out
																								value="${roomType.availableRooms}" />
																							phòng
																						</strong></span>
																				</div>
																			</div>
													</div>
												</aside>

								</div>
							</div>

							<jsp:include page="/views/common/footer.jsp" />

							<script>
								(function () {
									// Gallery thumbnail click
									function selectThumb(el, imgSrc) {
										document.getElementById('rdMainImg').src = imgSrc;
										document.querySelectorAll('.rd-gallery__thumb').forEach(t => t.classList.remove('rd-gallery__thumb--active'));
										el.classList.add('rd-gallery__thumb--active');
									}
									window.selectThumb = selectThumb;

									// Date validation
									var today = new Date().toISOString().split('T')[0];
									['rdCheckIn', 'rdCheckOut'].forEach(function (id) {
										var el = document.getElementById(id);
										if (el) el.min = today;
									});

									var form = document.getElementById('rdDateForm');
									if (form) {
										form.addEventListener('submit', function (e) {
											var ci = document.getElementById('rdCheckIn');
											var co = document.getElementById('rdCheckOut');
											if (ci && co && ci.value && co.value && ci.value >= co.value) {
												alert('Ngày trả phòng phải sau ngày nhận phòng!');
												co.focus();
												e.preventDefault();
											}
										});
									}

									// Animate items
									document.querySelectorAll('.rd-amenity, .rd-review-item').forEach(function (el, i) {
										el.style.animationDelay = (i * 0.05) + 's';
										el.classList.add('rd-anim-in');
									});
								})();
							</script>
				</body>

				</html>