<%@ page contentType="text/html;charset=UTF-8" language="java" isErrorPage="true" %>
	<!DOCTYPE html>
	<html lang="vi">

	<head>
		<meta charset="UTF-8">
		<meta name="viewport" content="width=device-width, initial-scale=1">
		<title>403 – Không có quyền truy cập | HotelBook</title>
		<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/style.css">
	</head>

	<body class="err-page" id="page403">

		<nav class="err-nav">
			<a href="${pageContext.request.contextPath}/hotels" class="err-nav__brand" id="errBrand">
				<i class="fa-solid fa-hotel"></i>
				<span>HotelBook</span>
			</a>
		</nav>

		<div class="err-body">
			<div class="err-card" id="errCard403">
				<div class="err-code err-code--403" id="errCode">403</div>
				<div class="err-icon err-icon--warning" id="errIcon">
					<i class="fa-solid fa-ban"></i>
				</div>
				<h1 class="err-title" id="errTitle">Không có quyền truy cập</h1>
				<p class="err-desc" id="errDesc">
					Bạn không có quyền truy cập trang này. Vui lòng đăng nhập với tài khoản phù hợp
					hoặc liên hệ quản trị viên nếu bạn cho rằng đây là lỗi.
				</p>
				<div class="err-actions" id="errActions">
					<a href="${pageContext.request.contextPath}/auth/login" class="err-btn err-btn--outline"
						id="btnLogin">
						<i class="fa-solid fa-right-to-bracket"></i> Đăng nhập
					</a>
					<a href="${pageContext.request.contextPath}/hotels" class="err-btn err-btn--primary" id="btnHome">
						<i class="fa-solid fa-house"></i> Về trang chủ
					</a>
				</div>
			</div>
		</div>

	</body>

	</html>