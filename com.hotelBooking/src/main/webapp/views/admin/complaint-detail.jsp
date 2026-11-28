<%@ page contentType="text/html;charset=UTF-8" language="java" %>
	<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
		<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
			<!DOCTYPE html>
			<html lang="vi">

			<head>
				<%@ include file="/views/common/head.jsp" %>
					<title>Xử lý khiếu nại #${complaint.id} – Admin</title>
			</head>

			<body>
				<%@ include file="/views/common/navbar-admin.jsp" %>

					<div class="container" style="max-width:800px">

						<c:if test="${not empty param.msg}">
							<div class="alert alert-success">${param.msg}</div>
						</c:if>
						<c:if test="${not empty param.error}">
							<div class="alert alert-danger">${param.error}</div>
						</c:if>

						<h2>Khiếu nại #${complaint.id}
							<span class="badge badge-${complaint.statusStr}">
								<c:choose>
									<c:when test="${complaint.statusStr == 'PENDING'}">⏳ Chờ xử lý</c:when>
									<c:when test="${complaint.statusStr == 'INVESTIGATING'}">🔍 Đang điều tra</c:when>
									<c:when test="${complaint.statusStr == 'RESOLVED'}">✅ Đã giải quyết</c:when>
									<c:when test="${complaint.statusStr == 'REJECTED'}">❌ Đã từ chối</c:when>
								</c:choose>
							</span>
						</h2>

						<%-- THÔNG TIN KHIẾU NẠI --%>
							<div class="card">
								<h3>${complaint.title}</h3>
								<table class="detail-table">
									<tr>
										<td>Khách hàng:</td>
										<td><strong>${complaint.customerName}</strong></td>
									</tr>
									<tr>
										<td>Khách sạn:</td>
										<td>${complaint.hotelName}</td>
									</tr>
									<tr>
										<td>Booking #:</td>
										<td>${complaint.bookingId}</td>
									</tr>
									<tr>
										<td>Ngày gửi:</td>
										<td>${complaint.createdAt}</td>
									</tr>
								</table>
								<div class="complaint-content">
									<h4>Nội dung khiếu nại:</h4>
									<p>${complaint.content}</p>
								</div>
								<c:if test="${not empty complaint.adminNote}">
									<div class="admin-note">
										<h4>Ghi chú Admin:</h4>
										<p>${complaint.adminNote}</p>
										<c:if test="${complaint.refundAmount > 0}">
											<p>Số tiền hoàn:
												<strong>
													<fmt:formatNumber value="${complaint.refundAmount}" type="number"
														groupingUsed="true" /> đ
												</strong>
											</p>
										</c:if>
									</div>
								</c:if>
							</div>

							<%-- THÔNG TIN BOOKING LIÊN QUAN --%>
								<c:if test="${not empty booking}">
									<div class="card">
										<h3>Thông tin đặt phòng liên quan</h3>
										<table class="detail-table">
											<tr>
												<td>Phòng:</td>
												<td>${booking.roomTypeName}</td>
											</tr>
											<tr>
												<td>Check-in:</td>
												<td>${booking.checkIn}</td>
											</tr>
											<tr>
												<td>Check-out:</td>
												<td>${booking.checkOut}</td>
											</tr>
											<tr>
												<td>Tổng tiền:</td>
												<td>
													<fmt:formatNumber value="${booking.totalPrice}" type="number"
														groupingUsed="true" /> đ
												</td>
											</tr>
											<tr>
												<td>Trạng thái booking:</td>
												<td>${booking.statusStr}</td>
											</tr>
										</table>
									</div>
								</c:if>

								<%-- FORM XỬ LÝ – chỉ hiện khi chưa đóng --%>
									<c:if test="${not complaint.closed}">
										<div class="card">
											<h3>Xử lý khiếu nại</h3>
											<form method="post"
												action="${pageContext.request.contextPath}/admin/complaints/update">
												<input type="hidden" name="complaintId" value="${complaint.id}">

												<div class="form-group">
													<label>Quyết định *</label>
													<div class="radio-group">
														<label class="radio-label">
															<input type="radio" name="status" value="INVESTIGATING">
															Đang điều tra
														</label>
														<label class="radio-label">
															<input type="radio" name="status" value="RESOLVED">
															Chấp nhận &amp; giải quyết
														</label>
														<label class="radio-label">
															<input type="radio" name="status" value="REJECTED">
															Từ chối khiếu nại
														</label>
													</div>
												</div>

												<div class="form-group" id="refundGroup" style="display:none">
													<label for="refundAmount">Số tiền hoàn trả (đồng)</label>
													<input type="number" id="refundAmount" name="refundAmount"
														class="form-control" min="0" step="10000" placeholder="0">
													<small>Giá trị đơn đặt:&nbsp;
														<strong>
															<fmt:formatNumber value="${booking.totalPrice}"
																type="number" groupingUsed="true" /> đ
														</strong>
														&nbsp;– Để 0 nếu không hoàn tiền. Có thể nhập vượt do thưởng/bù
														chi phí.
													</small>
												</div>

												<div class="form-group">
													<label for="adminNote">Ghi chú / Lý do *</label>
													<textarea id="adminNote" name="adminNote" class="form-control"
														rows="4" required
														placeholder="Mô tả quyết định, kết quả điều tra..."></textarea>
												</div>

												<button type="submit" class="btn btn-primary"
													onclick="return confirm('Xác nhận xử lý khiếu nại này?')">
													Lưu quyết định
												</button>
											</form>
										</div>
									</c:if>

					</div><%-- /container --%>

						<script>
							document.querySelectorAll('[name=status]').forEach(function (radio) {
								radio.addEventListener('change', function () {
									document.getElementById('refundGroup').style.display =
										this.value === 'RESOLVED' ? 'block' : 'none';
								});
							});
						</script>

						<%@ include file="/views/common/footer.jsp" %>
			</body>

			</html>