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
		content="Khám phá hàng trăm khách sạn, resort và khu nghỉ dưỡng với giá minh bạch và đánh giá thực tế từ khách hàng.">
	<%@ include file="/views/customer/customer-style.jspf" %>
</head>

<body class="bk-home">
	<jsp:include page="/views/common/navbar.jsp" />

	<%-- Hero Section --%>
	<header class="bk-hero">
		<div class="bk-hero__inner">
			<span class="bk-hero__kicker">
				<i class="fa-solid fa-compass"></i> Trải nghiệm lưu trú theo phong cách riêng
			</span>
			<h1 class="bk-hero__title">Tìm điểm dừng chân lý tưởng</h1>
			<p class="bk-hero__sub">Khám phá hàng loạt khách sạn, resort và villa được chọn lọc với giá minh bạch.</p>
			<div class="bk-vibes" aria-label="Gợi ý nhanh">
				<a href="${pageContext.request.contextPath}/hotels?minStars=5" class="bk-vibe-pill">
					<i class="fa-solid fa-crown"></i> 5 sao cao cấp
				</a>
				<a href="${pageContext.request.contextPath}/hotels?minRating=4&amp;sortBy=rating" class="bk-vibe-pill">
					<i class="fa-solid fa-heart"></i> Đánh giá xuất sắc
				</a>
				<a href="${pageContext.request.contextPath}/hotels?maxPrice=1000000&amp;sortBy=price_asc" class="bk-vibe-pill">
					<i class="fa-solid fa-tag"></i> Giá dưới 1 triệu
				</a>
				<a href="${pageContext.request.contextPath}/hotels?areaId=2" class="bk-vibe-pill">
					<i class="fa-solid fa-umbrella-beach"></i> Biển Đà Nẵng
				</a>
				<a href="${pageContext.request.contextPath}/hotels?areaId=5" class="bk-vibe-pill">
					<i class="fa-solid fa-sun"></i> Đảo Phú Quốc
				</a>
			</div>
		</div>
	</header>

	<%-- Floating Search Bar (submits to /hotels) --%>
	<div class="bk-search-wrap">
		<form method="get" action="${pageContext.request.contextPath}/hotels" class="bk-search-form" id="homeSearchForm">
			<div class="bk-search-grid">
				<div class="bk-search-cell" id="sfArea">
					<i class="fa-solid fa-location-dot bk-search-cell__icon" aria-hidden="true"></i>
					<div class="bk-search-cell__content">
						<label class="bk-search-cell__label" for="areaId">Bạn muốn đến đâu?</label>
						<select name="areaId" id="areaId" class="bk-search-cell__input">
							<option value="0">Tất cả khu vực</option>
							<c:if test="${not empty areas}">
								<c:forEach var="area" items="${areas}">
									<option value="${area.id}">
										<c:out value="${area.name}" />
									</option>
								</c:forEach>
							</c:if>
						</select>
					</div>
				</div>

				<div class="bk-search-cell" id="sfKeyword">
					<i class="fa-solid fa-bed bk-search-cell__icon" aria-hidden="true"></i>
					<div class="bk-search-cell__content">
						<label class="bk-search-cell__label" for="keyword">Tên khách sạn hoặc địa chỉ</label>
						<input type="text" name="keyword" id="keyword" class="bk-search-cell__input"
							placeholder="Nhập tên khách sạn, quận...">
					</div>
				</div>

				<div class="bk-search-cell" id="sfCheckIn">
					<i class="fa-regular fa-calendar-check bk-search-cell__icon" aria-hidden="true"></i>
					<div class="bk-search-cell__content">
						<label class="bk-search-cell__label" for="checkIn">Ngày nhận phòng</label>
						<input type="date" name="checkIn" id="checkIn" class="bk-search-cell__input"
							value="<c:out value='${checkIn}'/>">
					</div>
				</div>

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
					<span>Tìm phòng</span>
				</button>
			</div>
		</form>
	</div>

	<main class="bk-container" style="padding-bottom: 56px;">
		<%-- Offers Section --%>
		<section class="bk-section" aria-labelledby="offersTitle">
			<div class="bk-section__head">
				<div>
					<h2 class="bk-section__title" id="offersTitle">Ưu đãi nổi bật</h2>
					<p class="bk-section__sub">Khuyến mãi và lựa chọn được thiết kế cho hành trình tiếp theo của bạn</p>
				</div>
				<a href="${pageContext.request.contextPath}/hotels" class="bk-btn-ghost">
					Xem tất cả <c:out value="${totalHotelsCount}" /> chỗ nghỉ
				</a>
			</div>
			<div class="bk-offers-grid">
				<div class="bk-offer-card">
					<div>
						<span class="bk-offer-card__badge">Mùa du lịch</span>
						<h3 class="bk-offer-card__title">Kỳ nghỉ trọn vẹn với giá tốt nhất</h3>
						<p class="bk-offer-card__desc">Khám phá các khách sạn 4-5 sao với đánh giá cao nhất từ khách hàng.</p>
						<a href="${pageContext.request.contextPath}/hotels?minStars=4&amp;sortBy=rating"
							class="bk-offer-card__cta">Khám phá ưu đãi</a>
					</div>
					<div class="bk-offer-card__icon" aria-hidden="true">
						<i class="fa-solid fa-award"></i>
					</div>
				</div>
				<div class="bk-offer-card bk-offer-card--dark">
					<div>
						<span class="bk-offer-card__badge">Linh hoạt</span>
						<h3 class="bk-offer-card__title">Đặt ngay không phí trung gian</h3>
						<p class="bk-offer-card__desc">So sánh giá trực tiếp giữa các hạng phòng và đặt phòng tức thì.</p>
						<a href="${pageContext.request.contextPath}/hotels?sortBy=price_asc"
							class="bk-offer-card__cta">Xem giá tốt nhất</a>
					</div>
					<div class="bk-offer-card__icon" aria-hidden="true">
						<i class="fa-solid fa-bolt"></i>
					</div>
				</div>
			</div>
		</section>

		<%-- Accommodation types --%>
		<c:if test="${not empty hotelTypes}">
			<section class="bk-section" aria-labelledby="stayTypesTitle">
				<div class="bk-section__head">
					<div>
						<h2 class="bk-section__title" id="stayTypesTitle">Chọn kiểu nghỉ dưỡng phù hợp</h2>
						<p class="bk-section__sub">Từ khách sạn tiện nghi đến những đêm cắm trại giữa thiên nhiên</p>
					</div>
					<a href="${pageContext.request.contextPath}/hotels" class="bk-btn-ghost">Khám phá tất cả</a>
				</div>
				<div class="bk-stay-types">
					<c:forEach var="type" items="${hotelTypes}">
						<a class="bk-stay-type" href="${pageContext.request.contextPath}/hotels?hotelTypeId=${type.id}">
							<span class="bk-stay-type__icon" aria-hidden="true">
								<c:choose>
									<c:when test="${type.code == 'CAMPING'}"><i class="fa-solid fa-campground"></i></c:when>
									<c:when test="${type.code == 'RESORT'}"><i class="fa-solid fa-umbrella-beach"></i></c:when>
									<c:when test="${type.code == 'HOMESTAY'}"><i class="fa-solid fa-house-chimney"></i></c:when>
									<c:when test="${type.code == 'VILLA'}"><i class="fa-solid fa-house"></i></c:when>
									<c:when test="${type.code == 'APARTMENT'}"><i class="fa-solid fa-building"></i></c:when>
									<c:otherwise><i class="fa-solid fa-hotel"></i></c:otherwise>
								</c:choose>
							</span>
							<span class="bk-stay-type__name"><c:out value="${type.name}" /></span>
							<span class="bk-stay-type__desc"><c:out value="${type.description}" /></span>
							<span class="bk-stay-type__link">Khám phá <i class="fa-solid fa-arrow-right" aria-hidden="true"></i></span>
						</a>
					</c:forEach>
				</div>
			</section>
		</c:if>

		<%-- Trending Destinations from DB areas --%>
		<c:if test="${not empty areas}">
			<section class="bk-section" aria-labelledby="areasTitle">
				<div class="bk-section__head">
					<div>
						<h2 class="bk-section__title" id="areasTitle">Điểm đến thịnh hành</h2>
						<p class="bk-section__sub">Các khu vực nổi bật đang có phòng sẵn sàng đón khách</p>
					</div>
				</div>
				<div class="bk-areas-grid">
					<c:forEach var="area" items="${areas}" begin="0" end="5">
						<c:set var="areaImg" value="${pageContext.request.contextPath}/static/images/hotel-images/2/hotel-image-4.jpg" />
						<c:choose>
							<c:when test="${area.slug == 'ha-noi'}">
								<c:set var="areaImg" value="${pageContext.request.contextPath}/static/images/hotel-images/1/hotel-image-2.jpg" />
							</c:when>
							<c:when test="${area.slug == 'da-nang'}">
								<c:set var="areaImg" value="${pageContext.request.contextPath}/static/images/hotel-images/2/hotel-image-4.jpg" />
							</c:when>
							<c:when test="${area.slug == 'hoi-an'}">
								<c:set var="areaImg" value="${pageContext.request.contextPath}/static/images/hotel-images/3/eaa6e694-527d-435c-825d-ce47a832d6f8.jpg" />
							</c:when>
							<c:when test="${area.slug == 'nha-trang'}">
								<c:set var="areaImg" value="${pageContext.request.contextPath}/static/images/hotel-images/2/hotel-image-5.jpg" />
							</c:when>
							<c:when test="${area.slug == 'phu-quoc'}">
								<c:set var="areaImg" value="${pageContext.request.contextPath}/static/images/hotel-images/13/hotel-image-11.jpg" />
							</c:when>
							<c:when test="${area.slug == 'ho-chi-minh'}">
								<c:set var="areaImg" value="${pageContext.request.contextPath}/static/images/hotel-images/18/fa72dbf7-fb7d-42bf-9e44-21a51b988933.jpg" />
							</c:when>
						</c:choose>
						<a class="bk-area-card"
							href="${pageContext.request.contextPath}/hotels?areaId=${area.id}&amp;checkIn=${checkIn}&amp;checkOut=${checkOut}">
							<img class="bk-area-card__img" src="${areaImg}" alt="<c:out value='${area.name}'/>" loading="lazy"
								onerror="this.onerror=null;this.src='${pageContext.request.contextPath}/static/images/no-image.svg'">
							<div class="bk-area-card__overlay">
								<span class="bk-area-card__province"><c:out value="${area.province}" /></span>
								<div class="bk-area-card__name">
									<c:out value="${area.name}" />
								</div>
								<span class="bk-area-card__count">
									<c:out value="${area.hotelCount}" /> chỗ nghỉ
								</span>
							</div>
						</a>
					</c:forEach>
				</div>
			</section>
		</c:if>

		<%-- Top Rated Hotels from DB --%>
		<c:if test="${not empty favoriteHotels}">
			<section class="bk-section" aria-labelledby="favTitle">
				<div class="bk-section__head">
					<div>
						<h2 class="bk-section__title" id="favTitle">Chỗ nghỉ được khách yêu thích</h2>
						<p class="bk-section__sub">Những khách sạn có điểm đánh giá thực tế cao nhất từ hệ thống</p>
					</div>
					<a href="${pageContext.request.contextPath}/hotels?sortBy=rating" class="bk-btn-ghost">
						Xem thêm theo đánh giá
					</a>
				</div>
				<div class="bk-fav-grid">
					<c:forEach var="fav" items="${favoriteHotels}">
						<c:set var="favImgUrl" value="" />
						<c:if test="${not empty fav.primaryImage}">
							<c:choose>
								<c:when test="${fn:startsWith(fav.primaryImage, 'http')}">
									<c:set var="favImgUrl" value="${fav.primaryImage}" />
								</c:when>
								<c:otherwise>
									<c:set var="favImgUrl" value="${pageContext.request.contextPath}${fav.primaryImage}" />
								</c:otherwise>
							</c:choose>
						</c:if>
						<a class="bk-fav-card"
							href="${pageContext.request.contextPath}/hotels/detail?id=${fav.id}&amp;checkIn=${checkIn}&amp;checkOut=${checkOut}">
							<div class="bk-fav-card__img-wrap">
								<c:choose>
									<c:when test="${not empty favImgUrl}">
										<img class="bk-fav-card__img" src="${favImgUrl}" alt="<c:out value='${fav.name}'/>" loading="lazy"
											onerror="this.src='${pageContext.request.contextPath}/static/images/no-image.svg'">
									</c:when>
									<c:otherwise>
										<div class="bk-hotel-card__img-ph"><i class="fa-solid fa-hotel"></i></div>
									</c:otherwise>
								</c:choose>
							</div>
							<div class="bk-fav-card__body">
								<div class="bk-stars" style="margin-bottom:4px;">
									<c:if test="${fav.starRating > 0}">
										<c:forEach begin="1" end="${fav.starRating}">
											<i class="fa-solid fa-star"></i>
										</c:forEach>
									</c:if>
								</div>
								<h3 class="bk-fav-card__name"><c:out value="${fav.name}" /></h3>
								<p class="bk-fav-card__loc"><c:out value="${fav.areaName}" /></p>
								<c:if test="${fav.avgRating > 0}">
									<div class="bk-fav-card__rating">
										<span class="bk-score-badge"><c:out value="${fav.avgRating}" /></span>
										<span style="font-size:0.82rem; font-weight:600;">
											<c:choose>
												<c:when test="${fav.avgRating >= 4.5}">Xuất sắc</c:when>
												<c:when test="${fav.avgRating >= 4.0}">Rất tốt</c:when>
												<c:otherwise>Tốt</c:otherwise>
											</c:choose>
										</span>
										<span style="font-size:0.78rem; color:var(--bk-muted);">
											(<c:out value="${fav.reviewCount}" /> đánh giá)
										</span>
									</div>
								</c:if>
								<div class="bk-fav-card__price">
									<span>Bắt đầu từ</span>
									<strong>
										<c:choose>
											<c:when test="${not empty fav.minPrice}">
												<fmt:formatNumber value="${fav.minPrice}" type="number" groupingUsed="true" maxFractionDigits="0" /> đ
											</c:when>
											<c:otherwise>Liên hệ</c:otherwise>
										</c:choose>
									</strong>
								</div>
							</div>
						</a>
					</c:forEach>
				</div>
			</section>
		</c:if>

		<section class="bk-section" aria-labelledby="budgetTitle">
			<div class="bk-section__head">
				<div>
					<h2 class="bk-section__title" id="budgetTitle">Lên kế hoạch theo ngân sách</h2>
					<p class="bk-section__sub">Tìm lựa chọn hợp túi tiền, không cần mất thời gian lọc thủ công</p>
				</div>
			</div>
			<div class="bk-budget-grid">
				<a class="bk-budget-card bk-budget-card--soft" href="${pageContext.request.contextPath}/hotels?maxPrice=500000&amp;sortBy=price_asc">
					<span class="bk-budget-card__eyebrow">Tiết kiệm</span>
					<strong>Dưới 500.000đ</strong>
					<span>Chỗ nghỉ gọn gàng cho chuyến đi nhẹ nhàng</span>
					<i class="fa-solid fa-arrow-right" aria-hidden="true"></i>
				</a>
				<a class="bk-budget-card bk-budget-card--blue" href="${pageContext.request.contextPath}/hotels?minPrice=500000&amp;maxPrice=1500000&amp;sortBy=price_asc">
					<span class="bk-budget-card__eyebrow">Cân bằng</span>
					<strong>500.000đ – 1.500.000đ</strong>
					<span>Thêm tiện nghi cho kỳ nghỉ thoải mái</span>
					<i class="fa-solid fa-arrow-right" aria-hidden="true"></i>
				</a>
				<a class="bk-budget-card bk-budget-card--dark" href="${pageContext.request.contextPath}/hotels?minStars=4&amp;sortBy=rating">
					<span class="bk-budget-card__eyebrow">Nâng tầm kỳ nghỉ</span>
					<strong>Trải nghiệm cao cấp</strong>
					<span>Khám phá chỗ nghỉ 4–5 sao được đánh giá tốt</span>
					<i class="fa-solid fa-arrow-right" aria-hidden="true"></i>
				</a>
			</div>
		</section>

		<section class="bk-section bk-trip-guide" aria-labelledby="tripGuideTitle">
			<div class="bk-section__head">
				<div>
					<h2 class="bk-section__title" id="tripGuideTitle">Đặt phòng dễ dàng trong 3 bước</h2>
					<p class="bk-section__sub">Từ tìm kiếm đến xác nhận, mọi thứ đều rõ ràng và thuận tiện</p>
				</div>
				<a href="${pageContext.request.contextPath}/hotels" class="bk-btn-ghost">Bắt đầu tìm phòng</a>
			</div>
			<div class="bk-trip-steps">
				<article class="bk-trip-step">
					<span class="bk-trip-step__number">01</span>
					<i class="fa-solid fa-magnifying-glass" aria-hidden="true"></i>
					<h3>Tìm điểm đến</h3>
					<p>Chọn khu vực, ngày đi và kiểu lưu trú bạn yêu thích.</p>
				</article>
				<article class="bk-trip-step">
					<span class="bk-trip-step__number">02</span>
					<i class="fa-regular fa-rectangle-list" aria-hidden="true"></i>
					<h3>So sánh lựa chọn</h3>
					<p>Xem giá, tiện nghi và đánh giá trước khi quyết định.</p>
				</article>
				<article class="bk-trip-step">
					<span class="bk-trip-step__number">03</span>
					<i class="fa-solid fa-circle-check" aria-hidden="true"></i>
					<h3>Đặt và xác nhận</h3>
					<p>Gửi yêu cầu đặt phòng và theo dõi trạng thái ngay trên tài khoản.</p>
				</article>
			</div>
		</section>
	</main>

	<jsp:include page="/views/common/footer.jsp" />

	<script>
		(function () {
			var searchForm = document.getElementById('homeSearchForm');
			if (searchForm) {
				searchForm.addEventListener('submit', function (e) {
					var ci = document.getElementById('checkIn').value;
					var co = document.getElementById('checkOut').value;
					if (ci && co && co <= ci) {
						e.preventDefault();
						alert('Ngày trả phòng phải sau ngày nhận phòng!');
						document.getElementById('checkOut').focus();
					}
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
		})();
	</script>
</body>

</html>

