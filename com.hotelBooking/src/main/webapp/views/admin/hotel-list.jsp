<%@ page contentType="text/html;charset=UTF-8" language="java" %>
	<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
		<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
			<!DOCTYPE html>
			<html lang="vi">

			<head>
				<%@ include file="/views/common/head.jsp" %>
					<title>Quản lý khách sạn – Admin</title>
			</head>

			<body>
				<%@ include file="/views/common/navbar-admin.jsp" %>

					<div class="container">
						<h2>Quản lý khách sạn</h2>

						<c:if test="${not empty param.msg}">
							<div class="alert alert-success">${param.msg}</div>
						</c:if>
						<c:if test="${not empty param.error}">
							<div class="alert alert-danger">${param.error}</div>
						</c:if>

						<%-- Filter status --%>
							<div class="filter-tabs">
								<a href="?" class="tab ${empty statusFilter ? 'active' : ''}">Tất cả</a>
								<a href="?status=PENDING_APPROVAL"
									class="tab ${statusFilter=='PENDING_APPROVAL' ? 'active' : ''}">⏳ Chờ duyệt</a>
								<a href="?status=ACTIVE"
									class="tab ${statusFilter=='ACTIVE'           ? 'active' : ''}">✅
									Hoạt động</a>
								<a href="?status=SUSPENDED"
									class="tab ${statusFilter=='SUSPENDED'        ? 'active' : ''}">🔴 Bị ngưng</a>
							</div>

							<%-- Tìm kiếm --%>
								<form method="get" action="" style="margin-bottom:16px;display:flex;gap:8px">
									<c:if test="${not empty statusFilter}">
										<input type="hidden" name="status" value="${statusFilter}">
									</c:if>
									<input type="text" name="keyword" class="form-control" style="max-width:300px"
										value="<c:out value='${keyword}'/>" placeholder="Tìm tên, địa chỉ KS...">
									<button type="submit" class="btn btn-primary">Tìm</button>
								</form>

								<table class="data-table">
									<thead>
										<tr>
											<th>Tên</th>
											<th>Owner</th>
											<th>Khu vực</th>
											<th>Sao</th>
											<th>Trạng thái</th>
											<th>Ngày tạo</th>
											<th>Thao tác</th>
										</tr>
									</thead>
									<tbody>
										<c:forEach var="hotel" items="${hotels}">
											<tr>
												<td>
													<strong>${hotel.name}</strong><br>
													<small class="text-muted">${hotel.address}</small>
												</td>
												<td>${hotel.ownerName}</td>
												<td>${hotel.areaName}</td>
												<td>
													<c:if test="${hotel.starRating > 0}">
														<c:forEach begin="1" end="${hotel.starRating}">★</c:forEach>
													</c:if>
												</td>
												<td>
													<span class="badge badge-${hotel.status}">
														<c:choose>
															<c:when test="${hotel.status == 'PENDING_APPROVAL'}">⏳ Chờ
																duyệt
															</c:when>
															<c:when test="${hotel.status == 'ACTIVE'}">✅ Hoạt động
															</c:when>
															<c:when test="${hotel.status == 'SUSPENDED'}">🔴 Bị ngưng
															</c:when>
															<c:when test="${hotel.status == 'CLOSED'}">⚫ Đã đóng
															</c:when>
														</c:choose>
													</span>
												</td>
												<td style="font-size:12px">${hotel.createdAt}</td>
												<td>
													<%-- Eye icon: xem chi tiết --%>
														<a href="${pageContext.request.contextPath}/admin/hotels/detail?id=${hotel.id}"
															class="btn btn-outline-primary btn-sm"
															style="margin-right:4px;" title="Xem chi tiết">
															<i class="fa-solid fa-eye"></i>
														</a>
														<c:if test="${hotel.status == 'PENDING_APPROVAL'}">
															<form method="post"
																action="${pageContext.request.contextPath}/admin/hotels/approve"
																style="display:inline">
																<input type="hidden" name="hotelId" value="${hotel.id}">
																<button type="submit" class="btn btn-success btn-sm"
																	onclick="return confirm('Duyệt khách sạn ${hotel.name}?')">
																	✓ Duyệt
																</button>
															</form>
														</c:if>
														<c:if test="${hotel.status == 'ACTIVE'}">
															<form method="post"
																action="${pageContext.request.contextPath}/admin/hotels/suspend"
																style="display:inline">
																<input type="hidden" name="hotelId" value="${hotel.id}">
																<button type="submit" class="btn btn-danger btn-sm"
																	onclick="return confirm('Tạm ngưng khách sạn ${hotel.name}?')">
																	⏸ Ngưng
																</button>
															</form>
														</c:if>
														<%-- SUSPENDED: nút kích hoạt lại (route approve) --%>
															<c:if test="${hotel.status == 'SUSPENDED'}">
																<form method="post"
																	action="${pageContext.request.contextPath}/admin/hotels/approve"
																	style="display:inline">
																	<input type="hidden" name="hotelId"
																		value="${hotel.id}">
																	<button type="submit" class="btn btn-success btn-sm"
																		onclick="return confirm('Kích hoạt lại khách sạn ${hotel.name}?')">
																		✅ Kích hoạt lại
																	</button>
																</form>
															</c:if>
												</td>
											</tr>
										</c:forEach>
									</tbody>
								</table>

								<%-- Phân trang --%>
									<c:if test="${totalPages > 1}">
										<div class="pagination">
											<c:forEach begin="1" end="${totalPages}" var="p">
												<c:choose>
													<c:when test="${p == currentPage}"><span
															class="page-current">${p}</span></c:when>
													<c:otherwise><a
															href="?status=${statusFilter}&keyword=${keyword}&page=${p}">${p}</a>
													</c:otherwise>
												</c:choose>
											</c:forEach>
										</div>
									</c:if>
					</div><%-- /container --%>

						<%@ include file="/views/common/footer.jsp" %>
			</body>

			</html>