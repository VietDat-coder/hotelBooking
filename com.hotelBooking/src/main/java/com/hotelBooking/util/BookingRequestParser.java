package com.hotelBooking.util;

import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;

public final class BookingRequestParser {

	private BookingRequestParser() {
	}

	public static List<RoomSelection> parseRoomTypes(String value) {
		if (value == null || value.trim().isEmpty()) {
			throw new IllegalArgumentException("Thiếu thông tin loại phòng.");
		}

		List<RoomSelection> selections = new ArrayList<>();
		Set<Integer> roomTypeIds = new HashSet<>();
		for (String group : value.split(",", -1)) {
			String[] parts = group.split(":", -1);
			if (parts.length != 2) {
				throw new IllegalArgumentException("Thông tin loại phòng không hợp lệ.");
			}

			int roomTypeId = parsePositiveInt(parts[0]);
			int quantity = parsePositiveInt(parts[1]);
			if (!roomTypeIds.add(roomTypeId)) {
				throw new IllegalArgumentException("Một loại phòng không được lặp lại trong giỏ.");
			}
			selections.add(new RoomSelection(roomTypeId, quantity));
		}
		return Collections.unmodifiableList(selections);
	}

	public static Map<Integer, List<Integer>> parseSelectedRooms(String value, List<RoomSelection> selections) {
		if (value == null || value.trim().isEmpty()) {
			return Collections.emptyMap();
		}

		Map<Integer, Integer> requestedCounts = new HashMap<>();
		for (RoomSelection selection : selections) {
			requestedCounts.put(selection.getRoomTypeId(), selection.getQuantity());
		}

		Map<Integer, List<Integer>> selectedRooms = new LinkedHashMap<>();
		Set<Integer> allRoomIds = new HashSet<>();
		for (String group : value.split(",", -1)) {
			String[] parts = group.split(":", -1);
			if (parts.length != 2) {
				throw new IllegalArgumentException("Danh sách phòng đã chọn không hợp lệ.");
			}
			int roomTypeId = parsePositiveInt(parts[0]);
			Integer requestedCount = requestedCounts.get(roomTypeId);
			if (requestedCount == null || selectedRooms.containsKey(roomTypeId)) {
				throw new IllegalArgumentException("Loại phòng được chọn không khớp với giỏ.");
			}

			List<Integer> roomIds = new ArrayList<>();
			for (String id : parts[1].split("-", -1)) {
				int roomId = parsePositiveInt(id);
				if (!allRoomIds.add(roomId)) {
					throw new IllegalArgumentException("Không thể chọn cùng một phòng nhiều lần.");
				}
				roomIds.add(roomId);
			}
			if (roomIds.size() != requestedCount) {
				throw new IllegalArgumentException("Số phòng đã chọn không khớp với số lượng đặt.");
			}
			selectedRooms.put(roomTypeId, Collections.unmodifiableList(roomIds));
		}

		if (selectedRooms.size() != selections.size()) {
			throw new IllegalArgumentException("Cần chọn phòng cho từng loại phòng trong giỏ.");
		}
		return Collections.unmodifiableMap(selectedRooms);
	}

	public static Map<Integer, Integer> distributeGuests(List<RoomSelection> selections,
			Map<Integer, Integer> maxGuestsPerRoomType, int totalGuests) {
		if (selections == null || selections.isEmpty() || totalGuests < selections.size()) {
			throw new IllegalArgumentException("Số khách phải ít nhất là một khách cho mỗi loại phòng.");
		}

		long totalCapacity = 0;
		for (RoomSelection selection : selections) {
			Integer maxGuests = maxGuestsPerRoomType.get(selection.getRoomTypeId());
			if (maxGuests == null || maxGuests < 1) {
				throw new IllegalArgumentException("Sức chứa loại phòng không hợp lệ.");
			}
			totalCapacity += (long) maxGuests * selection.getQuantity();
		}
		if (totalGuests > totalCapacity) {
			throw new IllegalArgumentException("Số khách vượt quá sức chứa của các phòng đã chọn.");
		}

		Map<Integer, Integer> guestCounts = new LinkedHashMap<>();
		int remainingGuests = totalGuests;
		for (int i = 0; i < selections.size(); i++) {
			RoomSelection selection = selections.get(i);
			int remainingGroups = selections.size() - i - 1;
			long capacity = (long) maxGuestsPerRoomType.get(selection.getRoomTypeId()) * selection.getQuantity();
			int allocated = (int) Math.min(capacity, remainingGuests - remainingGroups);
			if (allocated < 1) {
				throw new IllegalArgumentException("Không thể phân bổ số khách cho các loại phòng đã chọn.");
			}
			guestCounts.put(selection.getRoomTypeId(), allocated);
			remainingGuests -= allocated;
		}
		return Collections.unmodifiableMap(guestCounts);
	}

	private static int parsePositiveInt(String value) {
		try {
			int parsed = Integer.parseInt(value.trim());
			if (parsed > 0) {
				return parsed;
			}
		} catch (NumberFormatException ignored) {
			// Converted below to one consistent validation error.
		}
		throw new IllegalArgumentException("Thông tin số lượng hoặc mã phòng không hợp lệ.");
	}

	public static final class RoomSelection {
		private final int roomTypeId;
		private final int quantity;

		private RoomSelection(int roomTypeId, int quantity) {
			this.roomTypeId = roomTypeId;
			this.quantity = quantity;
		}

		public int getRoomTypeId() {
			return roomTypeId;
		}

		public int getQuantity() {
			return quantity;
		}
	}
}
