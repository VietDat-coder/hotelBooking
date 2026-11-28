<%@ page contentType="text/html;charset=UTF-8" language="java" %>
	<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
		<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
			<!DOCTYPE html>
			<html lang="vi">

			<head>
				<%@ include file="/views/common/head.jsp" %>
					<title>Tìm khách sạn – HotelBook</title>
					<meta name="description"
						content="Tìm và đặt phòng khách sạn tốt nhất với giá ưu đãi. So sánh hàng trăm khách sạn, xem đánh giá thực từ khách hàng.">
					<%@ include file="/views/customer/customer-style.jspf" %>
			</head>

			<body>

				<%-- ═══════════ NAVBAR ═══════════ --%>
					<jsp:include page="/views/common/navbar.jsp" />

					<%-- ═══════════ HERO SEARCH BAR ═══════════ --%>
						<div class="hl-hero">
							<div class="hl-hero__inner">
								<div class="hl-hero__text">
									<h1 class="hl-hero__title">Tìm chỗ nghỉ hoàn hảo</h1>
									<p class="hl-hero__sub">Hàng trăm khách sạn với giá tốt nhất —
										Đặt ngay, không phí!</p>
								</div>

								<form method="get" action="${pageContext.request.contextPath}/hotels"
									class="hl-search-form" id="hotelSearchForm">
									<input type="hidden" name="minPrice" id="searchMinPrice"
										value="<c:out value='${minPrice}'/>">
									<input type="hidden" name="maxPrice" id="searchMaxPrice"
										value="<c:out value='${maxPrice}'/>">

									<div class="hl-search-form__grid">

										<%-- Điểm đến --%>
											<div class="hl-search-field" id="sfArea">
												<label class="hl-search-field__label" for="areaId"> <i
														class="fa-solid fa-location-dot"></i> Điểm đến
												</label> <select name="areaId" id="areaId"
													class="hl-search-field__input">
													<option value="0">Tất cả khu vực</option>
													<c:if test="${not empty areas}">
														<c:forEach var="area" items="${areas}">
															<option value="${area.id}" <c:if
																test="${area.id == selectedAreaId}">selected
													</c:if>>
													<c:out value="${area.name}" />
													</option>
													</c:forEach>
													</c:if>
												</select>
											</div>

											<%-- Từ khóa --%>
												<div class="hl-search-field" id="sfKeyword">
													<label class="hl-search-field__label" for="keyword"> <i
															class="fa-solid fa-magnifying-glass"></i> Tên / địa chỉ
													</label> <input type="text" name="keyword" id="keyword"
														class="hl-search-field__input"
														value="<c:out value='${keyword}'/>"
														placeholder="Tên khách sạn, địa chỉ...">
												</div>

												<%-- Ngày nhận phòng --%>
													<div class="hl-search-field" id="sfCheckIn">
														<label class="hl-search-field__label" for="checkIn"> <i
																class="fa-regular fa-calendar-check"></i> Nhận phòng
														</label> <input type="date" name="checkIn" id="checkIn"
															class="hl-search-field__input"
															value="<c:out value='${checkIn}'/>">
													</div>

													<%-- Ngày trả phòng --%>
														<div class="hl-search-field" id="sfCheckOut">
															<label class="hl-search-field__label" for="checkOut"> <i
																	class="fa-regular fa-calendar-xmark"></i> Trả phòng
															</label> <input type="date" name="checkOut" id="checkOut"
																class="hl-search-field__input"
																value="<c:out value='${checkOut}'/>">
														</div>

																<%-- Submit --%>
																	<div class="hl-search-field hl-search-field--btn"
																		id="sfSubmit">
																		<button type="submit" class="hl-search-btn"
																			id="btnSearch">
																			<i class="fa-solid fa-magnifying-glass"></i>
																			<span>Tìm kiếm</span>
																		</button>
																	</div>

									</div>
								</form>

								<div class="hl-hero__assurances" aria-label="Cam kết của HotelBook">
									<div class="hl-hero__assurance">
										<i class="fa-solid fa-circle-check" aria-hidden="true"></i>
										<span><strong>Không phí đặt phòng</strong><small>Thanh toán minh bạch</small></span>
									</div>
									<div class="hl-hero__assurance">
										<i class="fa-solid fa-shield-heart" aria-hidden="true"></i>
										<span><strong>Đặt phòng an tâm</strong><small>Hỗ trợ khi bạn cần</small></span>
									</div>
									<div class="hl-hero__assurance">
										<i class="fa-solid fa-headset" aria-hidden="true"></i>
										<span><strong>Hỗ trợ 24/7</strong><small>Luôn sẵn sàng đồng hành</small></span>
									</div>
								</div>
							</div>
						</div>
						<%-- /hero --%>

						<c:if test="${empty keyword && selectedAreaId == 0 && not empty areas}">
							<section class="hl-discover" aria-labelledby="discoverTitle">
								<div class="hl-discover__inner">
									<div class="hl-section-heading">
										<div>
											<h2 id="discoverTitle">Khám phá theo cách bạn muốn ở</h2>
											<p>Từ khách sạn trung tâm đến nơi nghỉ cho chuyến đi cuối tuần.</p>
										</div>
										<a href="${pageContext.request.contextPath}/hotels" class="hl-section-heading__link">Xem tất cả <i class="fa-solid fa-arrow-right" aria-hidden="true"></i></a>
									</div>
									<div class="hl-stay-types">
										<a class="hl-stay-type hl-stay-type--hotel" href="${pageContext.request.contextPath}/hotels">
											<i class="fa-solid fa-hotel" aria-hidden="true"></i><span>Khách sạn<small>Tiện nghi, thuận tiện</small></span>
										</a>
										<a class="hl-stay-type hl-stay-type--home" href="${pageContext.request.contextPath}/hotels">
											<i class="fa-solid fa-house" aria-hidden="true"></i><span>Căn hộ &amp; nhà ở<small>Thoải mái như ở nhà</small></span>
										</a>
										<a class="hl-stay-type hl-stay-type--resort" href="${pageContext.request.contextPath}/hotels">
											<i class="fa-solid fa-umbrella-beach" aria-hidden="true"></i><span>Resort nghỉ dưỡng<small>Dành cho kỳ nghỉ trọn vẹn</small></span>
										</a>
										<a class="hl-stay-type hl-stay-type--villa" href="${pageContext.request.contextPath}/hotels">
											<i class="fa-solid fa-mountain-sun" aria-hidden="true"></i><span>Villa &amp; homestay<small>Không gian có dấu ấn riêng</small></span>
										</a>
									</div>
								</div>
							</section>

							<section class="hl-offers" aria-labelledby="offersTitle">
								<div class="hl-offers__inner">
									<div class="hl-offer-copy">
										<p class="hl-eyebrow">Ưu đãi dành cho bạn</p>
										<h2 id="offersTitle">Sẵn sàng cho chuyến đi kế tiếp?</h2>
										<p>Khám phá những chỗ nghỉ phù hợp với nhịp điệu hành trình của bạn.</p>
										<a href="${pageContext.request.contextPath}/hotels" class="hl-offer-copy__cta">Khám phá chỗ nghỉ <i class="fa-solid fa-arrow-right" aria-hidden="true"></i></a>
									</div>
									<div class="hl-offer-art" aria-hidden="true">
										<div class="hl-offer-art__sun"></div>
										<i class="fa-solid fa-suitcase-rolling hl-offer-art__case"></i>
										<i class="fa-solid fa-paper-plane hl-offer-art__plane"></i>
									</div>
								</div>
							</section>

							<section class="hl-destinations" aria-labelledby="destinationsTitle">
								<div class="hl-destinations__inner">
									<div class="hl-destinations__heading">
										<div>
											<p class="hl-eyebrow">Điểm đến thịnh hành</p>
											<h2 id="destinationsTitle">Những nơi đang được yêu thích</h2>
										</div>
										<span>Chọn một khu vực để xem nơi lưu trú</span>
									</div>
									<div class="hl-destinations__list">
										<c:forEach var="area" items="${areas}" begin="0" end="5">
											<a class="hl-destination-chip"
												href="${pageContext.request.contextPath}/hotels?areaId=${area.id}&amp;checkIn=${checkIn}&amp;checkOut=${checkOut}">
												<i class="fa-solid fa-location-dot" aria-hidden="true"></i>
												<c:out value="${area.name}" />
												<i class="fa-solid fa-arrow-right" aria-hidden="true"></i>
											</a>
										</c:forEach>
									</div>
								</div>
							</section>
						</c:if>

							<%-- ═══════════ MAIN CONTENT ═══════════ --%>
								<div class="hl-page">
									<div class="hl-page__inner">

										<%-- ── SIDEBAR FILTER (LEFT) ── --%>
											<aside class="hl-sidebar" id="filterSidebar">

												<%-- Mobile toggle --%>
													<button class="hl-sidebar__toggle d-md-none" id="sidebarToggleBtn"
														type="button" aria-expanded="false" aria-controls="sidebarBody">
														<i class="fa-solid fa-sliders"></i> Bộ lọc <i
															class="fa-solid fa-chevron-down hl-sidebar__toggle-icon"
															id="sidebarChevron"></i>
													</button>

													<div class="hl-sidebar__body" id="sidebarBody">
														<form method="get"
															action="${pageContext.request.contextPath}/hotels"
															id="filterForm">

															<%-- Preserve search fields --%>
																<input type="hidden" name="areaId"
																	value="${selectedAreaId}">
																<input type="hidden" name="keyword"
																	value="<c:out value='${keyword}'/>"> <input
																	type="hidden" name="checkIn"
																	value="<c:out value='${checkIn}'/>">
																<input type="hidden" name="checkOut"
																	value="<c:out value='${checkOut}'/>">
																<input type="hidden" name="page" value="1">

																<div class="hl-filter-group" id="fgPrice">
																	<div class="hl-filter-group__heading">
																		<i class="fa-solid fa-tag" aria-hidden="true"></i>
																		Ngân sách mỗi đêm
																	</div>
																	<div class="hl-price-range">
																		<label for="minPrice">Giá thấp nhất</label>
																		<div class="hl-price-input">
																			<input type="number" name="minPrice" id="minPrice"
																				value="<c:out value='${minPrice}'/>" min="0" step="50000"
																				placeholder="Không giới hạn">
																			<span>đ</span>
																		</div>
																		<label for="maxPrice">Giá cao nhất</label>
																		<div class="hl-price-input">
																			<input type="number" name="maxPrice" id="maxPrice"
																				value="<c:out value='${maxPrice}'/>" min="0" step="50000"
																				placeholder="Không giới hạn">
																			<span>đ</span>
																		</div>
																	</div>
																</div>

																<%-- Đánh giá sao --%>
																	<div class="hl-filter-group" id="fgRating">
																		<div class="hl-filter-group__heading">
																			<i class="fa-solid fa-star"></i> Đánh giá
																			tối thiểu
																		</div>
																		<div class="hl-filter-stars" id="filterStars">
																			<label
																				class="hl-star-opt <c:if test='${minRating==0 || empty minRating}'>hl-star-opt--active</c:if>"
																				id="starAll"> <input type="radio"
																					name="minRating" value="0" <c:if
																					test="${minRating==0 || empty minRating}">checked
																				</c:if>>
																				Tất cả
																			</label>
																			<label
																				class="hl-star-opt <c:if test='${minRating==1}'>hl-star-opt--active</c:if>"
																				id="star1"> <input type="radio"
																					name="minRating" value="1" <c:if
																					test="${minRating==1}">checked
																				</c:if>>
																				<span
																					class="hl-star-opt__stars">★</span>
																				1+ điểm
																			</label> <label
																				class="hl-star-opt <c:if test='${minRating==2}'>hl-star-opt--active</c:if>"
																				id="star2"> <input type="radio"
																					name="minRating" value="2" <c:if
																					test="${minRating==2}">checked
																				</c:if>>
																				<span
																					class="hl-star-opt__stars">★★</span>
																				2+ điểm
																			</label> <label
																				class="hl-star-opt <c:if test='${minRating==3}'>hl-star-opt--active</c:if>"
																				id="star3"> <input type="radio"
																					name="minRating" value="3" <c:if
																					test="${minRating==3}">checked
																				</c:if>>
																				<span
																					class="hl-star-opt__stars">★★★</span>
																				3+ điểm
																			</label> <label
																				class="hl-star-opt <c:if test='${minRating==4}'>hl-star-opt--active</c:if>"
																				id="star4"> <input type="radio"
																					name="minRating" value="4" <c:if
																					test="${minRating==4}">checked
																				</c:if>>
																				<span
																					class="hl-star-opt__stars">★★★★</span>
																				4+ điểm
																			</label> <label
																				class="hl-star-opt <c:if test='${minRating==5}'>hl-star-opt--active</c:if>"
																				id="star5"> <input type="radio"
																					name="minRating" value="5" <c:if
																					test="${minRating==5}">checked
																				</c:if>>
																				<span
																					class="hl-star-opt__stars">★★★★★</span>
																				5 điểm
																			</label>
																		</div>
																	</div>

																	<%-- Hạng sao khách sạn --%>
																		<div class="hl-filter-group" id="fgStars">
																			<div class="hl-filter-group__heading">
																				<i class="fa-solid fa-hotel"></i> Hạng
																				sao khách sạn
																			</div>
																			<div class="hl-filter-stars"
																				id="filterHotelStars">
																				<label
																					class="hl-star-opt <c:if test='${minStars==0 || empty minStars}'>hl-star-opt--active</c:if>"
																					id="hstarAll"> <input type="radio"
																						name="minStars" value="0" <c:if
																						test="${minStars==0 || empty minStars}">checked
																					</c:if>>
																					Tất cả
																				</label> <label
																					class="hl-star-opt <c:if test='${minStars==1}'>hl-star-opt--active</c:if>"
																					id="hstar1"> <input type="radio"
																						name="minStars" value="1" <c:if
																						test="${minStars==1}">checked
																					</c:if>> <span
																						class="hl-star-opt__stars">★</span>
																					1 sao
																				</label> <label
																					class="hl-star-opt <c:if test='${minStars==2}'>hl-star-opt--active</c:if>"
																					id="hstar2"> <input type="radio"
																						name="minStars" value="2" <c:if
																						test="${minStars==2}">checked
																					</c:if>> <span
																						class="hl-star-opt__stars">★★</span>
																					2+ sao
																				</label> <label
																					class="hl-star-opt <c:if test='${minStars==3}'>hl-star-opt--active</c:if>"
																					id="hstar3"> <input type="radio"
																						name="minStars" value="3" <c:if
																						test="${minStars==3}">checked
																					</c:if>> <span
																						class="hl-star-opt__stars">★★★</span>
																					3+ sao
																				</label> <label
																					class="hl-star-opt <c:if test='${minStars==4}'>hl-star-opt--active</c:if>"
																					id="hstar4"> <input type="radio"
																						name="minStars" value="4" <c:if
																						test="${minStars==4}">checked
																					</c:if>> <span
																						class="hl-star-opt__stars">★★★★</span>
																					4+ sao
																				</label> <label
																					class="hl-star-opt <c:if test='${minStars==5}'>hl-star-opt--active</c:if>"
																					id="hstar5"> <input type="radio"
																						name="minStars" value="5" <c:if
																						test="${minStars==5}">checked
																					</c:if>> <span
																						class="hl-star-opt__stars">★★★★★</span>
																					5 sao
																				</label>
																			</div>
																		</div>

																		<%-- Sắp xếp --%>
																			<div class="hl-filter-group" id="fgSort">
																				<div class="hl-filter-group__heading">
																					<i
																						class="fa-solid fa-arrow-up-wide-short"></i>
																					Sắp xếp theo
																				</div>
																				<div class="hl-filter-sort"
																					id="filterSort">
																					<label
																						class="hl-sort-opt <c:if test='${empty sortBy}'>hl-sort-opt--active</c:if>"
																						id="sortDefault"> <input
																							type="radio" name="sortBy"
																							value="" <c:if
																							test="${empty sortBy}">checked
																						</c:if>> <i
																							class="fa-solid fa-clock-rotate-left"></i>
																						Mới nhất
																					</label> <label
																						class="hl-sort-opt <c:if test='${sortBy==\"
																						rating\"}'>hl-sort-opt--active
																						</c:if>"
																						id="sortRating"> <input
																							type="radio" name="sortBy"
																							value="rating" <c:if
																							test="${sortBy=='rating'}">checked
																						</c:if>>
																						<i class="fa-solid fa-star"></i>
																						Đánh giá cao
																					</label> <label
																						class="hl-sort-opt <c:if test='${sortBy==\"
																						price_asc\"}'>hl-sort-opt--active
																						</c:if>"
																						id="sortPriceAsc"> <input
																							type="radio" name="sortBy"
																							value="price_asc" <c:if
																							test="${sortBy=='price_asc'}">checked
																						</c:if>> <i
																							class="fa-solid fa-arrow-up"></i>
																						Giá tăng dần
																					</label> <label
																						class="hl-sort-opt <c:if test='${sortBy==\"
																						price_desc\"}'>hl-sort-opt--active
																						</c:if>"
																						id="sortPriceDesc"> <input
																							type="radio" name="sortBy"
																							value="price_desc" <c:if
																							test="${sortBy=='price_desc'}">checked
																						</c:if>> <i
																							class="fa-solid fa-arrow-down"></i>
																						Giá giảm dần
																					</label>
																				</div>
																			</div>

																			<%-- Nút áp dụng --%>
																				<button type="submit"
																					class="hl-filter-apply"
																					id="btnApplyFilter">
																					<i class="fa-solid fa-filter"></i>
																					Áp dụng bộ lọc
																				</button>

																				<%-- Nút xóa bộ lọc --%>
																					<a href="${pageContext.request.contextPath}/hotels"
																						class="hl-filter-reset"
																						id="btnResetFilter"> <i
																							class="fa-solid fa-rotate-left"></i>
																						Xóa bộ lọc
																					</a>

														</form>
													</div>
											</aside>
											<%-- /sidebar --%>

												<%-- ── RESULT LIST (RIGHT) ── --%>
													<main class="hl-results" id="hotelResults">


														<%-- Error message --%>
															<c:if test="${not empty errorMessage}">
																<div class="hl-alert hl-alert--danger" id="errorAlert">
																	<i class="fa-solid fa-circle-exclamation"></i>
																	<c:out value="${errorMessage}" />
																</div>
															</c:if>

															<%-- Results header --%>
																<div class="hl-results__header" id="resultsHeader">
																	<div class="hl-results__count" id="resultsCount">
																		<c:choose>
																			<c:when test="${not empty totalCount}">
																				<span class="hl-results__num">
																					<c:out value="${totalCount}" />
																				</span>
																				<span>khách sạn được tìm thấy</span>
																			</c:when>
																			<c:otherwise>
																				<span>Đang tải kết quả...</span>
																			</c:otherwise>
																		</c:choose>
																	</div>

																	<%-- Active filter badges --%>
																		<div class="hl-results__tags" id="activeTags">
																			<c:if test="${not empty keyword}">
																				<span class="hl-tag" id="tagKeyword"> <i
																						class="fa-solid fa-magnifying-glass"></i>
																					"
																					<c:out value="${keyword}" />"
																				</span>
																			</c:if>
																			<c:if test="${minStars > 0}">
																				<span class="hl-tag" id="tagMinStars">
																					<i class="fa-solid fa-hotel"></i>
																					<c:out value="${minStars}" />★+
																					sao
																				</span>
																			</c:if>
																			<c:if test="${minRating > 0}">
																				<span class="hl-tag" id="tagRating"> <i
																						class="fa-solid fa-star"></i>
																					<c:out value="${minRating}" />+
																					sao
																				</span>
																			</c:if>
																			<c:if test="${not empty checkIn}">
																				<span class="hl-tag" id="tagCheckIn"> <i
																						class="fa-regular fa-calendar-check"></i>
																					Nhận phòng: ${checkIn}
																				</span>
																			</c:if>
																			<c:if test="${not empty checkOut}">
																				<span class="hl-tag" id="tagCheckOut">
																					<i
																						class="fa-regular fa-calendar-xmark"></i>
																					Trả phòng: ${checkOut}
																				</span>
																			</c:if>
																			<c:if test="${minPrice > 0}">
																				<span class="hl-tag" id="tagMinPrice">
																					<i class="fa-solid fa-tag"></i> Từ
																					<fmt:formatNumber
																						value="${minPrice}"
																						type="number" />đ
																				</span>
																			</c:if>
																			<c:if test="${maxPrice > 0}">
																				<span class="hl-tag" id="tagMaxPrice">
																					<i class="fa-solid fa-tag"></i> Đến
																					<fmt:formatNumber
																						value="${maxPrice}"
																						type="number" />đ
																				</span>
																			</c:if>
																		</div>
																</div>

																<%-- ── EMPTY STATE ── --%>
																	<c:if test="${empty hotels}">
																		<div class="hl-empty" id="emptyState">
																			<div class="hl-empty__icon">
																				<i class="fa-solid fa-hotel"></i>
																			</div>
																			<h3 class="hl-empty__title">Không tìm thấy
																				khách sạn</h3>
																			<p class="hl-empty__sub">Thử thay đổi điểm
																				đến, từ khóa hoặc
																				nới lỏng bộ lọc để xem thêm kết quả.</p>
																			<a href="${pageContext.request.contextPath}/hotels"
																				class="hl-empty__cta"
																				id="btnResetEmpty"> <i
																					class="fa-solid fa-rotate-left"></i>
																				Xem tất cả khách sạn
																			</a>
																		</div>
																	</c:if>

																	<%-- ── HOTEL RESULT CARDS ── --%>
																		<c:if test="${not empty hotels}">
																			<div class="hl-card-list"
																				id="hotelCardList">
																				<%-- Tìm điểm đánh giá cao nhất để gắn
																					badge --%>
																					<c:set var="maxRating" value="0" />
																					<c:forEach var="h"
																						items="${hotels}">
																						<c:if
																							test="${h.avgRating > maxRating}">
																							<c:set var="maxRating"
																								value="${h.avgRating}" />
																						</c:if>
																					</c:forEach>

																					<c:forEach var="hotel"
																						items="${hotels}"
																						varStatus="loop">
																						<article class="hl-card"
																							id="hotelCard${hotel.id}">
																							<%-- Image --%>
																								<a href="${pageContext.request.contextPath}/hotels/detail?id=${hotel.id}"
																									class="hl-card__img-wrap"
																									tabindex="-1">
																									<c:choose>
																										<c:when
																											test="${not empty hotel.primaryImage}">
																											<img class="hl-card__img"
																												src="${pageContext.request.contextPath}${hotel.primaryImage}"
																												alt="<c:out value='${hotel.name}'/>"
																												loading="lazy"
																												onload="this.style.opacity=1"
																												onerror="this.closest('.hl-card__img-wrap').innerHTML='<div class=\'hl-card__img-ph\'>
																												<i class=\'fa-solidfa-hotel\'></i>
																												</div>'">
																										</c:when>
																										<c:otherwise>
																											<div
																												class="hl-card__img-ph">
																												<i
																													class="fa-solid fa-hotel"></i>
																											</div>
																										</c:otherwise>
																									</c:choose>


																									<c:if
																										test="${maxRating > 0 && hotel.avgRating == maxRating && loop.first}">
																										<span
																											class="hl-card__badge hl-card__badge--top"
																											id="badgeTop${hotel.id}">
																											<i
																												class="fa-solid fa-trophy"></i>Lựa
																											chọn hàng
																											đầu
																										</span>
																									</c:if>
																								</a>

																								<%-- Info --%>
																									<div
																										class="hl-card__body">

																										<%-- Name &
																											location
																											--%>
																											<div
																												class="hl-card__meta">
																												<h2
																													class="hl-card__name">
																													<a href="${pageContext.request.contextPath}/hotels/detail?id=${hotel.id}"
																														id="hotelLink${hotel.id}">
																														<c:out
																															value="${hotel.name}" />
																													</a>
																												</h2>
																												<p class="hl-card__location"
																													id="hotelLoc${hotel.id}">
																													<i
																														class="fa-solid fa-location-dot"></i>
																													<c:out
																														value="${hotel.areaName}" />
																													<c:if
																														test="${not empty hotel.address}">
																														&nbsp;—&nbsp;
																														<c:out
																															value="${hotel.address}" />
																													</c:if>
																												</p>
																											</div>

																											<%-- Stars
																												--%>
																												<div class="hl-card__stars"
																													id="hotelStars${hotel.id}">
																													<c:if
																														test="${hotel.starRating > 0}">
																														<c:forEach
																															begin="1"
																															end="${hotel.starRating}">
																															<span
																																class="hl-card__star">★</span>
																														</c:forEach>
																													</c:if>
																												</div>

																												<%-- Review
																													score
																													--%>
																													<div class="hl-card__review"
																														id="hotelReview${hotel.id}">
																														<c:if
																															test="${hotel.avgRating > 0}">
																															<span
																																class="hl-card__score"
																																id="score${hotel.id}">
																																<c:out
																																	value="${hotel.avgRating}" />
																															</span>
																															<div
																																class="hl-card__score-info">
																																<c:choose>
																																	<c:when
																																		test="${hotel.avgRating >= 4.5}">
																																		<span
																																			class="hl-card__verdict hl-card__verdict--great">Xuất
																																			sắc</span>
																																	</c:when>
																																	<c:when
																																		test="${hotel.avgRating >= 4.0}">
																																		<span
																																			class="hl-card__verdict hl-card__verdict--good">Rất
																																			tốt</span>
																																	</c:when>
																																	<c:when
																																		test="${hotel.avgRating >= 3.0}">
																																		<span
																																			class="hl-card__verdict hl-card__verdict--ok">Tốt</span>
																																	</c:when>
																																	<c:otherwise>
																																		<span
																																			class="hl-card__verdict">Bình
																																			thường</span>
																																	</c:otherwise>
																																</c:choose>
																																<c:if
																																	test="${hotel.reviewCount > 0}">
																																	<span
																																		class="hl-card__review-count"
																																		id="reviewCount${hotel.id}">
																																		<c:out
																																			value="${hotel.reviewCount}" />
																																		đánh
																																		giá
																																	</span>
																																</c:if>
																															</div>
																														</c:if>
																													</div>

																													<%-- Description
																														snippet
																														--%>
																														<c:if
																															test="${not empty hotel.description}">
																															<p class="hl-card__desc"
																																id="hotelDesc${hotel.id}">
																																<c:out
																																	value="${hotel.description}" />
																															</p>
																														</c:if>

																														<%-- Amenity
																															chips
																															--%>
																															<div class="hl-card__amenities"
																																id="hotelAmenities${hotel.id}">
																																<span
																																	class="hl-chip"><i
																																		class="fa-solid fa-wifi"></i>
																																	Wi-Fi</span>
																																<span
																																	class="hl-chip"><i
																																		class="fa-solid fa-snowflake"></i>
																																	Điều
																																	hòa</span>
																																<span
																																	class="hl-chip"><i
																																		class="fa-solid fa-car"></i>
																																	Đỗ
																																	xe</span>
																															</div>

																									</div>
																									<%-- /body --%>

																										<%-- Price & CTA
																											--%>
																											<div class="hl-card__price"
																												id="hotelPrice${hotel.id}">

																												<div
																													class="hl-card__price-row">
																													<div>
																														<div
																															class="hl-card__price-label">
																															Giá
																															từ
																														</div>
																														<div class="hl-card__price-value"
																															id="priceVal${hotel.id}">
																															<c:choose>
																																<c:when
																																	test="${not empty hotel.minPrice}">
																																	<fmt:formatNumber
																																		value="${hotel.minPrice}"
																																		type="number"
																																		groupingUsed="true"
																																		maxFractionDigits="0" />
																																	<span
																																		class="hl-card__price-unit">đ/đêm</span>
																																</c:when>
																																<c:otherwise>
																																	<span
																																		class="hl-card__price-contact">Liên
																																		hệ</span>
																																</c:otherwise>
																															</c:choose>
																														</div>
																													</div>
																													<c:choose>
																														<c:when
																															test="${hotel.autoAccept}">
																															<span
																																class="hl-card__badge-sm hl-card__badge-sm--instant"
																																id="badgeInstant${hotel.id}"><i
																																	class="fa-solid fa-bolt"></i>
																																Tự
																																động
																															</span>
																														</c:when>
																														<c:otherwise>
																															<span
																																class="hl-card__badge-sm hl-card__badge-sm--review"
																																id="badgeReview${hotel.id}"><i
																																	class="fa-solid fa-hourglass-half"></i>
																																Xét
																																duyệt
																															</span>
																														</c:otherwise>
																													</c:choose>
																												</div>

																												<a href="${pageContext.request.contextPath}/hotels/detail?id=${hotel.id}&checkIn=${checkIn}&checkOut=${checkOut}"
																													class="hl-card__cta"
																													id="ctaHotel${hotel.id}">
																													Xem
																													phòng
																													trống
																													<i
																														class="fa-solid fa-arrow-right"></i>
																												</a>

																											</div>
																											<%-- /price
																												--%>

																						</article>

																					</c:forEach>
																			</div>
																			<%-- /hotel-card-list --%>

																				<%-- ── PAGINATION ── --%>
																					<c:if test="${totalPages > 1}">
																						<nav class="hl-pagination"
																							id="paginationNav"
																							aria-label="Phân trang kết quả">
																							<ul
																								class="hl-pagination__list">

																								<%-- Prev --%>
																									<c:choose>
																										<c:when
																											test="${currentPage > 1}">
																											<li
																												class="hl-pagination__item">
																												<a class="hl-pagination__link"
																													href="?areaId=${selectedAreaId}&keyword=${keyword}&checkIn=${checkIn}&checkOut=${checkOut}&minPrice=${minPrice}&maxPrice=${maxPrice}&minRating=${minRating}&minStars=${minStars}&sortBy=${sortBy}&page=${currentPage-1}"
																													id="pgPrev">
																													<i
																														class="fa-solid fa-chevron-left"></i>
																													Trước
																												</a>
																											</li>
																										</c:when>
																										<c:otherwise>
																											<li
																												class="hl-pagination__item hl-pagination__item--disabled">
																												<span
																													class="hl-pagination__link">
																													<i
																														class="fa-solid fa-chevron-left"></i>
																													Trước
																												</span>
																											</li>
																										</c:otherwise>
																									</c:choose>

																									<%-- Page numbers
																										(window of 5)
																										--%>
																										<c:forEach
																											begin="1"
																											end="${totalPages}"
																											var="p">
																											<c:choose>
																												<c:when
																													test="${p == currentPage}">
																													<li
																														class="hl-pagination__item hl-pagination__item--active">
																														<span
																															class="hl-pagination__link"
																															id="pgCurrent${p}">${p}</span>
																													</li>
																												</c:when>
																												<c:when
																													test="${p == 1 || p == totalPages || (p >= currentPage - 2 && p <= currentPage + 2)}">
																													<li
																														class="hl-pagination__item">
																														<a class="hl-pagination__link"
																															href="?areaId=${selectedAreaId}&keyword=${keyword}&checkIn=${checkIn}&checkOut=${checkOut}&minPrice=${minPrice}&maxPrice=${maxPrice}&minRating=${minRating}&minStars=${minStars}&sortBy=${sortBy}&page=${p}"
																															id="pgNum${p}">${p}</a>
																													</li>
																												</c:when>
																												<c:when
																													test="${p == currentPage - 3 || p == currentPage + 3}">
																													<li
																														class="hl-pagination__item hl-pagination__item--ellipsis">
																														<span
																															class="hl-pagination__link">…</span>
																													</li>
																												</c:when>
																											</c:choose>
																										</c:forEach>

																										<%-- Next --%>
																											<c:choose>
																												<c:when
																													test="${currentPage < totalPages}">
																													<li
																														class="hl-pagination__item">
																														<a class="hl-pagination__link"
																															href="?areaId=${selectedAreaId}&keyword=${keyword}&checkIn=${checkIn}&checkOut=${checkOut}&minPrice=${minPrice}&maxPrice=${maxPrice}&minRating=${minRating}&minStars=${minStars}&sortBy=${sortBy}&page=${currentPage+1}"
																															id="pgNext">
																															Tiếp
																															<i
																																class="fa-solid fa-chevron-right"></i>
																														</a>
																													</li>
																												</c:when>
																												<c:otherwise>
																													<li
																														class="hl-pagination__item hl-pagination__item--disabled">
																														<span
																															class="hl-pagination__link">
																															Tiếp
																															<i
																																class="fa-solid fa-chevron-right"></i>
																														</span>
																													</li>
																												</c:otherwise>
																											</c:choose>

																							</ul>

																							<div class="hl-pagination__info"
																								id="pgInfo">
																								Trang <strong>
																									<c:out
																										value="${currentPage}" />
																								</strong> /
																								<c:out
																									value="${totalPages}" />
																							</div>
																						</nav>
																					</c:if>
																					<%-- /pagination --%>

																		</c:if>
																		<%-- /not empty hotels --%>

													</main>
													<%-- /results --%>

									</div>
								</div>
								<%-- /hl-page --%>

									<%-- ═══════════ FOOTER ═══════════ --%>
										<jsp:include page="/views/common/footer.jsp" />

										<%-- ═══════════ PAGE SCRIPTS ═══════════ --%>
											<script>
												(function () {

													/* ── Sidebar mobile toggle ── */
													var toggleBtn = document.getElementById('sidebarToggleBtn');
													var sidebarBody = document.getElementById('sidebarBody');
													var chevron = document.getElementById('sidebarChevron');

													if (toggleBtn && sidebarBody) {
														toggleBtn.addEventListener('click', function () {
															var open = sidebarBody.classList
																.toggle('hl-sidebar__body--open');
															toggleBtn.setAttribute('aria-expanded', open);
															if (chevron) {
																chevron.style.transform = open ? 'rotate(180deg)' : '';
															}
														});
													}

													/* ── Auto-submit filter on radio change ── */
													var filterForm = document.getElementById('filterForm');
													if (filterForm) {
														var radios = filterForm.querySelectorAll('input[type="radio"]');
														radios.forEach(function (r) {
															r.addEventListener('change', function () {
																filterForm.submit();
															});
														});
													}

													/* ── Star option active highlight ── */
													var starOpts = document
														.querySelectorAll('.hl-star-opt, .hl-sort-opt');
													starOpts
														.forEach(function (label) {
															var input = label.querySelector('input[type="radio"]');
															if (input) {
																input
																	.addEventListener(
																		'change',
																		function () {
																			var group = input.name;
																			document
																				.querySelectorAll(
																					'input[name="'
																					+ group
																					+ '"]')
																				.forEach(
																					function (r) {
																						var lbl = r
																							.closest('.hl-star-opt, .hl-sort-opt');
																						if (lbl) {
																							lbl.classList
																								.toggle(
																									'hl-star-opt--active',
																									r.checked);
																							lbl.classList
																								.toggle(
																									'hl-sort-opt--active',
																									r.checked);
																						}
																					});
																		});
															}
														});

													/* ── Date validation on search form ── */
													var searchForm = document.getElementById('hotelSearchForm');
													if (searchForm) {
														searchForm
															.addEventListener(
																'submit',
																function (e) {
																	var minPriceField = document.getElementById('minPrice');
																	var maxPriceField = document.getElementById('maxPrice');
																	var minP = parseFloat(minPriceField ? minPriceField.value : '') || 0;
																	var maxP = parseFloat(maxPriceField ? maxPriceField.value : '') || 0;
																	if (maxP > 0 && minP > maxP) {
																		e.preventDefault();
																		alert('Giá tối thiểu không được lớn hơn giá tối đa!');
																		if (minPriceField) minPriceField.focus();
																		return;
																	}

																	var ci = document.getElementById('checkIn').value;
																	var co = document.getElementById('checkOut').value;
																	if (ci && co && co <= ci) {
																		e.preventDefault();
																		alert('Ngày trả phòng phải sau ngày nhận phòng!');
																		document.getElementById('checkOut').focus();
																		return;
																	}
																	document.getElementById('searchMinPrice').value = minPriceField ? minPriceField.value : '';
																	document.getElementById('searchMaxPrice').value = maxPriceField ? maxPriceField.value : '';
																});

														var checkInInput = document.getElementById('checkIn');
														var checkOutInput = document.getElementById('checkOut');

														if (checkInInput && checkOutInput) {
															var today = new Date().toISOString().split('T')[0];
															checkInInput.setAttribute('min', today);

															checkInInput.addEventListener('change', function () {
																var minOut = new Date(this.value);
																minOut.setDate(minOut.getDate() + 1);
																var minOutStr = minOut.toISOString().split('T')[0];
																checkOutInput.setAttribute('min', minOutStr);
																if (checkOutInput.value && checkOutInput.value <= this.value) {
																	checkOutInput.value = minOutStr;
																}
															});
														}
													}

													/* ── Animate cards on page load ── */
													var cards = document.querySelectorAll('.hl-card');
													cards.forEach(function (card, i) {
														card.style.animationDelay = (i * 0.06) + 's';
														card.classList.add('hl-card--animate');
													});

												})();
											</script>


			</body>

			</html>
