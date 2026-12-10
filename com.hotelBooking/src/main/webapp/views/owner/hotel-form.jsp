<%@ page contentType="text/html;charset=UTF-8" language="java" %>
	<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
		<!DOCTYPE html>
		<html lang="vi">

		<head>
			<%@ include file="/views/common/head.jsp" %>
				<title>${empty hotel ? 'Thêm khách sạn' : 'Sửa khách sạn'} – Owner Portal</title>
				<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/hotel-form.css">
		</head>

		<body>
			<%@ include file="/views/common/navbar-owner.jsp" %>

				<div class="hf-page" id="hotelFormPage">
					<div class="hf-inner">

						<div style="margin-bottom:1.5rem;">
							<h1 style="font-size:1.4rem;font-weight:800;color:#1f2937;margin:0;">
								<i class="fa-solid fa-${empty hotel ? 'plus-circle' : 'pen-to-square'}"
									style="color:#3b82f6;"></i>
								${empty hotel ? 'Thêm khách sạn mới' : 'Sửa thông tin khách sạn'}
							</h1>
							<c:if test="${empty hotel}">
								<p style="color:#92400e;background:#fef9c3;border:1px solid #fde68a;border-radius:8px;
                       padding:.6rem 1rem;font-size:.85rem;margin:.75rem 0 0;">
									⚠️ Sau khi thêm, khách sạn sẽ ở trạng thái <strong>Chờ Admin duyệt</strong> trước
									khi hiển thị công khai.
								</p>
								<p style="color:#1e40af;background:#dbeafe;border:1px solid #bfdbfe;border-radius:8px;
                       padding:.6rem 1rem;font-size:.85rem;margin:.5rem 0 0;">
									<i class="fa-solid fa-images"></i> <strong>Lưu ý:</strong>
									Sau khi lưu khách sạn, bạn sẽ được chuyển đến trang <strong>Sửa</strong> để tải ảnh
									lên.
								</p>
							</c:if>
							<c:if test="${not empty param.error}">
								<p style="color:#dc2626;background:#fee2e2;border:1px solid #fecaca;border-radius:8px;
                       padding:.6rem 1rem;font-size:.85rem;margin:.75rem 0 0;">
									<i class="fa-solid fa-circle-exclamation"></i> ${param.error}
								</p>
							</c:if>
						</div>

						<form method="post" id="hotelForm"
							action="${pageContext.request.contextPath}/owner/hotels/${empty hotel ? 'add' : 'edit'}">
							<c:if test="${not empty hotel}">
								<input type="hidden" name="id" value="${hotel.id}">
							</c:if>
							<input type="hidden" name="latitude" id="hidLat" value="${hotel.latitude}">
							<input type="hidden" name="longitude" id="hidLng" value="${hotel.longitude}">

							<%-- CARD 1: Thông tin cơ bản --%>
								<div class="hf-card" id="cardBasic">
									<div class="hf-card__header">
										<i class="fa-solid fa-hotel"></i> Thông tin cơ bản
									</div>
									<div class="hf-card__body">
										<div class="hf-grid">

											<div class="hf-field" id="fieldArea">
												<label class="hf-label" for="areaId">Khu vực *</label>
												<select id="areaId" name="areaId" class="hf-input" required>
													<option value="">-- Chọn khu vực --</option>
													<c:forEach var="area" items="${areas}">
														<option value="${area.id}" ${area.id==hotel.areaId ? 'selected'
															: '' }>
															<c:out value="${area.name}" />
														</option>
													</c:forEach>
												</select>
											</div>

											<div class="hf-field" id="fieldHotelType">
												<label class="hf-label" for="hotelTypeId">Loại hình lưu trú *</label>
												<select id="hotelTypeId" name="hotelTypeId" class="hf-input" required>
													<option value="">-- Chọn loại hình --</option>
													<c:forEach var="type" items="${hotelTypes}">
														<option value="${type.id}" ${type.id==hotel.hotelTypeId ? 'selected' : ''}>
															<c:out value="${type.name}" />
														</option>
													</c:forEach>
												</select>
											</div>

											<div class="hf-field" id="fieldName">
												<label class="hf-label" for="name">Tên khách sạn *</label>
												<input type="text" id="name" name="name" class="hf-input"
													value="<c:out value='${hotel.name}'/>" maxlength="200" required>
											</div>

											<div class="hf-field hf-field--full" id="fieldDesc">
												<label class="hf-label" for="description">Mô tả</label>
												<textarea id="description" name="description" class="hf-input"
													placeholder="Mô tả tổng quan về khách sạn, điểm nổi bật..."><c:out value='${hotel.description}'/></textarea>
											</div>

											<div class="hf-field hf-field--full" id="fieldStars">
												<label class="hf-label">Hạng sao *</label>
												<div class="hf-radio-group" id="starGroup">
													<c:forEach begin="1" end="5" var="s">
														<label class="hf-radio-label" id="starLabel${s}">
															<input type="radio" name="starRating" value="${s}"
																${hotel.starRating==s || (empty hotel && s==3)
																? 'checked' : '' }>
															<c:forEach begin="1" end="${s}" var="star">★</c:forEach>
															${s} sao
														</label>
													</c:forEach>
												</div>
											</div>

										</div>
									</div>
								</div>

								<%-- CARD 2: Địa chỉ & Bản đồ --%>
									<div class="hf-card" id="cardAddress">
										<div class="hf-card__header">
											<i class="fa-solid fa-location-dot"></i> Địa chỉ &amp; Bản đồ
										</div>
										<div class="hf-card__body">

											<div class="hf-field hf-field--full" id="fieldAddress">
												<label class="hf-label" for="address">Địa chỉ *</label>
												<div style="display:flex;gap:.5rem;align-items:flex-start;">
													<input type="text" id="address" name="address" class="hf-input"
														style="flex:1;" value="<c:out value='${hotel.address}'/>"
														maxlength="500" required
														placeholder="Ví dụ: 123 Lê Lợi, Quận 1, TP. Hồ Chí Minh">
													<button type="button" id="btnSearchMap" onclick="searchMap()" style="padding:.65rem 1rem;background:#3b82f6;color:#fff;border:none;
                                       border-radius:8px;cursor:pointer;font-weight:600;white-space:nowrap;
                                       flex-shrink:0;">
														<i class="fa-solid fa-magnifying-glass-location"></i> Xem bản đồ
													</button>
												</div>
												<span id="mapMsg" style="display:none;"></span>
											</div>

											<%-- Google Maps iframe --%>
												<div id="mapPreview" style="display:none;">
													<iframe id="mapIframe" width="100%" height="280"
														style="border:0;border-radius:10px;" allowfullscreen
														loading="lazy" referrerpolicy="no-referrer-when-downgrade"
														src="">
													</iframe>
												</div>

												<%-- Nếu đang edit và đã có lat/lng → hiện map luôn --%>
													<c:if test="${not empty hotel && hotel.latitude != 0}">
														<script>
															document.addEventListener('DOMContentLoaded', function () {
																showMapByCoords(${hotel.latitude}, ${hotel.longitude});
															});
														</script>
													</c:if>

													<div class="hf-grid" style="margin-top:1rem;">
														<div class="hf-field" id="fieldLat">
															<label class="hf-label" for="displayLat">Vĩ độ (Latitude)
																<small style="font-weight:400;text-transform:none;">— tự
																	điền khi tìm bản đồ</small></label>
															<input type="text" id="displayLat" class="hf-input" readonly
																value="${hotel.latitude != 0 ? hotel.latitude : ''}"
																placeholder="Tự động">
														</div>
														<div class="hf-field" id="fieldLng">
															<label class="hf-label" for="displayLng">Kinh độ
																(Longitude)</label>
															<input type="text" id="displayLng" class="hf-input" readonly
																value="${hotel.longitude != 0 ? hotel.longitude : ''}"
																placeholder="Tự động">
														</div>
													</div>

										</div>
									</div>

									<%-- CARD 3: Vận hành --%>
										<div class="hf-card" id="cardOps">
											<div class="hf-card__header">
												<i class="fa-solid fa-sliders"></i> Vận hành
											</div>
											<div class="hf-card__body">
												<div class="hf-grid">
													<div class="hf-field" id="fieldCheckIn">
														<label class="hf-label" for="checkInTime">Giờ check-in</label>
														<input type="time" id="checkInTime" name="checkInTime"
															class="hf-input"
															value="${not empty hotel ? hotel.checkInTime : '14:00'}">
													</div>
													<div class="hf-field" id="fieldCheckOut">
														<label class="hf-label" for="checkOutTime">Giờ check-out</label>
														<input type="time" id="checkOutTime" name="checkOutTime"
															class="hf-input"
															value="${not empty hotel ? hotel.checkOutTime : '12:00'}">
													</div>
													<div class="hf-field hf-field--full" id="fieldCancelPolicy">
														<label class="hf-label" for="cancelPolicy">Chính sách hủy
															phòng</label>
														<textarea id="cancelPolicy" name="cancelPolicy" class="hf-input"
															placeholder="Ví dụ: Hủy trước 24h được hoàn 100%, hủy muộn hơn mất 50%..."><c:out value='${hotel.cancelPolicy}'/></textarea>
													</div>
													<div class="hf-field hf-field--full" id="fieldAutoAccept">
														<label class="hf-check-wrap">
															<input type="checkbox" name="autoAccept" value="true"
																id="autoAccept" ${hotel.autoAccept ? 'checked' : '' }>
															<span style="font-weight:600;">Tự động xác nhận đặt
																phòng</span>
														</label>
														<p
															style="font-size:.82rem;color:#6b7280;margin:.3rem 0 0 1.5rem;">
															Khi bật: booking hợp lệ được xác nhận tự động. Khi tắt: bạn
															phải duyệt thủ công.
														</p>
													</div>
												</div>
											</div>
										</div>

										<%-- Actions lưu form chính --%>
											<div class="hf-actions">
												<a href="${pageContext.request.contextPath}/owner/hotels"
													class="hf-btn-cancel" id="btnCancel">
													<i class="fa-solid fa-arrow-left"></i> Hủy
												</a>
												<button type="submit" class="hf-btn-submit" id="btnSubmit">
													<i class="fa-solid fa-floppy-disk"></i>
													${empty hotel ? 'Gửi yêu cầu thêm' : 'Lưu thay đổi'}
												</button>
											</div>
						</form><%-- /hotelForm --%>

							<%-- CARD ẢNH – NGOÀI form chính, tránh nested form (HTML invalid) --%>
								<c:if test="${not empty hotel}">
									<div class="hf-card" id="sectionImages" style="margin-top:1.5rem;">
										<div class="hf-card__header">
											<i class="fa-solid fa-images"></i> Ảnh khách sạn
											<span
												style="margin-left:auto;font-size:.75rem;font-weight:400;color:#6b7280;">
												Tối đa 10 ảnh · JPG, PNG, WEBP, GIF · ≤ 5 MB
											</span>
										</div>
										<div class="hf-card__body">

											<%-- Gallery ảnh hiện có --%>
												<c:choose>
													<c:when test="${empty hotelImages}">
														<div style="text-align:center;padding:1.5rem;color:#9ca3af;border:2px dashed #e5e7eb;
                                border-radius:10px;margin-bottom:1rem;" id="emptyImgMsg">
															<i class="fa-solid fa-image" style="font-size:2rem;"></i>
															<p style="margin:.5rem 0 0;">Chưa có ảnh nào. Tải ảnh lên
																bên dưới.</p>
														</div>
													</c:when>
													<c:otherwise>
														<div id="imageGallery" style="display:grid;grid-template-columns:repeat(auto-fill,minmax(140px,1fr));
                                                   gap:.75rem;margin-bottom:1.25rem;">
															<c:forEach var="img" items="${hotelImages}" varStatus="st">
																<div style="position:relative;border-radius:10px;overflow:hidden;
                                        border:2px solid ${img.isPrimary ? '#10b981' : '#e5e7eb'};
                                        background:#f3f4f6;" id="imgItem${img.id}">
																	<img src="${pageContext.request.contextPath}${img.imageUrl}"
																		alt="Ảnh ${st.index+1}"
																		style="width:100%;height:110px;object-fit:cover;display:block;"
																		onerror="this.closest('div').style.display='none'">
																	<c:if test="${img.isPrimary}">
																		<span style="position:absolute;top:5px;left:5px;background:#10b981;
                                                 color:#fff;font-size:.65rem;font-weight:700;padding:2px 7px;
                                                 border-radius:20px;">★ Chính</span>
																	</c:if>
																	<div
																		style="display:flex;gap:4px;padding:5px;background:rgba(0,0,0,.45);">
																		<%-- Set Primary --%>
																			<c:if test="${!img.isPrimary}">
																				<form method="post" style="flex:1;"
																					id="fmPrimary${img.id}"
																					action="${pageContext.request.contextPath}/owner/hotels/images/primary">
																					<input type="hidden" name="hotelId"
																						value="${hotel.id}">
																					<input type="hidden" name="imageId"
																						value="${img.id}">
																					<button type="submit" style="width:100%;border:none;background:#10b981;color:#fff;
                                                       border-radius:5px;font-size:.7rem;padding:3px;cursor:pointer;"
																						title="Đặt làm ảnh chính">
																						<i class="fa-solid fa-star"></i>
																					</button>
																				</form>
																			</c:if>
																			<%-- Xóa --%>
																				<form method="post" style="flex:1;"
																					id="fmDelete${img.id}"
																					action="${pageContext.request.contextPath}/owner/hotels/images/delete"
																					onsubmit="return confirm('Xóa ảnh này?')">
																					<input type="hidden" name="hotelId"
																						value="${hotel.id}">
																					<input type="hidden" name="imageId"
																						value="${img.id}">
																					<input type="hidden" name="imageUrl"
																						value="${img.imageUrl}">
																					<button type="submit" style="width:100%;border:none;background:#ef4444;color:#fff;
                                                       border-radius:5px;font-size:.7rem;padding:3px;cursor:pointer;"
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

												<%-- Form upload ảnh mới --%>
													<form method="post" enctype="multipart/form-data"
														action="${pageContext.request.contextPath}/owner/hotels/images/upload"
														id="uploadForm">
														<input type="hidden" name="hotelId" value="${hotel.id}">
														<div
															style="display:flex;gap:.75rem;align-items:flex-end;flex-wrap:wrap;">
															<div style="flex:1;min-width:200px;">
																<label class="hf-label" for="imageFile">Chọn ảnh
																	mới</label>
																<input type="file" id="imageFile" name="imageFile"
																	accept="image/jpeg,image/png,image/webp,image/gif"
																	class="hf-input" style="padding:.45rem .9rem;"
																	onchange="previewImg(this)">
															</div>
															<button type="submit" id="btnUpload" style="padding:.65rem 1.25rem;background:#10b981;color:#fff;border:none;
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

				<%@ include file="/views/common/footer.jsp" %>

					<script>
						/* ─── Google Map Helper ─────────────────────────────────────── */
						function searchMap() {
							var addr = document.getElementById('address').value.trim();
							if (!addr) {
								showMapMsg('Vui lòng nhập địa chỉ trước.', '#dc2626');
								return;
							}
							// Dùng Nominatim (OpenStreetMap) để geocode – không cần API key
							var url = 'https://nominatim.openstreetmap.org/search?q=' +
								encodeURIComponent(addr) + '&format=json&limit=1';
							showMapMsg('Đang tìm kiếm...', '#6b7280');
							fetch(url, {headers: {'Accept-Language': 'vi'}})
								.then(function (r) {return r.json();})
								.then(function (data) {
									if (data && data.length > 0) {
										var lat = parseFloat(data[0].lat);
										var lng = parseFloat(data[0].lon);
										showMapByCoords(lat, lng);
										document.getElementById('hidLat').value = lat;
										document.getElementById('hidLng').value = lng;
										document.getElementById('displayLat').value = lat;
										document.getElementById('displayLng').value = lng;
										showMapMsg('✓ Đã tìm thấy vị trí.', '#16a34a');
									} else {
										showMapMsg('Không tìm thấy địa chỉ. Thử nhập cụ thể hơn.', '#dc2626');
									}
								})
								.catch(function () {showMapMsg('Lỗi kết nối. Thử lại sau.', '#dc2626');});
						}

						function showMapByCoords(lat, lng) {
							var zoom = 16;
							var src = 'https://www.openstreetmap.org/export/embed.html?bbox='
								+ (lng - 0.005) + ',' + (lat - 0.003) + ',' + (lng + 0.005) + ',' + (lat + 0.003)
								+ '&layer=mapnik&marker=' + lat + ',' + lng;
							var iframe = document.getElementById('mapIframe');
							var preview = document.getElementById('mapPreview');
							iframe.src = src;
							preview.style.display = 'block';
						}

						function showMapMsg(msg, color) {
							var el = document.getElementById('mapMsg');
							el.textContent = msg;
							el.style.color = color;
							el.style.display = 'block';
						}

						// Highlight star radio labels
						(function () {
							var labels = document.querySelectorAll('.hf-radio-label');
							labels.forEach(function (lbl) {
								var inp = lbl.querySelector('input');
								if (inp && inp.checked) lbl.style.borderColor = '#3b82f6';
								if (inp) inp.addEventListener('change', function () {
									labels.forEach(function (l) {l.style.borderColor = ''; l.style.background = ''; l.style.color = ''; l.style.fontWeight = '';});
									lbl.style.borderColor = '#3b82f6';
									lbl.style.background = '#eff6ff';
									lbl.style.color = '#2563eb';
									lbl.style.fontWeight = '700';
								});
							});
						})();

						// Preview ảnh trước khi upload
						function previewImg(input) {
							var wrap = document.getElementById('imgPreviewWrap');
							var img = document.getElementById('imgPreview');
							if (input.files && input.files[0]) {
								var reader = new FileReader();
								reader.onload = function (e) {
									img.src = e.target.result;
									wrap.style.display = 'block';
								};
								reader.readAsDataURL(input.files[0]);
							} else {
								wrap.style.display = 'none';
							}
						}
					</script>
		</body>

		</html>