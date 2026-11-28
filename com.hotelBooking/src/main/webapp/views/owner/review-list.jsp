<%@ page contentType="text/html;charset=UTF-8" language="java" %>
	<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
		<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
			<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
				<!DOCTYPE html>
				<html lang="vi">

				<head>
					<%@ include file="/views/common/head.jsp" %>
						<title>Đánh giá khách hàng – Owner Portal</title>
						<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/review-list.css?v=3">
				</head>

				<body>
					<%@ include file="/views/common/navbar-owner.jsp" %>

						<div class="rv-page">
							<div class="rv-inner">

								<%-- Top bar --%>
									<div class="rv-topbar">
										<h1 class="rv-title">
											<i class="fa-solid fa-star" style="color:#f59e0b;"></i> Đánh giá khách hàng
										</h1>
										<form method="get" style="margin:0;">
											<select name="hotelId" class="rv-hotel-select" onchange="this.form.submit()"
												id="hotelSelector">
												<c:forEach var="h" items="${hotels}">
													<option value="${h.id}" ${h.id==selectedHotelId ? 'selected' : '' }>
														<c:out value="${h.name}" />
													</option>
												</c:forEach>
											</select>
										</form>
									</div>

									<%-- Alerts --%>
										<c:if test="${not empty param.msg}">
											<div class="rv-alert rv-alert--success"><i
													class="fa-solid fa-circle-check"></i>
												<c:out value="${param.msg}" />
											</div>
										</c:if>
										<c:if test="${not empty param.error}">
											<div class="rv-alert rv-alert--danger"><i
													class="fa-solid fa-circle-exclamation"></i>
												<c:out value="${param.error}" />
											</div>
										</c:if>

										<%-- Summary stats (if có review) --%>
											<c:if test="${not empty reviews}">
												<c:set var="totalRating" value="0" />
												<c:set var="cnt5" value="0" />
												<c:set var="cnt4" value="0" />
												<c:set var="cnt3" value="0" />
												<c:set var="cnt2" value="0" />
												<c:set var="cnt1" value="0" />
												<c:forEach var="rv" items="${reviews}">
													<c:set var="totalRating" value="${totalRating + rv.rating}" />
													<c:choose>
														<c:when test="${rv.rating == 5}">
															<c:set var="cnt5" value="${cnt5 + 1}" />
														</c:when>
														<c:when test="${rv.rating == 4}">
															<c:set var="cnt4" value="${cnt4 + 1}" />
														</c:when>
														<c:when test="${rv.rating == 3}">
															<c:set var="cnt3" value="${cnt3 + 1}" />
														</c:when>
														<c:when test="${rv.rating == 2}">
															<c:set var="cnt2" value="${cnt2 + 1}" />
														</c:when>
														<c:when test="${rv.rating == 1}">
															<c:set var="cnt1" value="${cnt1 + 1}" />
														</c:when>
													</c:choose>
												</c:forEach>
												<c:set var="avgRating"
													value="${reviews.size() > 0 ? totalRating / reviews.size() : 0}" />

												<div class="rv-summary">
													<div>
														<div class="rv-summary__avg">
															<fmt:formatNumber value="${avgRating}"
																maxFractionDigits="1" />
														</div>
														<div class="rv-summary__stars">
															<c:forEach begin="1" end="5" var="s">
																<c:choose>
																	<c:when test="${s <= avgRating}">★</c:when>
																	<c:otherwise><span style="opacity:.4;">★</span>
																	</c:otherwise>
																</c:choose>
															</c:forEach>
														</div>
														<div class="rv-summary__count">${reviews.size()} đánh giá trên
															trang này</div>
													</div>
													<div class="rv-summary__bars">
														<c:forEach begin="1" end="5" var="star" step="1">
															<c:set var="starRev"
																value="${star == 5 ? cnt5 : (star == 4 ? cnt4 : (star == 3 ? cnt3 : (star == 2 ? cnt2 : cnt1)))}" />
															<c:set var="pctBar"
																value="${reviews.size() > 0 ? starRev * 100 / reviews.size() : 0}" />
															<div class="rv-bar-row">
																<div class="rv-bar-label">${6 - star}★</div>
																<div class="rv-bar-track">
																	<div class="rv-bar-fill" style="width:${pctBar}%;">
																	</div>
																</div>
																<div class="rv-bar-pct">${pctBar}%</div>
															</div>
														</c:forEach>
													</div>
												</div>
											</c:if>

											<%-- Review list --%>
												<c:choose>
													<c:when test="${empty reviews}">
														<div class="rv-empty" id="emptyReviews">
															<i class="fa-regular fa-star"></i>
															<p style="font-size:1.1rem;font-weight:700;">Chưa có đánh
																giá nào</p>
															<p style="font-size:.88rem;">Khách hàng sẽ đánh giá sau khi
																hoàn thành lưu trú.</p>
														</div>
													</c:when>
													<c:otherwise>
														<c:forEach var="rv" items="${reviews}" varStatus="st">
															<div class="rv-card" id="reviewCard${rv.id}">
																<div class="rv-card__head">
																	<div class="rv-card__customer">
																		<div class="rv-card__avatar">
																			${fn:substring(rv.customerName, 0, 1)}
																		</div>
																		<div>
																			<div class="rv-card__name">
																				<c:out value="${rv.customerName}" />
																			</div>
																			<c:if test="${not empty rv.roomTypeName}">
																				<div class="rv-card__room">
																					<i class="fa-solid fa-bed"
																						style="font-size:.7rem;"></i>
																					Loại phòng:
																					<c:out value="${rv.roomTypeName}" />
																				</div>
																			</c:if>
																		</div>
																	</div>
																	<div class="rv-card__meta">
																		<div class="rv-stars">
																			<c:forEach begin="1" end="${rv.rating}">★
																			</c:forEach>
																			<c:forEach begin="${rv.rating + 1}" end="5">
																				<span class="rv-stars--empty">★</span>
																			</c:forEach>
																		</div>
																		<span
																			class="rv-rating-badge rv-rating-badge--${rv.rating}">${rv.rating}/5</span>
																		<div class="rv-card__date"><i
																				class="fa-regular fa-clock"></i>
																			${rv.createdAt}</div>
																	</div>
																</div>

																<c:if test="${not empty rv.comment}">
																	<div class="rv-card__comment">
																		<i class="fa-solid fa-quote-left"
																			style="color:#d1d5db;margin-right:.3rem;"></i>
																		<c:out value="${rv.comment}" />
																	</div>
																</c:if>

																<%-- Owner reply --%>
																	<c:choose>
																		<c:when test="${not empty rv.ownerReply}">
																			<div class="rv-card__reply">
																				<div class="rv-card__reply-header">
																					<i class="fa-solid fa-reply"></i>
																					Phản hồi của bạn
																				</div>
																				<div class="rv-card__reply-text">
																					<c:out value="${rv.ownerReply}" />
																				</div>
																			</div>
																		</c:when>
																		<c:otherwise>
																			<form method="post"
																				action="${pageContext.request.contextPath}/owner/reviews/reply"
																				class="rv-reply-form"
																				id="replyForm${rv.id}">
																				<input type="hidden" name="reviewId"
																					value="${rv.id}">
																				<input type="hidden" name="hotelId"
																					value="${selectedHotelId}">
																				<label class="rv-reply-form__label">
																					<i class="fa-solid fa-reply"></i>
																					Viết phản hồi cho đánh giá này:
																				</label>
																				<textarea name="reply"
																					class="rv-reply-form__input"
																					placeholder="Cảm ơn bạn đã đánh giá... Chúng tôi sẽ..."
																					required
																					id="replyText${rv.id}"></textarea>
																				<button type="submit"
																					class="rv-reply-form__submit"
																					id="btnReply${rv.id}">
																					<i
																						class="fa-solid fa-paper-plane"></i>
																					Gửi phản hồi
																				</button>
																			</form>
																		</c:otherwise>
																	</c:choose>
															</div>
														</c:forEach>
													</c:otherwise>
												</c:choose>

												<%-- Pagination --%>
													<c:if test="${totalPages > 1}">
														<div class="rv-pagination" id="pagination">
															<c:forEach begin="1" end="${totalPages}" var="p">
																<c:choose>
																	<c:when test="${p == currentPage}">
																		<span
																			class="rv-page-btn rv-page-btn--active">${p}</span>
																	</c:when>
																	<c:otherwise>
																		<a href="?hotelId=${selectedHotelId}&page=${p}"
																			class="rv-page-btn">${p}</a>
																	</c:otherwise>
																</c:choose>
															</c:forEach>
														</div>
													</c:if>

							</div>
						</div>

						<%@ include file="/views/common/footer.jsp" %>
				</body>

				</html>