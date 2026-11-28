CREATE TABLE IF NOT EXISTS booking_rooms (
    booking_id INT UNSIGNED NOT NULL,
    room_id INT NOT NULL,
    assigned_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (booking_id, room_id),
    KEY idx_booking_rooms_room (room_id),
    CONSTRAINT fk_booking_rooms_booking FOREIGN KEY (booking_id)
        REFERENCES bookings (id) ON DELETE CASCADE,
    CONSTRAINT fk_booking_rooms_room FOREIGN KEY (room_id)
        REFERENCES rooms (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT IGNORE INTO booking_rooms (booking_id, room_id)
SELECT id, room_id FROM bookings WHERE room_id IS NOT NULL;

DROP TRIGGER IF EXISTS trg_booking_rooms_status;
DELIMITER $$
CREATE TRIGGER trg_booking_rooms_status AFTER UPDATE ON bookings
FOR EACH ROW
BEGIN
    IF NEW.status = 'CHECKED_IN' AND OLD.status <> 'CHECKED_IN' THEN
        UPDATE rooms r
        JOIN booking_rooms br ON br.room_id = r.id
        SET r.status = 'OCCUPIED'
        WHERE br.booking_id = NEW.id AND r.status = 'AVAILABLE';
    ELSEIF NEW.status IN ('COMPLETED', 'CANCELLED', 'REJECTED')
        AND OLD.status NOT IN ('COMPLETED', 'CANCELLED', 'REJECTED') THEN
        UPDATE rooms r
        JOIN booking_rooms br ON br.room_id = r.id
        SET r.status = 'AVAILABLE'
        WHERE br.booking_id = NEW.id AND r.status = 'OCCUPIED';
    END IF;
END$$
DELIMITER ;
