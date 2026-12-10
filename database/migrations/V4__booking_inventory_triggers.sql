DROP TRIGGER IF EXISTS trg_bookings_auto_accept;
DROP TRIGGER IF EXISTS trg_bookings_room_avail_insert;
DROP TRIGGER IF EXISTS trg_bookings_status_update;
DROP TRIGGER IF EXISTS trg_booking_auto_accept;
DROP TRIGGER IF EXISTS trg_booking_confirmed;
DROP TRIGGER IF EXISTS trg_booking_completed_free_room;

DELIMITER $$

CREATE TRIGGER trg_bookings_auto_accept
BEFORE INSERT ON bookings
FOR EACH ROW
BEGIN
    DECLARE v_hotel_status VARCHAR(32) DEFAULT NULL;
    DECLARE v_auto_accept TINYINT DEFAULT 0;
    DECLARE v_room_hotel_id INT UNSIGNED DEFAULT NULL;
    DECLARE v_room_status VARCHAR(16) DEFAULT NULL;
    DECLARE v_available_rooms INT DEFAULT 0;

    IF NEW.num_rooms < 1 OR NEW.num_guests < 1 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Booking must include at least one room and one guest';
    END IF;

    IF NEW.check_in IS NULL OR NEW.check_out IS NULL OR NEW.check_out <= NEW.check_in THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Booking check-out must be after check-in';
    END IF;

    SELECT status, auto_accept
      INTO v_hotel_status, v_auto_accept
      FROM hotels
     WHERE id = NEW.hotel_id
     LIMIT 1;

    IF v_hotel_status IS NULL OR v_hotel_status <> 'ACTIVE' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Hotel is not active';
    END IF;

    SELECT hotel_id, status, available_rooms
      INTO v_room_hotel_id, v_room_status, v_available_rooms
      FROM room_types
     WHERE id = NEW.room_type_id
     LIMIT 1;

    IF v_room_hotel_id IS NULL
       OR v_room_hotel_id <> NEW.hotel_id
       OR v_room_status <> 'ACTIVE' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Room type is not active for this hotel';
    END IF;

    IF v_auto_accept = 1
       AND v_available_rooms >= NEW.num_rooms
       AND NEW.status = 'PENDING' THEN
        SET NEW.status = 'CONFIRMED';
    END IF;
END$$

CREATE TRIGGER trg_bookings_room_avail_insert
AFTER INSERT ON bookings
FOR EACH ROW
BEGIN
    IF NEW.status = 'CONFIRMED' THEN
        UPDATE room_types
           SET available_rooms = available_rooms - NEW.num_rooms
         WHERE id = NEW.room_type_id
           AND available_rooms >= NEW.num_rooms;

        IF ROW_COUNT() <> 1 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Not enough available rooms to confirm booking';
        END IF;
    END IF;
END$$

CREATE TRIGGER trg_bookings_status_update
AFTER UPDATE ON bookings
FOR EACH ROW
BEGIN
    IF OLD.status = 'PENDING' AND NEW.status = 'CONFIRMED' THEN
        UPDATE room_types
           SET available_rooms = available_rooms - NEW.num_rooms
         WHERE id = NEW.room_type_id
           AND available_rooms >= NEW.num_rooms;

        IF ROW_COUNT() <> 1 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Not enough available rooms to confirm booking';
        END IF;
    END IF;

    IF OLD.status IN ('CONFIRMED', 'CHECKED_IN')
       AND NEW.status IN ('CANCELLED', 'REJECTED', 'COMPLETED') THEN
        UPDATE room_types
           SET available_rooms = LEAST(total_rooms, available_rooms + OLD.num_rooms)
         WHERE id = OLD.room_type_id;
    END IF;
END$$

DELIMITER ;
