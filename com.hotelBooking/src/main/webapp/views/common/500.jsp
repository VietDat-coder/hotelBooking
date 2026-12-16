<%@ page contentType="text/html;charset=UTF-8" language="java" isErrorPage="true" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">

	<head>
		<meta charset="UTF-8">
		<meta name="viewport" content="width=device-width, initial-scale=1">
		<title>500 – Lỗi hệ thống | HotelBook</title>
		<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/style.css">
	</head>

	<body class="err-page" id="page500">
		<c:choose>
			<c:when test="${not empty sessionScope.loggedUser and sessionScope.loggedUser.hotelOwner}">
				<c:set var="errorHomeUrl" value="${pageContext.request.contextPath}/owner/dashboard" />
			</c:when>
			<c:when test="${not empty sessionScope.loggedUser and sessionScope.loggedUser.admin}">
				<c:set var="errorHomeUrl" value="${pageContext.request.contextPath}/admin/dashboard" />
			</c:when>
			<c:otherwise>
				<c:set var="errorHomeUrl" value="${pageContext.request.contextPath}/hotels" />
			</c:otherwise>
		</c:choose>

		<nav class="err-nav">
			<a href="${errorHomeUrl}" class="err-nav__brand" id="errBrand">
				<i class="fa-solid fa-hotel"></i>
				<span>HotelBook</span>
			</a>
		</nav>

		<div class="err-body">
			<div class="err-card" id="errCard500">
				<div class="err-code err-code--500" id="errCode">500</div>
				<div class="err-icon err-icon--danger" id="errIcon">
					<i class="fa-solid fa-triangle-exclamation"></i>
				</div>
				<h1 class="err-title" id="errTitle">Lỗi máy chủ</h1>
				<p class="err-desc" id="errDesc">
					Đã xảy ra lỗi không mong muốn. Nhóm kỹ thuật đã được thông báo và đang xử lý.
					Vui lòng thử lại sau ít phút.
				</p>

				<%-- Dev mode error detail --%>
					<% Object ex=request.getAttribute("javax.servlet.error.exception"); if (ex !=null && "development"
						.equals(System.getProperty("app.env"))) { %>
						<div class="err-trace" id="errTrace">
							<div class="err-trace__header">
								<i class="fa-solid fa-code"></i> Chi tiết lỗi (Chế độ dev)
							</div>
							<code class="err-trace__body"><%= ((Exception)ex).getMessage() %></code>
						</div>
						<% } %>

							<div class="err-actions" id="errActions">
								<a href="javascript:history.back()" class="err-btn err-btn--outline" id="btnBack">
									<i class="fa-solid fa-rotate-left"></i> Thử lại
								</a>
								<a href="${errorHomeUrl}" class="err-btn err-btn--primary"
									id="btnHome">
									<i class="fa-solid fa-house"></i> Về trang chủ
								</a>
							</div>
							<p class="err-hint">
								<i class="fa-solid fa-headset"></i>
								Nếu lỗi tiếp diễn, hãy <a href="mailto:support@hotelbook.vn">liên hệ hỗ trợ</a>.
							</p>
			</div>
		</div>

	</body>

	</html>