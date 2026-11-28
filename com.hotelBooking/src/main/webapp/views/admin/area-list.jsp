<%@ page contentType="text/html;charset=UTF-8" language="java" %>
	<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
		<!DOCTYPE html>
		<html lang="vi">

		<head>
			<%@ include file="/views/common/head.jsp" %>
				<title>Quản lý khu vực – Admin</title>
		</head>

		<body>
			<%@ include file="/views/common/navbar-admin.jsp" %>

				<div class="container" style="max-width:800px">
					<h2>Quản lý khu vực du lịch</h2>
					<p class="text-muted">Danh mục này được dùng để customer lọc khách sạn theo khu vực.</p>

					<c:if test="${not empty param.msg}">
						<div class="alert alert-success">${param.msg}</div>
					</c:if>
					<c:if test="${not empty param.error}">
						<div class="alert alert-danger">${param.error}</div>
					</c:if>

					<%-- Form thêm khu vực mới --%>
						<div class="card" style="margin-bottom:24px">
							<h3 style="margin-bottom:16px">Thêm khu vực mới</h3>
							<form method="post" action="${pageContext.request.contextPath}/admin/areas/add">
								<div
									style="display:grid;grid-template-columns:1fr 1fr 1fr auto;gap:10px;align-items:end">
									<div class="form-group" style="margin:0">
										<label>Tên khu vực *</label>
										<input type="text" name="name" class="form-control" placeholder="Hà Nội"
											maxlength="120" required>
									</div>
									<div class="form-group" style="margin:0">
										<label>Slug (URL) *</label>
										<input type="text" name="slug" class="form-control" placeholder="ha-noi"
											maxlength="120" required pattern="[a-z0-9-]+"
											title="Chỉ dùng chữ thường, số và dấu gạch ngang">
									</div>
									<div class="form-group" style="margin:0">
										<label>Tỉnh / Thành phố</label>
										<input type="text" name="province" class="form-control" placeholder="Hà Nội"
											maxlength="120">
									</div>
									<button type="submit" class="btn btn-primary">+ Thêm</button>
								</div>
								<small class="text-muted" style="margin-top:6px;display:block">
									Slug dùng trong URL: ví dụ "ha-noi" → /hotels?area=ha-noi. Chỉ dùng chữ thường, số,
									dấu gạch ngang.
								</small>
							</form>
						</div>

						<%-- Danh sách khu vực --%>
							<table class="data-table">
								<thead>
									<tr>
										<th>#</th>
										<th>Tên khu vực</th>
										<th>Slug</th>
										<th>Tỉnh / Thành phố</th>
										<th>Ngày tạo</th>
									</tr>
								</thead>
								<tbody>
									<c:forEach var="area" items="${areas}">
										<tr>
											<td>${area.id}</td>
											<td><strong>${area.name}</strong></td>
											<td><code>${area.slug}</code></td>
											<td>${area.province}</td>
											<td style="font-size:12px">${area.createdAt}</td>
										</tr>
									</c:forEach>
								</tbody>
							</table>

							<c:if test="${empty areas}">
								<div class="empty-state">
									<p>Chưa có khu vực nào. Hãy thêm khu vực đầu tiên.</p>
								</div>
							</c:if>
				</div>

				<script>
					document.querySelector('[name=name]').addEventListener('input', function () {
						var slug = this.value.toLowerCase()
							.normalize('NFD').replace(/[\u0300-\u036f]/g, '')
							.replace(/[^a-z0-9\s-]/g, '')
							.replace(/\s+/g, '-').replace(/-+/g, '-').trim();
						document.querySelector('[name=slug]').value = slug;
					});
				</script>
				</div><%-- /container --%>

					<%@ include file="/views/common/footer.jsp" %>
		</body>

		</html>