CREATE TABLE IF NOT EXISTS admin_revenue (
    id INT AUTO_INCREMENT PRIMARY KEY,
    booking_id INT NOT NULL,
    hotel_id INT NOT NULL,
    hotel_name VARCHAR(255) NOT NULL,
    total_amount DECIMAL(18,2) NOT NULL,
    fee_amount DECIMAL(18,2) NOT NULL,
    fee_rate DECIMAL(5,4) NOT NULL DEFAULT 0.10,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_booking (booking_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT IGNORE INTO admin_revenue (booking_id, hotel_id, hotel_name, total_amount, fee_amount, fee_rate)
SELECT b.id, b.hotel_id, h.name, b.total_price, ROUND(b.total_price * 0.10, 2), 0.10
FROM bookings b
JOIN hotels h ON h.id=b.hotel_id
JOIN payments p ON p.booking_id=b.id
WHERE p.status='PAID' AND p.amount >= b.total_price;
