<%@ page contentType="text/html;charset=UTF-8" language="java" %>
	<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
		<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
			<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
				<!DOCTYPE html>
				<html lang="vi">

				<head>
					<%@ include file="/views/common/head.jsp" %>
						<title>Quản lý vật tư – Owner Portal</title>
						<link rel="stylesheet"
							href="${pageContext.request.contextPath}/static/css/supply-manage.css?v=3">

				</head>

				<body>
					<%@ include file="/views/common/navbar-owner.jsp" %>

						<div class="sp-page" id="supplyPage">
							<div class="sp-container">

								<%-- Page Header --%>
									<div class="sp-page-header">
										<div class="sp-breadcrumb">
											<a href="${pageContext.request.contextPath}/owner/dashboard"><i
													class="fa-solid fa-house"></i></a>
											<i class="fa-solid fa-chevron-right sp-bc-sep"></i>
											<a href="${pageContext.request.contextPath}/owner/supplies">Vật tư</a>
											<c:if test="${not empty selectedHotel}">
												<i class="fa-solid fa-chevron-right sp-bc-sep"></i>
												<a
													href="${pageContext.request.contextPath}/owner/supplies?hotelId=${selectedHotel.id}">
													<c:out value="${selectedHotel.name}" />
												</a>
											</c:if>
											<c:if test="${not empty selectedRoomType}">
												<i class="fa-solid fa-chevron-right sp-bc-sep"></i>
												<a
													href="${pageContext.request.contextPath}/owner/supplies?hotelId=${selectedHotel.id}&roomTypeId=${selectedRoomType.id}">
													<c:out value="${selectedRoomType.name}" />
												</a>
											</c:if>
											<c:if test="${not empty selectedRoomNum}">
												<i class="fa-solid fa-chevron-right sp-bc-sep"></i>
												<span>Phòng ${selectedRoomNum}</span>
											</c:if>
										</div>
										<h1 class="sp-page-title">
											<i class="fa-solid fa-boxes-stacked"></i>
											<c:choose>
												<c:when test="${not empty selectedRoom}">Vật tư –
													<c:out value="${selectedRoom.name}" /> (Phòng ${selectedRoomNum})
												</c:when>
												<c:when test="${not empty selectedRoomType}">Chọn phòng –
													<c:out value="${selectedRoomType.name}" />
												</c:when>
												<c:when test="${not empty selectedHotel}">Chọn loại phòng –
													<c:out value="${selectedHotel.name}" />
												</c:when>
												<c:otherwise>Quản lý vật tư</c:otherwise>
											</c:choose>
										</h1>
									</div>

									<%-- Messages --%>
										<c:if test="${not empty param.msg}">
											<div class="sp-alert sp-alert--success"><i
													class="fa-solid fa-check-circle"></i>
												<c:out value="${param.msg}" />
											</div>
										</c:if>
										<c:if test="${not empty param.error}">
											<div class="sp-alert sp-alert--danger"><i
													class="fa-solid fa-exclamation-circle"></i>
												<c:out value="${param.error}" />
											</div>
										</c:if>

										<%-- ═══ Chọn khách sạn ═══ --%>
											<c:if test="${empty selectedHotel}">
												<div class="sp-step-title"><i class="fa-solid fa-1"></i> Chọn khách sạn
												</div>
												<c:if test="${empty hotels}">
													<div class="sp-empty"><i class="fa-solid fa-hotel"></i>
														<p>Bạn chưa có khách sạn nào</p>
													</div>
												</c:if>
												<div class="sp-hotel-grid" id="hotelGrid">
													<c:forEach var="h" items="${hotels}">
														<a href="${pageContext.request.contextPath}/owner/supplies?hotelId=${h.id}"
															class="sp-hotel-card" id="hotelCard${h.id}">
															<div class="sp-hotel-card__icon"><i
																	class="fa-solid fa-hotel"></i></div>
															<div class="sp-hotel-card__info">
																<div class="sp-hotel-card__name">
																	<c:out value="${h.name}" />
																</div>
																<div class="sp-hotel-card__addr"><i
																		class="fa-solid fa-location-dot"></i>
																	<c:out value="${h.address}" />
																</div>
															</div>
															<i
																class="fa-solid fa-chevron-right sp-hotel-card__arrow"></i>
														</a>
													</c:forEach>
												</div>
											</c:if>

											<%-- ═══ Chọn loại phòng ═══ --%>
												<c:if test="${not empty selectedHotel and empty selectedRoomType}">
													<div class="sp-step-info">
														<i class="fa-solid fa-circle-info"></i>
														Chọn <strong>loại phòng</strong> bạn muốn quản lý vật tư
													</div>
													<div class="sp-step-title"><i class="fa-solid fa-2"></i> Chọn loại
														phòng</div>
													<c:if test="${empty roomTypes}">
														<div class="sp-empty"><i class="fa-solid fa-bed"></i>
															<p>Khách sạn này chưa có loại phòng nào</p>
														</div>
													</c:if>
													<div class="sp-room-grid" id="roomTypeGrid">
														<c:forEach var="rt" items="${roomTypes}">
															<a href="${pageContext.request.contextPath}/owner/supplies?hotelId=${selectedHotel.id}&roomTypeId=${rt.id}"
																class="sp-room-card" id="roomTypeCard${rt.id}">
																<div class="sp-room-card__img">
																	<c:choose>
																		<c:when test="${not empty rt.primaryImage}">
																			<img src="${pageContext.request.contextPath}/${rt.primaryImage}"
																				alt="<c:out value='${rt.name}'/>">
																		</c:when>
																		<c:otherwise>
																			<div class="sp-room-card__img-ph"><i
																					class="fa-solid fa-bed"></i></div>
																		</c:otherwise>
																	</c:choose>
																</div>
																<div class="sp-room-card__info">
																	<div class="sp-room-card__name">
																		<c:out value="${rt.name}" />
																	</div>
																	<div class="sp-room-card__meta">
																		<c:if test="${not empty rt.bedType}"><span><i
																					class="fa-solid fa-bed"></i>
																				<c:out value="${rt.bedType}" />
																			</span></c:if>
																		<span><i class="fa-solid fa-door-open"></i>
																			${rt.totalRooms} phòng</span>
																	</div>
																</div>
																<div class="sp-room-card__action">
																	<i class="fa-solid fa-boxes-stacked"></i> Xem phòng
																	<i class="fa-solid fa-arrow-right"></i>
																</div>
															</a>
														</c:forEach>
													</div>
												</c:if>

												<%-- ═══ Chọn phòng cụ thể ═══ --%>
													<c:if test="${not empty selectedRoomType and empty selectedRoom}">
														<%-- Info bar loại phòng --%>
															<div class="sp-room-type-info-bar">
																<div class="sp-room-type-info-bar__main">
																	<i class="fa-solid fa-bed"
																		style="font-size:1.5rem;opacity:.9;"></i>
																	<div>
																		<div class="sp-room-type-info-bar__name">
																			<c:out value="${selectedRoomType.name}" />
																		</div>
																		<div class="sp-room-type-info-bar__meta">
																			<c:out value="${selectedHotel.name}" />
																			<c:if
																				test="${not empty selectedRoomType.bedType}">
																				·
																				<c:out
																					value="${selectedRoomType.bedType}" />
																			</c:if>
																			· ${selectedRoomType.totalRooms} phòng
																		</div>
																	</div>
																</div>
																<a href="${pageContext.request.contextPath}/owner/supplies?hotelId=${selectedHotel.id}"
																	class="sp-btn sp-btn--outline sp-btn--sm"
																	style="border-color:rgba(255,255,255,.5);color:#fff;background:rgba(255,255,255,.1);">
																	<i class="fa-solid fa-arrow-left"></i> Đổi loại
																	phòng
																</a>
															</div>

															<div class="sp-step-info">
																<i class="fa-solid fa-circle-info"></i>
																Chọn phòng bạn muốn xem / quản lý vật tư
															</div>
															<div class="sp-step-title"><i class="fa-solid fa-3"></i>
																Chọn phòng</div>

															<c:choose>
																<c:when test="${selectedRoomType.totalRooms <= 0}">
																	<div class="sp-empty">
																		<i class="fa-solid fa-bed"></i>
																		<p>Loại phòng này chưa cấu hình số phòng.</p>
																		<a href="${pageContext.request.contextPath}/owner/rooms/edit?id=${selectedRoomType.id}&hotelId=${selectedHotel.id}"
																			class="sp-btn sp-btn--primary">
																			<i class="fa-solid fa-pen"></i> Chỉnh sửa
																			loại phòng
																		</a>
																	</div>
																</c:when>
																<c:otherwise>
																	<div class="sp-room-num-grid" id="roomNumGrid">
																		<c:forEach begin="1"
																			end="${selectedRoomType.totalRooms}"
																			var="rn">
																			<a href="${pageContext.request.contextPath}/owner/supplies?hotelId=${selectedHotel.id}&roomTypeId=${selectedRoomType.id}&roomNum=${rn}"
																				class="sp-room-num-card"
																				id="roomNumCard${rn}">
																				<i class="fa-solid fa-door-open"></i>
																				<div class="sp-room-num-card__num">${rn}
																				</div>
																				<div class="sp-room-num-card__label">
																					Phòng ${rn}</div>
																			</a>
																		</c:forEach>
																	</div>
																</c:otherwise>
															</c:choose>
													</c:if>

													<%-- ═══ Quản lý vật tư ═══ --%>
														<c:if test="${not empty selectedRoom}">
															<div class="sp-supply-layout" id="supplyLayout">

																<%-- Room info bar --%>
																	<div class="sp-room-info-bar" id="spRoomInfoBar">
																		<div class="sp-room-info-bar__main">
																			<i class="fa-solid fa-door-open"></i>
																			<div>
																				<div class="sp-room-info-bar__name">
																					<c:out
																						value="${selectedRoom.name}" />
																					<span class="sp-current-room-badge">
																						<i
																							class="fa-solid fa-hashtag"></i>
																						Phòng ${selectedRoomNum}
																					</span>
																				</div>
																				<div class="sp-room-info-bar__hotel">
																					<c:out
																						value="${selectedHotel.name}" />
																				</div>
																			</div>
																		</div>
																		<div
																			style="display:flex;gap:.5rem;flex-wrap:wrap;">
																			<a href="${pageContext.request.contextPath}/owner/supplies?hotelId=${selectedHotel.id}&roomTypeId=${selectedRoom.id}"
																				class="sp-btn sp-btn--outline sp-btn--sm">
																				<i class="fa-solid fa-arrow-left"></i>
																				Đổi phòng
																			</a>
																			<a href="${pageContext.request.contextPath}/owner/supplies?hotelId=${selectedHotel.id}"
																				class="sp-btn sp-btn--outline sp-btn--sm">
																				<i class="fa-solid fa-bed"></i> Đổi loại
																				phòng
																			</a>
																		</div>
																	</div>

																	<%-- Supply list + Add form --%>
																		<div class="sp-content">

																			<%-- Add supply form --%>
																				<div class="sp-add-card" id="spAddCard">
																					<div class="sp-add-card__title"><i
																							class="fa-solid fa-plus-circle"></i>
																						Thêm vật tư mới</div>
																					<form method="post"
																						action="${pageContext.request.contextPath}/owner/supplies/add"
																						class="sp-add-form"
																						id="spAddForm">
																						<input type="hidden"
																							name="hotelId"
																							value="${selectedHotel.id}">
																						<input type="hidden"
																							name="roomTypeId"
																							value="${selectedRoomType.id}">
																						<input type="hidden"
																							name="roomNum"
																							value="${selectedRoomNum}">
																						<div class="sp-form-grid">
																							<div class="sp-form-group">
																								<label>Tên vật tư
																									*</label>
																								<input type="text"
																									name="name"
																									class="sp-input"
																									required
																									placeholder="Ví dụ: Dầu gội, Remote TV...">
																							</div>
																							<div class="sp-form-group">
																								<label>Danh mục</label>
																								<select name="category"
																									class="sp-input">
																									<option
																										value="AMENITY">
																										Tiện nghi
																									</option>
																									<option
																										value="ELECTRONICS">
																										Điện tử</option>
																									<option
																										value="FURNITURE">
																										Nội thất
																									</option>
																									<option
																										value="FOOD">Đồ
																										ăn uống</option>
																									<option
																										value="LINEN">
																										Vải vóc</option>
																									<option
																										value="OTHER">
																										Khác</option>
																								</select>
																							</div>
																							<div class="sp-form-group">
																								<label>Đơn vị</label>
																								<input type="text"
																									name="unit"
																									class="sp-input"
																									placeholder="Cái, chiếc, bộ...">
																							</div>
																							<div class="sp-form-group">
																								<label>Số lượng</label>
																								<input type="number"
																									name="quantity"
																									class="sp-input"
																									min="0" value="1">
																							</div>
																							<div class="sp-form-group">
																								<label>Giá mỗi đơn vị
																									(₫)</label>
																								<input type="number"
																									name="pricePerUnit"
																									class="sp-input"
																									min="0" step="1000"
																									placeholder="0">
																							</div>
																							<div class="sp-form-group">
																								<label>Ghi chú</label>
																								<input type="text"
																									name="notes"
																									class="sp-input"
																									placeholder="Ghi chú tùy chọn...">
																							</div>
																						</div>
																						<div class="sp-form-actions">
																							<button type="submit"
																								class="sp-btn sp-btn--primary">
																								<i
																									class="fa-solid fa-plus"></i>
																								Thêm vật tư
																							</button>
																						</div>
																					</form>
																				</div>

																				<%-- Supply list table --%>
																					<div class="sp-list-card"
																						id="spListCard">
																						<div
																							class="sp-list-card__header">
																							<div
																								class="sp-list-card__title">
																								<i
																									class="fa-solid fa-list"></i>
																								Danh sách vật tư
																								<span
																									class="sp-count-badge">${fn:length(supplies)}</span>
																							</div>
																						</div>

																						<c:if test="${empty supplies}">
																							<div class="sp-empty">
																								<i
																									class="fa-solid fa-box-open"></i>
																								<p>Chưa có vật tư nào.
																									Thêm vật tư đầu tiên
																									ở trên.</p>
																							</div>
																						</c:if>

																						<c:if
																							test="${not empty supplies}">
																							<div class="sp-table-wrap">
																								<table class="sp-table"
																									id="spTable">
																									<thead>
																										<tr>
																											<th>Tên vật
																												tư</th>
																											<th>Danh mục
																											</th>
																											<th>Đơn vị
																											</th>
																											<th>Số lượng
																											</th>
																											<th>Giá/đơn
																												vị</th>
																											<th>Ghi chú
																											</th>
																											<th>Thao tác
																											</th>
																										</tr>
																									</thead>
																									<tbody>
																										<c:forEach
																											var="s"
																											items="${supplies}"
																											varStatus="st">
																											<tr
																												id="supplyRow${s.id}">
																												<td
																													class="sp-supply-name">
																													<i
																														class="fa-solid fa-box sp-cat-icon sp-cat-${fn:toLowerCase(s.categoryStr)}"></i>
																													<c:out
																														value="${s.name}" />
																												</td>
																												<td>
																													<span
																														class="sp-cat-badge sp-cat-badge--${fn:toLowerCase(s.categoryStr)}">
																														<c:out
																															value="${s.categoryDisplay}" />
																													</span>
																												</td>
																												<td>
																													<c:out
																														value="${s.unit}"
																														default="—" />
																												</td>
																												<td
																													class="sp-qty">
																													<c:choose>
																														<c:when
																															test="${s.quantity <= 0}">
																															<span
																																class="sp-qty--zero">
																																<c:out
																																	value="${s.quantity}" />
																															</span>
																														</c:when>
																														<c:otherwise>
																															<c:out
																																value="${s.quantity}" />
																														</c:otherwise>
																													</c:choose>
																												</td>
																												<td
																													class="sp-price">
																													<c:if
																														test="${s.pricePerUnit > 0}">
																														<fmt:formatNumber
																															value="${s.pricePerUnit}"
																															type="number"
																															groupingUsed="true" />
																														₫
																													</c:if>
																													<c:if
																														test="${s.pricePerUnit <= 0}">
																														—
																													</c:if>
																												</td>
																												<td
																													class="sp-notes">
																													<c:out
																														value="${s.notes}"
																														default="—" />
																												</td>
																												<td
																													class="sp-actions">
																													<button
																														class="sp-btn sp-btn--icon sp-btn--edit"
																														data-id="${s.id}"
																														data-name="<c:out value='${s.name}'/>"
																														data-unit="<c:out value='${s.unit}'/>"
																														data-cat="<c:out value='${s.categoryStr}'/>"
																														data-notes="<c:out value='${s.notes}'/>"
																														data-qty="${s.quantity}"
																														data-price="${s.pricePerUnit}"
																														onclick="editSupply(this)"
																														title="Sửa">
																														<i
																															class="fa-solid fa-pen"></i>
																													</button>
																													<form
																														method="post"
																														action="${pageContext.request.contextPath}/owner/supplies/delete"
																														style="display:inline;"
																														onsubmit="return confirm('Xóa vật tư &quot;${s.name}&quot;?')">
																														<input
																															type="hidden"
																															name="id"
																															value="${s.id}">
																														<input
																															type="hidden"
																															name="hotelId"
																															value="${selectedHotel.id}">
																														<input
																															type="hidden"
																															name="roomTypeId"
																															value="${selectedRoomType.id}">
																														<input
																															type="hidden"
																															name="roomNum"
																															value="${selectedRoomNum}">
																														<button
																															type="submit"
																															class="sp-btn sp-btn--icon sp-btn--delete"
																															title="Xóa">
																															<i
																																class="fa-solid fa-trash"></i>
																														</button>
																													</form>
																												</td>
																											</tr>
																										</c:forEach>
																									</tbody>
																								</table>
																							</div>
																						</c:if>
																					</div>

																		</div><%-- /sp-content --%>
															</div><%-- /sp-supply-layout --%>
														</c:if>

							</div>
						</div>

						<%-- Edit Modal --%>
							<div class="sp-modal-overlay" id="spEditModal" style="display:none;"
								onclick="closeEditModal()">
								<div class="sp-modal" onclick="event.stopPropagation()">
									<div class="sp-modal-header">
										<h3><i class="fa-solid fa-pen"></i> Sửa vật tư</h3>
										<button class="sp-modal-close" onclick="closeEditModal()"><i
												class="fa-solid fa-xmark"></i></button>
									</div>
									<form method="post" action="${pageContext.request.contextPath}/owner/supplies/edit"
										class="sp-modal-body" id="editForm">
										<input type="hidden" name="id" id="editId">
										<input type="hidden" name="hotelId" value="${selectedHotel.id}">
										<input type="hidden" name="roomTypeId" value="${selectedRoomType.id}">
										<input type="hidden" name="roomNum" value="${selectedRoomNum}">
										<div class="sp-form-group">
											<label>Tên vật tư *</label>
											<input type="text" name="name" id="editName" class="sp-input" required>
										</div>
										<div class="sp-form-group">
											<label>Danh mục</label>
											<select name="category" id="editCategory" class="sp-input">
												<option value="AMENITY">Tiện nghi</option>
												<option value="ELECTRONICS">Điện tử</option>
												<option value="FURNITURE">Nội thất</option>
												<option value="FOOD">Đồ ăn uống</option>
												<option value="LINEN">Vải vóc</option>
												<option value="OTHER">Khác</option>
											</select>
										</div>
										<div class="sp-form-group">
											<label>Đơn vị</label>
											<input type="text" name="unit" id="editUnit" class="sp-input">
										</div>
										<div class="sp-form-group">
											<label>Số lượng</label>
											<input type="number" name="quantity" id="editQty" class="sp-input" min="0">
										</div>
										<div class="sp-form-group">
											<label>Giá/đơn vị (₫)</label>
											<input type="number" name="pricePerUnit" id="editPrice" class="sp-input"
												min="0" step="1000">
										</div>
										<div class="sp-form-group">
											<label>Ghi chú</label>
											<input type="text" name="notes" id="editNotes" class="sp-input">
										</div>
										<div class="sp-modal-footer">
											<button type="submit" class="sp-btn sp-btn--primary"><i
													class="fa-solid fa-save"></i> Lưu</button>
											<button type="button" class="sp-btn sp-btn--outline"
												onclick="closeEditModal()">Hủy</button>
										</div>
									</form>
								</div>
							</div>

							<%@ include file="/views/common/footer.jsp" %>

								<script>
									function editSupply(btn) {
										var id = btn.getAttribute('data-id');
										var name = btn.getAttribute('data-name');
										var unit = btn.getAttribute('data-unit');
										var cat = btn.getAttribute('data-cat');
										var notes = btn.getAttribute('data-notes');
										var qty = btn.getAttribute('data-qty');
										var price = btn.getAttribute('data-price');

										document.getElementById('editId').value = id || '';
										document.getElementById('editName').value = name || '';
										document.getElementById('editUnit').value = unit || '';
										document.getElementById('editQty').value = qty || '0';
										document.getElementById('editPrice').value = price || '';
										document.getElementById('editNotes').value = notes || '';
										var sel = document.getElementById('editCategory');
										for (var i = 0; i < sel.options.length; i++) {
											if (sel.options[i].value === cat) {sel.selectedIndex = i; break;}
										}
										document.getElementById('spEditModal').style.display = 'flex';
									}
									function closeEditModal() {
										document.getElementById('spEditModal').style.display = 'none';
									}
									document.addEventListener('keydown', function (e) {if (e.key === 'Escape') closeEditModal();});
								</script>
				</body>

				</html>