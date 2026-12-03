package com.hotelBooking.controller;

import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.StandardCopyOption;
import java.util.UUID;
import java.util.logging.Level;
import java.util.logging.Logger;

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.Part;

import com.hotelBooking.dao.HotelDAO;
import com.hotelBooking.dao.HotelImageDAO;
import com.hotelBooking.dao.RoomTypeDAO;
import com.hotelBooking.dao.RoomTypeImageDAO;
import com.hotelBooking.model.User;
import com.hotelBooking.util.AppConfig;
import com.hotelBooking.util.ValidationUtil;

/**
 * ImageUploadServlet – quản lý ảnh khách sạn VÀ ảnh loại phòng.
 *
 * Hotel routes: POST /owner/hotels/images/upload → upload ảnh hotel POST
 * /owner/hotels/images/delete → xóa ảnh hotel POST /owner/hotels/images/primary
 * → đặt primary hotel
 *
 * Room routes: POST /owner/rooms/images/upload → upload ảnh phòng POST
 * /owner/rooms/images/delete → xóa ảnh phòng POST /owner/rooms/images/primary →
 * đặt primary phòng
 *
 * Static serving: GET /hotel-images/* → phục vụ file từ uploadBaseDir
 *
 * File lưu: {uploadBaseDir}/{hotelId}/{uuid}.ext (hotel)
 * {uploadBaseDir}/rooms/{roomTypeId}/{uuid}.ext (room)
 */
@WebServlet(name = "ImageUploadServlet", urlPatterns = { "/owner/hotels/images/upload", "/owner/hotels/images/delete",
		"/owner/hotels/images/primary", "/owner/rooms/images/upload", "/owner/rooms/images/delete",
		"/owner/rooms/images/primary", "/hotel-images/*" })
@MultipartConfig(fileSizeThreshold = 1024 * 1024, maxFileSize = 5 * 1024 * 1024, maxRequestSize = 20 * 1024 * 1024)
public class ImageUploadServlet extends HttpServlet {

	private static final Logger LOGGER = Logger.getLogger(ImageUploadServlet.class.getName());
	private static final int MAX_IMAGES = 10;
	private static final String[] ALLOWED_TYPES = { "image/jpeg", "image/png", "image/webp", "image/gif" };

	/** Thư mục gốc lưu file – nằm ngoài webapp, không bị xóa khi redeploy */
	private File uploadBaseDir;

	private final HotelDAO hotelDAO = new HotelDAO();
	private final HotelImageDAO hotelImageDAO = new HotelImageDAO();
	private final RoomTypeDAO roomTypeDAO = new RoomTypeDAO();
	private final RoomTypeImageDAO roomTypeImageDAO = new RoomTypeImageDAO();

	@Override
	public void init() throws ServletException {
		String defaultDir = new File(System.getProperty("user.home"), "hotelbook-uploads").getAbsolutePath();
		String legacyProp = System.getProperty("hotelbooking.upload.dir");
		String base = (legacyProp != null && !legacyProp.trim().isEmpty())
				? legacyProp.trim()
				: AppConfig.get("HOTELBOOK_UPLOAD_DIR", defaultDir);
		uploadBaseDir = new File(base);
		if (!uploadBaseDir.exists()) {
			uploadBaseDir.mkdirs();
		}
		LOGGER.info("[ImageUpload] Serving from: " + uploadBaseDir.getAbsolutePath());
	}

	/** Phục vụ file ảnh tĩnh qua /hotel-images/* */
	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		String pathInfo = req.getPathInfo();
		if (pathInfo == null || pathInfo.equals("/")) {
			resp.sendError(404);
			return;
		}
		if (pathInfo.contains("..")) {
			resp.sendError(400);
			return;
		}
		String resourcePath = "/static/images/hotel-images" + pathInfo.replace('\\', '/');
		String fileName = resourcePath.substring(resourcePath.lastIndexOf('/') + 1);
		String mime = getServletContext().getMimeType(fileName);
		try (InputStream input = getServletContext().getResourceAsStream(resourcePath)) {
			if (input != null) {
				resp.setContentType(mime != null ? mime : "application/octet-stream");
				Files.copy(input, resp.getOutputStream());
				return;
			}
		}

