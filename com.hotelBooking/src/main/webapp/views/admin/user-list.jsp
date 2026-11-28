<%@ page contentType="text/html;charset=UTF-8" language="java" %>
	<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
		<!DOCTYPE html>
		<html lang="vi">

		<head>
			<%@ include file="/views/common/head.jsp" %>
				<title>Quản lý người dùng – Admin</title>
		</head>

		<body>
			<%@ include file="/views/common/navbar-admin.jsp" %>

				<div class="container">
					<div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:16px;">
						<h2 style="margin:0;">Quản lý người dùng</h2>
						<button onclick="document.getElementById('addUserModal').style.display='flex'"
							class="btn btn-primary" style="display:flex; align-items:center; gap:7px;">
							<i class="fa-solid fa-user-plus"></i> Thêm người dùng
						</button>
					</div>

					<c:if test="${not empty param.msg}">
						<div class="alert alert-success">${param.msg}</div>
					</c:if>
					<c:if test="${not empty param.error}">
						<div class="alert alert-danger">${param.error}</div>
					</c:if>

					<%-- Modal Thêm User --%>
						<div id="addUserModal" style="display:none; position:fixed; inset:0; background:rgba(0,0,0,.55); z-index:9999;
                                align-items:center; justify-content:center;">
							<div style="background:#fff; border-radius:14px; padding:32px; width:480px; max-width:95vw;
                                    box-shadow:0 8px 40px rgba(0,0,0,.25); position:relative;">
								<button onclick="document.getElementById('addUserModal').style.display='none'" style="position:absolute; top:12px; right:16px; background:none; border:none;
                                           font-size:1.3rem; cursor:pointer; color:#6b7280;">✕</button>
								<h3 style="margin:0 0 20px; font-size:1.1rem; font-weight:700; color:#1f2937;">
									<i class="fa-solid fa-user-plus" style="color:#003580;"></i> Thêm người dùng mới
								</h3>
								<form method="post" action="${pageContext.request.contextPath}/admin/users/add">
									<div style="margin-bottom:14px;">
										<label
											style="font-size:.85rem; font-weight:600; color:#374151; display:block; margin-bottom:5px;">
											Họ và tên <span style="color:#dc2626;">*</span>
										</label>
										<input type="text" name="fullName" required
											style="width:100%; padding:9px 12px; border:1.5px solid #e5e7eb; border-radius:8px; font-size:.9rem;"
											placeholder="Nguyễn Văn A">
									</div>
									<div style="margin-bottom:14px;">
										<label
											style="font-size:.85rem; font-weight:600; color:#374151; display:block; margin-bottom:5px;">
											Email <span style="color:#dc2626;">*</span>
										</label>
										<input type="email" name="email" required
											style="width:100%; padding:9px 12px; border:1.5px solid #e5e7eb; border-radius:8px; font-size:.9rem;"
											placeholder="user@example.com">
									</div>
									<div style="margin-bottom:14px;">
										<label
											style="font-size:.85rem; font-weight:600; color:#374151; display:block; margin-bottom:5px;">
											Mật khẩu <span style="color:#dc2626;">*</span>
										</label>
										<input type="password" name="password" required
											style="width:100%; padding:9px 12px; border:1.5px solid #e5e7eb; border-radius:8px; font-size:.9rem;"
											placeholder="Ít nhất 6 ký tự">
									</div>
									<div style="margin-bottom:14px;">
										<label
											style="font-size:.85rem; font-weight:600; color:#374151; display:block; margin-bottom:5px;">Số
											điện thoại</label>
										<input type="text" name="phone"
											style="width:100%; padding:9px 12px; border:1.5px solid #e5e7eb; border-radius:8px; font-size:.9rem;"
											placeholder="0901234567">
									</div>
									<div style="margin-bottom:20px;">
										<label
											style="font-size:.85rem; font-weight:600; color:#374151; display:block; margin-bottom:5px;">Vai
											trò</label>
										<select name="role"
											style="width:100%; padding:9px 12px; border:1.5px solid #e5e7eb; border-radius:8px; font-size:.9rem;">
											<option value="CUSTOMER">👤 Customer</option>
											<option value="HOTEL_OWNER">🏨 Hotel Owner</option>
											<option value="ADMIN">⚙️ Admin</option>
										</select>
									</div>
									<div style="display:flex; gap:10px; justify-content:flex-end;">
										<button type="button"
											onclick="document.getElementById('addUserModal').style.display='none'"
											class="btn btn-secondary">Hủy</button>
										<button type="submit" class="btn btn-primary">
											<i class="fa-solid fa-user-plus"></i> Tạo người dùng
										</button>
									</div>
								</form>
							</div>
						</div>

						<%-- Filter + Search --%>
							<form method="get" action="" style="display:flex;gap:8px;margin-bottom:16px;flex-wrap:wrap">
								<select name="role" class="form-control" style="width:160px">
									<option value="">-- Tất cả role --</option>
									<option value="CUSTOMER" ${roleFilter=='CUSTOMER' ? 'selected' : '' }>Customer
									</option>
									<option value="HOTEL_OWNER" ${roleFilter=='HOTEL_OWNER' ? 'selected' : '' }>Hotel
										Owner
									</option>
									<option value="ADMIN" ${roleFilter=='ADMIN' ? 'selected' : '' }>Admin</option>
								</select>
								<select name="status" class="form-control" style="width:150px">
									<option value="">-- Tất cả trạng thái --</option>
									<option value="ACTIVE" ${statusFilter=='ACTIVE' ? 'selected' : '' }>Active</option>
									<option value="INACTIVE" ${statusFilter=='INACTIVE' ? 'selected' : '' }>Inactive
									</option>
									<option value="BANNED" ${statusFilter=='BANNED' ? 'selected' : '' }>Banned</option>
								</select>
								<input type="text" name="keyword" class="form-control" style="flex:1;min-width:200px"
									value="<c:out value='${keyword}'/>" placeholder="Tìm tên, email...">
								<button type="submit" class="btn btn-primary">Tìm</button>
							</form>

							<table class="data-table">
								<thead>
									<tr>
										<th>Họ tên</th>
										<th>Email</th>
										<th>SĐT</th>
										<th>Role</th>
										<th>Trạng thái</th>
										<th>Ngày tạo</th>
										<th>Thao tác</th>
									</tr>
								</thead>
								<tbody>
									<c:forEach var="u" items="${users}">
										<tr>
											<td><strong>${u.fullName}</strong></td>
											<td>${u.email}</td>
											<td>${u.phone}</td>
											<td>
												<span
													class="badge badge-${u.role == 'ADMIN' ? 'INVESTIGATING' : u.role == 'HOTEL_OWNER' ? 'CONFIRMED' : 'PENDING'}">
													${u.role == 'CUSTOMER' ? '👤 Customer' : u.role == 'HOTEL_OWNER' ?
													'🏨
													Owner' : '⚙️ Admin'}
												</span>
											</td>
											<td>
												<span
													class="badge badge-${u.status == 'ACTIVE' ? 'CONFIRMED' : 'CANCELLED'}">
													${u.status == 'ACTIVE' ? '✅ Active' : u.status == 'INACTIVE' ? '⏸
													Inactive' : '🔴 Banned'}
												</span>
											</td>
											<td style="font-size:12px">${u.createdAt}</td>
											<td>
												<div style="display:flex;gap:4px;align-items:center;flex-wrap:wrap;">
													<a href="${pageContext.request.contextPath}/admin/users/detail?id=${u.id}"
														style="padding:.25rem .6rem;background:#ede9fe;color:#7c3aed;border-radius:6px;
                                                      font-size:.75rem;font-weight:700;text-decoration:none;">
														<i class="fa-solid fa-eye"></i>
													</a>
													<c:if test="${u.role != 'ADMIN'}">
														<form method="post"
															action="${pageContext.request.contextPath}/admin/users/status"
															style="display:inline;">
															<input type="hidden" name="userId" value="${u.id}">
															<c:choose>
																<c:when test="${u.status == 'ACTIVE'}">
																	<input type="hidden" name="status" value="BANNED">
																	<button type="submit" class="btn btn-danger btn-sm"
																		onclick="return confirm('Khóa tài khoản ${u.email}?')">Khóa</button>
																</c:when>
																<c:otherwise>
																	<input type="hidden" name="status" value="ACTIVE">
																	<button type="submit" class="btn btn-success btn-sm"
																		onclick="return confirm('Mở khóa ${u.email}?')">Mở
																		khóa</button>
																</c:otherwise>
															</c:choose>
														</form>
													</c:if>
												</div>
											</td>
										</tr>
									</c:forEach>
								</tbody>
							</table>

							<c:if test="${totalPages > 1}">
								<div class="pagination">
									<c:forEach begin="1" end="${totalPages}" var="p">
										<c:choose>
											<c:when test="${p == currentPage}"><span class="page-current">${p}</span>
											</c:when>
											<c:otherwise><a
													href="?role=${roleFilter}&status=${statusFilter}&keyword=${keyword}&page=${p}">${p}</a>
											</c:otherwise>
										</c:choose>
									</c:forEach>
								</div>
							</c:if>
				</div><%-- /container --%>

					<%@ include file="/views/common/footer.jsp" %>
		</body>

		</html>