<%@ page contentType="text/html;charset=UTF-8" language="java" isErrorPage="true" %>
	<!DOCTYPE html>
	<html lang="vi">

	<head>
		<meta charset="UTF-8">
		<meta name="viewport" content="width=device-width, initial-scale=1">
		<title>404 – Không tìm thấy trang | HotelBook</title>
		<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/style.css">
	</head>

	<body class="err-page" id="page404">

		<%-- Mini navbar --%>
			<nav class="err-nav">
				<a href="${pageContext.request.contextPath}/hotels" class="err-nav__brand" id="errBrand">
					<i class="fa-solid fa-hotel"></i>
					<span>HotelBook</span>
				</a>
			</nav>

			<div class="err-body">
				<div class="err-card" id="errCard404">
					<div class="err-code err-code--404" id="errCode">404</div>
					<div class="err-icon" id="errIcon">
						<i class="fa-solid fa-magnifying-glass"></i>
					</div>
					<h1 class="err-title" id="errTitle">Trang không tồn tại</h1>
					<p class="err-desc" id="errDesc">
						Trang bạn đang tìm kiếm không tồn tại, đã bị di chuyển hoặc xóa.
						Kiểm tra lại đường dẫn hoặc quay về trang chủ.
					</p>
					<div class="err-actions" id="errActions">
						<a href="javascript:history.back()" class="err-btn err-btn--outline" id="btnBack">
							<i class="fa-solid fa-arrow-left"></i> Quay lại
						</a>
						<a href="${pageContext.request.contextPath}/hotels" class="err-btn err-btn--primary"
							id="btnHome">
							<i class="fa-solid fa-house"></i> Về trang chủ
						</a>
					</div>
					<p class="err-hint">
						<i class="fa-solid fa-lightbulb"></i>
						Bạn có thể thử <a href="${pageContext.request.contextPath}/hotels">tìm kiếm khách sạn</a> từ
						trang chủ.
					</p>
				</div>
			</div>

	</body>

	</html>