		// Strip leading '/' – nếu để nguyên thì new File(parent, "\sub") trên Windows
		// sẽ được resolve thành absolute path (root drive), không phải relative to
		// parent.
		String subPath = pathInfo.startsWith("/") ? pathInfo.substring(1) : pathInfo;
		File file = new File(uploadBaseDir, subPath.replace('/', File.separatorChar));
		if (!file.exists() || !file.isFile()) {
			resp.sendError(404);
			return;
		}
		resp.setContentType(mime != null ? mime : "application/octet-stream");
		resp.setContentLengthLong(file.length());
		java.nio.file.Files.copy(file.toPath(), resp.getOutputStream());

	}

	@Override
	protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		req.setCharacterEncoding("UTF-8");
		String uri = req.getRequestURI();

		if (uri.contains("/hotels/images/")) {
			// Hotel image routes
			if (uri.contains("/upload")) {
				handleHotelUpload(req, resp);
			} else if (uri.contains("/delete")) {
				handleHotelDelete(req, resp);
			} else if (uri.contains("/primary")) {
				handleHotelSetPrimary(req, resp);
			} else {
				resp.sendError(404);
			}
		} else if (uri.contains("/rooms/images/")) {
			// Room image routes
			if (uri.contains("/upload")) {
				handleRoomUpload(req, resp);
			} else if (uri.contains("/delete")) {
				handleRoomDelete(req, resp);
			} else if (uri.contains("/primary")) {
				handleRoomSetPrimary(req, resp);
			} else {
				resp.sendError(404);
			}
		} else {
			resp.sendError(404);
		}
	}

	// ═══════════════════════════════════════════════════════════
	// HOTEL IMAGE HANDLERS
	// ═══════════════════════════════════════════════════════════

	private void handleHotelUpload(HttpServletRequest req, HttpServletResponse resp)
			throws ServletException, IOException {
		User owner = getOwner(req);
		int hotelId = ValidationUtil.parseInt(req.getParameter("hotelId"), 0);

		if (!isHotelOwner(hotelId, owner.getId())) {
			resp.sendError(403);
			return;
		}

		int count = hotelImageDAO.countByHotel(hotelId);
		if (count >= MAX_IMAGES) {
			redirectHotel(resp, req, hotelId, "Tối đa " + MAX_IMAGES + " ảnh mỗi khách sạn.");
			return;
		}

		Part filePart = req.getPart("imageFile");
		if (filePart == null || filePart.getSize() == 0) {
			redirectHotel(resp, req, hotelId, "Vui lòng chọn file ảnh.");
			return;
		}
		String ct = filePart.getContentType();
		if (!isAllowedType(ct)) {
			redirectHotel(resp, req, hotelId, "Chỉ chấp nhận JPG, PNG, WEBP, GIF.");
			return;
		}

		File dest = saveFile(filePart, ct, String.valueOf(hotelId));
		if (dest == null) {
			redirectHotel(resp, req, hotelId, "Lưu file thất bại.");
			return;
		}

		String imageUrl = "/hotel-images/" + hotelId + "/" + dest.getName();
		int newId = hotelImageDAO.insert(hotelId, imageUrl, count == 0);
		if (newId == -1) {
			dest.delete();
			redirectHotel(resp, req, hotelId, "Lưu DB thất bại.");
			return;
		}

		redirectHotelOk(resp, req, hotelId, "Upload ảnh thành công!");
	}

	private void handleHotelDelete(HttpServletRequest req, HttpServletResponse resp) throws IOException {
		User owner = getOwner(req);
		int hotelId = ValidationUtil.parseInt(req.getParameter("hotelId"), 0);
		int imageId = ValidationUtil.parseInt(req.getParameter("imageId"), 0);
		String url = req.getParameter("imageUrl");

		if (!isHotelOwner(hotelId, owner.getId())) {
			resp.sendError(403);
			return;
		}

		boolean ok = hotelImageDAO.delete(imageId, hotelId);
		if (ok && url != null && url.startsWith("/hotel-images/")) {
			deleteFile(url.substring("/hotel-images/".length()));
		}
		redirectHotelOk(resp, req, hotelId, ok ? "Đã xóa ảnh." : "Xóa thất bại.");
	}

	private void handleHotelSetPrimary(HttpServletRequest req, HttpServletResponse resp) throws IOException {
		User owner = getOwner(req);
		int hotelId = ValidationUtil.parseInt(req.getParameter("hotelId"), 0);
		int imageId = ValidationUtil.parseInt(req.getParameter("imageId"), 0);

		if (!isHotelOwner(hotelId, owner.getId())) {
			resp.sendError(403);
			return;
		}

		boolean ok = hotelImageDAO.setPrimary(imageId, hotelId);
		redirectHotelOk(resp, req, hotelId, ok ? "Đã đặt ảnh đại diện." : "Thất bại.");
	}

	// ═══════════════════════════════════════════════════════════
	// ROOM IMAGE HANDLERS
	// ═══════════════════════════════════════════════════════════

	private void handleRoomUpload(HttpServletRequest req, HttpServletResponse resp)
			throws ServletException, IOException {
		User owner = getOwner(req);
		int roomTypeId = ValidationUtil.parseInt(req.getParameter("roomTypeId"), 0);
		int hotelId = ValidationUtil.parseInt(req.getParameter("hotelId"), 0);

		if (!isHotelOwner(hotelId, owner.getId())) {
			resp.sendError(403);
			return;
		}

		int count = roomTypeImageDAO.countByRoomType(roomTypeId);
		if (count >= MAX_IMAGES) {
			redirectRoom(resp, req, roomTypeId, hotelId, "Tối đa " + MAX_IMAGES + " ảnh mỗi loại phòng.");
			return;
		}

		Part filePart = req.getPart("imageFile");
		if (filePart == null || filePart.getSize() == 0) {
			redirectRoom(resp, req, roomTypeId, hotelId, "Vui lòng chọn file ảnh.");
			return;
		}
		String ct = filePart.getContentType();
		if (!isAllowedType(ct)) {
			redirectRoom(resp, req, roomTypeId, hotelId, "Chỉ chấp nhận JPG, PNG, WEBP, GIF.");
			return;
		}

		// Lưu vào thư mục rooms/{roomTypeId}/
		File dest = saveFile(filePart, ct, "rooms/" + roomTypeId);
		if (dest == null) {
			redirectRoom(resp, req, roomTypeId, hotelId, "Lưu file thất bại.");
			return;
		}

		String imageUrl = "/hotel-images/rooms/" + roomTypeId + "/" + dest.getName();
		int newId = roomTypeImageDAO.insert(roomTypeId, imageUrl, count == 0);
		if (newId == -1) {
			dest.delete();
			redirectRoom(resp, req, roomTypeId, hotelId, "Lưu DB thất bại.");
			return;
		}

		redirectRoomOk(resp, req, roomTypeId, hotelId, "Upload ảnh thành công!");
	}

	private void handleRoomDelete(HttpServletRequest req, HttpServletResponse resp) throws IOException {
		User owner = getOwner(req);
		int roomTypeId = ValidationUtil.parseInt(req.getParameter("roomTypeId"), 0);
		int hotelId = ValidationUtil.parseInt(req.getParameter("hotelId"), 0);
		int imageId = ValidationUtil.parseInt(req.getParameter("imageId"), 0);
		String url = req.getParameter("imageUrl");

		if (!isHotelOwner(hotelId, owner.getId())) {
			resp.sendError(403);
			return;
		}

		boolean ok = roomTypeImageDAO.delete(imageId, roomTypeId);
		if (ok && url != null && url.startsWith("/hotel-images/")) {
			deleteFile(url.substring("/hotel-images/".length()));
		}
		redirectRoomOk(resp, req, roomTypeId, hotelId, ok ? "Đã xóa ảnh." : "Xóa thất bại.");
	}

	private void handleRoomSetPrimary(HttpServletRequest req, HttpServletResponse resp) throws IOException {
		User owner = getOwner(req);
		int roomTypeId = ValidationUtil.parseInt(req.getParameter("roomTypeId"), 0);
		int hotelId = ValidationUtil.parseInt(req.getParameter("hotelId"), 0);
		int imageId = ValidationUtil.parseInt(req.getParameter("imageId"), 0);

		if (!isHotelOwner(hotelId, owner.getId())) {
			resp.sendError(403);
			return;
		}

		boolean ok = roomTypeImageDAO.setPrimary(imageId, roomTypeId);
		redirectRoomOk(resp, req, roomTypeId, hotelId, ok ? "Đã đặt ảnh đại diện." : "Thất bại.");
	}

	// ═══════════════════════════════════════════════════════════
	// COMMON HELPERS
	// ═══════════════════════════════════════════════════════════

	/** Lưu file vào {uploadBaseDir}/{subDir}/{uuid}.ext */
	private File saveFile(Part part, String contentType, String subDir) {
		try {
			File dir = new File(uploadBaseDir, subDir);
			dir.mkdirs();
			String fileName = UUID.randomUUID().toString() + getExtension(contentType);
			File dest = new File(dir, fileName);
			try (InputStream is = part.getInputStream()) {
				Files.copy(is, dest.toPath(), StandardCopyOption.REPLACE_EXISTING);
			}
			return dest;
		} catch (IOException e) {
			LOGGER.log(Level.SEVERE, "saveFile() thất bại", e);
			return null;
		}
	}

	private void deleteFile(String subPath) {
		new File(uploadBaseDir, subPath.replace('/', File.separatorChar)).delete();
	}

	private User getOwner(HttpServletRequest req) {
		return (User) req.getSession(false).getAttribute("loggedUser");
	}

	private boolean isHotelOwner(int hotelId, int ownerId) {
		return hotelId > 0 && hotelDAO.isOwner(hotelId, ownerId);
	}

	private boolean isAllowedType(String ct) {
		if (ct == null) {
			return false;
		}
		for (String t : ALLOWED_TYPES) {
			if (t.equalsIgnoreCase(ct)) {
				return true;
			}
		}
		return false;
	}

	private String getExtension(String ct) {
		if (ct == null) {
			return ".jpg";
		}
		switch (ct.toLowerCase()) {
		case "image/png":
			return ".png";
		case "image/webp":
			return ".webp";
		case "image/gif":
			return ".gif";
		default:
			return ".jpg";
		}
	}

	// Redirect helpers – hotel
	private void redirectHotel(HttpServletResponse resp, HttpServletRequest req, int hotelId, String error)
			throws IOException {
		resp.sendRedirect(
				req.getContextPath() + "/owner/hotels/edit?id=" + hotelId + "&error=" + enc(error) + "#sectionImages");
	}

	private void redirectHotelOk(HttpServletResponse resp, HttpServletRequest req, int hotelId, String msg)
			throws IOException {
		resp.sendRedirect(
				req.getContextPath() + "/owner/hotels/edit?id=" + hotelId + "&msg=" + enc(msg) + "#sectionImages");
	}

	// Redirect helpers – room
	private void redirectRoom(HttpServletResponse resp, HttpServletRequest req, int roomTypeId, int hotelId,
			String error) throws IOException {
		resp.sendRedirect(req.getContextPath() + "/owner/rooms/edit?id=" + roomTypeId + "&hotelId=" + hotelId
				+ "&error=" + enc(error) + "#sectionImages");
	}

	private void redirectRoomOk(HttpServletResponse resp, HttpServletRequest req, int roomTypeId, int hotelId,
			String msg) throws IOException {
		resp.sendRedirect(req.getContextPath() + "/owner/rooms/edit?id=" + roomTypeId + "&hotelId=" + hotelId + "&msg="
				+ enc(msg) + "#sectionImages");
	}

	private String enc(String s) {
		try {
			return java.net.URLEncoder.encode(s, "UTF-8");
		} catch (Exception e) {
			return s;
		}
	}
}
