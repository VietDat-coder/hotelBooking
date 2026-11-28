<%@ page contentType="text/html;charset=UTF-8" language="java" %>
	<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
		<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
			<!DOCTYPE html>
			<html lang="vi">

			<head>
				<%@ include file="/views/common/head.jsp" %>
					<title>${empty room ? 'Thêm loại phòng' : 'Sửa loại phòng'} – Owner Portal</title>
					<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/room-form.css?v=3">
			</head>

			<body>
				<%@ include file="/views/common/navbar-owner.jsp" %>

					<div class="rf-page">
						<div class="rf-inner" id="roomFormPage">

							<%-- Header --%>
								<div style="margin-bottom:1.4rem;">
									<a href="${pageContext.request.contextPath}/owner/rooms?hotelId=${hotel.id}"
										style="font-size:.85rem;color:#6b7280;text-decoration:none;display:inline-flex;align-items:center;gap:.3rem;margin-bottom:.5rem;">
										<i class="fa-solid fa-arrow-left"></i> Quay lại danh sách phòng
									</a>
									<h1 style="font-size:1.35rem;font-weight:800;color:#1f2937;margin:0;">
										<i class="fa-solid fa-${empty room ? 'plus-circle' : 'pen-to-square'}"
											style="color:#3b82f6;"></i>
										${empty room ? 'Thêm loại phòng mới' : 'Sửa loại phòng'}
									</h1>
									<p style="margin:.25rem 0 0;font-size:.85rem;color:#6b7280;">
										Khách sạn: <strong>
											<c:out value="${hotel.name}" />
										</strong>
									</p>
									<%-- Alerts --%>
										<c:if test="${not empty param.msg}">
											<div style="margin-top:.75rem;background:#dcfce7;border:1px solid #86efac;color:#166534;
                        border-radius:8px;padding:.65rem 1rem;font-size:.85rem;" id="alertMsg">
												<i class="fa-solid fa-circle-check"></i>
												<c:out value="${param.msg}" />
											</div>
										</c:if>
										<c:if test="${not empty param.error}">
											<div style="margin-top:.75rem;background:#fee2e2;border:1px solid #fca5a5;color:#991b1b;
                        border-radius:8px;padding:.65rem 1rem;font-size:.85rem;" id="alertErr">
												<i class="fa-solid fa-circle-exclamation"></i>
												<c:out value="${param.error}" />
											</div>
										</c:if>
										<c:if test="${empty room}">
											<p style="margin-top:.6rem;background:#dbeafe;border:1px solid #bfdbfe;color:#1e40af;
                      border-radius:8px;padding:.6rem 1rem;font-size:.84rem;">
												<i class="fa-solid fa-images"></i> <strong>Lưu ý:</strong>
												Sau khi lưu, bạn sẽ chuyển sang trang Sửa để tải ảnh lên.
											</p>
										</c:if>
								</div>

								<%-- ── FORM THÔNG TIN ── --%>
									<form method="post" id="roomForm"
										action="${pageContext.request.contextPath}/owner/rooms/${empty room ? 'add' : 'edit'}">
										<input type="hidden" name="hotelId" value="${hotel.id}">
										<c:if test="${not empty room}">
											<input type="hidden" name="id" value="${room.id}">
										</c:if>

										<%-- CARD 1: Thông tin cơ bản --%>
											<div class="rf-card" id="cardBasic">
												<div class="rf-card__header">
													<i class="fa-solid fa-bed"></i> Thông tin cơ bản
												</div>
												<div class="rf-card__body">
													<div class="rf-grid">
														<div class="rf-field rf-field--full" id="fieldName">
															<label class="rf-label" for="name">Tên loại phòng *</label>
															<input type="text" id="name" name="name" class="rf-input"
																value="<c:out value='${room.name}'/>"
																placeholder="Standard, Deluxe, Suite..." maxlength="150"
																required>
														</div>
														<div class="rf-field" id="fieldBedType">
															<label class="rf-label" for="bedType">Loại giường</label>
															<select id="bedType" name="bedType" class="rf-input">
																<option value="">-- Chọn --</option>
																<option value="Single" ${room.bedType=='Single'
																	? 'selected' :''}>Single</option>
																<option value="Double" ${room.bedType=='Double'
																	? 'selected' :''}>Double</option>
																<option value="Queen" ${room.bedType=='Queen'
																	? 'selected' :''}>Queen</option>
																<option value="King" ${room.bedType=='King' ? 'selected'
																	:''}>King</option>
																<option value="Twin" ${room.bedType=='Twin' ? 'selected'
																	:''}>Twin (2 đơn)</option>
																<option value="Bunk" ${room.bedType=='Bunk' ? 'selected'
																	:''}>Bunk (giường tầng)</option>
																<option value="1 double 1 single"
																	${room.bedType=='1 double 1 single' ? 'selected'
																	:''}>1 double 1 single</option>
																<option value="1 double 2 single"
																	${room.bedType=='1 double 2 single' ? 'selected'
																	:''}>1 double 2 single</option>
																<option value="2 double" ${room.bedType=='2 double'
																	? 'selected' :''}>2 double</option>
															</select>
														</div>
														<div class="rf-field" id="fieldArea">
															<label class="rf-label" for="areaSqm">Diện tích (m²)</label>
															<input type="number" id="areaSqm" name="areaSqm"
																class="rf-input" value="${room.areaSqm}" min="1"
																step="0.5" placeholder="25">
														</div>
														<div class="rf-field" id="fieldGuests">
															<label class="rf-label" for="maxGuests">Số khách tối đa
																*</label>
															<input type="number" id="maxGuests" name="maxGuests"
																class="rf-input"
																value="${not empty room ? room.maxGuests : 2}" min="1"
																max="20" required>
														</div>
														<div class="rf-field" id="fieldRooms">
															<label class="rf-label" for="totalRooms">Tổng số phòng
																*</label>
															<input type="number" id="totalRooms" name="totalRooms"
																class="rf-input"
																value="${not empty room ? room.totalRooms : 1}" min="1"
																max="999" required ${not empty room ? 'readonly' : '' }>
															<c:if test="${not empty room}">
																<span style="font-size:.76rem;color:#9ca3af;">Không thể
																	thay đổi sau khi tạo</span>
															</c:if>
														</div>
														<div class="rf-field rf-field--full" id="fieldPrice">
															<label class="rf-label" for="basePrice">Giá cơ bản / đêm
																(VNĐ) *</label>
															<input type="number" id="basePrice" name="basePrice"
																class="rf-input" value="${room.basePrice}" min="0"
																step="1000" placeholder="500000" required>
														</div>
														<div class="rf-field rf-field--full" id="fieldDesc">
															<label class="rf-label" for="description">Mô tả
																phòng</label>
															<textarea id="description" name="description"
																class="rf-input"
																placeholder="View biển, ban công, bồn tắm..."><c:out value='${room.description}'/></textarea>
														</div>
													</div>
												</div>
											</div>

											<%-- Actions form chính --%>
												<div class="rf-actions" id="formActions">
													<a href="${pageContext.request.contextPath}/owner/rooms?hotelId=${hotel.id}"
														class="rf-btn-cancel" id="btnCancel">
														<i class="fa-solid fa-xmark"></i> Hủy
													</a>
													<button type="submit" class="rf-btn-submit" id="btnSave">
														<i
															class="fa-solid fa-${empty room ? 'plus' : 'floppy-disk'}"></i>
														${empty room ? 'Thêm loại phòng' : 'Lưu thay đổi'}
													</button>
												</div>
									</form>

									<%-- ── CARD ẢNH – chỉ hiện khi EDIT --%>
										<c:if test="${not empty room}">
											<div class="rf-card" id="sectionImages" style="margin-top:1.5rem;">
												<div class="rf-card__header">
													<i class="fa-solid fa-images"></i> Ảnh loại phòng
													<span
														style="margin-left:auto;font-size:.74rem;font-weight:400;color:#6b7280;">
														Tối đa 10 ảnh · JPG, PNG, WEBP · ≤ 5 MB
													</span>
												</div>
												<div class="rf-card__body">

													<%-- Gallery ảnh hiện có --%>
														<c:choose>
															<c:when test="${empty roomImages}">
																<div style="text-align:center;padding:1.5rem;color:#9ca3af;border:2px dashed #e5e7eb;
                                border-radius:10px;margin-bottom:1rem;" id="emptyImgMsg">
																	<i class="fa-solid fa-image"
																		style="font-size:2rem;"></i>
																	<p style="margin:.5rem 0 0;font-size:.85rem;">Chưa
																		có ảnh. Tải lên bên dưới.</p>
																</div>
															</c:when>
															<c:otherwise>
																<div class="img-gallery" id="roomImageGallery">
																	<c:forEach var="img" items="${roomImages}"
																		varStatus="st">
																		<div class="img-item ${img.isPrimary ? 'primary-img' : ''}"
																			id="imgItem${img.id}">
																			<img src="${pageContext.request.contextPath}${img.imageUrl}"
																				alt="Ảnh ${st.index + 1}"
																				onerror="this.closest('.img-item').style.display='none'">
																			<c:if test="${img.isPrimary}">
																				<span class="img-primary-badge">★
																					Chính</span>
																			</c:if>
																			<div class="img-item__actions">
																				<%-- Set Primary --%>
																					<c:if test="${!img.isPrimary}">
																						<form method="post"
																							style="flex:1;"
																							id="fmPri${img.id}"
																							action="${pageContext.request.contextPath}/owner/rooms/images/primary">
																							<input type="hidden"
																								name="roomTypeId"
																								value="${room.id}">
																							<input type="hidden"
																								name="hotelId"
																								value="${hotel.id}">
																							<input type="hidden"
																								name="imageId"
																								value="${img.id}">
																							<button type="submit"
																								class="img-btn img-btn--star"
																								title="Đặt làm ảnh chính">
																								<i
																									class="fa-solid fa-star"></i>
																							</button>
																						</form>
																					</c:if>
																					<%-- Delete --%>
																						<form method="post"
																							style="flex:1;"
																							id="fmDel${img.id}"
																							action="${pageContext.request.contextPath}/owner/rooms/images/delete"
																							onsubmit="return confirm('Xóa ảnh này?')">
																							<input type="hidden"
																								name="roomTypeId"
																								value="${room.id}">
																							<input type="hidden"
																								name="hotelId"
																								value="${hotel.id}">
																							<input type="hidden"
																								name="imageId"
																								value="${img.id}">
																							<input type="hidden"
																								name="imageUrl"
																								value="${img.imageUrl}">
																							<button type="submit"
																								class="img-btn img-btn--del"
																								title="Xóa ảnh">
																								<i
																									class="fa-solid fa-trash"></i>
																							</button>
																						</form>
																			</div>
																		</div>
																	</c:forEach>
																</div>
															</c:otherwise>
														</c:choose>

														<%-- Form upload --%>
															<form method="post" enctype="multipart/form-data"
																id="uploadForm"
																action="${pageContext.request.contextPath}/owner/rooms/images/upload">
																<input type="hidden" name="roomTypeId"
																	value="${room.id}">
																<input type="hidden" name="hotelId" value="${hotel.id}">
																<div
																	style="display:flex;gap:.75rem;align-items:flex-end;flex-wrap:wrap;">
																	<div style="flex:1;min-width:200px;">
																		<label class="rf-label" for="imageFile">Chọn ảnh
																			mới</label>
																		<input type="file" id="imageFile"
																			name="imageFile" class="rf-input"
																			accept="image/jpeg,image/png,image/webp,image/gif"
																			style="padding:.45rem .85rem;"
																			onchange="previewImg(this)">
																	</div>
																	<button type="submit" id="btnUpload" style="padding:.62rem 1.2rem;background:#10b981;color:#fff;border:none;
                                   border-radius:8px;font-weight:700;cursor:pointer;flex-shrink:0;">
																		<i class="fa-solid fa-upload"></i> Tải lên
																	</button>
																</div>
																<div id="imgPreviewWrap"
																	style="margin-top:.75rem;display:none;">
																	<img id="imgPreview" src="" alt="Preview"
																		style="max-height:120px;border-radius:8px;border:1px solid #e5e7eb;">
																</div>
															</form>

												</div>
											</div>
										</c:if>

						</div>
					</div>

					<script>
						function previewImg(input) {
							if (input.files && input.files[0]) {
								var wrap = document.getElementById('imgPreviewWrap');
								var prev = document.getElementById('imgPreview');
								var reader = new FileReader();
								reader.onload = function (e) {
									prev.src = e.target.result;
									wrap.style.display = 'block';
								};
								reader.readAsDataURL(input.files[0]);
							}
						}
						// Tự scroll đến section ảnh nếu có anchor
						if (window.location.hash === '#sectionImages') {
							setTimeout(function () {
								var el = document.getElementById('sectionImages');
								if (el) el.scrollIntoView({behavior: 'smooth', block: 'start'});
							}, 300);
						}
					</script>

					<%@ include file="/views/common/footer.jsp" %>
			</body>

			</html>