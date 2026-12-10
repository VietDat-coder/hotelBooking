CREATE TABLE IF NOT EXISTS hotel_types (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    code VARCHAR(50) NOT NULL,
    name VARCHAR(100) NOT NULL,
    description VARCHAR(255) DEFAULT NULL,
    is_active TINYINT(1) NOT NULL DEFAULT 1,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uq_hotel_types_code (code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT IGNORE INTO hotel_types (code, name, description) VALUES
('HOTEL', 'Hotel', 'Khách sạn'),
('RESORT', 'Resort', 'Khu nghỉ dưỡng'),
('HOMESTAY', 'Homestay', 'Nhà ở lưu trú'),
('VILLA', 'Villa', 'Biệt thự lưu trú'),
('APARTMENT', 'Apartment', 'Căn hộ lưu trú'),
('CAMPING', 'Camping', 'Chỗ cắm trại hoặc glamping');

ALTER TABLE hotels
    ADD COLUMN IF NOT EXISTS hotel_type_id INT UNSIGNED NOT NULL DEFAULT 1 AFTER area_id;

UPDATE hotels h
JOIN hotel_types ht ON ht.code = 'HOTEL'
SET h.hotel_type_id = ht.id
WHERE h.hotel_type_id IS NULL OR h.hotel_type_id = 0;

ALTER TABLE hotels
    ADD CONSTRAINT fk_hotels_hotel_type
    FOREIGN KEY (hotel_type_id) REFERENCES hotel_types(id);

DROP TRIGGER IF EXISTS trg_bookings_status_update;
DROP TRIGGER IF EXISTS trg_booking_rooms_status;
DROP TABLE IF EXISTS booking_rooms;

ALTER TABLE bookings DROP FOREIGN KEY IF EXISTS fk_bk_room;
ALTER TABLE bookings DROP COLUMN IF EXISTS room_id;
DROP TABLE IF EXISTS rooms;

DELIMITER $$
CREATE TRIGGER trg_bookings_status_update AFTER UPDATE ON bookings
FOR EACH ROW
BEGIN
    IF OLD.status = 'PENDING' AND NEW.status = 'CONFIRMED' THEN
        UPDATE room_types
        SET available_rooms = GREATEST(0, available_rooms - NEW.num_rooms)
        WHERE id = NEW.room_type_id;
    END IF;

    IF OLD.status IN ('CONFIRMED','CHECKED_IN')
       AND NEW.status IN ('CANCELLED','REJECTED','COMPLETED') THEN
        UPDATE room_types
        SET available_rooms = LEAST(total_rooms, available_rooms + OLD.num_rooms)
        WHERE id = OLD.room_type_id;
    END IF;
END$$
DELIMITER ;
