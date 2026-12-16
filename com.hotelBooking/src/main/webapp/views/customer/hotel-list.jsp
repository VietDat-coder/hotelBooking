<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html>
<html lang="vi">

<head>
	<%@ include file="/views/common/head.jsp" %>
	<title>HotelBook - Đặt phòng khách sạn trực tuyến</title>
	<meta name="description"
		content="Tìm và đặt phòng khách sạn tốt nhất với giá ưu đãi. So sánh hàng trăm khách sạn, xem đánh giá thực từ khách hàng.">
	<%@ include file="/views/customer/customer-style.jspf" %>
</head>

<body>
	<jsp:include page="/views/common/navbar.jsp" />

	<%-- Compact Search Header Strip --%>
	<section class="bk-hero" style="padding: 22px 20px 58px;">
		<div class="bk-hero__inner">
			<div style="font-size: 0.85rem; color: rgba(255,255,255,0.82); margin-bottom: 6px;">
				<a href="${pageContext.request.contextPath}/home" style="color: #99f6e4; text-decoration: none;">Trang chủ</a>
				<span> / </span>
				<span>Danh sách khách sạn</span>
			</div>
			<h1 class="bk-hero__title" style="font-size: clamp(1.45rem, 2.6vw, 2rem); margin-bottom: 0;">
				Tìm kiếm &amp; lọc chỗ nghỉ phù hợp
			</h1>
		</div>
	</section>

	<%-- Floating Search Bar --%>
	<div class="bk-search-wrap" style="margin-top: -36px;">
		<form method="get" action="${pageContext.request.contextPath}/hotels" class="bk-search-form" id="hotelSearchForm">
			<input type="hidden" name="minPrice" id="searchMinPrice" value="<c:out value='${minPrice}'/>">
			<input type="hidden" name="maxPrice" id="searchMaxPrice" value="<c:out value='${maxPrice}'/>">
			<input type="hidden" name="sortBy" value="<c:out value='${sortBy}'/>">
			<input type="hidden" name="hotelTypeId" value="${selectedHotelTypeId}">

			<div class="bk-search-grid">
				<%-- Area Select --%>
				<div class="bk-search-cell" id="sfArea">
					<i class="fa-solid fa-location-dot bk-search-cell__icon" aria-hidden="true"></i>
					<div class="bk-search-cell__content">
						<label class="bk-search-cell__label" for="areaId">Bạn muốn đến đâu?</label>
						<select name="areaId" id="areaId" class="bk-search-cell__input">
							<option value="0">Tất cả khu vực</option>
							<c:if test="${not empty areas}">
								<c:forEach var="area" items="${areas}">
									<option value="${area.id}" <c:if test="${area.id == selectedAreaId}">selected</c:if>>
										<c:out value="${area.name}" />
									</option>
								</c:forEach>
							</c:if>
						</select>
					</div>
				</div>

				<%-- Keyword --%>
				<div class="bk-search-cell" id="sfKeyword">
					<i class="fa-solid fa-bed bk-search-cell__icon" aria-hidden="true"></i>
					<div class="bk-search-cell__content">
						<label class="bk-search-cell__label" for="keyword">Tên khách sạn hoặc địa chỉ</label>
						<input type="text" name="keyword" id="keyword" class="bk-search-cell__input"
							value="<c:out value='${keyword}'/>" placeholder="Nhập tên khách sạn, quận...">
					</div>
				</div>

				<%-- Check-in --%>
				<div class="bk-search-cell" id="sfCheckIn">
					<i class="fa-regular fa-calendar-check bk-search-cell__icon" aria-hidden="true"></i>
					<div class="bk-search-cell__content">
						<label class="bk-search-cell__label" for="checkIn">Ngày nhận phòng</label>
						<input type="date" name="checkIn" id="checkIn" class="bk-search-cell__input"
							value="<c:out value='${checkIn}'/>">
					</div>
				</div>

				<%-- Check-out --%>
				<div class="bk-search-cell" id="sfCheckOut">
					<i class="fa-regular fa-calendar-xmark bk-search-cell__icon" aria-hidden="true"></i>
					<div class="bk-search-cell__content">
						<label class="bk-search-cell__label" for="checkOut">Ngày trả phòng</label>
						<input type="date" name="checkOut" id="checkOut" class="bk-search-cell__input"
							value="<c:out value='${checkOut}'/>">
					</div>
				</div>

				<button type="submit" class="bk-search-btn" id="btnSearch">
					<i class="fa-solid fa-magnifying-glass"></i>
					<span>Tìm</span>
				</button>
			</div>
		</form>
	</div>

	<%-- Main Search Results and Left Filter Sidebar --%>
	<div class="bk-container bk-results-section">
		<div class="bk-results-layout">
			<%-- Left Sidebar Filter --%>
			<aside class="bk-sidebar" id="filterSidebar">
				<div class="bk-sidebar__header">
					<span>Chọn lọc theo:</span>
					<button class="btn btn-sm btn-outline-primary d-lg-none" id="sidebarToggleBtn" type="button"
						aria-expanded="false" aria-controls="sidebarBody">
						<i class="fa-solid fa-sliders"></i>
					</button>
				</div>

				<div class="hl-sidebar__body" id="sidebarBody">
					<form method="get" action="${pageContext.request.contextPath}/hotels" id="filterForm">
						<input type="hidden" name="areaId" value="${selectedAreaId}">
						<input type="hidden" name="keyword" value="<c:out value='${keyword}'/>">
						<input type="hidden" name="checkIn" value="<c:out value='${checkIn}'/>">
						<input type="hidden" name="checkOut" value="<c:out value='${checkOut}'/>">
						<input type="hidden" name="sortBy" value="<c:out value='${sortBy}'/>">
						<input type="hidden" name="hotelTypeId" value="${selectedHotelTypeId}">
						<input type="hidden" name="page" value="1">

						<%-- Budget Filter --%>
						<div class="bk-filter-box" id="fgPrice">
							<div class="bk-filter-box__title">Ngân sách của bạn (mỗi đêm)</div>
							<div class="bk-budget-inputs">
								<div class="bk-budget-field">
									<label for="minPrice">Tối thiểu (đ)</label>
									<input type="number" name="minPrice" id="minPrice" value="<c:out value='${minPrice}'/>"
										min="0" step="50000" placeholder="0">
								</div>
								<div class="bk-budget-field">
									<label for="maxPrice">Tối đa (đ)</label>
									<input type="number" name="maxPrice" id="maxPrice" value="<c:out value='${maxPrice}'/>"
										min="0" step="50000" placeholder="Không giới hạn">
								</div>
							</div>
							<div class="bk-quick-budgets">
								<button type="button" class="bk-quick-budget-btn" data-min="0" data-max="800000">Dưới 800k</button>
								<button type="button" class="bk-quick-budget-btn" data-min="800000" data-max="1500000">800k - 1.5tr</button>
								<button type="button" class="bk-quick-budget-btn" data-min="1500000" data-max="">Trên 1.5tr</button>
							</div>
						</div>

						<%-- Hotel Star Rating --%>
						<div class="bk-filter-box" id="fgStars">
							<div class="bk-filter-box__title">Xếp hạng chỗ nghỉ</div>
							<div class="bk-check-list" id="filterHotelStars">
								<label class="bk-check-item">
									<input type="radio" name="minStars" value="0" <c:if test="${minStars==0 || empty minStars}">checked</c:if>>
									<span>Tất cả hạng sao</span>
								</label>
								<label class="bk-check-item">
									<input type="radio" name="minStars" value="5" <c:if test="${minStars==5}">checked</c:if>>
									<span>5 sao</span>
								</label>
								<label class="bk-check-item">
									<input type="radio" name="minStars" value="4" <c:if test="${minStars==4}">checked</c:if>>
									<span>4 sao</span>
								</label>
								<label class="bk-check-item">
									<input type="radio" name="minStars" value="3" <c:if test="${minStars==3}">checked</c:if>>
									<span>3 sao</span>
								</label>
								<label class="bk-check-item">
									<input type="radio" name="minStars" value="2" <c:if test="${minStars==2}">checked</c:if>>
									<span>2 sao</span>
								</label>
								<label class="bk-check-item">
									<input type="radio" name="minStars" value="1" <c:if test="${minStars==1}">checked</c:if>>
									<span>1 sao</span>
								</label>
							</div>
						</div>

						<%-- Guest Review Score --%>
						<div class="bk-filter-box" id="fgRating">
							<div class="bk-filter-box__title">Điểm đánh giá của khách</div>
							<div class="bk-check-list" id="filterStars">
								<label class="bk-check-item">
									<input type="radio" name="minRating" value="0" <c:if test="${minRating==0 || empty minRating}">checked</c:if>>
									<span>Tất cả đánh giá</span>
								</label>
								<label class="bk-check-item">
									<input type="radio" name="minRating" value="5" <c:if test="${minRating==5}">checked</c:if>>
									<span>Tuyệt hảo: 5.0</span>
								</label>
								<label class="bk-check-item">
									<input type="radio" name="minRating" value="4" <c:if test="${minRating==4}">checked</c:if>>
									<span>Rất tốt: 4.0+</span>
								</label>
								<label class="bk-check-item">
									<input type="radio" name="minRating" value="3" <c:if test="${minRating==3}">checked</c:if>>
									<span>Tốt: 3+</span>
								</label>
								<label class="bk-check-item">
									<input type="radio" name="minRating" value="2" <c:if test="${minRating==2}">checked</c:if>>
									<span>Trung bình</span>
								</label>
							</div>
						</div>

						<div class="bk-filter-actions">
							<button type="submit" class="bk-btn-primary" id="btnApplyFilter">
								<i class="fa-solid fa-filter"></i> Áp dụng bộ lọc
							</button>
							<a href="${pageContext.request.contextPath}/hotels" class="bk-btn-ghost" id="btnResetFilter">
								Xóa bộ lọc
							</a>
						</div>
					</form>
				</div>
			</aside>

			<%-- Right Results Column --%>
			<main id="hotelResults">
				<c:if test="${not empty errorMessage}">
					<div class="hl-alert hl-alert--danger" id="errorAlert">
						<i class="fa-solid fa-circle-exclamation"></i>
						<c:out value="${errorMessage}" />
					</div>
				</c:if>

				<div class="bk-results-top">
					<div class="bk-results-top__row">
						<h2 class="bk-results-heading" id="resultsCount">
							<c:choose>
								<c:when test="${not empty totalCount}">
									<c:out value="${totalCount}" /> chỗ nghỉ được tìm thấy
								</c:when>
								<c:otherwise>
									Đang tải kết quả...
								</c:otherwise>
							</c:choose>
						</h2>
						<span class="bk-saved-counter" id="savedCounter" style="display:none;">
							<i class="fa-solid fa-heart"></i> Đã lưu <strong id="savedCounterNum">0</strong> chỗ nghỉ
						</span>
					</div>

					<%-- Booking.com Sort Tabs --%>
					<div class="bk-sort-bar" role="tablist" aria-label="Sắp xếp kết quả">
						<a href="?areaId=${selectedAreaId}&amp;hotelTypeId=${selectedHotelTypeId}&amp;keyword=${keyword}&amp;checkIn=${checkIn}&amp;checkOut=${checkOut}&amp;minPrice=${minPrice}&amp;maxPrice=${maxPrice}&amp;minRating=${minRating}&amp;minStars=${minStars}&amp;sortBy=&amp;page=1"
							class="bk-sort-tab <c:if test='${empty sortBy}'>bk-sort-tab--active</c:if>">
							Lựa chọn hàng đầu của chúng tôi
						</a>
						<a href="?areaId=${selectedAreaId}&amp;hotelTypeId=${selectedHotelTypeId}&amp;keyword=${keyword}&amp;checkIn=${checkIn}&amp;checkOut=${checkOut}&amp;minPrice=${minPrice}&amp;maxPrice=${maxPrice}&amp;minRating=${minRating}&amp;minStars=${minStars}&amp;sortBy=price_asc&amp;page=1"
							class="bk-sort-tab <c:if test='${sortBy == "price_asc"}'>bk-sort-tab--active</c:if>">
							Giá (ưu tiên thấp nhất)
						</a>
						<a href="?areaId=${selectedAreaId}&amp;hotelTypeId=${selectedHotelTypeId}&amp;keyword=${keyword}&amp;checkIn=${checkIn}&amp;checkOut=${checkOut}&amp;minPrice=${minPrice}&amp;maxPrice=${maxPrice}&amp;minRating=${minRating}&amp;minStars=${minStars}&amp;sortBy=price_desc&amp;page=1"
							class="bk-sort-tab <c:if test='${sortBy == "price_desc"}'>bk-sort-tab--active</c:if>">
							Giá (ưu tiên cao nhất)
						</a>
						<a href="?areaId=${selectedAreaId}&amp;hotelTypeId=${selectedHotelTypeId}&amp;keyword=${keyword}&amp;checkIn=${checkIn}&amp;checkOut=${checkOut}&amp;minPrice=${minPrice}&amp;maxPrice=${maxPrice}&amp;minRating=${minRating}&amp;minStars=${minStars}&amp;sortBy=rating&amp;page=1"
							class="bk-sort-tab <c:if test='${sortBy == "rating"}'>bk-sort-tab--active</c:if>">
							Xếp hạng đánh giá cao nhất
						</a>
					</div>

					<%-- Active filter tags --%>
					<div class="bk-active-tags" id="activeTags">
						<c:if test="${not empty keyword}">
							<span class="bk-tag"><i class="fa-solid fa-magnifying-glass"></i> "<c:out value="${keyword}" />"</span>
						</c:if>
						<c:if test="${minStars > 0}">
							<span class="bk-tag"><i class="fa-solid fa-star"></i> Từ <c:out value="${minStars}" /> sao</span>
						</c:if>
						<c:if test="${minRating > 0}">
							<span class="bk-tag"><i class="fa-solid fa-thumbs-up"></i> Điểm <c:out value="${minRating}" />+</span>
						</c:if>
						<c:if test="${not empty checkIn}">
							<span class="bk-tag"><i class="fa-regular fa-calendar"></i> <c:out value="${checkIn}" /> - <c:out value="${checkOut}" /></span>
						</c:if>
						<c:if test="${not empty minPriceValue && minPriceValue > 0}">
							<span class="bk-tag">Từ <fmt:formatNumber value="${minPriceValue}" type="number" />đ</span>
						</c:if>
						<c:if test="${not empty maxPriceValue && maxPriceValue > 0}">
							<span class="bk-tag">Đến <fmt:formatNumber value="${maxPriceValue}" type="number" />đ</span>
						</c:if>
					</div>
				</div>

				<%-- Empty State --%>
				<c:if test="${empty hotels}">
					<div class="hl-empty" id="emptyState">
						<div class="hl-empty__icon"><i class="fa-solid fa-hotel"></i></div>
						<h3 class="hl-empty__title">Không tìm thấy chỗ nghỉ phù hợp</h3>
						<p class="hl-empty__sub">Thử thay đổi khu vực, từ khóa hoặc nới lỏng bộ lọc ngân sách để xem thêm kết quả.</p>
						<a href="${pageContext.request.contextPath}/hotels" class="hl-empty__cta" id="btnResetEmpty">
							<i class="fa-solid fa-rotate-left"></i> Xem tất cả chỗ nghỉ
						</a>
					</div>
				</c:if>

				<%-- Hotel Cards List --%>
				<c:if test="${not empty hotels}">
					<c:set var="maxRating" value="0" />
					<c:forEach var="h" items="${hotels}">
						<c:if test="${h.avgRating > maxRating}">
							<c:set var="maxRating" value="${h.avgRating}" />
						</c:if>
					</c:forEach>

					<div class="bk-card-list" id="hotelCardList">
						<c:forEach var="hotel" items="${hotels}" varStatus="loop">
							<c:set var="cardImgUrl" value="" />
							<c:if test="${not empty hotel.primaryImage}">
								<c:choose>
									<c:when test="${fn:startsWith(hotel.primaryImage, 'http')}">
										<c:set var="cardImgUrl" value="${hotel.primaryImage}" />
									</c:when>
									<c:otherwise>
										<c:set var="cardImgUrl" value="${pageContext.request.contextPath}${hotel.primaryImage}" />
									</c:otherwise>
								</c:choose>
							</c:if>

							<article class="bk-hotel-card" id="hotelCard${hotel.id}">
								<div class="bk-hotel-card__media">
									<a href="${pageContext.request.contextPath}/hotels/detail?id=${hotel.id}&amp;checkIn=${checkIn}&amp;checkOut=${checkOut}"
										tabindex="-1">
										<c:choose>
											<c:when test="${not empty cardImgUrl}">
												<img class="bk-hotel-card__img" src="${cardImgUrl}" alt="<c:out value='${hotel.name}'/>"
													loading="lazy" onload="this.classList.add('loaded')"
													onerror="this.onerror=null;this.src='${pageContext.request.contextPath}/static/images/no-image.svg';this.classList.add('loaded')">
											</c:when>
											<c:otherwise>
												<div class="bk-hotel-card__img-ph"><i class="fa-solid fa-hotel"></i></div>
											</c:otherwise>
										</c:choose>
									</a>
									<c:if test="${maxRating > 0 && hotel.avgRating == maxRating && loop.first}">
										<span class="bk-hotel-card__badge" id="badgeTop${hotel.id}">Lựa chọn hàng đầu</span>
									</c:if>
									<button type="button" class="bk-wish-btn" data-hotel-id="${hotel.id}"
										aria-label="Lưu vào danh sách yêu thích" title="Lưu chỗ nghỉ">
										<i class="fa-regular fa-heart"></i>
									</button>
								</div>

								<div class="bk-hotel-card__info">
									<div class="bk-hotel-card__title-row">
										<h3 class="bk-hotel-card__name">
											<a href="${pageContext.request.contextPath}/hotels/detail?id=${hotel.id}&amp;checkIn=${checkIn}&amp;checkOut=${checkOut}"
												id="hotelLink${hotel.id}">
												<c:out value="${hotel.name}" />
											</a>
										</h3>
										<div class="bk-stars" id="hotelStars${hotel.id}">
											<c:if test="${hotel.starRating > 0}">
												<c:forEach begin="1" end="${hotel.starRating}">
													<i class="fa-solid fa-star"></i>
												</c:forEach>
											</c:if>
										</div>
									</div>

									<p class="bk-hotel-card__loc" id="hotelLoc${hotel.id}">
										<i class="fa-solid fa-location-dot"></i>
										<c:out value="${hotel.areaName}" />
										<c:if test="${not empty hotel.address}">
											<span> - <c:out value="${hotel.address}" /></span>
										</c:if>
									</p>

									<div class="bk-hotel-card__perks" id="hotelAmenities${hotel.id}">
										<c:choose>
											<c:when test="${hotel.autoAccept}">
												<span class="bk-perk-pill bk-perk-pill--green" id="badgeInstant${hotel.id}">
													<i class="fa-solid fa-bolt"></i> Xác nhận tức thì
												</span>
											</c:when>
											<c:otherwise>
												<span class="bk-perk-pill bk-perk-pill--neutral" id="badgeReview${hotel.id}">
													<i class="fa-solid fa-clock"></i> Chờ xác nhận
												</span>
											</c:otherwise>
										</c:choose>

										<c:set var="hotelAmens" value="${hotelAmenitiesMap[hotel.id]}" />
										<c:if test="${not empty hotelAmens}">
											<c:forEach var="amen" items="${hotelAmens}" begin="0" end="3">
												<span class="bk-perk-pill bk-perk-pill--neutral">
													<i class="fa-solid fa-check"></i> <c:out value="${amen}" />
												</span>
											</c:forEach>
										</c:if>
									</div>

									<c:if test="${not empty hotel.description}">
										<p class="bk-hotel-card__desc" id="hotelDesc${hotel.id}">
											<c:out value="${hotel.description}" />
										</p>
									</c:if>

									<div class="bk-hotel-card__times">
										<c:if test="${not empty hotel.checkInTime}">
											<span><i class="fa-regular fa-clock"></i> Nhận phòng: <c:out value="${hotel.checkInTime}" /></span>
										</c:if>
										<c:if test="${not empty hotel.checkOutTime}">
											<span><i class="fa-regular fa-clock"></i> Trả phòng: <c:out value="${hotel.checkOutTime}" /></span>
										</c:if>
									</div>
								</div>

								<div class="bk-hotel-card__aside" id="hotelPrice${hotel.id}">
									<div class="bk-rating-box" id="hotelReview${hotel.id}">
										<c:if test="${hotel.avgRating > 0}">
											<div class="bk-rating-text">
												<strong>
													<c:choose>
														<c:when test="${hotel.avgRating >= 4.5}">Xuất sắc</c:when>
														<c:when test="${hotel.avgRating >= 4.0}">Rất tốt</c:when>
														<c:when test="${hotel.avgRating >= 3.0}">Tốt</c:when>
														<c:otherwise>Khá</c:otherwise>
													</c:choose>
												</strong>
												<c:if test="${hotel.reviewCount > 0}">
													<span id="reviewCount${hotel.id}"><c:out value="${hotel.reviewCount}" /> đánh giá</span>
												</c:if>
											</div>
											<span class="bk-score-badge" id="score${hotel.id}">
												<c:out value="${hotel.avgRating}" />
											</span>
										</c:if>
									</div>

									<div class="bk-price-block">
										<div class="bk-price-block__note">1 đêm, giá từ</div>
										<div class="bk-price-block__val" id="priceVal${hotel.id}">
											<c:choose>
												<c:when test="${not empty hotel.minPrice}">
													<fmt:formatNumber value="${hotel.minPrice}" type="number" groupingUsed="true" maxFractionDigits="0" /> đ
												</c:when>
												<c:otherwise>Liên hệ</c:otherwise>
											</c:choose>
										</div>
										<div class="bk-price-block__tax">Không phí đặt phòng</div>
										<a href="${pageContext.request.contextPath}/hotels/detail?id=${hotel.id}&amp;checkIn=${checkIn}&amp;checkOut=${checkOut}"
											class="bk-price-block__cta" id="ctaHotel${hotel.id}">
											Xem chỗ trống <i class="fa-solid fa-chevron-right"></i>
										</a>
									</div>
								</div>
							</article>
						</c:forEach>
					</div>

					<%-- Pagination --%>
					<c:if test="${totalPages > 1}">
						<nav id="paginationNav" aria-label="Phân trang kết quả">
							<ul class="bk-pagination">
								<c:choose>
									<c:when test="${currentPage > 1}">
										<li>
											<a class="bk-page-link" id="pgPrev"
												href="?areaId=${selectedAreaId}&amp;hotelTypeId=${selectedHotelTypeId}&amp;keyword=${keyword}&amp;checkIn=${checkIn}&amp;checkOut=${checkOut}&amp;minPrice=${minPrice}&amp;maxPrice=${maxPrice}&amp;minRating=${minRating}&amp;minStars=${minStars}&amp;sortBy=${sortBy}&amp;page=${currentPage-1}">
												<i class="fa-solid fa-chevron-left"></i>
											</a>
										</li>
									</c:when>
									<c:otherwise>
										<li><span class="bk-page-link bk-page-link--disabled"><i class="fa-solid fa-chevron-left"></i></span></li>
									</c:otherwise>
								</c:choose>

								<c:forEach begin="1" end="${totalPages}" var="p">
									<c:choose>
										<c:when test="${p == currentPage}">
											<li><span class="bk-page-link bk-page-link--active" id="pgCurrent${p}">${p}</span></li>
										</c:when>
										<c:when test="${p == 1 || p == totalPages || (p >= currentPage - 2 && p <= currentPage + 2)}">
											<li>
												<a class="bk-page-link" id="pgNum${p}"
													href="?areaId=${selectedAreaId}&amp;hotelTypeId=${selectedHotelTypeId}&amp;keyword=${keyword}&amp;checkIn=${checkIn}&amp;checkOut=${checkOut}&amp;minPrice=${minPrice}&amp;maxPrice=${maxPrice}&amp;minRating=${minRating}&amp;minStars=${minStars}&amp;sortBy=${sortBy}&amp;page=${p}">
													${p}
												</a>
											</li>
										</c:when>
									</c:choose>
								</c:forEach>

								<c:choose>
									<c:when test="${currentPage < totalPages}">
										<li>
											<a class="bk-page-link" id="pgNext"
												href="?areaId=${selectedAreaId}&amp;hotelTypeId=${selectedHotelTypeId}&amp;keyword=${keyword}&amp;checkIn=${checkIn}&amp;checkOut=${checkOut}&amp;minPrice=${minPrice}&amp;maxPrice=${maxPrice}&amp;minRating=${minRating}&amp;minStars=${minStars}&amp;sortBy=${sortBy}&amp;page=${currentPage+1}">
												<i class="fa-solid fa-chevron-right"></i>
											</a>
										</li>
									</c:when>
									<c:otherwise>
										<li><span class="bk-page-link bk-page-link--disabled"><i class="fa-solid fa-chevron-right"></i></span></li>
									</c:otherwise>
								</c:choose>
							</ul>
						</nav>
					</c:if>
				</c:if>
			</main>
		</div>
	</div>

	<jsp:include page="/views/common/footer.jsp" />

	<script>
		(function () {
			var toggleBtn = document.getElementById('sidebarToggleBtn');
			var sidebarBody = document.getElementById('sidebarBody');
			if (toggleBtn && sidebarBody) {
				toggleBtn.addEventListener('click', function () {
					var open = sidebarBody.classList.toggle('hl-sidebar__body--open');
					toggleBtn.setAttribute('aria-expanded', open);
				});
			}

			function hasValidPriceRange() {
				var minPriceField = document.getElementById('minPrice');
				var maxPriceField = document.getElementById('maxPrice');
				var minText = minPriceField ? minPriceField.value.trim() : '';
				var maxText = maxPriceField ? maxPriceField.value.trim() : '';
				var minPrice = minText === '' ? 0 : Number(minText);
				var maxPrice = maxText === '' ? 0 : Number(maxText);

				if (!Number.isFinite(minPrice) || !Number.isFinite(maxPrice) || minPrice < 0 || maxPrice < 0) {
					alert('Vui lòng nhập mức giá hợp lệ, không âm.');
					if (minPriceField) minPriceField.focus();
					return false;
				}
				if (maxPrice > 0 && minPrice > maxPrice) {
					alert('Giá tối thiểu không được lớn hơn giá tối đa!');
					if (minPriceField) minPriceField.focus();
					return false;
				}
				return true;
			}

			var filterForm = document.getElementById('filterForm');
			if (filterForm) {
				filterForm.addEventListener('submit', function (e) {
					if (!hasValidPriceRange()) e.preventDefault();
				});

				filterForm.querySelectorAll('input[type="radio"]').forEach(function (r) {
					r.addEventListener('change', function () {
						filterForm.requestSubmit();
					});
				});

				document.querySelectorAll('.bk-quick-budget-btn').forEach(function (btn) {
					btn.addEventListener('click', function () {
						var minEl = document.getElementById('minPrice');
						var maxEl = document.getElementById('maxPrice');
						if (minEl) minEl.value = btn.getAttribute('data-min') || '';
						if (maxEl) maxEl.value = btn.getAttribute('data-max') || '';
						filterForm.requestSubmit();
					});
				});
			}

			/* Wishlist toggle with localStorage */
			var wishKey = 'hotelbook_saved_ids';
			function getSavedIds() {
				try {
					var raw = localStorage.getItem(wishKey);
					return raw ? JSON.parse(raw) : [];
				} catch (err) {
					return [];
				}
			}
			function saveIds(ids) {
				try {
					localStorage.setItem(wishKey, JSON.stringify(ids));
				} catch (err) {
				}
			}
			function syncWishlistUI() {
				var ids = getSavedIds();
				var counter = document.getElementById('savedCounter');
				var counterNum = document.getElementById('savedCounterNum');
				if (counter && counterNum) {
					counterNum.textContent = ids.length;
					counter.style.display = ids.length > 0 ? 'inline-flex' : 'none';
				}
				document.querySelectorAll('.bk-wish-btn').forEach(function (btn) {
					var id = btn.getAttribute('data-hotel-id');
					var icon = btn.querySelector('i');
					var saved = ids.indexOf(id) !== -1;
					btn.classList.toggle('is-saved', saved);
					if (icon) {
						icon.className = saved ? 'fa-solid fa-heart' : 'fa-regular fa-heart';
					}
				});
			}
			document.querySelectorAll('.bk-wish-btn').forEach(function (btn) {
				btn.addEventListener('click', function () {
					var id = btn.getAttribute('data-hotel-id');
					var ids = getSavedIds();
					var idx = ids.indexOf(id);
					if (idx === -1) {
						ids.push(id);
					} else {
						ids.splice(idx, 1);
					}
					saveIds(ids);
					syncWishlistUI();
				});
			});
			syncWishlistUI();

			var searchForm = document.getElementById('hotelSearchForm');
			if (searchForm) {
				searchForm.addEventListener('submit', function (e) {
					if (!hasValidPriceRange()) {
						e.preventDefault();
						return;
					}

					var minPriceField = document.getElementById('minPrice');
					var maxPriceField = document.getElementById('maxPrice');

					var ci = document.getElementById('checkIn').value;
					var co = document.getElementById('checkOut').value;
					if ((ci && !co) || (!ci && co)) {
						e.preventDefault();
						alert('Vui lòng chọn cả ngày nhận phòng và ngày trả phòng.');
						document.getElementById(ci ? 'checkOut' : 'checkIn').focus();
						return;
					}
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

			var projectHotelImages = [
				'/hotel-images/1/hotel-image-2.jpg',
				'/hotel-images/1/hotel-image-3.jpg',
				'/hotel-images/2/hotel-image-4.jpg',
				'/hotel-images/2/hotel-image-5.jpg',
				'/hotel-images/3/eaa6e694-527d-435c-825d-ce47a832d6f8.jpg',
				'/hotel-images/4/hotel-image-7.jpg',
				'/hotel-images/5/bd4e9e09-8341-4c8d-9e2c-b6f729dc0130.jpg',
				'/hotel-images/5/e11627a1-9086-4167-9cd2-5d825f74a6d5.jpg',
				'/hotel-images/6/846816ca-cf9a-4733-97df-d0f8c96c89f6.jpg',
				'/hotel-images/7/95687ffb-b4c0-4e9d-b38f-629f9d03805f.jpg',
				'/hotel-images/8/c0adb611-34ec-4489-8d32-666ff4be8350.jpg',
				'/hotel-images/13/hotel-image-11.jpg',
				'/hotel-images/18/fa72dbf7-fb7d-42bf-9e44-21a51b988933.jpg',
				'/hotel-images/24/2f023d03-6b8c-4aea-a3b8-00ec1cdde60f.jpg',
				'/hotel-images/rooms/1/room-image-5.jpg',
				'/hotel-images/rooms/2/room-image-6.jpg',
				'/hotel-images/rooms/3/room-image-7.jpg',
				'/hotel-images/rooms/4/room-image-8.jpg',
				'/hotel-images/rooms/5/room-image-9.jpg',
				'/hotel-images/rooms/6/room-image-10.jpg',
				'/hotel-images/rooms/7/room-image-11.jpg',
				'/hotel-images/rooms/8/room-image-12.jpg',
				'/hotel-images/rooms/9/room-image-13.jpg',
				'/hotel-images/rooms/13/ee0c5ea3-1944-42ce-af92-1998513f1fbd.jpg',
				'/hotel-images/rooms/14/be4b19c9-538c-4307-a037-00085ddf59b7.jpg',
				'/hotel-images/rooms/15/5b45a3aa-4a19-4a33-8889-3c1cd0d2839c.jpg',
				'/hotel-images/rooms/15/f1145e55-75fd-43a0-9e38-813dcd7f5ae8.jpg',
				'/hotel-images/rooms/16/71218f79-8964-4fc2-b242-1b5d63f145be.webp',
				'/hotel-images/rooms/44/377b3c43-7491-4556-b6ed-6188259cb8c7.jpg',
				'/hotel-images/rooms/45/39438d8a-a7c7-4d65-9138-bfc72766d66f.jpg',
				'/hotel-images/rooms/46/aa59797a-c956-44bd-8a37-a2ef346b7fe7.jpg',
				'/hotel-images/rooms/47/0ac3d05b-41d5-4607-b71c-44be4170e209.jpg',
				'/hotel-images/rooms/75/9a42089e-a449-4e10-a34e-6a1a382b0f0d.jpg',
				'/hotel-images/rooms/76/8a525e8e-3d62-4d85-872e-58f4f3c7bb44.jpg',
				'/hotel-images/rooms/77/f236db0d-b769-4ec0-8f4f-6c54591ba4c6.jpg',
				'/hotel-images/rooms/78/574a365a-71d7-4380-a6ab-bf80e8a21812.jpg',
				'/hotel-images/rooms/106/aa64a5a3-e1d7-4d0e-8223-a5bc245fded0.jpg',
				'/hotel-images/rooms/107/6b8f573c-54a8-4886-ae51-929638b8eb67.jpg',
				'/hotel-images/rooms/108/9eaeef9d-851a-4110-a5f6-a5a8e2cacdfa.jpg',
				'/hotel-images/rooms/109/ff189732-b494-4275-bbd7-14d23f311e3e.jpg'
			];

			document.querySelectorAll('.bk-hotel-card__img-ph').forEach(function (placeholder, index) {
				var card = placeholder.closest('.bk-hotel-card');
				var hotelId = card ? parseInt(card.id.replace('hotelCard', ''), 10) : index;
				var imageIndex = isNaN(hotelId) ? index : hotelId;
				imageIndex = imageIndex % projectHotelImages.length;

				placeholder.style.backgroundImage =
					"url('" + '${pageContext.request.contextPath}' + projectHotelImages[imageIndex] + "')";
				placeholder.style.backgroundSize = 'cover';
				placeholder.style.backgroundPosition = 'center';
				placeholder.style.backgroundRepeat = 'no-repeat';
				placeholder.innerHTML = '';
			});
		})();
	</script>
</body>

</html>
