<%@ page contentType="text/html;charset=UTF-8" language="java" %>
	<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
		<!DOCTYPE html>
		<html lang="vi">

		<head>
			<%@ include file="/views/common/head.jsp" %>
				<title>Quản lý khiếu nại – Admin</title>
		</head>

		<body>
			<%@ include file="/views/common/navbar-admin.jsp" %>

				<div class="container">
					<h2>Quản lý khiếu nại</h2>

					<div class="filter-tabs">
						<a href="?" class="tab ${empty statusFilter ? 'active' : ''}">Tất cả</a>
						<a href="?status=PENDING" class="tab ${statusFilter=='PENDING'       ? 'active' : ''}">⏳ Chờ xử
							lý</a>
						<a href="?status=INVESTIGATING" class="tab ${statusFilter=='INVESTIGATING' ? 'active' : ''}">🔍
							Đang điều tra</a>
						<a href="?status=RESOLVED" class="tab ${statusFilter=='RESOLVED'      ? 'active' : ''}">✅ Đã
							giải quyết</a>
						<a href="?status=REJECTED" class="tab ${statusFilter=='REJECTED'      ? 'active' : ''}">❌ Đã từ
							chối</a>
					</div>

					<c:if test="${empty complaints}">
						<div class="empty-state">
							<p>Không có khiếu nại nào.</p>
						</div>
					</c:if>

					<table class="data-table">
						<thead>
							<tr>
								<th>#</th>
								<th>Tiêu đề</th>
								<th>Khách hàng</th>
								<th>Khách sạn</th>
								<th>Ngày gửi</th>
								<th>Trạng thái</th>
								<th></th>
							</tr>
						</thead>
						<tbody>
							<c:forEach var="cp" items="${complaints}">
								<tr>
									<td>${cp.id}</td>
									<td><strong>${cp.title}</strong></td>
									<td>${cp.customerName}</td>
									<td>${cp.hotelName}</td>
									<td style="font-size:12px">${cp.createdAt}</td>
									<td>
										<span class="badge badge-${cp.status}">
											<c:choose>
												<c:when test="${cp.status == 'PENDING'}">⏳ Chờ xử lý</c:when>
												<c:when test="${cp.status == 'INVESTIGATING'}">🔍 Đang điều tra</c:when>
												<c:when test="${cp.status == 'RESOLVED'}">✅ Đã giải quyết</c:when>
												<c:when test="${cp.status == 'REJECTED'}">❌ Từ chối</c:when>
											</c:choose>
										</span>
									</td>
									<td>
										<a href="${pageContext.request.contextPath}/admin/complaints/detail?id=${cp.id}"
											class="btn btn-sm btn-outline">
											${cp.status == 'PENDING' || cp.status == 'INVESTIGATING' ? 'Xử lý' : 'Xem'}
										</a>
									</td>
								</tr>
							</c:forEach>
						</tbody>
					</table>

					<c:if test="${totalPages > 1}">
						<div class="pagination">
							<c:forEach begin="1" end="${totalPages}" var="p">
								<c:choose>
									<c:when test="${p == currentPage}"><span class="page-current">${p}</span></c:when>
									<c:otherwise><a href="?status=${statusFilter}&page=${p}">${p}</a></c:otherwise>
								</c:choose>
							</c:forEach>
						</div>
					</c:if>
				</div><%-- /container --%>

					<%@ include file="/views/common/footer.jsp" %>
		</body>

		</html>