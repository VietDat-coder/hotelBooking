package com.hotelBooking.util;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertThrows;

import java.util.Arrays;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.junit.Test;

public class BookingRequestParserTest {

	@Test
	public void parsesRoomQuantitiesAndExactManualAssignments() {
		List<BookingRequestParser.RoomSelection> selections = BookingRequestParser.parseRoomTypes("4:2,7:1");
		Map<Integer, List<Integer>> selected = BookingRequestParser.parseSelectedRooms("4:11-12,7:21", selections);

		assertEquals(2, selections.size());
		assertEquals(2, selections.get(0).getQuantity());
		assertEquals(Arrays.asList(11, 12), selected.get(4));
		assertEquals(Arrays.asList(21), selected.get(7));
	}

	@Test
	public void rejectsMalformedOrDuplicateRoomSelections() {
		assertThrows(IllegalArgumentException.class, () -> BookingRequestParser.parseRoomTypes("4:2,4:1"));
		assertThrows(IllegalArgumentException.class, () -> BookingRequestParser.parseRoomTypes("4:0"));

		List<BookingRequestParser.RoomSelection> selections = BookingRequestParser.parseRoomTypes("4:2,7:1");
		assertThrows(IllegalArgumentException.class,
				() -> BookingRequestParser.parseSelectedRooms("4:11,7:21", selections));
		assertThrows(IllegalArgumentException.class,
				() -> BookingRequestParser.parseSelectedRooms("4:11-11,7:21", selections));
		assertThrows(IllegalArgumentException.class,
				() -> BookingRequestParser.parseSelectedRooms("4:11-12", selections));
	}

	@Test
	public void distributesGuestsAcrossTypesWithoutExceedingCapacity() {
		List<BookingRequestParser.RoomSelection> selections = BookingRequestParser.parseRoomTypes("4:1,7:2");
		Map<Integer, Integer> capacities = new HashMap<>();
		capacities.put(4, 2);
		capacities.put(7, 3);

		Map<Integer, Integer> allocated = BookingRequestParser.distributeGuests(selections, capacities, 7);

		assertEquals(Integer.valueOf(2), allocated.get(4));
		assertEquals(Integer.valueOf(5), allocated.get(7));
		assertThrows(IllegalArgumentException.class,
				() -> BookingRequestParser.distributeGuests(selections, capacities, 1));
		assertThrows(IllegalArgumentException.class,
				() -> BookingRequestParser.distributeGuests(selections, capacities, 9));
	}
}
