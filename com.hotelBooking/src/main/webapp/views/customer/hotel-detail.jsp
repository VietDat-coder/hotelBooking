<%@ page contentType="text/html;charset=UTF-8" language="java" %>
	<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
		<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
			<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
				<!DOCTYPE html>
				<html lang="vi">

				<head>
					<%@ include file="/views/common/head.jsp" %>
						<title>
							<c:out value="${hotel.name}" /> – HotelBook
						</title>
						<meta name="description"
							content="Đặt phòng tại ${hotel.name} – ${hotel.areaName}. Xem phòng trống, giá tốt nhất và đặt ngay hôm nay.">
						<meta name="ctx" content="${pageContext.request.contextPath}">
						<%@ include file="/views/customer/customer-style.jspf" %>
				</head>

				<body>

					<%-- ═══════════ NAVBAR ═══════════ --%>
						<jsp:include page="/views/common/navbar.jsp" />

						<%-- ═══════════ OWNER PREVIEW BANNER ═══════════ --%>
							<c:if test="${param.previewMode == 'owner'}">
								<div id="ownerPreviewBanner"
									style="position: sticky; top: 0; z-index: 9999; background: linear-gradient(90deg, #7c3aed 0%, #a855f7 100%); color: #fff; display: flex; align-items: center; justify-content: space-between; padding: .6rem 1.5rem; font-size: .88rem; font-weight: 600; box-shadow: 0 2px 12px rgba(124, 58, 237, .35); gap: 1rem; flex-wrap: wrap;">
									<span style="display: flex; align-items: center; gap: .55rem;">
										<i class="fa-solid fa-eye" style="font-size: 1rem;"></i> <span>Chế
											độ xem trước – Bạn đang xem trang khách sạn theo góc nhìn khách
											hàng</span>
									</span> <a href="javascript:window.close();" id="btnBackToOwner"
										style="display: inline-flex; align-items: center; gap: .4rem; background: rgba(255, 255, 255, .18); color: #fff; border: 1px solid rgba(255, 255, 255, .45); padding: .35rem .9rem; border-radius: 7px; font-size: .82rem; font-weight: 700; text-decoration: none; transition: background .15s; white-space: nowrap;"
										onmouseover="this.style.background='rgba(255,255,255,.28)'"
										onmouseout="this.style.background='rgba(255,255,255,.18)'"> <i
											class="fa-solid fa-arrow-left"></i> Quay lại Owner Portal
									</a>
								</div>
							</c:if>

							<%-- ═══════════ BREADCRUMB ═══════════ --%>
								<div class="hd-breadcrumb" id="hdBreadcrumb">
									<div class="hd-breadcrumb__inner">
										<a href="${pageContext.request.contextPath}/hotels" id="bcHome">
											<i class="fa-solid fa-house"></i> Khách sạn
										</a> <span class="hd-breadcrumb__sep"><i
												class="fa-solid fa-chevron-right"></i></span> <span
											class="hd-breadcrumb__current">
											<c:out value="${hotel.name}" default="Chi tiết khách sạn" />
										</span>
									</div>
								</div>

								<%-- ═══════════ MAIN LAYOUT ═══════════ --%>
									<div class="hd-page" id="hotelDetailPage">
										<div class="hd-page__inner">
											<c:catch var="mainError">
												<%-- ── LEFT: Main Content ── --%>
													<div class="hd-main" id="hdMain">
														<nav class="bk-detail-tabs" aria-label="Điều hướng chi tiết chỗ nghỉ">
															<a href="#hdHeader" class="bk-detail-tab bk-detail-tab--active">Tổng quan</a>
															<a href="#hotelAmenities" class="bk-detail-tab">Tiện nghi</a>
															<a href="#roomListSection" class="bk-detail-tab">Thông tin &amp; giá phòng</a>
															<a href="#reviewsSection" class="bk-detail-tab">Đánh giá của khách (<c:out value="${totalReviews}" />)</a>
														</nav>

														<%-- ── HOTEL HEADER ── --%>
															<div class="hd-header" id="hdHeader">
																<div class="hd-header__top">
																	<div class="hd-header__info">
																		<h1 class="hd-header__name" id="hotelName">
																			<c:out value="${hotel.name}"
																				default="Khách sạn" />
																		</h1>

																		<%-- Stars --%>
																			<div class="hd-header__stars"
																				id="hotelStars">
																				<c:if test="${hotel.starRating > 0}">
																					<c:forEach begin="1"
																						end="${hotel.starRating}">
																						<i
																							class="fa-solid fa-star hd-star"></i>
																					</c:forEach>
																				</c:if>
																			</div>

																			<%-- Review score --%>
																				<c:if test="${hotel.avgRating > 0}">
																					<div class="hd-header__review"
																						id="hotelReviewScore">
																						<span class="hd-score"
																							id="scoreBox">
																							<c:out
																								value="${hotel.avgRating}" />
																						</span>
																						<div class="hd-score-detail">
																							<c:choose>
																								<c:when
																									test="${hotel.avgRating >= 4.5}">
																									<strong
																										class="hd-verdict hd-verdict--great">Xuất
																										sắc</strong>
																								</c:when>
																								<c:when
																									test="${hotel.avgRating >= 4.0}">
																									<strong
																										class="hd-verdict hd-verdict--good">Rất
																										tốt</strong>
																								</c:when>
																								<c:when
																									test="${hotel.avgRating >= 3.0}">
																									<strong
																										class="hd-verdict hd-verdict--ok">Tốt</strong>
																								</c:when>
																								<c:otherwise>
																									<strong
																										class="hd-verdict">Bình
																										thường</strong>
																								</c:otherwise>
																							</c:choose>
																							<c:if
																								test="${hotel.reviewCount > 0}">
																								<span
																									class="hd-review-count"
																									id="reviewCount">
																									<c:out
																										value="${hotel.reviewCount}" />
																									đánh giá
																								</span>
																							</c:if>
																						</div>
																					</div>
																				</c:if>
																	</div>

																	<%-- Quick meta chips --%>
																		<div class="hd-header__chips" id="hotelChips">
																			<c:if test="${hotel.autoAccept}">
																				<span class="hd-chip hd-chip--instant"
																					id="chipInstant">
																					<i class="fa-solid fa-bolt"></i> Xác
																					nhận ngay
																				</span>
																			</c:if>
																			<c:if test="${not empty hotel.checkInTime}">
																				<span class="hd-chip" id="chipCheckin">
																					<i
																						class="fa-solid fa-right-to-bracket"></i>
																					Check-in:
																					<c:out
																						value="${hotel.checkInTime}" />
																				</span>
																			</c:if>
																			<c:if
																				test="${not empty hotel.checkOutTime}">
																				<span class="hd-chip" id="chipCheckout">
																					<i
																						class="fa-solid fa-right-from-bracket"></i>
																					Check-out:
																					<c:out
																						value="${hotel.checkOutTime}" />
																				</span>
																			</c:if>
																		</div>
																</div>

																<%-- Location --%>
																	<p class="hd-header__location" id="hotelLocation">
																		<i class="fa-solid fa-location-dot"></i>
																		<c:if test="${not empty hotel.address}">
																			<c:out value="${hotel.address}" />
																		</c:if>
																		<c:if test="${not empty hotel.areaName}">
																			<c:if test="${not empty hotel.address}"> —
																			</c:if>
																			<c:out value="${hotel.areaName}" />
																		</c:if>
																	</p>
															</div>
															<%-- /hd-header --%>

																<%-- ── GALLERY ── --%>
																	<div class="hd-gallery" id="hotelGallery">
																		<c:choose>
																			<%-- Có ảnh thực từ DB --%>
																				<c:when test="${not empty hotelImages}">
																					<div class="hd-gallery__main"
																						id="galleryMain">
																						<c:choose>
																							<c:when test="${fn:startsWith(hotelImages[0].imageUrl, 'http')}">
																								<c:set var="mainImgSrc" value="${hotelImages[0].imageUrl}" />
																							</c:when>
																							<c:otherwise>
																								<c:set var="mainImgSrc" value="${pageContext.request.contextPath}${hotelImages[0].imageUrl}" />
																							</c:otherwise>
																						</c:choose>
																						<img src="${mainImgSrc}"
																							alt="<c:out value='${hotel.name}'/>"
																							class="hd-gallery__main-img"
																							id="galleryMainImg"
																							loading="eager"
																							onerror="this.onerror=null;this.src='${pageContext.request.contextPath}/static/images/no-image.svg'">
																						<div
																							class="hd-gallery__overlay">
																							<span
																								class="hd-gallery__label">
																								<i
																									class="fa-solid fa-images"></i>
																								${fn:length(hotelImages)}
																								ảnh
																							</span>
																						</div>
																					</div>
																					<%-- Thumbnails --%>
																						<c:if
																							test="${fn:length(hotelImages) > 1}">
																							<div class="hd-gallery__grid"
																								id="galleryGrid">
																								<c:forEach var="img"
																									items="${hotelImages}"
																									varStatus="st"
																									begin="1" end="3">
																									<c:choose>
																										<c:when test="${fn:startsWith(img.imageUrl, 'http')}">
																											<c:set var="thumbImgSrc" value="${img.imageUrl}" />
																										</c:when>
																										<c:otherwise>
																											<c:set var="thumbImgSrc" value="${pageContext.request.contextPath}${img.imageUrl}" />
																										</c:otherwise>
																									</c:choose>
																									<div class="hd-gallery__thumb"
																										id="galleryThumb${st.index}"
																										onclick="document.getElementById('galleryMainImg').src='${thumbImgSrc}'"
																										style="cursor: pointer;">
																										<img src="${thumbImgSrc}"
																											alt="Ảnh ${st.index + 1}"
																											loading="lazy"
																											onload="this.classList.add('loaded')"
																											onerror="this.closest('.hd-gallery__thumb').style.display='none'">
																										<div class="hd-gallery__thumb-overlay<c:if test="
																											${st.last &&
																											fn:length(hotelImages)>
																											4}">
																											hd-gallery__thumb-overlay--more
																						</c:if>">
																						<c:if
																							test="${st.last && fn:length(hotelImages) > 4}">
																							<span><i
																									class="fa-solid fa-images"></i>
																								+${fn:length(hotelImages)
																								- 4}</span>
																						</c:if>
																	</div>
													</div>
													</c:forEach>
										</div>
										</c:if>
										</c:when>
										<%-- Chỉ có primaryImage (chưa có trong bảng hotel_images) --%>
											<c:when test="${not empty hotel.primaryImage}">
												<c:choose>
													<c:when test="${fn:startsWith(hotel.primaryImage, 'http')}">
														<c:set var="primaryImgSrc" value="${hotel.primaryImage}" />
													</c:when>
													<c:otherwise>
														<c:set var="primaryImgSrc" value="${pageContext.request.contextPath}${hotel.primaryImage}" />
													</c:otherwise>
												</c:choose>
												<div class="hd-gallery__main" id="galleryMain">
													<img src="${primaryImgSrc}"
														alt="<c:out value='${hotel.name}'/>"
														class="hd-gallery__main-img" id="galleryMainImg" loading="eager"
														onerror="this.onerror=null;this.src='${pageContext.request.contextPath}/static/images/no-image.svg'">
													<div class="hd-gallery__overlay">
														<span class="hd-gallery__label"> <i
																class="fa-solid fa-images"></i> Ảnh khách sạn
														</span>
													</div>
												</div>
											</c:when>
											<%-- Chưa có ảnh --%>
												<c:otherwise>
													<div class="hd-gallery__placeholder" id="galleryPlaceholder">
														<i class="fa-solid fa-hotel"></i> <span>Chưa có ảnh</span>
													</div>
												</c:otherwise>
												</c:choose>
									</div>
									<%-- /gallery --%>


										<%-- ── DESCRIPTION ── --%>
											<c:if test="${not empty hotel.description}">
												<div class="hd-section" id="hotelDescSection">
													<h2 class="hd-section__title">
														<i class="fa-solid fa-circle-info"></i> Giới thiệu
													</h2>
													<p class="hd-desc" id="hotelDesc">
														<c:out value="${hotel.description}" />
													</p>
												</div>
											</c:if>

											<%-- Amenities from DB hotel_amenities --%>
												<div class="hd-section" id="hotelAmenities">
													<h2 class="hd-section__title">
														<i class="fa-solid fa-star"></i> Các tiện nghi được ưa chuộng nhất
													</h2>
													<div class="hd-amenities" id="amenitiesGrid">
														<c:choose>
															<c:when test="${not empty amenities}">
																<c:forEach var="amen" items="${amenities}">
																	<div class="hd-amenity">
																		<i class="fa-solid fa-circle-check" style="color: var(--bk-green);"></i>
																		<span><c:out value="${amen}" /></span>
																	</div>
																</c:forEach>
															</c:when>
															<c:otherwise>
																<div class="hd-amenity">
																	<i class="fa-solid fa-wifi" style="color: var(--bk-green);"></i>
																	<span>WiFi miễn phí</span>
																</div>
																<div class="hd-amenity">
																	<i class="fa-solid fa-concierge-bell" style="color: var(--bk-green);"></i>
																	<span>Lễ tân phục vụ chu đáo</span>
																</div>
															</c:otherwise>
														</c:choose>
													</div>
												</div>

												<%-- ── DATE PICKER BAR ── --%>
													<div class="hd-section hd-datebar" id="hdDateBar">
														<h2 class="hd-section__title">
															<i class="fa-solid fa-calendar-days"></i> Chọn ngày lưu trú
														</h2>
														<form method="get"
															action="${pageContext.request.contextPath}/hotels/detail"
															class="hd-datebar__form" id="datePickerForm">
															<input type="hidden" name="id" value="${hotel.id}">
															<div class="hd-datebar__grid">
																<div class="hd-datebar__field" id="fieldCheckin">
																	<label class="hd-datebar__label" for="checkInDate">
																		<i class="fa-solid fa-calendar-plus"></i> Nhận
																		phòng
																	</label> <input type="date" name="checkIn"
																		id="checkInDate" class="hd-datebar__input"
																		value="${checkIn}" required>
																</div>
																<div class="hd-datebar__field" id="fieldCheckout">
																	<label class="hd-datebar__label" for="checkOutDate">
																		<i class="fa-solid fa-calendar-minus"></i> Trả
																		phòng
																	</label> <input type="date" name="checkOut"
																		id="checkOutDate" class="hd-datebar__input"
																		value="${checkOut}" required>
																</div>
																<div class="hd-datebar__meta" id="nightsDisplay">
																	<c:if test="${nights > 0}">
																		<span class="hd-nights-badge" id="nightsBadge">
																			<i class="fa-solid fa-moon"></i>
																			<c:out value="${nights}" />
																			đêm
																		</span>
																	</c:if>
																</div>
																<div class="hd-datebar__action">
																	<button type="submit" class="hd-datebar__btn"
																		id="btnCheckAvail">
																		<i class="fa-solid fa-magnifying-glass"></i>
																		Kiểm tra phòng
																		trống
																	</button>
																</div>
															</div>
															<c:if test="${not empty checkIn}">
																<p class="hd-datebar__note" id="dateNote">
																	<i class="fa-solid fa-circle-check"
																		style="color: var(--success)"></i> Đang hiển thị
																	phòng từ <strong>
																		<c:out value="${checkIn}" />
																	</strong> đến <strong>
																		<c:out value="${checkOut}" />
																	</strong> (
																	<c:out value="${nights}" />
																	đêm)
																</p>
															</c:if>
														</form>
													</div>

													<%-- ── ROOM LIST ── --%>

														<div class="hd-section" id="roomListSection">
															<h2 class="hd-section__title">
																<i class="fa-solid fa-bed"></i> Chọn loại phòng
															</h2>

															<c:if test="${empty roomTypes}">
																<div class="hd-empty-rooms" id="emptyRooms">
																	<i class="fa-solid fa-bed-pulse"></i>
																	<h3>Không có phòng trống</h3>
																	<p>Vui lòng chọn ngày khác để xem phòng khả dụng.
																	</p>
																</div>
															</c:if>

															<c:if test="${not empty roomTypes}">
																<div class="hd-room-table-wrap" id="roomTableWrap">
																	<table class="hd-room-table" id="roomTable">
																		<thead>
																			<tr>
																				<th class="hd-rt__col-room">Loại phòng
																				</th>
																				<th class="hd-rt__col-price">Giá / đêm
																				</th>
																				<th class="hd-rt__col-qty">Số lượng</th>
																				<th class="hd-rt__col-act">Chọn</th>
																			</tr>
																		</thead>
																		<tbody>
																			<c:forEach var="room" items="${roomTypes}"
																				varStatus="rloop">
																				<tr class="hd-rt__row ${room.availableRooms <= 0 ? 'hd-rt__row--unavail' : ''}"
																					id="rtRow${room.id}"
																					data-room-id="${room.id}"
																					data-price="${room.displayPrice}"
																					data-avail="${room.availableRooms}">

																					<%-- Cột 1: Thông tin phòng --%>
																						<td class="hd-rt__cell-room">
																							<div
																								class="hd-rt__room-wrap">
																								<div class="hd-rt__thumb"
																									id="rtThumb${room.id}">
																									<c:choose>
																										<c:when
																											test="${not empty room.primaryImage}">
																											<c:choose>
																												<c:when test="${fn:startsWith(room.primaryImage, 'http')}">
																													<c:set var="roomImgSrc" value="${room.primaryImage}" />
																												</c:when>
																												<c:otherwise>
																													<c:set var="roomImgSrc" value="${pageContext.request.contextPath}${room.primaryImage}" />
																												</c:otherwise>
																											</c:choose>
																											<img src="${roomImgSrc}"
																												alt="<c:out value='${room.name}'/>"
																												loading="lazy"
																												onload="this.classList.add('loaded')"
																												onerror="this.onerror=null;this.src='${pageContext.request.contextPath}/static/images/no-image.svg'; this.classList.add('loaded')">
																										</c:when>
																										<c:otherwise>
																											<div
																												class="hd-rt__thumb-ph">
																												<i
																													class="fa-solid fa-bed"></i>
																											</div>
																										</c:otherwise>
																									</c:choose>
																								</div>
																								<div
																									class="hd-rt__room-info">
																									<div class="hd-rt__room-name"
																										id="rtName${room.id}">
																										<c:out
																											value="${room.name}"
																											default="Phòng" />
																									</div>
																									<div
																										class="hd-rt__specs">
																										<c:if
																											test="${not empty room.bedType}">
																											<span
																												class="hd-rt__spec"><i
																													class="fa-solid fa-bed"></i>
																												<c:out
																													value="${room.bedType}" />
																											</span>
																										</c:if>
																										<c:if
																											test="${room.areaSqm > 0}">
																											<span
																												class="hd-rt__spec"><i
																													class="fa-solid fa-vector-square"></i>
																												<c:out
																													value="${room.areaSqm}" />
																												m²
																											</span>
																										</c:if>
																										<c:if
																											test="${room.maxGuests > 0}">
																											<span
																												class="hd-rt__spec"><i
																													class="fa-solid fa-user-group"></i>
																												Tối đa
																												<c:out
																													value="${room.maxGuests}" />
																												khách
																											</span>
																										</c:if>
																										<span
																											class="hd-rt__spec ${room.availableRooms <= 0 ? 'hd-rt__spec--zero' : ''}">
																											<i
																												class="fa-solid fa-door-open"></i>
																											<c:choose>
																												<c:when
																													test="${room.availableRooms > 0}">
																													Còn
																													<c:out
																														value="${room.availableRooms}" />
																													phòng
																												</c:when>
																												<c:otherwise>
																													Hết
																													phòng
																												</c:otherwise>
																											</c:choose>
																										</span>
																									</div>
																									<div
																										class="hd-rt__amenities">
																										<span><i
																												class="fa-solid fa-wifi"></i>
																											Wi-Fi</span>
																										<span><i
																												class="fa-solid fa-snowflake"></i>
																											Điều
																											hòa</span>
																										<span><i
																												class="fa-solid fa-tv"></i>
																											TV</span>
																									</div>
																									<c:if
																										test="${not empty room.description}">
																										<div
																											class="hd-rt__desc">
																											<c:out
																												value="${room.description}" />
																										</div>
																									</c:if>
																									<a href="${pageContext.request.contextPath}/customer/room/detail?id=${room.id}<c:if test='${not empty checkIn}'>&amp;checkIn=${checkIn}&amp;checkOut=${checkOut}&amp;numRooms=1</c:if>"
																										class="hd-rt__detail-link"
																										id="rtDetail${room.id}">
																										<i
																											class="fa-solid fa-circle-info"></i>
																										Xem chi tiết
																										phòng
																									</a>
																								</div>
																							</div>
																						</td>

																						<%-- Cột 2: Giá --%>
																							<td class="hd-rt__cell-price"
																								id="rtPrice${room.id}">
																								<c:if
																									test="${not empty room.displayPrice}">
																									<div
																										class="hd-rt__price-val">
																										<fmt:formatNumber
																											value="${room.displayPrice}"
																											type="number"
																											groupingUsed="true" />
																										đ
																									</div>
																									<div
																										class="hd-rt__price-unit">
																										/ đêm</div>
																									<c:if
																										test="${nights > 0}">
																										<div
																											class="hd-rt__price-total">
																											Tổng
																											<strong>
																												<fmt:formatNumber
																													value="${room.displayPrice * nights}"
																													type="number"
																													groupingUsed="true" />
																												đ
																											</strong>
																										</div>
																									</c:if>
																								</c:if>
																							</td>

																							<%-- Cột 3: Số lượng --%>
																								<td
																									class="hd-rt__cell-qty">
																									<c:choose>
																										<c:when
																											test="${room.availableRooms > 0}">
																											<select
																												class="hd-rt__qty-select"
																												id="rtQty${room.id}"
																												data-room-id="${room.id}"
																												data-price="${room.displayPrice}"
																												data-name="<c:out value='${room.name}'/>"
																												data-nights="${nights}"
																												onchange="onQtyChange(this)">
																												<option
																													value="0">
																													0
																												</option>
																												<c:forEach
																													begin="1"
																													end="${room.availableRooms}"
																													var="n">
																													<option
																														value="${n}">
																														${n}
																													</option>
																												</c:forEach>
																											</select>
																										</c:when>
																										<c:otherwise>
																											<span
																												class="hd-rt__qty-na">&mdash;</span>
																										</c:otherwise>
																									</c:choose>
																								</td>

																								<%-- Cột 4: Chọn phòng
																									--%>
																									<td
																										class="hd-rt__cell-act">
																										<c:choose>
																											<c:when
																												test="${room.availableRooms <= 0}">
																												<button
																													class="hd-rt__btn hd-rt__btn--full"
																													disabled>
																													<i
																														class="fa-solid fa-ban"></i>
																													Hết
																													phòng
																												</button>
																											</c:when>
																											<c:when
																												test="${not empty sessionScope.loggedUser}">
																												<a href="javascript:void(0)"
																													onclick="handleTableRowBook('${room.id}', '${pageContext.request.contextPath}/customer/booking/new?roomTypeId=${room.id}&amp;checkIn=${checkIn}&amp;checkOut=${checkOut}')"
																													class="hd-rt__btn hd-rt__btn--book"
																													id="rtBtn${room.id}">
																													<i
																														class="fa-solid fa-circle-check"></i>
																													Đặt
																													ngay
																												</a>
																											</c:when>
																											<c:otherwise>
																												<c:set
																													var="bkPath"
																													value="/customer/booking/new?roomTypeId=${room.id}&checkIn=${checkIn}&checkOut=${checkOut}&numRooms=1" />
																												<a href="${pageContext.request.contextPath}/auth/login?redirect=${bkPath}"
																													class="hd-rt__btn hd-rt__btn--login"
																													id="rtBtn${room.id}">
																													<i
																														class="fa-solid fa-right-to-bracket"></i>
																													Đăng
																													nhập
																													để
																													đặt
																												</a>
																											</c:otherwise>
																										</c:choose>
																									</td>
																				</tr>
																			</c:forEach>
																		</tbody>
																	</table>
																</div>
															</c:if>
															<%-- /not empty roomTypes --%>
																<%-- /not empty roomTypes --%>

														</div>
														<%-- /room list section --%>

															<%-- ── ĐÁNH GIÁ TỪ KHÁCH HÀNG ── --%>
																<c:if test="${not empty reviews}">
																	<div class="hd-section hd-reviews"
																		id="reviewsSection">
																		<h2 class="hd-section__title">
																			<i class="fa-solid fa-star"></i> Đánh giá từ
																			khách hàng
																			<c:if test="${hotel.reviewCount > 0}">
																				<span
																					class="hd-review-total-badge">${hotel.reviewCount}
																					đánh giá</span>
																			</c:if>
																		</h2>

																		<%-- Điểm trung bình --%>
																			<c:if test="${hotel.avgRating > 0}">
																				<div class="hd-review-avg"
																					id="reviewAvgBar">
																					<div class="hd-review-avg__score">
																						${hotel.avgRating}</div>
																					<div class="hd-review-avg__info">
																						<div
																							class="hd-review-avg__stars">
																							<c:forEach begin="1" end="5"
																								var="s">
																								<i class="fa-solid fa-star${s <= hotel.avgRating ? '' : '-half-stroke'}"
																									style="color:${s <= hotel.avgRating ? '#f59e0b' : '#d1d5db'}"></i>
																							</c:forEach>
																						</div>
																						<div
																							class="hd-review-avg__label">
																							Điểm đánh giá trung
																							bình / 5</div>
																					</div>
																				</div>
																			</c:if>

																			<%-- Danh sách review --%>
																				<div class="hd-review-list"
																					id="reviewList">
																					<c:forEach var="rv"
																						items="${reviews}"
																						varStatus="rvSt">
																						<div class="hd-review-card"
																							id="reviewCard${rv.id}">
																							<div
																								class="hd-review-card__header">
																								<div
																									class="hd-review-card__avatar">
																									<c:out
																										value="${fn:substring(rv.customerName, 0, 1)}" />
																								</div>
																								<div
																									class="hd-review-card__meta">
																									<div
																										class="hd-review-card__name">
																										<c:out
																											value="${rv.customerName}" />
																									</div>
																									<%-- Loại phòng đã ở
																										--%>
																										<c:if
																											test="${not empty rv.roomTypeName}">
																											<div
																												class="hd-review-card__room-tag">
																												<i
																													class="fa-solid fa-bed"></i>
																												Đã ở:
																												<strong>
																													<c:out
																														value="${rv.roomTypeName}" />
																												</strong>
																											</div>
																										</c:if>
																										<div
																											class="hd-review-card__date">
																											<fmt:formatDate
																												value="${rv.createdAtDate}"
																												pattern="dd/MM/yyyy"
																												type="date" />
																										</div>
																								</div>
																								<div
																									class="hd-review-card__stars">
																									<c:forEach begin="1"
																										end="5" var="s">
																										<i class="fa-solid fa-star"
																											style="color:${s <= rv.rating ? '#f59e0b' : '#e5e7eb'}; font-size:13px;"></i>
																									</c:forEach>
																									<span
																										class="hd-review-card__score-num">${rv.rating}/5</span>
																								</div>
																							</div>
																							<c:if
																								test="${not empty rv.comment}">
																								<p
																									class="hd-review-card__comment">
																									<i
																										class="fa-solid fa-quote-left hd-review-card__quote-icon"></i>
																									<c:out
																										value="${rv.comment}" />
																								</p>
																							</c:if>
																							<%-- Phản hồi chủ khách sạn
																								--%>
																								<c:if
																									test="${not empty rv.ownerReply}">
																									<div
																										class="hd-review-card__owner-reply">
																										<div
																											class="hd-review-card__reply-header">
																											<i
																												class="fa-solid fa-reply"></i>
																											Phản hồi từ
																											khách sạn
																										</div>
																										<p
																											class="hd-review-card__reply-text">
																											<c:out
																												value="${rv.ownerReply}" />
																										</p>
																									</div>
																								</c:if>
																						</div>
																					</c:forEach>
																				</div>

																				<c:if test="${totalReviews > 5}">
																					<div class="hd-review-more"
																						id="reviewMoreWrap">
																						<a href="${pageContext.request.contextPath}/hotels/detail?id=${hotel.id}&checkIn=${checkIn}&checkOut=${checkOut}#reviewsSection"
																							class="hd-review-more__btn">
																							<i
																								class="fa-solid fa-chevron-down"></i>
																							Xem thêm
																							<c:out
																								value="${totalReviews - 5}" />
																							đánh giá khác
																						</a>
																					</div>
																				</c:if>
																	</div>
																</c:if>
																<%-- /reviews --%>

																	<%-- ── CANCEL POLICY ── --%>
																		<c:if test="${not empty hotel.cancelPolicy}">
																			<div class="hd-section hd-policy"
																				id="cancelPolicy">
																				<h2 class="hd-section__title">
																					<i
																						class="fa-solid fa-file-contract"></i>
																					Chính sách hủy phòng
																				</h2>
																				<div class="hd-policy__body">
																					<i
																						class="fa-solid fa-circle-info hd-policy__icon"></i>
																					<p class="hd-policy__text">
																						<c:out
																							value="${hotel.cancelPolicy}" />
																					</p>
																				</div>
																			</div>
																		</c:if>

																		</div>
																		<%-- /hd-main --%>

																			<%-- ── RIGHT: Booking Sidebar ── --%>
																				<aside class="hd-sidebar"
																					id="hdBookingSidebar">
																					<c:catch var="sidebarError">
																						<div class="hd-sidebar__card"
																							id="sidebarCard">

																							<%-- Price teaser --%>
																								<div class="hd-sidebar__price-teaser"
																									id="priceTease">
																									<c:if
																										test="${not empty roomTypes}">
																										<c:set
																											var="firstRoom"
																											value="${roomTypes[0]}" />
																										<c:if
																											test="${not empty firstRoom.displayPrice}">
																											<div
																												class="hd-sidebar__from">
																												Giá từ
																											</div>
																											<div class="hd-sidebar__price"
																												id="sidebarPrice">
																												<fmt:formatNumber
																													value="${firstRoom.displayPrice}"
																													type="number"
																													groupingUsed="true" />
																												<span
																													class="hd-sidebar__price-unit">đ
																													/
																													đêm</span>
																											</div>
																										</c:if>
																									</c:if>
																									<c:if
																										test="${empty roomTypes}">
																										<div
																											class="hd-sidebar__from">
																											Chưa có
																											thông tin
																											giá</div>
																									</c:if>
																								</div>

																								<%-- Date summary --%>
																									<div class="hd-sidebar__dates"
																										id="sidebarDates">
																										<div
																											class="hd-sidebar__date-row">
																											<div class="hd-sidebar__date-box"
																												id="sbCheckin">
																												<div
																													class="hd-sidebar__date-label">
																													<i
																														class="fa-solid fa-plane-arrival"></i>
																													Nhận
																													phòng
																												</div>
																												<div
																													class="hd-sidebar__date-val">
																													<c:out
																														value="${checkIn}"
																														default="—" />
																												</div>
																											</div>
																											<div
																												class="hd-sidebar__date-arrow">
																												<i
																													class="fa-solid fa-arrow-right-long"></i>
																												<c:if
																													test="${nights > 0}">
																													<span
																														class="hd-sidebar__nights"
																														id="sbNights">
																														<c:out
																															value="${nights}" />
																														đêm
																													</span>
																												</c:if>
																											</div>
																											<div class="hd-sidebar__date-box"
																												id="sbCheckout">
																												<div
																													class="hd-sidebar__date-label">
																													<i
																														class="fa-solid fa-plane-departure"></i>
																													Trả
																													phòng
																												</div>
																												<div
																													class="hd-sidebar__date-val">
																													<c:out
																														value="${checkOut}"
																														default="—" />
																												</div>
																											</div>
																										</div>
																									</div>

																									<%-- Update dates
																										shortcut --%>
																										<form
																											method="get"
																											action="${pageContext.request.contextPath}/hotels/detail"
																											class="hd-sidebar__mini-form"
																											id="sidebarDateForm">
																											<input
																												type="hidden"
																												name="id"
																												value="${hotel.id}">
																											<div
																												class="hd-sidebar__mini-row">
																												<div class="hd-sidebar__mini-field"
																													id="sbFieldIn">
																													<label
																														for="sbCheckIn">Nhận
																														phòng</label>
																													<input
																														type="date"
																														name="checkIn"
																														id="sbCheckIn"
																														value="${checkIn}">
																												</div>
																												<div class="hd-sidebar__mini-field"
																													id="sbFieldOut">
																													<label
																														for="sbCheckOut">Trả
																														phòng</label>
																													<input
																														type="date"
																														name="checkOut"
																														id="sbCheckOut"
																														value="${checkOut}">
																												</div>
																											</div>
																											<button
																												type="submit"
																												class="hd-sidebar__update-btn"
																												id="btnSidebarUpdate">
																												<i
																													class="fa-solid fa-arrows-rotate"></i>
																												Cập nhật
																												ngày
																											</button>
																										</form>

																										<%-- Trust
																											badges --%>
																											<div class="hd-sidebar__trust"
																												id="sidebarTrust">
																												<div
																													class="hd-trust-item">
																													<i
																														class="fa-solid fa-shield-halved"></i>
																													<span>Thanh
																														toán
																														bảo
																														mật</span>
																												</div>
																												<div
																													class="hd-trust-item">
																													<i
																														class="fa-solid fa-headset"></i>
																													<span>Hỗ
																														trợ
																														24/7</span>
																												</div>
																												<div
																													class="hd-trust-item">
																													<i
																														class="fa-solid fa-badge-check"></i>
																													<span>Giá
																														tốt
																														nhất
																														đảm
																														bảo</span>
																												</div>
																											</div>

																											<%-- CTA —
																												scroll
																												to rooms
																												--%>
																												<a href="#roomListSection"
																													class="hd-sidebar__cta"
																													id="sidebarCTA">
																													<i
																														class="fa-solid fa-bed"></i>
																													Xem
																													các
																													loại
																													phòng
																												</a>

																												<%-- CTA
																													—
																													Book
																													Now
																													(dynamic)
																													--%>
																													<c:choose>
																														<c:when
																															test="${not empty sessionScope.loggedUser}">
																															<a href="javascript:void(0)"
																																onclick="handleSidebarBook(event)"
																																class="hd-sidebar__book-now hd-sidebar__book-now--disabled"
																																id="sidebarBookNow"
																																data-logged="true"
																																data-checkin="${checkIn}"
																																data-checkout="${checkOut}">
																																<i class="fa-solid fa-bolt"
																																	id="sbBookNowIcon"></i>
																																<span
																																	id="sbBookNowLabel">Chọn
																																	phòng
																																	để
																																	đặt</span>
																															</a>
																														</c:when>
																														<c:otherwise>
																															<a href="${pageContext.request.contextPath}/auth/login"
																																class="hd-sidebar__book-now hd-sidebar__book-now--login"
																																id="sidebarBookNow"
																																data-logged="false"
																																data-checkin="${checkIn}"
																																data-checkout="${checkOut}">
																																<i class="fa-solid fa-right-to-bracket"
																																	id="sbBookNowIcon"></i>
																																<span
																																	id="sbBookNowLabel">Đăng
																																	nhập
																																	để
																																	đặt</span>
																															</a>
																														</c:otherwise>
																													</c:choose>

																													<%-- Hotel
																														quick
																														info
																														--%>
																														<div class="hd-sidebar__meta"
																															id="sidebarMeta">
																															<c:if
																																test="${hotel.avgRating > 0}">
																																<div
																																	class="hd-sidebar__meta-row">
																																	<span><i
																																			class="fa-solid fa-star"></i>
																																		Điểm
																																		đánh
																																		giá</span>
																																	<strong>
																																		<c:out
																																			value="${hotel.avgRating}" />
																																		/5
																																	</strong>
																																</div>
																															</c:if>
																															<c:if
																																test="${hotel.reviewCount > 0}">
																																<div
																																	class="hd-sidebar__meta-row">
																																	<span><i
																																			class="fa-solid fa-comment"></i>
																																		Tổng
																																		đánh
																																		giá</span>
																																	<strong>
																																		<c:out
																																			value="${hotel.reviewCount}" />
																																	</strong>
																																</div>
																															</c:if>
																															<c:if
																																test="${hotel.starRating > 0}">
																																<div
																																	class="hd-sidebar__meta-row">
																																	<span><i
																																			class="fa-solid fa-hotel"></i>
																																		Hạng
																																		sao</span>
																																	<strong>
																																		<c:if
																																			test="${hotel.starRating > 0}">
																																			<c:forEach
																																				begin="1"
																																				end="${hotel.starRating}">
																																				★
																																			</c:forEach>
																																		</c:if>
																																	</strong>
																																</div>
																															</c:if>
																														</div>

																														<%-- Owner
																															contact
																															info
																															--%>
																															<c:if
																																test="${not empty hotelOwner}">
																																<div
																																	style="margin-top: 16px; background: #f0fdf4; border: 1px solid #bbf7d0; border-radius: 12px; padding: 16px;">
																																	<div
																																		style="font-size: .78rem; font-weight: 700; text-transform: uppercase; letter-spacing: .06em; color: #15803d; margin-bottom: 12px;">
																																		<i
																																			class="fa-solid fa-user-tie"></i>
																																		Liên
																																		hệ
																																		chủ
																																		khách
																																		sạn
																																	</div>
																																	<div
																																		style="font-size: .88rem; font-weight: 600; color: #1f2937; margin-bottom: 8px;">
																																		<i class="fa-solid fa-user"
																																			style="color: #16a34a; width: 16px;"></i>
																																		<c:out
																																			value="${hotelOwner.fullName}" />
																																	</div>
																																	<c:if
																																		test="${not empty hotelOwner.phone}">
																																		<a href="tel:${hotelOwner.phone}"
																																			style="display: flex; align-items: center; gap: 7px; font-size: .85rem; color: #166534; font-weight: 600; text-decoration: none; padding: 7px 0; border-bottom: 1px solid #d1fae5;">
																																			<i class="fa-solid fa-phone"
																																				style="width: 16px;"></i>
																																			${hotelOwner.phone}
																																		</a>
																																	</c:if>
																																	<a href="mailto:${hotelOwner.email}"
																																		style="display: flex; align-items: center; gap: 7px; font-size: .82rem; color: #166534; text-decoration: none; padding-top: 7px; word-break: break-all;">
																																		<i class="fa-solid fa-envelope"
																																			style="width: 16px;"></i>
																																		<c:out
																																			value="${hotelOwner.email}" />
																																	</a>
																																</div>
																															</c:if>

																						</div>
																					</c:catch>
																					<c:if
																						test="${not empty sidebarError}">
																						<div
																							style="background: red; color: white; padding: 10px; margin-top: 10px;">
																							<strong>Sidebar
																								Error:</strong>
																							${sidebarError.message}
																						</div>
																					</c:if>
																				</aside>
																				<%-- /hd-sidebar --%>

																					</c:catch>
																					<c:if test="${not empty mainError}">
																						<div
																							style="grid-column: 1/-1; background: #fee2e2; color: #b91c1c; padding: 20px; border-radius: 12px; margin-top: 20px; font-family: monospace;">
																							<strong>FATAL JSP ERROR (ID
																								7):</strong>
																							${mainError.message} <br>
																							${mainError}
																						</div>
																					</c:if>
																					</div>
																					</div>
																					<%-- /hd-page --%>

																						<%-- ═══════════ FOOTER
																							═══════════ --%>
																							<jsp:include
																								page="/views/common/footer.jsp" />

																							<%-- ═══════════ PAGE
																								SCRIPTS ═══════════ --%>
																								<script>
																									(function () {

																										/* ── Date validation ── */
																										function validateDates(formEl) {
																											if (!formEl) return true;
																											var ci = formEl.querySelector('[name="checkIn"]');
																											var co = formEl.querySelector('[name="checkOut"]');
																											if (!ci || !co) return true;
																											if (ci.value && co.value && ci.value >= co.value) {
																												alert('Ngày trả phòng phải sau ngày nhận phòng!');
																												co.focus();
																												return false;
																											}
																											return true;
																										}

																										var dateForm = document.getElementById('datePickerForm');
																										if (dateForm) {
																											dateForm.addEventListener('submit', function (e) {
																												if (!validateDates(this)) e.preventDefault();
																											});
																										}

																										var sbForm = document.getElementById('sidebarDateForm');
																										if (sbForm) {
																											sbForm.addEventListener('submit', function (e) {
																												if (!validateDates(this)) e.preventDefault();
																											});
																										}

																										/* ── Sync sidebar date inputs with main form ── */
																										var mainIn = document.getElementById('checkInDate');
																										var mainOut = document.getElementById('checkOutDate');
																										var sbIn = document.getElementById('sbCheckIn');
																										var sbOut = document.getElementById('sbCheckOut');

																										if (mainIn && sbIn) {
																											mainIn.addEventListener('change', function () {sbIn.value = this.value;});
																											sbIn.addEventListener('change', function () {mainIn.value = this.value;});
																										}
																										if (mainOut && sbOut) {
																											mainOut.addEventListener('change', function () {sbOut.value = this.value;});
																											sbOut.addEventListener('change', function () {mainOut.value = this.value;});
																										}

																										/* ── Gallery thumbnail click → update main ── */
																										var mainImg = document.getElementById('galleryMainImg');
																										var thumbs = document.querySelectorAll('.hd-gallery__thumb img');
																										thumbs.forEach(function (th) {
																											th.addEventListener('click', function () {
																												if (mainImg) {
																													mainImg.src = this.src;
																													mainImg.classList.add('hd-gallery__main-img--flash');
																													setTimeout(function () {
																														mainImg.classList.remove('hd-gallery__main-img--flash');
																													}, 400);
																												}
																											});
																										});

																										/* ── Animate room cards in ── */
																										var roomCards = document.querySelectorAll('.hd-room-card');
																										roomCards.forEach(function (c, i) {
																											c.style.animationDelay = (i * 0.08) + 's';
																											c.classList.add('hd-room-card--animate');
																										});

																										/* ── Set min date on date inputs ── */
																										var today = new Date().toISOString().split('T')[0];
																										['checkInDate', 'checkOutDate', 'sbCheckIn', 'sbCheckOut'].forEach(function (id) {
																											var el = document.getElementById(id);
																											if (el) el.min = today;
																										});

																									})();

																									/* ── Context Path (set once from JSP EL) ── */
																									var JS_CTX_PATH = '${pageContext.request.contextPath}';

																									/* ── Toast notification helper ── */
																									function showToast(message, type) {
																										var existing = document.getElementById('hdToast');
																										if (existing) existing.remove();

																										var colors = {
																											warning: {bg: '#fffbeb', border: '#f59e0b', text: '#92400e', icon: '⚠️'},
																											success: {bg: '#f0fdf4', border: '#22c55e', text: '#14532d', icon: '✅'},
																											error: {bg: '#fef2f2', border: '#ef4444', text: '#7f1d1d', icon: '❌'}
																										};
																										var c = colors[type] || colors.warning;

																										var toast = document.createElement('div');
																										toast.id = 'hdToast';
																										toast.style.cssText = 'position:fixed; bottom:28px; left:50%; transform:translateX(-50%); '
																											+ 'background:' + c.bg + '; border:1.5px solid ' + c.border + '; color:' + c.text + '; '
																											+ 'padding:13px 22px; border-radius:12px; font-size:.93rem; font-weight:600; '
																											+ 'box-shadow:0 8px 24px rgba(0,0,0,.13); z-index:9999; '
																											+ 'animation:hdToastIn .25s ease; white-space:nowrap;';
																										toast.textContent = message;

																										if (!document.getElementById('hdToastStyle')) {
																											var st = document.createElement('style');
																											st.id = 'hdToastStyle';
																											st.textContent = '@keyframes hdToastIn{from{opacity:0;transform:translateX(-50%) translateY(16px)}to{opacity:1;transform:translateX(-50%) translateY(0)}}';
																											document.head.appendChild(st);
																										}

																										document.body.appendChild(toast);
																										setTimeout(function () {
																											toast.style.transition = 'opacity .3s';
																											toast.style.opacity = '0';
																											setTimeout(function () {if (toast.parentNode) toast.remove();}, 320);
																										}, 2500);
																									}

																									/* ── Dynamic Room Selection & Sidebar Update ── */
																									function onQtyChange(selectEl) {
																										var qty = parseInt(selectEl.value);
																										var roomId = selectEl.getAttribute('data-room-id');
																										var price = parseFloat(selectEl.getAttribute('data-price')) || 0;
																										var name = selectEl.getAttribute('data-name');
																										var nights = parseInt(selectEl.getAttribute('data-nights')) || 1;

																										// Update booking link numRooms parameter if it exists
																										var btn = document.getElementById('rtBtn' + roomId);
																										if (btn && btn.tagName.toLowerCase() === 'a') {
																											var href = btn.getAttribute('href');
																											if (href) {
																												href = href.replace(/numRooms=\d+/, 'numRooms=' + (qty > 0 ? qty : 1));
																												btn.setAttribute('href', href);
																											}
																										}

																										// Highlight row
																										var row = document.getElementById('rtRow' + roomId);
																										if (row) {
																											if (qty > 0) row.classList.add('hd-rt__row--selected');
																											else row.classList.remove('hd-rt__row--selected');
																										}

																										// Update sidebar if we have a summary section
																										// Check if sidebar has a container for selected rooms, if not create it
																										var sidebarPriceBox = document.getElementById('priceTease');
																										if (sidebarPriceBox) {
																											var selectionsBox = document.getElementById('sbSelections');
																											if (!selectionsBox) {
																												selectionsBox = document.createElement('div');
																												selectionsBox.id = 'sbSelections';
																												selectionsBox.style.marginTop = '15px';
																												selectionsBox.style.paddingTop = '15px';
																												selectionsBox.style.borderTop = '1px solid #e5e7eb';
																												sidebarPriceBox.parentNode.insertBefore(selectionsBox, sidebarPriceBox.nextSibling);
																											}

																											// Build total
																											var totalCost = 0;
																											var totalQty = 0;
																											var html = '<div style="font-size:0.85rem; font-weight:700; color:#1f2937; margin-bottom:10px;">Phòng đã chọn:</div>';

																											var selects = document.querySelectorAll('.hd-rt__qty-select');
																											selects.forEach(function (s) {
																												var q = parseInt(s.value);
																												if (q > 0) {
																													var p = parseFloat(s.getAttribute('data-price')) || 0;
																													var n = s.getAttribute('data-name');
																													var cost = q * p * nights;
																													totalCost += cost;
																													totalQty += q;

																													html += '<div style="display:flex; justify-content:space-between; font-size:0.8rem; margin-bottom:5px; color:#4b5563;">';
																													html += '<span>' + q + 'x ' + n + '</span>';
																													html += '<span style="font-weight:600;">' + new Intl.NumberFormat('vi-VN').format(cost) + 'đ</span>';
																													html += '</div>';
																												}
																											});

																											if (totalQty > 0) {
																												html += '<div style="display:flex; justify-content:space-between; font-size:1rem; font-weight:700; color:#003580; margin-top:10px; padding-top:10px; border-top:1px dashed #cbd5e1;">';
																												html += '<span>Tổng thanh toán:</span>';
																												html += '<span>' + new Intl.NumberFormat('vi-VN').format(totalCost) + 'đ</span>';
																												html += '</div>';
																												selectionsBox.innerHTML = html;
																												selectionsBox.style.display = 'block';

																												// Hide the default "price teaser" if something is selected
																												sidebarPriceBox.style.display = 'none';
																											} else {
																												selectionsBox.style.display = 'none';
																												sidebarPriceBox.style.display = 'block';
																											}
																										}

																										// ── Update "Đặt ngay" button in sidebar ──
																										updateBookNowBtn();
																									}

																									function updateBookNowBtn() {
																										var bookNow = document.getElementById('sidebarBookNow');
																										if (!bookNow) return;

																										var isLogged = bookNow.getAttribute('data-logged') === 'true';
																										if (!isLogged) return;

																										var checkIn = bookNow.getAttribute('data-checkin') || '';
																										var checkOut = bookNow.getAttribute('data-checkout') || '';

																										// Thu thập TẤT CẢ loại phòng đã chọn (không chỉ loại đầu tiên)
																										var selects = document.querySelectorAll('.hd-rt__qty-select');
																										var totalQtySelected = 0;
																										var hasAnySelected = false;

																										selects.forEach(function (s) {
																											var q = parseInt(s.value);
																											if (q > 0) {
																												totalQtySelected += q;
																												hasAnySelected = true;
																											}
																										});

																										var iconEl = document.getElementById('sbBookNowIcon');
																										var labelEl = document.getElementById('sbBookNowLabel');

																										if (hasAnySelected && checkIn && checkOut) {
																											bookNow.classList.remove('hd-sidebar__book-now--disabled');
																											bookNow.classList.add('hd-sidebar__book-now--active');
																											if (iconEl) iconEl.className = 'fa-solid fa-bolt';
																											if (labelEl) labelEl.textContent = 'Đặt ngay (' + totalQtySelected + ' phòng)';

																										} else if (hasAnySelected && (!checkIn || !checkOut)) {
																											bookNow.classList.remove('hd-sidebar__book-now--active');
																											bookNow.classList.add('hd-sidebar__book-now--disabled');
																											if (iconEl) iconEl.className = 'fa-solid fa-calendar-days';
																											if (labelEl) labelEl.textContent = 'Vui lòng chọn ngày';

																										} else {
																											bookNow.classList.remove('hd-sidebar__book-now--active');
																											bookNow.classList.add('hd-sidebar__book-now--disabled');
																											if (iconEl) iconEl.className = 'fa-solid fa-bolt';
																											if (labelEl) labelEl.textContent = 'Chọn phòng để đặt';
																										}
																									}

																									// ── XỬ LÝ LỰA CHỌN PHÒNG (TỰ ĐỘNG / TỰ CHỌN) ──
																									// Lưu danh sách TẤT CẢ loại phòng đã chọn: [{roomTypeId, qty, name}, ...]
																									var currentSelections = [];
																									var currentBookUrl = '';
																									var currentRoomTypeId = 0;
																									var currentQty = 1;

																									// Thu thập tất cả lựa chọn từ bảng phòng
																									function collectAllSelections() {
																										var result = [];
																										var selects = document.querySelectorAll('.hd-rt__qty-select');
																										selects.forEach(function (s) {
																											var q = parseInt(s.value);
																											if (q > 0) {
																												result.push({
																													roomTypeId: s.getAttribute('data-room-id'),
																													qty: q,
																													name: s.getAttribute('data-name') || ('Loại phòng ' + s.getAttribute('data-room-id'))
																												});
																											}
																										});
																										return result;
																									}

																									function handleSidebarBook(e) {
																										var bookNow = document.getElementById('sidebarBookNow');

																										if (bookNow.classList.contains('hd-sidebar__book-now--disabled')) {
																											var checkIn = bookNow.getAttribute('data-checkin');
																											var checkOut = bookNow.getAttribute('data-checkout');
																											var selections = collectAllSelections();
																											if (selections.length > 0 && (!checkIn || !checkOut)) {
																												document.getElementById('hdDateBar').scrollIntoView({behavior: 'smooth', block: 'center'});
																											} else {
																												document.getElementById('roomListSection').scrollIntoView({behavior: 'smooth', block: 'center'});
																											}
																											return;
																										}

																										var bookNow = document.getElementById('sidebarBookNow');
																										var checkIn = bookNow.getAttribute('data-checkin') || '';
																										var checkOut = bookNow.getAttribute('data-checkout') || '';
																										var selections = collectAllSelections();

																										if (selections.length > 0 && checkIn && checkOut) {
																											var rtParams = selections.map(function (s) {return s.roomTypeId + ':' + s.qty;}).join(',');
																											var bookUrl = JS_CTX_PATH + '/customer/booking/new?roomTypes=' + rtParams
																												+ '&checkIn=' + checkIn + '&checkOut=' + checkOut;
																											currentSelections = selections;
																											currentRoomTypeId = selections[0].roomTypeId; // keep for fallback
																											currentQty = selections[0].qty;
																											currentBookUrl = bookUrl;
																											var askModal = new bootstrap.Modal(document.getElementById('askBookingTypeModal'));
																											askModal.show();
																										}
																									}

																									function handleTableRowBook(roomTypeId, baseUrl) {
																										var qtySelect = document.getElementById('rtQty' + roomTypeId);
																										var qty = qtySelect ? parseInt(qtySelect.value) : 0;

																										// ── Kiểm tra: chưa chọn số lượng ──
																										if (!qty || qty <= 0) {
																											showToast('⚠️ Bạn chưa chọn số lượng phòng!', 'warning');
																											if (qtySelect) {
																												qtySelect.focus();
																												qtySelect.style.outline = '2px solid #f59e0b';
																												setTimeout(function () {qtySelect.style.outline = '';}, 2000);
																											}
																											return;
																										}

																										// Xóa roomTypeId và numRooms khỏi baseUrl cũ nếu có, thay bằng roomTypes
																										var cleanUrl = baseUrl.replace(/roomTypeId=\d+&/, '').replace(/&numRooms=\d+/, '');
																										var bookUrl = cleanUrl + (cleanUrl.indexOf('?') === -1 ? '?' : '&') + 'roomTypes=' + roomTypeId + ':' + qty;

																										currentSelections = [{roomTypeId: roomTypeId, qty: qty, name: ''}];
																										currentRoomTypeId = roomTypeId;
																										currentQty = qty;
																										currentBookUrl = bookUrl;
																										var askModal = new bootstrap.Modal(document.getElementById('askBookingTypeModal'));
																										askModal.show();
																									}

																									function askBookingType(roomTypeId, qty, bookUrl) {
																										currentRoomTypeId = roomTypeId;
																										currentQty = qty;
																										currentBookUrl = bookUrl;
																										var askModal = new bootstrap.Modal(document.getElementById('askBookingTypeModal'));
																										askModal.show();
																									}

																									function proceedAutoBooking() {
																										window.location.href = currentBookUrl;
																									}

																									// Biến lưu kết quả fetch theo từng roomTypeId để validate nhiều nhóm
																									var manualSelectionData = {}; // { roomTypeId: [selectedRoomId, ...] }

																									function openManualSelection() {
																										var askModalEl = document.getElementById('askBookingTypeModal');
																										var askModal = bootstrap.Modal.getInstance(askModalEl);
																										if (askModal) askModal.hide();

																										var container = document.getElementById('manualRoomList');
																										container.innerHTML = '<div class="text-center py-3"><i class="fa-solid fa-spinner fa-spin"></i> Đang tải danh sách phòng...</div>';
																										document.getElementById('btnManualBook').disabled = true;
																										manualSelectionData = {};

																										// Fetch tất cả các loại phòng đã chọn song song
																										var fetchPromises = currentSelections.map(function (sel) {
																											var ci = document.getElementById('checkInDate') ? document.getElementById('checkInDate').value : '';
																											var co = document.getElementById('checkOutDate') ? document.getElementById('checkOutDate').value : '';
																											var qs = '?roomTypeId=' + sel.roomTypeId;
																											if (ci) qs += '&checkIn=' + ci;
																											if (co) qs += '&checkOut=' + co;
																											return fetch(JS_CTX_PATH + '/hotels/rooms' + qs)
																												.then(function (r) {return r.json();})
																												.then(function (rooms) {return {sel: sel, rooms: rooms};});
																										});

																										Promise.all(fetchPromises)
																											.then(function (results) {
																												container.innerHTML = '';
																												var totalNeeded = 0;

																												results.forEach(function (res) {
																													var sel = res.sel;
																													var rooms = res.rooms;
																													var needed = sel.qty;

																													// Tiêu đề nhóm
																													var groupHeader = document.createElement('div');
																													groupHeader.style.cssText = 'width:100%; font-weight:700; color:#1e3a5f; font-size:.92rem; margin:12px 0 6px; padding-bottom:6px; border-bottom:2px solid #bfdbfe;';
																													groupHeader.innerHTML = '<i class="fa-solid fa-door-open me-1" style="color:#3b82f6"></i> '
																														+ (sel.name || 'Loại phòng ' + sel.roomTypeId)
																														+ ' <span style="font-weight:400; color:#6b7280; font-size:.82rem;">— cần chọn <strong>' + needed + '</strong> phòng</span>';
																													container.appendChild(groupHeader);

																													if (rooms.length === 0) {
																														var noRoom = document.createElement('p');
																														noRoom.className = 'text-danger small ms-2';
																														noRoom.textContent = 'Không có phòng vật lý nào trong hệ thống cho loại này.';
																														container.appendChild(noRoom);
																													} else {
																														if (rooms.length < needed) {
																															var warn = document.createElement('div');
																															warn.className = 'alert alert-warning py-1 mb-2 small';
																															warn.innerHTML = 'Chỉ còn <strong>' + rooms.length + '</strong> phòng để chọn, không đủ số lượng yêu cầu. Hãy giảm số phòng hoặc chọn tự động.';
																															container.appendChild(warn);
																														}

																														var listRow = document.createElement('div');
																														listRow.className = 'd-flex flex-wrap gap-2 mb-2 ms-1';

																														rooms.forEach(function (r) {
																															var label = document.createElement('label');
																															label.className = 'btn btn-outline-primary btn-sm d-flex align-items-center gap-1';
																															label.style.cursor = 'pointer';

																															var cb = document.createElement('input');
																															cb.type = 'checkbox';
																															cb.className = 'manual-room-cb';
																															cb.setAttribute('data-room-type', sel.roomTypeId);
																															cb.setAttribute('data-needed', needed);
																															cb.value = r.id;

																															cb.addEventListener('change', function () {
																																var rtId = this.getAttribute('data-room-type');
																																var needCount = parseInt(this.getAttribute('data-needed'));
																																var groupChecked = document.querySelectorAll('.manual-room-cb[data-room-type="' + rtId + '"]:checked').length;
																																if (groupChecked > needCount) {
																																	this.checked = false;
																																	alert('Loại phòng này chỉ chọn tối đa ' + needCount + ' phòng.');
																																}
																																validateManualBooking();
																															});

																															label.appendChild(cb);
																															label.appendChild(document.createTextNode('Phòng ' + r.roomNumber + (r.floor > 0 ? ' (Tầng ' + r.floor + ')' : '')));
																															listRow.appendChild(label);
																														});
																														container.appendChild(listRow);
																													}

																													manualSelectionData[sel.roomTypeId] = {needed: needed, selected: []};
																													totalNeeded += needed;
																												});

																												if (totalNeeded === 0) {
																													document.getElementById('btnManualBook').disabled = true;
																												}

																												var manualModal = new bootstrap.Modal(document.getElementById('manualRoomModal'));
																												manualModal.show();
																											})
																											.catch(function (err) {
																												console.error(err);
																												alert('Lỗi tải danh sách phòng. Vui lòng thử lại sau.');
																											});
																									}

																									function validateManualBooking() {
																										var allOk = true;
																										currentSelections.forEach(function (sel) {
																											var data = manualSelectionData[sel.roomTypeId];
																											if (!data) {allOk = false; return;}
																											var checkedCount = document.querySelectorAll('.manual-room-cb[data-room-type="' + sel.roomTypeId + '"]:checked').length;
																											if (checkedCount !== data.needed) allOk = false;
																										});
																										document.getElementById('btnManualBook').disabled = !allOk;
																									}

																									function proceedManualBooking() {
																										// Kiểm tra lần cuối
																										var selectedGroups = [];
																										var valid = true;
																										currentSelections.forEach(function (sel) {
																											var data = manualSelectionData[sel.roomTypeId];
																											var boxes = document.querySelectorAll('.manual-room-cb[data-room-type="' + sel.roomTypeId + '"]:checked');
																											if (boxes.length !== (data ? data.needed : sel.qty)) {
																												valid = false;
																											}
																											var ids = [];
																											boxes.forEach(function (cb) {ids.push(cb.value);});
																											selectedGroups.push(sel.roomTypeId + ':' + ids.join('-'));
																										});
																										if (!valid) {
																											alert('Vui lòng chọn đủ số phòng cho từng loại.');
																											return;
																										}
																										window.location.href = currentBookUrl + '&selectedRooms=' + selectedGroups.join(',');
																									}
																								</script>

																								<%-- Modal: Tùy chọn xếp
																									phòng --%>
																									<div class="modal fade"
																										id="askBookingTypeModal"
																										tabindex="-1"
																										aria-hidden="true">
																										<div
																											class="modal-dialog modal-dialog-centered">
																											<div class="modal-content border-0 shadow"
																												style="border-radius: 16px;">
																												<div class="modal-header"
																													style="background: #f8fafc; border-bottom: 1px solid #e2e8f0; border-radius: 16px 16px 0 0;">
																													<h5
																														class="modal-title fw-bold text-dark">
																														<i
																															class="fa-solid fa-bed text-primary me-2"></i>
																														Lựa
																														chọn
																														phòng
																													</h5>
																													<button
																														type="button"
																														class="btn-close"
																														data-bs-dismiss="modal"
																														aria-label="Close"></button>
																												</div>
																												<div
																													class="modal-body text-center py-4">
																													<h6 class="mb-4"
																														style="color: #334155; line-height: 1.5;">
																														Bạn
																														có
																														muốn
																														hệ
																														thống
																														tự
																														động
																														chọn
																														các
																														phòng
																														gần
																														nhau
																														không?
																													</h6>
																													<div
																														class="d-flex justify-content-center gap-3">
																														<button
																															type="button"
																															class="btn btn-outline-secondary px-4 fw-bold"
																															style="border-radius: 10px;"
																															onclick="openManualSelection()">Tôi
																															tự
																															chọn</button>
																														<button
																															type="button"
																															class="btn btn-primary px-4 fw-bold"
																															style="border-radius: 10px; background: #003580; border: none;"
																															onclick="proceedAutoBooking()">Có,
																															tự
																															động
																															chọn</button>
																													</div>
																												</div>
																											</div>
																										</div>
																									</div>

																									<%-- Modal: Chọn
																										phòng cụ thể
																										--%>
																										<div class="modal fade"
																											id="manualRoomModal"
																											tabindex="-1"
																											aria-hidden="true">
																											<div
																												class="modal-dialog modal-dialog-centered">
																												<div class="modal-content border-0 shadow"
																													style="border-radius: 16px;">
																													<div class="modal-header"
																														style="background: #f8fafc; border-bottom: 1px solid #e2e8f0; border-radius: 16px 16px 0 0;">
																														<h5
																															class="modal-title fw-bold text-dark">
																															<i
																																class="fa-solid fa-door-open text-primary me-2"></i>
																															Chọn
																															số
																															phòng
																															cụ
																															thể
																														</h5>
																														<button
																															type="button"
																															class="btn-close"
																															data-bs-dismiss="modal"
																															aria-label="Close"></button>
																													</div>
																													<div
																														class="modal-body py-4">
																														<div
																															id="manualRoomList">
																															<!-- Rendered via JS, grouped by room type -->
																														</div>
																													</div>
																													<div class="modal-footer"
																														style="border-top: 1px solid #e2e8f0;">
																														<button
																															type="button"
																															class="btn btn-secondary"
																															data-bs-dismiss="modal"
																															style="border-radius: 10px;">Hủy</button>
																														<button
																															type="button"
																															class="btn btn-primary"
																															style="background: #003580; border: none; border-radius: 10px;"
																															onclick="proceedManualBooking()"
																															id="btnManualBook"
																															disabled>Xác
																															nhận
																															&
																															Đặt
																															ngay</button>
																													</div>
																												</div>
																											</div>
																										</div>

				</body>

				</html>