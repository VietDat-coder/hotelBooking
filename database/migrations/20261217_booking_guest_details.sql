ALTER TABLE bookings
  MODIFY customer_id int(10) UNSIGNED DEFAULT NULL,
  ADD COLUMN guest_name varchar(150) DEFAULT NULL AFTER customer_id,
  ADD COLUMN guest_email varchar(191) DEFAULT NULL AFTER guest_name,
  ADD COLUMN guest_phone varchar(20) DEFAULT NULL AFTER guest_email;

SET SQL_SAFE_UPDATES = 0;
UPDATE bookings b
JOIN users owner_account ON owner_account.id = b.customer_id AND owner_account.role = 'HOTEL_OWNER'
SET b.guest_name = CASE WHEN b.special_request LIKE '%Khách: %'
      THEN NULLIF(TRIM(SUBSTRING_INDEX(
        SUBSTRING_INDEX(b.special_request, 'Khách: ', -1), ']', 1)), '')
      ELSE NULL END,
    b.guest_phone = CASE WHEN b.special_request LIKE '%SĐT: %'
      THEN NULLIF(TRIM(SUBSTRING_INDEX(
        SUBSTRING_INDEX(b.special_request, 'SĐT: ', -1), ']', 1)), '')
      ELSE NULL END,
    b.customer_id = NULL
WHERE b.special_request LIKE '[Đặt bởi Owner%';

UPDATE bookings b
JOIN (
  SELECT phone, MIN(id) AS customer_id
  FROM users
  WHERE role = 'CUSTOMER' AND status = 'ACTIVE' AND phone IS NOT NULL AND phone <> ''
  GROUP BY phone
  HAVING COUNT(*) = 1
) matched_customer ON matched_customer.phone = b.guest_phone
JOIN users customer_account ON customer_account.id = matched_customer.customer_id
SET b.customer_id = customer_account.id,
    b.guest_email = customer_account.email
WHERE b.customer_id IS NULL AND b.guest_phone IS NOT NULL;
SET SQL_SAFE_UPDATES = 1;