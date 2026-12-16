-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Máy chủ: 127.0.0.1
-- Thời gian đã tạo: Th12 02, 2026 lúc 10:28 AM
-- Phiên bản máy phục vụ: 10.4.32-MariaDB
-- Phiên bản PHP: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Cơ sở dữ liệu: `hotel_booking`
--

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `admin_revenue`
--

CREATE TABLE `admin_revenue` (
  `id` int(10) UNSIGNED NOT NULL,
  `booking_id` int(10) UNSIGNED NOT NULL,
  `hotel_id` int(10) UNSIGNED NOT NULL,
  `hotel_name` varchar(255) NOT NULL,
  `total_amount` decimal(18,2) NOT NULL,
  `fee_amount` decimal(18,2) NOT NULL,
  `fee_rate` decimal(5,4) NOT NULL DEFAULT 0.1000,
  `created_at` datetime DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `admin_revenue`
--

INSERT INTO `admin_revenue` (`id`, `booking_id`, `hotel_id`, `hotel_name`, `total_amount`, `fee_amount`, `fee_rate`, `created_at`) VALUES
(1, 20, 5, 'Hanoi Luxury Hotel 1', 950000.00, 95000.00, 0.1000, '2026-11-28 21:35:53'),
(2, 22, 7, 'Danang Sea View 1', 1050000.00, 105000.00, 0.1000, '2026-11-28 21:35:53'),
(3, 29, 4, 'Khách sạn test1', 600000.00, 60000.00, 0.1000, '2026-11-28 21:35:53'),
(4, 34, 1, 'Hanoi Grand Hotel', 1600000.00, 160000.00, 0.1000, '2026-11-29 14:36:40'),
(5, 35, 2, 'Da Nang Beach Resort', 4400000.00, 440000.00, 0.1000, '2026-11-29 14:36:40'),
(6, 36, 3, 'Hoi An Ancient Boutique', 1800000.00, 180000.00, 0.1000, '2026-11-29 14:36:40');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `areas`
--

CREATE TABLE `areas` (
  `id` int(10) UNSIGNED NOT NULL,
  `name` varchar(120) NOT NULL COMMENT 'Tên khu vực, ví dụ: Hà Nội, Đà Nẵng',
  `slug` varchar(120) NOT NULL COMMENT 'URL-friendly, ví dụ: ha-noi',
  `province` varchar(120) NOT NULL COMMENT 'Tỉnh / Thành phố trực thuộc',
  `description` text DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Danh mục khu vực / thành phố du lịch – Admin quản lý';

--
-- Đang đổ dữ liệu cho bảng `areas`
--

INSERT INTO `areas` (`id`, `name`, `slug`, `province`, `description`, `created_at`) VALUES
(1, 'Hà Nội', 'ha-noi', 'Hà Nội', NULL, '2026-04-09 23:21:40'),
(2, 'Đà Nẵng', 'da-nang', 'Đà Nẵng', NULL, '2026-04-09 23:21:40'),
(3, 'Hội An', 'hoi-an', 'Quảng Nam', NULL, '2026-04-09 23:21:40'),
(4, 'Nha Trang', 'nha-trang', 'Khánh Hòa', NULL, '2026-04-09 23:21:40'),
(5, 'Phú Quốc', 'phu-quoc', 'Kiên Giang', NULL, '2026-04-09 23:21:40'),
(6, 'TP. Hồ Chí Minh', 'ho-chi-minh', 'TP. Hồ Chí Minh', NULL, '2026-04-09 23:21:40');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `audit_logs`
--

CREATE TABLE `audit_logs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `actor_id` int(10) UNSIGNED DEFAULT NULL,
  `action` varchar(100) NOT NULL,
  `target_table` varchar(64) DEFAULT NULL,
  `target_id` int(10) UNSIGNED DEFAULT NULL,
  `old_value` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`old_value`)),
  `new_value` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`new_value`)),
  `ip_address` varchar(45) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Ghi lại mọi hành động quan trọng của admin & owner';

--
-- Đang đổ dữ liệu cho bảng `audit_logs`
--

INSERT INTO `audit_logs` (`id`, `actor_id`, `action`, `target_table`, `target_id`, `old_value`, `new_value`, `ip_address`, `created_at`) VALUES
(1, 9, 'APPROVE_HOTEL', 'hotels', 4, '{\"status\": \"PENDING_APPROVAL\"}', '{\"status\": \"ACTIVE\"}', '127.0.0.1', '2026-11-29 14:37:15'),
(2, 17, 'CREATE_ADMIN', 'users', 17, NULL, '{\"email\": \"superadmin@hotel.vn\", \"role\": \"ADMIN\"}', '127.0.0.1', '2026-11-29 14:37:15'),
(3, 17, 'INVESTIGATE_COMPLAINT', 'complaints', 2, '{\"status\": \"PENDING\"}', '{\"status\": \"INVESTIGATING\"}', '127.0.0.1', '2026-11-29 14:37:15'),
(4, 2, 'CHECK_IN_BOOKING', 'bookings', 34, '{\"status\": \"CONFIRMED\"}', '{\"status\": \"CHECKED_IN\", \"room_number\": \"101\"}', '192.168.1.15', '2026-11-29 14:37:15');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `bookings`
--

CREATE TABLE `bookings` (
  `id` int(10) UNSIGNED NOT NULL,
  `customer_id` int(10) UNSIGNED DEFAULT NULL,
  `guest_name` varchar(150) DEFAULT NULL,
  `guest_email` varchar(191) DEFAULT NULL,
  `guest_phone` varchar(20) DEFAULT NULL,
  `hotel_id` int(10) UNSIGNED NOT NULL,
  `room_type_id` int(10) UNSIGNED NOT NULL,
  `room_id` int(10) UNSIGNED DEFAULT NULL,
  `check_in` date NOT NULL,
  `check_out` date NOT NULL,
  `num_guests` tinyint(4) NOT NULL DEFAULT 1,
  `num_rooms` smallint(6) NOT NULL DEFAULT 1,
  `total_price` decimal(14,2) NOT NULL,
  `status` enum('PENDING','CONFIRMED','CHECKED_IN','COMPLETED','CANCELLED','REJECTED') NOT NULL DEFAULT 'PENDING',
  `cancel_reason` text DEFAULT NULL,
  `special_request` text DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT NULL ON UPDATE current_timestamp()
) ;

--
-- Đang đổ dữ liệu cho bảng `bookings`
--

INSERT INTO `bookings` (`id`, `customer_id`, `hotel_id`, `room_type_id`, `room_id`, `check_in`, `check_out`, `num_guests`, `num_rooms`, `total_price`, `status`, `cancel_reason`, `special_request`, `created_at`, `updated_at`) VALUES
(4, 7, 4, 9, NULL, '2026-04-18', '2026-04-19', 1, 1, 200000.00, 'CANCELLED', 'Khách hàng tự hủy', '', '2026-04-18 03:03:14', '2026-04-26 17:45:00'),
(5, 8, 4, 7, NULL, '2026-04-18', '2026-04-19', 1, 1, 500000.00, 'REJECTED', 'không', '', '2026-04-18 03:06:15', '2026-04-18 03:06:33'),
(6, 8, 4, 7, NULL, '2026-04-18', '2026-04-19', 1, 1, 500000.00, 'CANCELLED', 'Khách hàng tự hủy', '', '2026-04-18 03:07:26', '2026-04-18 03:08:24'),
(7, 7, 4, 7, NULL, '2026-04-26', '2026-04-27', 1, 1, 500000.00, 'CANCELLED', '', '', '2026-04-26 17:44:42', '2026-04-26 17:44:51'),
(8, 7, 4, 9, NULL, '2026-04-26', '2026-04-27', 1, 1, 200000.00, 'CANCELLED', 'Khách hàng tự hủy', '', '2026-04-26 22:56:36', '2026-05-05 09:12:03'),
(9, 7, 4, 7, NULL, '2026-05-05', '2026-05-06', 1, 1, 500000.00, 'CANCELLED', 'Khách hàng tự hủy', 'Có ghẹ 50kg', '2026-05-05 09:06:40', '2026-05-05 09:11:51'),
(12, 7, 6, 14, NULL, '2026-05-05', '2026-05-06', 1, 1, 1000000.00, 'CANCELLED', '', '', '2026-05-05 09:11:27', '2026-05-05 09:11:40'),
(17, 7, 6, 14, NULL, '2026-05-07', '2026-05-08', 1, 1, 1000000.00, 'PENDING', NULL, '', '2026-05-07 01:05:15', NULL),
(19, 7, 6, 14, NULL, '2026-05-07', '2026-05-08', 1, 1, 1000000.00, 'PENDING', NULL, '', '2026-05-07 01:55:16', NULL),
(20, 7, 5, 13, NULL, '2026-05-07', '2026-05-08', 1, 1, 950000.00, 'CONFIRMED', NULL, '', '2026-05-07 02:06:41', NULL),
(21, 7, 7, 15, NULL, '2026-05-07', '2026-05-08', 1, 1, 1050000.00, 'CONFIRMED', NULL, '', '2026-05-07 12:19:40', NULL),
(22, 7, 7, 15, NULL, '2026-05-07', '2026-05-08', 1, 1, 1050000.00, 'COMPLETED', NULL, '', '2026-05-07 13:42:06', '2026-05-19 10:08:10'),
(23, 7, 7, 15, NULL, '2026-05-07', '2026-05-08', 1, 1, 1050000.00, 'CANCELLED', 'Khách hàng tự hủy', '', '2026-05-07 14:24:36', '2026-05-19 09:47:13'),
(24, 7, 8, 16, NULL, '2026-05-07', '2026-05-08', 1, 1, 1100000.00, 'CANCELLED', 'Khách hàng tự hủy', '', '2026-05-07 14:36:26', '2026-05-19 09:47:05'),
(25, 7, 8, 47, NULL, '2026-05-07', '2026-05-08', 1, 1, 1760000.00, 'REJECTED', 'ghét', '', '2026-05-07 15:14:38', '2026-05-07 15:46:43'),
(26, 7, 8, 16, NULL, '2026-05-07', '2026-05-08', 1, 1, 1100000.00, 'CANCELLED', 'Khách hàng tự hủy', '', '2026-05-07 15:55:49', '2026-05-19 09:43:49'),
(27, 7, 7, 46, NULL, '2026-05-07', '2026-05-08', 1, 1, 1690000.00, 'CANCELLED', '', '', '2026-05-07 16:42:10', '2026-05-18 00:15:38'),
(28, 7, 7, 15, NULL, '2026-05-07', '2026-05-08', 1, 1, 1050000.00, 'CANCELLED', 'Khách hàng tự hủy', '', '2026-05-07 16:58:00', '2026-05-18 00:09:31'),
(29, 7, 4, 9, NULL, '2026-05-09', '2026-05-12', 1, 1, 600000.00, 'COMPLETED', NULL, '', '2026-05-09 00:46:18', '2026-05-16 03:01:34'),
(30, 7, 7, 15, NULL, '2026-05-14', '2026-05-15', 1, 1, 1050000.00, 'COMPLETED', NULL, '', '2026-05-14 13:15:10', '2026-05-14 13:17:42'),
(31, 7, 8, 16, NULL, '2026-05-19', '2026-05-20', 1, 1, 1100000.00, 'CANCELLED', 'Khách hàng tự hủy', '', '2026-05-19 09:43:21', '2026-05-19 09:43:42'),
(32, 7, 8, 16, NULL, '2026-05-19', '2026-05-20', 1, 1, 1100000.00, 'CANCELLED', '', '[ĐẶT CỌC 30%] ', '2026-05-19 09:45:59', '2026-05-19 09:46:58'),
(33, 7, 8, 16, 114, '2026-05-19', '2026-05-20', 1, 1, 1100000.00, 'REJECTED', 'chưa đặt cọc', '[ĐẶT CỌC 30%] ', '2026-05-19 13:12:19', '2026-05-19 22:16:46'),
(34, 4, 1, 1, 1, '2026-11-29', '2026-12-01', 2, 1, 1600000.00, 'CHECKED_IN', NULL, 'Nhận phòng sớm nếu có thể', '2026-11-29 14:36:40', '2026-11-29 14:36:40'),
(35, 5, 2, 4, 45, '2026-11-26', '2026-11-28', 2, 1, 4400000.00, 'COMPLETED', NULL, 'Tầng cao view biển', '2026-11-29 14:36:40', NULL),
(36, 16, 3, 6, 96, '2026-11-24', '2026-11-26', 2, 1, 1800000.00, 'COMPLETED', NULL, 'Mượn xe đạp buổi sáng', '2026-11-29 14:36:40', NULL),
(37, 2, 5, 13, 159, '2026-12-02', '2026-12-03', 1, 1, 950000.00, 'CONFIRMED', NULL, '[Đặt bởi Owner | Khách: lô văn đề | SĐT: 0952191823] thật luxury nhất cho tôi', '2026-12-02 14:27:49', '2026-12-02 14:27:49');

--
-- Bẫy `bookings`
--
DELIMITER $$
CREATE TRIGGER `trg_bookings_auto_accept` BEFORE INSERT ON `bookings` FOR EACH ROW BEGIN
    DECLARE v_auto INT DEFAULT 0;
    DECLARE v_avail INT DEFAULT 0;

    SELECT `auto_accept` INTO v_auto FROM `hotels` WHERE `id` = NEW.`hotel_id`;
    SELECT `available_rooms` INTO v_avail FROM `room_types` WHERE `id` = NEW.`room_type_id`;

    IF v_auto = 1 AND v_avail >= NEW.`num_rooms` AND NEW.`status` = 'PENDING' THEN
        SET NEW.`status` = 'CONFIRMED';
    END IF;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_bookings_room_avail_insert` AFTER INSERT ON `bookings` FOR EACH ROW BEGIN
    IF NEW.`status` = 'CONFIRMED' THEN
        UPDATE `room_types`
        SET `available_rooms` = GREATEST(0, `available_rooms` - NEW.`num_rooms`)
        WHERE `id` = NEW.`room_type_id`;
    END IF;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_bookings_status_update` AFTER UPDATE ON `bookings` FOR EACH ROW BEGIN
    -- Chuyển từ PENDING sang CONFIRMED -> giảm available_rooms
    IF OLD.`status` = 'PENDING' AND NEW.`status` = 'CONFIRMED' THEN
        UPDATE `room_types`
        SET `available_rooms` = GREATEST(0, `available_rooms` - NEW.`num_rooms`)
        WHERE `id` = NEW.`room_type_id`;
    END IF;

    -- Hủy / Từ chối / Hoàn thành -> trả lại available_rooms
    IF OLD.`status` IN ('CONFIRMED', 'CHECKED_IN')
       AND NEW.`status` IN ('CANCELLED', 'REJECTED', 'COMPLETED') THEN
        UPDATE `room_types`
        SET `available_rooms` = LEAST(`total_rooms`, `available_rooms` + OLD.`num_rooms`)
        WHERE `id` = OLD.`room_type_id`;
    END IF;

    -- Cập nhật trạng thái phòng vật lý (cột room_id trực tiếp trên bookings)
    IF NEW.`room_id` IS NOT NULL AND NEW.`status` IN ('COMPLETED','CANCELLED','REJECTED')
       AND OLD.`status` NOT IN ('COMPLETED','CANCELLED','REJECTED') THEN
        UPDATE `rooms` SET `status` = 'AVAILABLE' WHERE `id` = NEW.`room_id`;
    END IF;

    IF NEW.`room_id` IS NOT NULL AND NEW.`status` = 'CHECKED_IN'
       AND OLD.`status` <> 'CHECKED_IN' THEN
        UPDATE `rooms` SET `status` = 'OCCUPIED' WHERE `id` = NEW.`room_id`;
    END IF;

    -- Cập nhật trạng thái các phòng trong bảng trung gian booking_rooms
    IF NEW.`status` = 'CHECKED_IN' AND OLD.`status` <> 'CHECKED_IN' THEN
        UPDATE `rooms` r
        JOIN `booking_rooms` br ON br.`room_id` = r.`id`
        SET r.`status` = 'OCCUPIED'
        WHERE br.`booking_id` = NEW.`id` AND r.`status` = 'AVAILABLE';
    ELSEIF NEW.`status` IN ('COMPLETED', 'CANCELLED', 'REJECTED')
        AND OLD.`status` NOT IN ('COMPLETED', 'CANCELLED', 'REJECTED') THEN
        UPDATE `rooms` r
        JOIN `booking_rooms` br ON br.`room_id` = r.`id`
        SET r.`status` = 'AVAILABLE'
        WHERE br.`booking_id` = NEW.`id` AND r.`status` = 'OCCUPIED';
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `booking_rooms`
--

CREATE TABLE `booking_rooms` (
  `booking_id` int(10) UNSIGNED NOT NULL,
  `room_id` int(10) UNSIGNED NOT NULL,
  `assigned_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `booking_rooms`
--

INSERT INTO `booking_rooms` (`booking_id`, `room_id`, `assigned_at`) VALUES
(33, 114, '2026-11-28 21:35:53'),
(34, 1, '2026-11-29 14:36:40'),
(35, 45, '2026-11-29 14:36:40'),
(36, 96, '2026-11-29 14:36:40'),
(37, 159, '2026-12-02 14:27:49');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `complaints`
--

CREATE TABLE `complaints` (
  `id` int(10) UNSIGNED NOT NULL,
  `customer_id` int(10) UNSIGNED NOT NULL,
  `booking_id` int(10) UNSIGNED NOT NULL,
  `hotel_id` int(10) UNSIGNED NOT NULL,
  `title` varchar(255) NOT NULL,
  `content` text NOT NULL,
  `status` enum('PENDING','INVESTIGATING','RESOLVED','REJECTED') NOT NULL DEFAULT 'PENDING',
  `admin_id` int(10) UNSIGNED DEFAULT NULL,
  `admin_note` text DEFAULT NULL,
  `refund_amount` decimal(14,2) NOT NULL DEFAULT 0.00,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT NULL ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Khiếu nại của customer gửi lên Admin';

--
-- Đang đổ dữ liệu cho bảng `complaints`
--

INSERT INTO `complaints` (`id`, `customer_id`, `booking_id`, `hotel_id`, `title`, `content`, `status`, `admin_id`, `admin_note`, `refund_amount`, `created_at`, `updated_at`) VALUES
(1, 7, 8, 4, 'Mất Vệ Sinh', 'Phòng có gián', 'RESOLVED', 9, 'Chấp nhận kết quả khiếu nại của quý khách', 0.00, '2026-04-26 23:12:36', '2026-05-09 01:32:50'),
(2, 5, 35, 2, 'Điều hòa phòng kêu to ban đêm', 'Đêm đầu tiên máy lạnh phát tiếng ồn lớn khiến khó ngủ, sáng hôm sau kỹ thuật mới lên xử lý.', 'INVESTIGATING', 17, 'Đang liên hệ quản lý Da Nang Beach Resort xác minh biên bản kỹ thuật.', 0.00, '2026-11-29 14:36:40', NULL);

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `complaint_logs`
--

CREATE TABLE `complaint_logs` (
  `id` int(10) UNSIGNED NOT NULL,
  `complaint_id` int(10) UNSIGNED NOT NULL,
  `actor_id` int(10) UNSIGNED NOT NULL,
  `action` varchar(100) NOT NULL,
  `old_status` varchar(50) DEFAULT NULL,
  `new_status` varchar(50) DEFAULT NULL,
  `note` text DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Audit log mọi thay đổi trạng thái của complaint';

--
-- Đang đổ dữ liệu cho bảng `complaint_logs`
--

INSERT INTO `complaint_logs` (`id`, `complaint_id`, `actor_id`, `action`, `old_status`, `new_status`, `note`, `created_at`) VALUES
(1, 1, 7, 'CREATED', NULL, 'PENDING', 'Khiếu nại mới được gửi', '2026-04-26 23:12:37'),
(2, 1, 9, 'STATUS_CHANGED', 'PENDING', 'RESOLVED', 'Chấp nhận kết quả khiếu nại của quý khách', '2026-05-09 01:32:50'),
(5, 2, 5, 'CREATED', NULL, 'PENDING', 'Khách hàng gửi khiếu nại sau khi trả phòng', '2026-11-29 14:37:15'),
(6, 2, 17, 'STATUS_CHANGED', 'PENDING', 'INVESTIGATING', 'Super Admin Vỹ tiếp nhận và mở điều tra', '2026-11-29 14:37:15');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `hotels`
--

CREATE TABLE `hotels` (
  `id` int(10) UNSIGNED NOT NULL,
  `owner_id` int(10) UNSIGNED NOT NULL COMMENT 'FK -> users (role=HOTEL_OWNER)',
  `area_id` int(10) UNSIGNED NOT NULL COMMENT 'FK -> areas',
  `name` varchar(200) NOT NULL,
  `description` text DEFAULT NULL,
  `address` varchar(500) NOT NULL,
  `latitude` decimal(10,7) DEFAULT NULL COMMENT 'Toạ độ GPS',
  `longitude` decimal(10,7) DEFAULT NULL,
  `star_rating` tinyint(4) NOT NULL DEFAULT 3 COMMENT '1-5 sao',
  `avg_rating` decimal(3,2) NOT NULL DEFAULT 0.00 COMMENT 'Điểm TB từ reviews, cập nhật trigger',
  `review_count` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `status` enum('PENDING_APPROVAL','ACTIVE','SUSPENDED','CLOSED') NOT NULL DEFAULT 'PENDING_APPROVAL',
  `auto_accept` tinyint(1) NOT NULL DEFAULT 0 COMMENT '1=tự động xác nhận booking',
  `check_in_time` time NOT NULL DEFAULT '14:00:00',
  `check_out_time` time NOT NULL DEFAULT '12:00:00',
  `cancel_policy` text DEFAULT NULL COMMENT 'Chính sách huỷ phòng của KS',
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT NULL ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Khách sạn – do hotel_owner tạo, admin duyệt';

--
-- Đang đổ dữ liệu cho bảng `hotels`
--

INSERT INTO `hotels` (`id`, `owner_id`, `area_id`, `name`, `description`, `address`, `latitude`, `longitude`, `star_rating`, `avg_rating`, `review_count`, `status`, `auto_accept`, `check_in_time`, `check_out_time`, `cancel_policy`, `created_at`, `updated_at`) VALUES
(1, 2, 1, 'Hanoi Grand Hotel', NULL, '12 Hàng Bạc, Hoàn Kiếm, Hà Nội', NULL, NULL, 4, 0.00, 0, 'ACTIVE', 1, '14:00:00', '12:00:00', NULL, '2026-04-09 23:21:40', NULL),
(2, 2, 2, 'Da Nang Beach Resort', NULL, '88 Võ Nguyên Giáp, Ngũ Hành Sơn, Đà Nẵng', NULL, NULL, 5, 5.00, 1, 'ACTIVE', 0, '14:00:00', '12:00:00', NULL, '2026-04-09 23:21:40', '2026-11-29 14:36:40'),
(3, 3, 3, 'Hoi An Ancient Boutique', NULL, '45 Trần Phú, Hội An', NULL, NULL, 3, 4.00, 1, 'ACTIVE', 1, '14:00:00', '12:00:00', NULL, '2026-04-09 23:21:40', '2026-11-29 14:36:40'),
(4, 8, 1, 'Khách sạn test1', '', '187 Lê Duẩn', NULL, NULL, 3, 5.00, 1, 'ACTIVE', 0, '14:00:00', '12:00:00', '', '2026-04-15 13:03:56', '2026-05-19 09:47:32'),
(5, 2, 1, 'Hanoi Luxury Hotel 1', '', 'Hoàn Kiếm, Hà Nội', NULL, NULL, 4, 0.00, 0, 'ACTIVE', 1, '14:00:00', '12:00:00', '', '2026-04-27 00:07:21', '2026-12-02 14:51:01'),
(6, 2, 1, 'Hanoi Luxury Hotel 2', NULL, 'Ba Đình, Hà Nội', NULL, NULL, 5, 0.00, 0, 'ACTIVE', 0, '14:00:00', '12:00:00', NULL, '2026-04-27 00:07:21', NULL),
(7, 3, 2, 'Danang Sea View 1', '', 'Sơn Trà, Đà Nẵng', NULL, NULL, 5, 5.00, 1, 'ACTIVE', 1, '14:00:00', '12:00:00', '', '2026-04-27 00:07:21', '2026-05-18 00:09:43'),
(8, 3, 2, 'Danang Sea View 2', '', 'Ngũ Hành Sơn, Đà Nẵng', NULL, NULL, 4, 0.00, 0, 'ACTIVE', 0, '14:00:00', '12:00:00', '', '2026-04-27 00:07:21', '2026-05-07 14:48:04'),
(9, 4, 3, 'Hoi An Riverside 1', NULL, 'Hội An', NULL, NULL, 3, 0.00, 0, 'ACTIVE', 1, '14:00:00', '12:00:00', NULL, '2026-04-27 00:07:21', NULL),
(10, 4, 3, 'Hoi An Riverside 2', NULL, 'Hội An', NULL, NULL, 4, 0.00, 0, 'ACTIVE', 1, '14:00:00', '12:00:00', NULL, '2026-04-27 00:07:21', NULL),
(11, 5, 4, 'Nha Trang Beach 1', NULL, 'Nha Trang', NULL, NULL, 5, 0.00, 0, 'ACTIVE', 0, '14:00:00', '12:00:00', NULL, '2026-04-27 00:07:21', NULL),
(12, 5, 4, 'Nha Trang Beach 2', NULL, 'Nha Trang', NULL, NULL, 4, 0.00, 0, 'ACTIVE', 1, '14:00:00', '12:00:00', NULL, '2026-04-27 00:07:21', NULL),
(13, 6, 5, 'Phu Quoc Resort 1', NULL, 'Phú Quốc', NULL, NULL, 5, 0.00, 0, 'ACTIVE', 1, '14:00:00', '12:00:00', NULL, '2026-04-27 00:07:21', NULL),
(14, 6, 5, 'Phu Quoc Resort 2', NULL, 'Phú Quốc', NULL, NULL, 4, 0.00, 0, 'ACTIVE', 0, '14:00:00', '12:00:00', NULL, '2026-04-27 00:07:21', NULL),
(15, 7, 6, 'Saigon Central 1', NULL, 'Quận 1', NULL, NULL, 4, 0.00, 0, 'ACTIVE', 1, '14:00:00', '12:00:00', NULL, '2026-04-27 00:07:21', NULL),
(16, 7, 6, 'Saigon Central 2', NULL, 'Quận 3', NULL, NULL, 3, 0.00, 0, 'ACTIVE', 1, '14:00:00', '12:00:00', NULL, '2026-04-27 00:07:21', NULL),
(17, 2, 1, 'Hanoi Boutique 3', NULL, 'Cầu Giấy', NULL, NULL, 3, 0.00, 0, 'ACTIVE', 1, '14:00:00', '12:00:00', NULL, '2026-04-27 00:07:21', NULL),
(18, 3, 2, 'Danang Hotel 3', NULL, 'Hải Châu', NULL, NULL, 4, 0.00, 0, 'ACTIVE', 1, '14:00:00', '12:00:00', NULL, '2026-04-27 00:07:21', NULL),
(19, 4, 3, 'Hoi An Villa 3', NULL, 'Hội An', NULL, NULL, 3, 0.00, 0, 'ACTIVE', 1, '14:00:00', '12:00:00', NULL, '2026-04-27 00:07:21', NULL),
(20, 5, 4, 'Nha Trang Hotel 3', NULL, 'Nha Trang', NULL, NULL, 4, 0.00, 0, 'ACTIVE', 1, '14:00:00', '12:00:00', NULL, '2026-04-27 00:07:21', NULL),
(21, 6, 5, 'Phu Quoc Villa 3', NULL, 'Phú Quốc', NULL, NULL, 5, 0.00, 0, 'ACTIVE', 1, '14:00:00', '12:00:00', NULL, '2026-04-27 00:07:21', NULL),
(22, 7, 6, 'Saigon Hotel 3', NULL, 'Quận 5', NULL, NULL, 3, 0.00, 0, 'ACTIVE', 1, '14:00:00', '12:00:00', NULL, '2026-04-27 00:07:21', NULL),
(23, 2, 1, 'Hanoi Hotel 4', NULL, 'Đống Đa', NULL, NULL, 4, 0.00, 0, 'ACTIVE', 1, '14:00:00', '12:00:00', NULL, '2026-04-27 00:07:21', NULL),
(24, 3, 2, 'Danang Resort 4', NULL, 'Sơn Trà', NULL, NULL, 5, 0.00, 0, 'ACTIVE', 1, '14:00:00', '12:00:00', NULL, '2026-04-27 00:07:21', NULL);

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `hotel_amenities`
--

CREATE TABLE `hotel_amenities` (
  `id` int(10) UNSIGNED NOT NULL,
  `hotel_id` int(10) UNSIGNED NOT NULL,
  `amenity_name` varchar(100) NOT NULL COMMENT 'Ví dụ: WiFi, Hồ bơi, Gym',
  `amenity_icon` varchar(100) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `hotel_amenities`
--

INSERT INTO `hotel_amenities` (`id`, `hotel_id`, `amenity_name`, `amenity_icon`) VALUES
(1, 1, 'WiFi miễn phí', NULL),
(2, 1, 'Hồ bơi', NULL),
(3, 1, 'Bãi đỗ xe', NULL),
(4, 1, 'Nhà hàng', NULL),
(5, 2, 'WiFi miễn phí', NULL),
(6, 2, 'Hồ bơi vô cực', NULL),
(7, 2, 'Spa', NULL),
(8, 2, 'Gym', NULL),
(9, 2, 'Bar bể bơi', NULL),
(10, 3, 'WiFi miễn phí', NULL),
(11, 3, 'Xe đạp miễn phí', NULL),
(12, 3, 'Bữa sáng', NULL),
(13, 1, 'WiFi miễn phí', NULL),
(14, 2, 'WiFi miễn phí', NULL),
(15, 4, 'WiFi miễn phí', NULL),
(16, 5, 'WiFi miễn phí', NULL),
(17, 6, 'WiFi miễn phí', NULL),
(18, 7, 'WiFi miễn phí', NULL),
(19, 8, 'WiFi miễn phí', NULL),
(20, 9, 'WiFi miễn phí', NULL),
(21, 10, 'WiFi miễn phí', NULL),
(22, 11, 'WiFi miễn phí', NULL),
(23, 12, 'WiFi miễn phí', NULL),
(24, 13, 'WiFi miễn phí', NULL),
(25, 14, 'WiFi miễn phí', NULL),
(26, 15, 'WiFi miễn phí', NULL),
(27, 16, 'WiFi miễn phí', NULL),
(28, 17, 'WiFi miễn phí', NULL),
(29, 18, 'WiFi miễn phí', NULL),
(30, 19, 'WiFi miễn phí', NULL),
(31, 20, 'WiFi miễn phí', NULL),
(32, 21, 'WiFi miễn phí', NULL),
(33, 22, 'WiFi miễn phí', NULL),
(34, 23, 'WiFi miễn phí', NULL),
(35, 24, 'WiFi miễn phí', NULL),
(36, 3, 'WiFi miễn phí', NULL),
(44, 1, 'Hồ bơi', NULL),
(45, 2, 'Hồ bơi', NULL),
(46, 4, 'Hồ bơi', NULL),
(47, 5, 'Hồ bơi', NULL),
(48, 6, 'Hồ bơi', NULL),
(49, 7, 'Hồ bơi', NULL),
(50, 8, 'Hồ bơi', NULL),
(51, 9, 'Hồ bơi', NULL),
(52, 10, 'Hồ bơi', NULL),
(53, 11, 'Hồ bơi', NULL),
(54, 12, 'Hồ bơi', NULL),
(55, 13, 'Hồ bơi', NULL),
(56, 14, 'Hồ bơi', NULL),
(57, 15, 'Hồ bơi', NULL),
(58, 16, 'Hồ bơi', NULL),
(59, 17, 'Hồ bơi', NULL),
(60, 18, 'Hồ bơi', NULL),
(61, 19, 'Hồ bơi', NULL),
(62, 20, 'Hồ bơi', NULL),
(63, 21, 'Hồ bơi', NULL),
(64, 22, 'Hồ bơi', NULL),
(65, 23, 'Hồ bơi', NULL),
(66, 24, 'Hồ bơi', NULL),
(67, 3, 'Hồ bơi', NULL),
(75, 1, 'Bãi đỗ xe', NULL),
(76, 2, 'Bãi đỗ xe', NULL),
(77, 4, 'Bãi đỗ xe', NULL),
(78, 5, 'Bãi đỗ xe', NULL),
(79, 6, 'Bãi đỗ xe', NULL),
(80, 7, 'Bãi đỗ xe', NULL),
(81, 8, 'Bãi đỗ xe', NULL),
(82, 9, 'Bãi đỗ xe', NULL),
(83, 10, 'Bãi đỗ xe', NULL),
(84, 11, 'Bãi đỗ xe', NULL),
(85, 12, 'Bãi đỗ xe', NULL),
(86, 13, 'Bãi đỗ xe', NULL),
(87, 14, 'Bãi đỗ xe', NULL),
(88, 15, 'Bãi đỗ xe', NULL),
(89, 16, 'Bãi đỗ xe', NULL),
(90, 17, 'Bãi đỗ xe', NULL),
(91, 18, 'Bãi đỗ xe', NULL),
(92, 19, 'Bãi đỗ xe', NULL),
(93, 20, 'Bãi đỗ xe', NULL),
(94, 21, 'Bãi đỗ xe', NULL),
(95, 22, 'Bãi đỗ xe', NULL),
(96, 23, 'Bãi đỗ xe', NULL),
(97, 24, 'Bãi đỗ xe', NULL),
(98, 3, 'Bãi đỗ xe', NULL),
(106, 1, 'Nhà hàng', NULL),
(107, 2, 'Nhà hàng', NULL),
(108, 4, 'Nhà hàng', NULL),
(109, 5, 'Nhà hàng', NULL),
(110, 6, 'Nhà hàng', NULL),
(111, 7, 'Nhà hàng', NULL),
(112, 8, 'Nhà hàng', NULL),
(113, 9, 'Nhà hàng', NULL),
(114, 10, 'Nhà hàng', NULL),
(115, 11, 'Nhà hàng', NULL),
(116, 12, 'Nhà hàng', NULL),
(117, 13, 'Nhà hàng', NULL),
(118, 14, 'Nhà hàng', NULL),
(119, 15, 'Nhà hàng', NULL),
(120, 16, 'Nhà hàng', NULL),
(121, 17, 'Nhà hàng', NULL),
(122, 18, 'Nhà hàng', NULL),
(123, 19, 'Nhà hàng', NULL),
(124, 20, 'Nhà hàng', NULL),
(125, 21, 'Nhà hàng', NULL),
(126, 22, 'Nhà hàng', NULL),
(127, 23, 'Nhà hàng', NULL),
(128, 24, 'Nhà hàng', NULL),
(129, 3, 'Nhà hàng', NULL);

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `hotel_images`
--

CREATE TABLE `hotel_images` (
  `id` int(10) UNSIGNED NOT NULL,
  `hotel_id` int(10) UNSIGNED NOT NULL,
  `image_url` varchar(500) NOT NULL,
  `caption` varchar(200) DEFAULT NULL,
  `is_primary` tinyint(1) NOT NULL DEFAULT 0,
  `sort_order` smallint(6) NOT NULL DEFAULT 0,
  `uploaded_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `hotel_images`
--

INSERT INTO `hotel_images` (`id`, `hotel_id`, `image_url`, `caption`, `is_primary`, `sort_order`, `uploaded_at`) VALUES
(1, 7, '/hotel-images/7/95687ffb-b4c0-4e9d-b38f-629f9d03805f.jpg', NULL, 1, 0, '2026-04-27 23:10:39'),
(2, 1, '/hotel-images/1/hotel-image-2.jpg', 'Mặt tiền Hanoi Grand Hotel', 1, 0, '2026-11-29 14:36:40'),
(3, 1, '/hotel-images/1/hotel-image-3.jpg', 'Sảnh lễ tân sang trọng', 0, 1, '2026-11-29 14:36:40'),
(4, 2, '/hotel-images/2/hotel-image-4.jpg', 'Hồ bơi vô cực Da Nang Beach Resort', 1, 0, '2026-11-29 14:36:40'),
(5, 2, '/hotel-images/2/hotel-image-5.jpg', 'Bãi biển riêng buổi hoàng hôn', 0, 1, '2026-11-29 14:36:40'),
(6, 3, '/hotel-images/3/eaa6e694-527d-435c-825d-ce47a832d6f8.jpg', 'Kiến trúc cổ điển Hội An', 1, 0, '2026-11-29 14:36:40'),
(7, 4, '/hotel-images/4/hotel-image-7.jpg', 'Toàn cảnh Khách sạn test1', 1, 0, '2026-11-29 14:36:40'),
(8, 5, '/hotel-images/5/e11627a1-9086-4167-9cd2-5d825f74a6d5.jpg', 'Hanoi Luxury Hotel 1', 1, 0, '2026-11-29 14:36:40'),
(9, 6, '/hotel-images/6/846816ca-cf9a-4733-97df-d0f8c96c89f6.jpg', 'Hanoi Luxury Hotel 2', 1, 0, '2026-11-29 14:36:40'),
(10, 8, '/hotel-images/8/c0adb611-34ec-4489-8d32-666ff4be8350.jpg', 'Danang Sea View 2', 1, 0, '2026-11-29 14:36:40'),
(11, 13, '/hotel-images/13/hotel-image-11.jpg', 'Phu Quoc Resort 1', 1, 0, '2026-11-29 14:36:40'),
(12, 5, '/hotel-images/5/bd4e9e09-8341-4c8d-9e2c-b6f729dc0130.jpg', NULL, 0, 0, '2026-12-02 14:47:58'),
(13, 18, '/hotel-images/18/fa72dbf7-fb7d-42bf-9e44-21a51b988933.jpg', NULL, 1, 0, '2026-12-03 15:27:23'),
(14, 24, '/hotel-images/24/2f023d03-6b8c-4aea-a3b8-00ec1cdde60f.jpg', NULL, 1, 0, '2026-12-03 15:27:23');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `notifications`
--

CREATE TABLE `notifications` (
  `id` int(10) UNSIGNED NOT NULL,
  `user_id` int(10) UNSIGNED NOT NULL,
  `title` varchar(200) NOT NULL,
  `message` text NOT NULL,
  `link_url` varchar(500) DEFAULT NULL,
  `is_read` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Thông báo in-app cho mọi loại người dùng';

--
-- Đang đổ dữ liệu cho bảng `notifications`
--

INSERT INTO `notifications` (`id`, `user_id`, `title`, `message`, `link_url`, `is_read`, `created_at`) VALUES
(1, 8, 'Khách sạn đã được duyệt', 'Khách sạn \"Khách sạn test1\" đã được phê duyệt và hiện trên hệ thống.', '/hotelBooking/owner/hotels', 1, '2026-04-17 23:57:32'),
(2, 7, 'Đặt phòng đã được xác nhận', 'Đơn #4 tại Khách sạn test1 đã được xác nhận.', '/hotelBooking/customer/booking/detail?id=4', 1, '2026-04-18 03:03:58'),
(3, 8, 'Đặt phòng bị từ chối', 'Đơn #5 đã bị từ chối. Lý do: không', '/hotelBooking/customer/booking/detail?id=5', 1, '2026-04-18 03:06:33'),
(4, 8, 'Đặt phòng đã được xác nhận', 'Đơn #6 tại Khách sạn test1 đã được xác nhận.', '/hotelBooking/customer/booking/detail?id=6', 1, '2026-04-18 03:07:36'),
(5, 3, 'Khách sạn bị tạm ngưng', 'Khách sạn \"Hoi An Ancient Boutique\" đã bị tạm ngưng. Liên hệ admin để biết thêm.', NULL, 1, '2026-04-26 18:55:30'),
(6, 7, 'Đặt phòng đã được xác nhận', 'Đơn #8 tại Khách sạn test1 đã được xác nhận.', '/hotelBooking/customer/booking/detail?id=8', 1, '2026-04-26 23:10:44'),
(7, 1, 'Khiếu nại mới từ khách hàng', 'Nguyen Viet Dat gửi khiếu nại: \"Mất Vệ Sinh\"', '/hotelBooking/admin/complaints/detail?id=1', 0, '2026-04-26 23:12:37'),
(8, 9, 'Khiếu nại mới từ khách hàng', 'Nguyen Viet Dat gửi khiếu nại: \"Mất Vệ Sinh\"', '/hotelBooking/admin/complaints/detail?id=1', 0, '2026-04-26 23:12:37'),
(9, 7, 'Đặt phòng đã được xác nhận', 'Đơn #9 tại Khách sạn test1 đã được xác nhận.', '/hotelBooking/customer/booking/detail?id=9', 1, '2026-05-05 09:07:18'),
(10, 3, 'Khách sạn bị tạm ngưng', 'Khách sạn \"Hoi An Ancient Boutique\" đã bị tạm ngưng. Liên hệ admin để biết thêm.', NULL, 1, '2026-05-07 14:46:22'),
(11, 3, 'Khách sạn bị tạm ngưng', 'Khách sạn \"Hoi An Ancient Boutique\" đã bị tạm ngưng. Liên hệ admin để biết thêm.', NULL, 1, '2026-05-07 14:46:33'),
(12, 7, 'Đặt phòng đã được xác nhận', 'Đơn #24 tại Danang Sea View 2 đã được xác nhận.', '/hotelBooking/customer/booking/detail?id=24', 1, '2026-05-07 15:12:09'),
(13, 7, 'Đặt phòng bị từ chối', 'Đơn #25 đã bị từ chối. Lý do: ghét', '/hotelBooking/customer/booking/detail?id=25', 1, '2026-05-07 15:46:43'),
(14, 7, 'Đặt phòng đã được xác nhận', 'Đơn #26 tại Danang Sea View 2 đã được xác nhận.', '/hotelBooking/customer/booking/detail?id=26', 1, '2026-05-07 16:42:46'),
(15, 7, 'Đặt phòng đã được xác nhận', 'Đơn #29 tại Khách sạn test1 đã được xác nhận.', '/hotelBooking/customer/booking/detail?id=29', 1, '2026-05-09 00:47:27'),
(16, 3, 'Khách sạn bị tạm ngưng', 'Khách sạn \"Hoi An Ancient Boutique\" đã bị tạm ngưng. Liên hệ admin để biết thêm.', NULL, 1, '2026-05-09 01:26:15'),
(17, 7, 'Khiếu nại đã được giải quyết', 'Khiếu nại \"Mất Vệ Sinh\" đã được Admin xử lý.', '/hotelBooking/customer/booking/detail?id=8', 1, '2026-05-09 01:32:50'),
(18, 7, 'Check-in được xác nhận', 'Đơn #30 tại Danang Sea View 1 đã được check-in.', '/hotelBooking/customer/booking/detail?id=30', 0, '2026-05-14 13:17:06'),
(19, 7, 'Check-out hoàn tất', 'Cảm ơn bạn đã lưu trú tại Danang Sea View 1. Đơn #30 đã hoàn thành.', '/hotelBooking/customer/booking/detail?id=30', 0, '2026-05-14 13:17:42'),
(20, 7, 'Check-in được xác nhận', 'Đơn #29 tại Khách sạn test1 đã được check-in.', '/hotelBooking/customer/booking/detail?id=29', 0, '2026-05-16 03:01:29'),
(21, 7, 'Check-out hoàn tất', 'Cảm ơn bạn đã lưu trú tại Khách sạn test1. Đơn #29 đã hoàn thành.', '/hotelBooking/customer/booking/detail?id=29', 0, '2026-05-16 03:01:34'),
(22, 7, 'Check-in được xác nhận', 'Đơn #22 tại Danang Sea View 1 đã được check-in.', '/hotelBooking/customer/booking/detail?id=22', 0, '2026-05-19 10:08:04'),
(23, 7, 'Check-out hoàn tất', 'Cảm ơn bạn đã lưu trú tại Danang Sea View 1. Đơn #22 đã hoàn thành.', '/hotelBooking/customer/booking/detail?id=22', 0, '2026-05-19 10:08:10'),
(24, 3, 'Khách sạn đã được kích hoạt lại', 'Khách sạn \"Hoi An Ancient Boutique\" đã được phê duyệt và hiện trên hệ thống.', '/hotelBooking/owner/hotels', 1, '2026-05-19 10:17:41'),
(25, 7, 'Đặt phòng bị từ chối', 'Đơn #33 đã bị từ chối. Lý do: chưa đặt cọc', '/hotelBooking/customer/booking/detail?id=33', 0, '2026-05-19 22:16:46');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `payments`
--

CREATE TABLE `payments` (
  `id` int(10) UNSIGNED NOT NULL,
  `booking_id` int(10) UNSIGNED NOT NULL,
  `amount` decimal(14,2) NOT NULL,
  `method` enum('BANK_TRANSFER','VNPAY','MOMO','CREDIT_CARD','CASH') NOT NULL,
  `status` enum('PENDING','PAID','REFUNDED','PARTIALLY_REFUNDED','FAILED') NOT NULL DEFAULT 'PENDING',
  `transaction_ref` varchar(191) DEFAULT NULL,
  `refund_amount` decimal(14,2) NOT NULL DEFAULT 0.00,
  `refund_note` text DEFAULT NULL,
  `paid_at` datetime DEFAULT NULL,
  `refunded_at` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Thông tin thanh toán của mỗi đơn đặt phòng';

--
-- Đang đổ dữ liệu cho bảng `payments`
--

INSERT INTO `payments` (`id`, `booking_id`, `amount`, `method`, `status`, `transaction_ref`, `refund_amount`, `refund_note`, `paid_at`, `refunded_at`, `created_at`) VALUES
(1, 4, 200000.00, 'BANK_TRANSFER', 'PENDING', NULL, 0.00, NULL, NULL, NULL, '2026-04-18 03:03:14'),
(2, 5, 500000.00, 'BANK_TRANSFER', 'PENDING', NULL, 0.00, NULL, NULL, NULL, '2026-04-18 03:06:15'),
(3, 6, 500000.00, 'BANK_TRANSFER', 'PENDING', NULL, 0.00, NULL, NULL, NULL, '2026-04-18 03:07:26'),
(4, 7, 500000.00, 'BANK_TRANSFER', 'PENDING', NULL, 0.00, NULL, NULL, NULL, '2026-04-26 17:44:42'),
(5, 8, 200000.00, 'BANK_TRANSFER', 'REFUNDED', 'MOCK-4FB706A8', 200000.00, 'Hoàn tiền do hủy booking', '2026-04-26 22:57:00', '2026-05-05 09:12:03', '2026-04-26 22:56:36'),
(6, 9, 500000.00, 'BANK_TRANSFER', 'REFUNDED', 'MOCK-E46DE1E2', 500000.00, 'Hoàn tiền do hủy booking', '2026-05-05 09:08:08', '2026-05-05 09:11:51', '2026-05-05 09:06:40'),
(7, 12, 1000000.00, 'BANK_TRANSFER', 'PENDING', NULL, 0.00, NULL, NULL, NULL, '2026-05-05 09:11:27'),
(8, 17, 1000000.00, 'BANK_TRANSFER', 'FAILED', NULL, 0.00, NULL, NULL, NULL, '2026-05-07 01:05:15'),
(9, 19, 1000000.00, 'BANK_TRANSFER', 'PENDING', NULL, 0.00, NULL, NULL, NULL, '2026-05-07 01:55:16'),
(10, 20, 950000.00, 'BANK_TRANSFER', 'PAID', 'MOCK-94C6E3B8', 0.00, NULL, '2026-05-07 02:07:04', NULL, '2026-05-07 02:06:41'),
(11, 21, 1050000.00, 'BANK_TRANSFER', 'PENDING', NULL, 0.00, NULL, NULL, NULL, '2026-05-07 12:19:40'),
(12, 22, 1050000.00, 'BANK_TRANSFER', 'PAID', 'MOCK-2EB06BC5', 0.00, NULL, '2026-05-07 13:42:25', NULL, '2026-05-07 13:42:06'),
(13, 23, 1050000.00, 'BANK_TRANSFER', 'REFUNDED', 'MOCK-7160FA11', 1050000.00, 'Hoàn tiền do hủy booking', '2026-05-07 14:24:48', '2026-05-19 09:47:13', '2026-05-07 14:24:36'),
(14, 24, 1100000.00, 'BANK_TRANSFER', 'PENDING', NULL, 0.00, NULL, NULL, NULL, '2026-05-07 14:36:26'),
(15, 25, 1760000.00, 'BANK_TRANSFER', 'PENDING', NULL, 0.00, NULL, NULL, NULL, '2026-05-07 15:14:38'),
(16, 26, 1100000.00, 'BANK_TRANSFER', 'PENDING', NULL, 0.00, NULL, NULL, NULL, '2026-05-07 15:55:49'),
(17, 27, 1690000.00, 'BANK_TRANSFER', 'PENDING', NULL, 0.00, NULL, NULL, NULL, '2026-05-07 16:42:10'),
(18, 28, 1050000.00, 'BANK_TRANSFER', 'PENDING', NULL, 0.00, NULL, NULL, NULL, '2026-05-07 16:58:00'),
(19, 29, 600000.00, 'BANK_TRANSFER', 'PAID', 'MOCK-9ABE283D', 0.00, NULL, '2026-05-09 00:46:48', NULL, '2026-05-09 00:46:18'),
(20, 30, 1050000.00, 'CASH', 'PENDING', NULL, 0.00, NULL, NULL, NULL, '2026-05-14 13:15:10'),
(21, 31, 1100000.00, 'CASH', 'PENDING', NULL, 0.00, NULL, NULL, NULL, '2026-05-19 09:43:21'),
(22, 32, 1100000.00, 'BANK_TRANSFER', 'PENDING', NULL, 0.00, NULL, NULL, NULL, '2026-05-19 09:45:59'),
(23, 33, 1100000.00, 'BANK_TRANSFER', 'PENDING', NULL, 0.00, NULL, NULL, NULL, '2026-05-19 13:12:19'),
(24, 34, 1600000.00, 'VNPAY', 'PAID', 'VNPAY-20261129-001', 0.00, NULL, '2026-11-29 14:36:40', NULL, '2026-11-29 14:36:40'),
(25, 35, 4400000.00, 'CREDIT_CARD', 'PAID', 'CC-20261126-882', 0.00, NULL, '2026-11-26 14:36:40', NULL, '2026-11-29 14:36:40'),
(26, 36, 1800000.00, 'MOMO', 'PAID', 'MOMO-20261124-519', 0.00, NULL, '2026-11-24 14:36:40', NULL, '2026-11-29 14:36:40'),
(27, 37, 950000.00, 'VNPAY', 'PENDING', NULL, 0.00, NULL, NULL, NULL, '2026-12-02 14:27:49');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `reviews`
--

CREATE TABLE `reviews` (
  `id` int(10) UNSIGNED NOT NULL,
  `booking_id` int(10) UNSIGNED NOT NULL,
  `customer_id` int(10) UNSIGNED NOT NULL,
  `hotel_id` int(10) UNSIGNED NOT NULL,
  `rating` tinyint(4) NOT NULL,
  `comment` text DEFAULT NULL,
  `owner_reply` text DEFAULT NULL,
  `owner_replied_at` datetime DEFAULT NULL,
  `is_hidden` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` datetime NOT NULL DEFAULT current_timestamp()
) ;

--
-- Đang đổ dữ liệu cho bảng `reviews`
--

INSERT INTO `reviews` (`id`, `booking_id`, `customer_id`, `hotel_id`, `rating`, `comment`, `owner_reply`, `owner_replied_at`, `is_hidden`, `created_at`) VALUES
(1, 30, 7, 7, 5, NULL, NULL, NULL, 0, '2026-05-18 00:09:43'),
(2, 29, 7, 4, 5, 'Phòng sạch đẹp', NULL, NULL, 0, '2026-05-19 09:47:32'),
(3, 35, 5, 2, 5, 'Hồ bơi vô cực cực đẹp, nhân viên nhiệt tình chu đáo, bữa sáng buffet đa dạng.', 'Cảm ơn quý khách đã tin tưởng lựa chọn Da Nang Beach Resort! Rất hân hạnh được đón tiếp quý khách lần tới.', '2026-11-29 14:36:40', 0, '2026-11-29 14:36:40'),
(4, 36, 16, 3, 4, 'Phòng decor đậm chất Hội An, gần phố cổ, đi bộ vài phút là tới.', 'Hoi An Ancient Boutique xin chân thành cảm ơn đánh giá của bạn!', '2026-11-29 14:36:40', 0, '2026-11-29 14:36:40');

--
-- Bẫy `reviews`
--
DELIMITER $$
CREATE TRIGGER `trg_reviews_rating_insert` AFTER INSERT ON `reviews` FOR EACH ROW BEGIN
    UPDATE `hotels`
    SET `avg_rating`   = COALESCE((SELECT ROUND(AVG(`rating`), 2) FROM `reviews` WHERE `hotel_id` = NEW.`hotel_id` AND `is_hidden` = 0), 0.00),
        `review_count` = (SELECT COUNT(*) FROM `reviews` WHERE `hotel_id` = NEW.`hotel_id` AND `is_hidden` = 0)
    WHERE `id` = NEW.`hotel_id`;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_reviews_rating_update` AFTER UPDATE ON `reviews` FOR EACH ROW BEGIN
    UPDATE `hotels`
    SET `avg_rating`   = COALESCE((SELECT ROUND(AVG(`rating`), 2) FROM `reviews` WHERE `hotel_id` = NEW.`hotel_id` AND `is_hidden` = 0), 0.00),
        `review_count` = (SELECT COUNT(*) FROM `reviews` WHERE `hotel_id` = NEW.`hotel_id` AND `is_hidden` = 0)
    WHERE `id` = NEW.`hotel_id`;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `rooms`
--

CREATE TABLE `rooms` (
  `id` int(10) UNSIGNED NOT NULL,
  `hotel_id` int(10) UNSIGNED NOT NULL,
  `room_type_id` int(10) UNSIGNED NOT NULL,
  `room_number` varchar(30) NOT NULL,
  `floor` int(11) DEFAULT 1,
  `status` enum('AVAILABLE','OCCUPIED','MAINTENANCE') DEFAULT 'AVAILABLE',
  `notes` text DEFAULT NULL,
  `created_at` datetime DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `rooms`
--

INSERT INTO `rooms` (`id`, `hotel_id`, `room_type_id`, `room_number`, `floor`, `status`, `notes`, `created_at`) VALUES
(1, 1, 1, '101', 1, 'OCCUPIED', NULL, '2026-05-19 22:59:21'),
(2, 1, 1, '102', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(3, 1, 1, '103', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(4, 1, 1, '104', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(5, 1, 1, '105', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(6, 1, 1, '106', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(7, 1, 1, '107', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(8, 1, 1, '108', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(9, 1, 1, '109', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(10, 1, 1, '110', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(11, 1, 2, '201', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(12, 1, 2, '202', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(13, 1, 2, '203', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(14, 1, 2, '204', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(15, 1, 2, '205', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(16, 1, 2, '206', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(17, 1, 3, '207', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(18, 1, 3, '208', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(19, 1, 10, '209', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(20, 1, 10, '210', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(21, 1, 10, '301', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(22, 1, 10, '302', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(23, 1, 10, '303', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(24, 1, 10, '304', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(25, 1, 10, '305', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(26, 1, 10, '306', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(27, 1, 10, '307', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(28, 1, 10, '308', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(29, 1, 41, '309', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(30, 1, 41, '310', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(31, 1, 41, '401', 4, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(32, 1, 41, '402', 4, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(33, 1, 41, '403', 4, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(34, 1, 41, '404', 4, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(35, 1, 41, '405', 4, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(36, 1, 41, '406', 4, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(37, 1, 72, '407', 4, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(38, 1, 72, '408', 4, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(39, 1, 72, '409', 4, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(40, 1, 72, '410', 4, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(41, 1, 72, '501', 5, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(42, 1, 103, '502', 5, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(43, 1, 103, '503', 5, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(44, 1, 103, '504', 5, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(45, 2, 4, '101', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(46, 2, 4, '102', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(47, 2, 4, '103', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(48, 2, 4, '104', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(49, 2, 4, '105', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(50, 2, 4, '106', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(51, 2, 4, '107', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(52, 2, 4, '108', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(53, 2, 4, '109', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(54, 2, 4, '110', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(55, 2, 4, '201', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(56, 2, 4, '202', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(57, 2, 4, '203', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(58, 2, 4, '204', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(59, 2, 4, '205', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(60, 2, 4, '206', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(61, 2, 4, '207', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(62, 2, 4, '208', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(63, 2, 4, '209', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(64, 2, 4, '210', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(65, 2, 5, '301', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(66, 2, 5, '302', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(67, 2, 5, '303', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(68, 2, 5, '304', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(69, 2, 5, '305', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(70, 2, 11, '306', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(71, 2, 11, '307', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(72, 2, 11, '308', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(73, 2, 11, '309', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(74, 2, 11, '310', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(75, 2, 11, '401', 4, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(76, 2, 11, '402', 4, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(77, 2, 11, '403', 4, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(78, 2, 11, '404', 4, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(79, 2, 11, '405', 4, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(80, 2, 42, '406', 4, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(81, 2, 42, '407', 4, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(82, 2, 42, '408', 4, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(83, 2, 42, '409', 4, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(84, 2, 42, '410', 4, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(85, 2, 42, '501', 5, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(86, 2, 42, '502', 5, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(87, 2, 42, '503', 5, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(88, 2, 73, '504', 5, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(89, 2, 73, '505', 5, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(90, 2, 73, '506', 5, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(91, 2, 73, '507', 5, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(92, 2, 73, '508', 5, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(93, 2, 104, '509', 5, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(94, 2, 104, '510', 5, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(95, 2, 104, '601', 6, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(96, 3, 6, '101', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(97, 3, 6, '102', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(98, 3, 6, '103', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(99, 3, 6, '104', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(100, 3, 6, '105', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(101, 3, 6, '106', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(102, 3, 6, '107', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(103, 3, 6, '108', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(104, 3, 33, '109', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(105, 3, 33, '110', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(106, 3, 33, '201', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(107, 3, 33, '202', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(108, 3, 33, '203', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(109, 3, 33, '204', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(110, 3, 33, '205', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(111, 3, 33, '206', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(112, 3, 33, '207', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(113, 3, 33, '208', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(114, 3, 64, '209', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(115, 3, 64, '210', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(116, 3, 64, '301', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(117, 3, 64, '302', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(118, 3, 64, '303', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(119, 3, 64, '304', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(120, 3, 64, '305', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(121, 3, 64, '306', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(122, 3, 95, '307', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(123, 3, 95, '308', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(124, 3, 95, '309', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(125, 3, 95, '310', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(126, 3, 95, '401', 4, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(127, 3, 126, '402', 4, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(128, 3, 126, '403', 4, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(129, 3, 126, '404', 4, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(130, 4, 7, '101', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(131, 4, 8, '102', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(132, 4, 9, '103', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(133, 4, 12, '104', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(134, 4, 12, '105', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(135, 4, 12, '106', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(136, 4, 12, '107', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(137, 4, 12, '108', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(138, 4, 12, '109', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(139, 4, 12, '110', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(140, 4, 12, '201', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(141, 4, 12, '202', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(142, 4, 12, '203', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(143, 4, 43, '204', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(144, 4, 43, '205', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(145, 4, 43, '206', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(146, 4, 43, '207', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(147, 4, 43, '208', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(148, 4, 43, '209', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(149, 4, 43, '210', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(150, 4, 43, '301', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(151, 4, 74, '302', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(152, 4, 74, '303', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(153, 4, 74, '304', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(154, 4, 74, '305', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(155, 4, 74, '306', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(156, 4, 105, '307', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(157, 4, 105, '308', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(158, 4, 105, '309', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(159, 5, 13, '101', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(160, 5, 13, '102', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(161, 5, 13, '103', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(162, 5, 13, '104', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(163, 5, 13, '105', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(164, 5, 13, '106', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(165, 5, 13, '107', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(166, 5, 13, '108', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(167, 5, 13, '109', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(168, 5, 13, '110', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(169, 5, 44, '201', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(170, 5, 44, '202', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(171, 5, 44, '203', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(172, 5, 44, '204', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(173, 5, 44, '205', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(174, 5, 44, '206', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(175, 5, 44, '207', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(176, 5, 44, '208', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(177, 5, 75, '209', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(178, 5, 75, '210', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(179, 5, 75, '301', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(180, 5, 75, '302', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(181, 5, 75, '303', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(182, 5, 106, '304', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(183, 5, 106, '305', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(184, 5, 106, '306', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(185, 6, 14, '101', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(186, 6, 14, '102', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(187, 6, 14, '103', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(188, 6, 14, '104', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(189, 6, 14, '105', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(190, 6, 14, '106', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(191, 6, 14, '107', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(192, 6, 14, '108', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(193, 6, 14, '109', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(194, 6, 14, '110', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(195, 6, 45, '201', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(196, 6, 45, '202', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(197, 6, 45, '203', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(198, 6, 45, '204', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(199, 6, 45, '205', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(200, 6, 45, '206', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(201, 6, 45, '207', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(202, 6, 45, '208', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(203, 6, 76, '209', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(204, 6, 76, '210', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(205, 6, 76, '301', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(206, 6, 76, '302', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(207, 6, 76, '303', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(208, 6, 107, '304', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(209, 6, 107, '305', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(210, 6, 107, '306', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(211, 7, 15, '101', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(212, 7, 15, '102', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(213, 7, 15, '103', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(214, 7, 15, '104', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(215, 7, 15, '105', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(216, 7, 15, '106', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(217, 7, 15, '107', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(218, 7, 15, '108', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(219, 7, 15, '109', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(220, 7, 15, '110', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(221, 7, 46, '201', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(222, 7, 46, '202', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(223, 7, 46, '203', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(224, 7, 46, '204', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(225, 7, 46, '205', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(226, 7, 46, '206', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(227, 7, 46, '207', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(228, 7, 46, '208', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(229, 7, 77, '209', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(230, 7, 77, '210', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(231, 7, 77, '301', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(232, 7, 77, '302', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(233, 7, 77, '303', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(234, 7, 108, '304', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(235, 7, 108, '305', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(236, 7, 108, '306', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(237, 8, 16, '101', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(238, 8, 16, '102', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(239, 8, 16, '103', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(240, 8, 16, '104', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(241, 8, 16, '105', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(242, 8, 16, '106', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(243, 8, 16, '107', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(244, 8, 16, '108', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(245, 8, 16, '109', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(246, 8, 16, '110', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(247, 8, 47, '201', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(248, 8, 47, '202', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(249, 8, 47, '203', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(250, 8, 47, '204', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(251, 8, 47, '205', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(252, 8, 47, '206', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(253, 8, 47, '207', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(254, 8, 47, '208', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(255, 8, 78, '209', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(256, 8, 78, '210', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(257, 8, 78, '301', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(258, 8, 78, '302', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(259, 8, 78, '303', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(260, 8, 109, '304', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(261, 8, 109, '305', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(262, 8, 109, '306', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(263, 9, 17, '101', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(264, 9, 17, '102', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(265, 9, 17, '103', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(266, 9, 17, '104', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(267, 9, 17, '105', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(268, 9, 17, '106', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(269, 9, 17, '107', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(270, 9, 17, '108', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(271, 9, 17, '109', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(272, 9, 17, '110', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(273, 9, 48, '201', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(274, 9, 48, '202', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(275, 9, 48, '203', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(276, 9, 48, '204', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(277, 9, 48, '205', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(278, 9, 48, '206', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(279, 9, 48, '207', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(280, 9, 48, '208', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(281, 9, 79, '209', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(282, 9, 79, '210', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(283, 9, 79, '301', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(284, 9, 79, '302', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(285, 9, 79, '303', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(286, 9, 110, '304', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(287, 9, 110, '305', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(288, 9, 110, '306', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(289, 10, 18, '101', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(290, 10, 18, '102', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(291, 10, 18, '103', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(292, 10, 18, '104', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(293, 10, 18, '105', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(294, 10, 18, '106', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(295, 10, 18, '107', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(296, 10, 18, '108', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(297, 10, 18, '109', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(298, 10, 18, '110', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(299, 10, 49, '201', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(300, 10, 49, '202', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(301, 10, 49, '203', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(302, 10, 49, '204', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(303, 10, 49, '205', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(304, 10, 49, '206', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(305, 10, 49, '207', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(306, 10, 49, '208', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(307, 10, 80, '209', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(308, 10, 80, '210', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(309, 10, 80, '301', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(310, 10, 80, '302', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(311, 10, 80, '303', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(312, 10, 111, '304', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(313, 10, 111, '305', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(314, 10, 111, '306', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(315, 11, 19, '101', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(316, 11, 19, '102', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(317, 11, 19, '103', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(318, 11, 19, '104', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(319, 11, 19, '105', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(320, 11, 19, '106', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(321, 11, 19, '107', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(322, 11, 19, '108', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(323, 11, 19, '109', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(324, 11, 19, '110', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(325, 11, 50, '201', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(326, 11, 50, '202', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(327, 11, 50, '203', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(328, 11, 50, '204', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(329, 11, 50, '205', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(330, 11, 50, '206', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(331, 11, 50, '207', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(332, 11, 50, '208', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(333, 11, 81, '209', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(334, 11, 81, '210', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(335, 11, 81, '301', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(336, 11, 81, '302', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(337, 11, 81, '303', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(338, 11, 112, '304', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(339, 11, 112, '305', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(340, 11, 112, '306', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(341, 12, 20, '101', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(342, 12, 20, '102', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(343, 12, 20, '103', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(344, 12, 20, '104', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(345, 12, 20, '105', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(346, 12, 20, '106', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(347, 12, 20, '107', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(348, 12, 20, '108', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(349, 12, 20, '109', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(350, 12, 20, '110', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(351, 12, 51, '201', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(352, 12, 51, '202', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(353, 12, 51, '203', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(354, 12, 51, '204', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(355, 12, 51, '205', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(356, 12, 51, '206', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(357, 12, 51, '207', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(358, 12, 51, '208', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(359, 12, 82, '209', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(360, 12, 82, '210', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(361, 12, 82, '301', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(362, 12, 82, '302', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(363, 12, 82, '303', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(364, 12, 113, '304', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(365, 12, 113, '305', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(366, 12, 113, '306', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(367, 13, 21, '101', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(368, 13, 21, '102', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(369, 13, 21, '103', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(370, 13, 21, '104', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(371, 13, 21, '105', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(372, 13, 21, '106', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(373, 13, 21, '107', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(374, 13, 21, '108', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(375, 13, 21, '109', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(376, 13, 21, '110', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(377, 13, 52, '201', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(378, 13, 52, '202', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(379, 13, 52, '203', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(380, 13, 52, '204', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(381, 13, 52, '205', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(382, 13, 52, '206', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(383, 13, 52, '207', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(384, 13, 52, '208', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(385, 13, 83, '209', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(386, 13, 83, '210', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(387, 13, 83, '301', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(388, 13, 83, '302', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(389, 13, 83, '303', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(390, 13, 114, '304', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(391, 13, 114, '305', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(392, 13, 114, '306', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(393, 14, 22, '101', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(394, 14, 22, '102', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(395, 14, 22, '103', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(396, 14, 22, '104', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(397, 14, 22, '105', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(398, 14, 22, '106', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(399, 14, 22, '107', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(400, 14, 22, '108', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(401, 14, 22, '109', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(402, 14, 22, '110', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(403, 14, 53, '201', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(404, 14, 53, '202', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(405, 14, 53, '203', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(406, 14, 53, '204', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(407, 14, 53, '205', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(408, 14, 53, '206', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(409, 14, 53, '207', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(410, 14, 53, '208', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(411, 14, 84, '209', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(412, 14, 84, '210', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(413, 14, 84, '301', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(414, 14, 84, '302', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(415, 14, 84, '303', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(416, 14, 115, '304', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(417, 14, 115, '305', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(418, 14, 115, '306', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(419, 15, 23, '101', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(420, 15, 23, '102', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(421, 15, 23, '103', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(422, 15, 23, '104', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(423, 15, 23, '105', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(424, 15, 23, '106', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(425, 15, 23, '107', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(426, 15, 23, '108', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(427, 15, 23, '109', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(428, 15, 23, '110', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(429, 15, 54, '201', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(430, 15, 54, '202', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(431, 15, 54, '203', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(432, 15, 54, '204', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(433, 15, 54, '205', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(434, 15, 54, '206', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(435, 15, 54, '207', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(436, 15, 54, '208', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(437, 15, 85, '209', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(438, 15, 85, '210', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(439, 15, 85, '301', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(440, 15, 85, '302', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(441, 15, 85, '303', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(442, 15, 116, '304', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(443, 15, 116, '305', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(444, 15, 116, '306', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(445, 16, 24, '101', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(446, 16, 24, '102', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(447, 16, 24, '103', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(448, 16, 24, '104', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(449, 16, 24, '105', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(450, 16, 24, '106', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(451, 16, 24, '107', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(452, 16, 24, '108', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(453, 16, 24, '109', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(454, 16, 24, '110', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(455, 16, 55, '201', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(456, 16, 55, '202', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(457, 16, 55, '203', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(458, 16, 55, '204', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(459, 16, 55, '205', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(460, 16, 55, '206', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(461, 16, 55, '207', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(462, 16, 55, '208', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(463, 16, 86, '209', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(464, 16, 86, '210', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(465, 16, 86, '301', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(466, 16, 86, '302', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(467, 16, 86, '303', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(468, 16, 117, '304', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(469, 16, 117, '305', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(470, 16, 117, '306', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(471, 17, 25, '101', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(472, 17, 25, '102', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(473, 17, 25, '103', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(474, 17, 25, '104', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(475, 17, 25, '105', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(476, 17, 25, '106', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(477, 17, 25, '107', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(478, 17, 25, '108', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(479, 17, 25, '109', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(480, 17, 25, '110', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(481, 17, 56, '201', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(482, 17, 56, '202', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(483, 17, 56, '203', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(484, 17, 56, '204', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(485, 17, 56, '205', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(486, 17, 56, '206', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(487, 17, 56, '207', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(488, 17, 56, '208', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(489, 17, 87, '209', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(490, 17, 87, '210', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(491, 17, 87, '301', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(492, 17, 87, '302', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(493, 17, 87, '303', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(494, 17, 118, '304', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(495, 17, 118, '305', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(496, 17, 118, '306', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(497, 18, 26, '101', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(498, 18, 26, '102', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(499, 18, 26, '103', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(500, 18, 26, '104', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(501, 18, 26, '105', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(502, 18, 26, '106', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(503, 18, 26, '107', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(504, 18, 26, '108', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(505, 18, 26, '109', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(506, 18, 26, '110', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(507, 18, 57, '201', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(508, 18, 57, '202', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(509, 18, 57, '203', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(510, 18, 57, '204', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(511, 18, 57, '205', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:21'),
(512, 18, 57, '206', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(513, 18, 57, '207', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(514, 18, 57, '208', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(515, 18, 88, '209', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(516, 18, 88, '210', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(517, 18, 88, '301', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(518, 18, 88, '302', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(519, 18, 88, '303', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(520, 18, 119, '304', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(521, 18, 119, '305', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(522, 18, 119, '306', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(523, 19, 27, '101', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(524, 19, 27, '102', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(525, 19, 27, '103', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(526, 19, 27, '104', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(527, 19, 27, '105', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(528, 19, 27, '106', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(529, 19, 27, '107', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(530, 19, 27, '108', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(531, 19, 27, '109', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(532, 19, 27, '110', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(533, 19, 58, '201', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(534, 19, 58, '202', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(535, 19, 58, '203', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(536, 19, 58, '204', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(537, 19, 58, '205', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(538, 19, 58, '206', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(539, 19, 58, '207', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(540, 19, 58, '208', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(541, 19, 89, '209', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(542, 19, 89, '210', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(543, 19, 89, '301', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(544, 19, 89, '302', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(545, 19, 89, '303', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(546, 19, 120, '304', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(547, 19, 120, '305', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(548, 19, 120, '306', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(549, 20, 28, '101', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(550, 20, 28, '102', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(551, 20, 28, '103', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(552, 20, 28, '104', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(553, 20, 28, '105', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(554, 20, 28, '106', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(555, 20, 28, '107', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(556, 20, 28, '108', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(557, 20, 28, '109', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(558, 20, 28, '110', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(559, 20, 59, '201', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(560, 20, 59, '202', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(561, 20, 59, '203', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(562, 20, 59, '204', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(563, 20, 59, '205', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(564, 20, 59, '206', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(565, 20, 59, '207', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(566, 20, 59, '208', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(567, 20, 90, '209', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(568, 20, 90, '210', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(569, 20, 90, '301', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(570, 20, 90, '302', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(571, 20, 90, '303', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(572, 20, 121, '304', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(573, 20, 121, '305', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(574, 20, 121, '306', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(575, 21, 29, '101', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(576, 21, 29, '102', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(577, 21, 29, '103', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(578, 21, 29, '104', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(579, 21, 29, '105', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(580, 21, 29, '106', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(581, 21, 29, '107', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(582, 21, 29, '108', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(583, 21, 29, '109', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(584, 21, 29, '110', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(585, 21, 60, '201', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(586, 21, 60, '202', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(587, 21, 60, '203', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(588, 21, 60, '204', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(589, 21, 60, '205', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(590, 21, 60, '206', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(591, 21, 60, '207', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(592, 21, 60, '208', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(593, 21, 91, '209', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(594, 21, 91, '210', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(595, 21, 91, '301', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(596, 21, 91, '302', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(597, 21, 91, '303', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(598, 21, 122, '304', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(599, 21, 122, '305', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(600, 21, 122, '306', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(601, 22, 30, '101', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(602, 22, 30, '102', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(603, 22, 30, '103', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(604, 22, 30, '104', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(605, 22, 30, '105', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(606, 22, 30, '106', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(607, 22, 30, '107', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(608, 22, 30, '108', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(609, 22, 30, '109', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(610, 22, 30, '110', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(611, 22, 61, '201', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(612, 22, 61, '202', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(613, 22, 61, '203', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(614, 22, 61, '204', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(615, 22, 61, '205', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(616, 22, 61, '206', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(617, 22, 61, '207', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(618, 22, 61, '208', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(619, 22, 92, '209', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(620, 22, 92, '210', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(621, 22, 92, '301', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(622, 22, 92, '302', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(623, 22, 92, '303', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(624, 22, 123, '304', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(625, 22, 123, '305', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(626, 22, 123, '306', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(627, 23, 31, '101', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(628, 23, 31, '102', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(629, 23, 31, '103', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(630, 23, 31, '104', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(631, 23, 31, '105', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(632, 23, 31, '106', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(633, 23, 31, '107', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(634, 23, 31, '108', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(635, 23, 31, '109', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(636, 23, 31, '110', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(637, 23, 62, '201', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(638, 23, 62, '202', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(639, 23, 62, '203', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(640, 23, 62, '204', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(641, 23, 62, '205', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(642, 23, 62, '206', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(643, 23, 62, '207', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(644, 23, 62, '208', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(645, 23, 93, '209', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(646, 23, 93, '210', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(647, 23, 93, '301', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(648, 23, 93, '302', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(649, 23, 93, '303', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(650, 23, 124, '304', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(651, 23, 124, '305', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(652, 23, 124, '306', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(653, 24, 32, '101', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(654, 24, 32, '102', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(655, 24, 32, '103', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(656, 24, 32, '104', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(657, 24, 32, '105', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(658, 24, 32, '106', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(659, 24, 32, '107', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(660, 24, 32, '108', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(661, 24, 32, '109', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(662, 24, 32, '110', 1, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(663, 24, 63, '201', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(664, 24, 63, '202', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(665, 24, 63, '203', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(666, 24, 63, '204', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(667, 24, 63, '205', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(668, 24, 63, '206', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(669, 24, 63, '207', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(670, 24, 63, '208', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(671, 24, 94, '209', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(672, 24, 94, '210', 2, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(673, 24, 94, '301', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(674, 24, 94, '302', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(675, 24, 94, '303', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(676, 24, 125, '304', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(677, 24, 125, '305', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:22'),
(678, 24, 125, '306', 3, 'AVAILABLE', NULL, '2026-05-19 22:59:22');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `room_prices`
--

CREATE TABLE `room_prices` (
  `id` int(10) UNSIGNED NOT NULL,
  `room_type_id` int(10) UNSIGNED NOT NULL,
  `date_from` date NOT NULL,
  `date_to` date NOT NULL,
  `price` decimal(12,2) NOT NULL,
  `note` varchar(200) DEFAULT NULL
) ;

--
-- Đang đổ dữ liệu cho bảng `room_prices`
--

INSERT INTO `room_prices` (`id`, `room_type_id`, `date_from`, `date_to`, `price`, `note`) VALUES
(1, 1, '2026-01-27', '2026-02-05', 1200000.00, 'Tết Nguyên Đán 2026'),
(2, 2, '2026-01-27', '2026-02-05', 1800000.00, 'Tết Nguyên Đán 2026'),
(3, 4, '2026-04-28', '2026-05-04', 2800000.00, 'Nghỉ lễ 30/4 – 1/5'),
(4, 9, '2026-06-01', '2026-08-31', 260000.00, 'Mùa hè'),
(5, 7, '2026-06-01', '2026-08-31', 650000.00, 'Mùa hè'),
(6, 8, '2026-06-01', '2026-08-31', 780000.00, 'Mùa hè'),
(7, 10, '2026-06-01', '2026-08-31', 975000.00, 'Mùa hè'),
(8, 1, '2026-06-01', '2026-08-31', 1040000.00, 'Mùa hè'),
(9, 11, '2026-06-01', '2026-08-31', 1040000.00, 'Mùa hè'),
(10, 33, '2026-06-01', '2026-08-31', 1105000.00, 'Mùa hè'),
(11, 6, '2026-06-01', '2026-08-31', 1170000.00, 'Mùa hè'),
(12, 12, '2026-06-01', '2026-08-31', 1170000.00, 'Mùa hè'),
(13, 13, '2026-06-01', '2026-08-31', 1235000.00, 'Mùa hè'),
(14, 14, '2026-06-01', '2026-08-31', 1300000.00, 'Mùa hè'),
(15, 15, '2026-06-01', '2026-08-31', 1365000.00, 'Mùa hè'),
(16, 16, '2026-06-01', '2026-08-31', 1430000.00, 'Mùa hè'),
(17, 17, '2026-06-01', '2026-08-31', 1495000.00, 'Mùa hè'),
(18, 2, '2026-06-01', '2026-08-31', 1560000.00, 'Mùa hè'),
(19, 18, '2026-06-01', '2026-08-31', 1560000.00, 'Mùa hè'),
(20, 19, '2026-06-01', '2026-08-31', 1625000.00, 'Mùa hè'),
(21, 41, '2026-06-01', '2026-08-31', 1651000.00, 'Mùa hè'),
(22, 20, '2026-06-01', '2026-08-31', 1690000.00, 'Mùa hè'),
(23, 42, '2026-06-01', '2026-08-31', 1742000.00, 'Mùa hè'),
(24, 21, '2026-06-01', '2026-08-31', 1755000.00, 'Mùa hè'),
(25, 22, '2026-06-01', '2026-08-31', 1820000.00, 'Mùa hè'),
(26, 64, '2026-06-01', '2026-08-31', 1833000.00, 'Mùa hè'),
(27, 23, '2026-06-01', '2026-08-31', 1885000.00, 'Mùa hè'),
(28, 43, '2026-06-01', '2026-08-31', 1924000.00, 'Mùa hè'),
(29, 24, '2026-06-01', '2026-08-31', 1950000.00, 'Mùa hè'),
(30, 25, '2026-06-01', '2026-08-31', 2015000.00, 'Mùa hè'),
(31, 44, '2026-06-01', '2026-08-31', 2015000.00, 'Mùa hè'),
(32, 26, '2026-06-01', '2026-08-31', 2080000.00, 'Mùa hè'),
(33, 45, '2026-06-01', '2026-08-31', 2106000.00, 'Mùa hè'),
(34, 27, '2026-06-01', '2026-08-31', 2145000.00, 'Mùa hè'),
(35, 46, '2026-06-01', '2026-08-31', 2197000.00, 'Mùa hè'),
(36, 28, '2026-06-01', '2026-08-31', 2210000.00, 'Mùa hè'),
(37, 29, '2026-06-01', '2026-08-31', 2275000.00, 'Mùa hè'),
(38, 47, '2026-06-01', '2026-08-31', 2288000.00, 'Mùa hè'),
(39, 30, '2026-06-01', '2026-08-31', 2340000.00, 'Mùa hè'),
(40, 48, '2026-06-01', '2026-08-31', 2379000.00, 'Mùa hè'),
(41, 31, '2026-06-01', '2026-08-31', 2405000.00, 'Mùa hè'),
(42, 32, '2026-06-01', '2026-08-31', 2470000.00, 'Mùa hè'),
(43, 49, '2026-06-01', '2026-08-31', 2470000.00, 'Mùa hè'),
(44, 50, '2026-06-01', '2026-08-31', 2561000.00, 'Mùa hè'),
(45, 51, '2026-06-01', '2026-08-31', 2652000.00, 'Mùa hè'),
(46, 52, '2026-06-01', '2026-08-31', 2743000.00, 'Mùa hè'),
(47, 53, '2026-06-01', '2026-08-31', 2834000.00, 'Mùa hè'),
(48, 4, '2026-06-01', '2026-08-31', 2860000.00, 'Mùa hè'),
(49, 54, '2026-06-01', '2026-08-31', 2925000.00, 'Mùa hè'),
(50, 55, '2026-06-01', '2026-08-31', 3016000.00, 'Mùa hè'),
(51, 56, '2026-06-01', '2026-08-31', 3107000.00, 'Mùa hè'),
(52, 57, '2026-06-01', '2026-08-31', 3198000.00, 'Mùa hè'),
(53, 3, '2026-06-01', '2026-08-31', 3250000.00, 'Mùa hè'),
(54, 58, '2026-06-01', '2026-08-31', 3289000.00, 'Mùa hè'),
(55, 59, '2026-06-01', '2026-08-31', 3380000.00, 'Mùa hè'),
(56, 72, '2026-06-01', '2026-08-31', 3380000.00, 'Mùa hè'),
(57, 60, '2026-06-01', '2026-08-31', 3471000.00, 'Mùa hè'),
(58, 73, '2026-06-01', '2026-08-31', 3510000.00, 'Mùa hè'),
(59, 61, '2026-06-01', '2026-08-31', 3562000.00, 'Mùa hè'),
(60, 95, '2026-06-01', '2026-08-31', 3640000.00, 'Mùa hè'),
(61, 62, '2026-06-01', '2026-08-31', 3653000.00, 'Mùa hè'),
(62, 63, '2026-06-01', '2026-08-31', 3744000.00, 'Mùa hè'),
(63, 74, '2026-06-01', '2026-08-31', 3770000.00, 'Mùa hè'),
(64, 75, '2026-06-01', '2026-08-31', 3900000.00, 'Mùa hè'),
(65, 76, '2026-06-01', '2026-08-31', 4030000.00, 'Mùa hè'),
(66, 103, '2026-06-01', '2026-08-31', 4056000.00, 'Mùa hè'),
(67, 77, '2026-06-01', '2026-08-31', 4160000.00, 'Mùa hè'),
(68, 104, '2026-06-01', '2026-08-31', 4212000.00, 'Mùa hè'),
(69, 78, '2026-06-01', '2026-08-31', 4290000.00, 'Mùa hè'),
(70, 126, '2026-06-01', '2026-08-31', 4368000.00, 'Mùa hè'),
(71, 79, '2026-06-01', '2026-08-31', 4420000.00, 'Mùa hè'),
(72, 105, '2026-06-01', '2026-08-31', 4524000.00, 'Mùa hè'),
(73, 80, '2026-06-01', '2026-08-31', 4550000.00, 'Mùa hè'),
(74, 81, '2026-06-01', '2026-08-31', 4680000.00, 'Mùa hè'),
(75, 106, '2026-06-01', '2026-08-31', 4680000.00, 'Mùa hè'),
(76, 82, '2026-06-01', '2026-08-31', 4810000.00, 'Mùa hè'),
(77, 107, '2026-06-01', '2026-08-31', 4836000.00, 'Mùa hè'),
(78, 83, '2026-06-01', '2026-08-31', 4940000.00, 'Mùa hè'),
(79, 108, '2026-06-01', '2026-08-31', 4992000.00, 'Mùa hè'),
(80, 84, '2026-06-01', '2026-08-31', 5070000.00, 'Mùa hè'),
(81, 109, '2026-06-01', '2026-08-31', 5148000.00, 'Mùa hè'),
(82, 85, '2026-06-01', '2026-08-31', 5200000.00, 'Mùa hè'),
(83, 110, '2026-06-01', '2026-08-31', 5304000.00, 'Mùa hè'),
(84, 86, '2026-06-01', '2026-08-31', 5330000.00, 'Mùa hè'),
(85, 87, '2026-06-01', '2026-08-31', 5460000.00, 'Mùa hè'),
(86, 111, '2026-06-01', '2026-08-31', 5460000.00, 'Mùa hè'),
(87, 88, '2026-06-01', '2026-08-31', 5590000.00, 'Mùa hè'),
(88, 112, '2026-06-01', '2026-08-31', 5616000.00, 'Mùa hè'),
(89, 89, '2026-06-01', '2026-08-31', 5720000.00, 'Mùa hè'),
(90, 113, '2026-06-01', '2026-08-31', 5772000.00, 'Mùa hè'),
(91, 90, '2026-06-01', '2026-08-31', 5850000.00, 'Mùa hè'),
(92, 114, '2026-06-01', '2026-08-31', 5928000.00, 'Mùa hè'),
(93, 91, '2026-06-01', '2026-08-31', 5980000.00, 'Mùa hè'),
(94, 115, '2026-06-01', '2026-08-31', 6084000.00, 'Mùa hè'),
(95, 92, '2026-06-01', '2026-08-31', 6110000.00, 'Mùa hè'),
(96, 93, '2026-06-01', '2026-08-31', 6240000.00, 'Mùa hè'),
(97, 116, '2026-06-01', '2026-08-31', 6240000.00, 'Mùa hè'),
(98, 94, '2026-06-01', '2026-08-31', 6370000.00, 'Mùa hè'),
(99, 117, '2026-06-01', '2026-08-31', 6396000.00, 'Mùa hè'),
(100, 5, '2026-06-01', '2026-08-31', 6500000.00, 'Mùa hè'),
(101, 118, '2026-06-01', '2026-08-31', 6552000.00, 'Mùa hè'),
(102, 119, '2026-06-01', '2026-08-31', 6708000.00, 'Mùa hè'),
(103, 120, '2026-06-01', '2026-08-31', 6864000.00, 'Mùa hè'),
(104, 121, '2026-06-01', '2026-08-31', 7020000.00, 'Mùa hè'),
(105, 122, '2026-06-01', '2026-08-31', 7176000.00, 'Mùa hè'),
(106, 123, '2026-06-01', '2026-08-31', 7332000.00, 'Mùa hè'),
(107, 124, '2026-06-01', '2026-08-31', 7488000.00, 'Mùa hè'),
(108, 125, '2026-06-01', '2026-08-31', 7644000.00, 'Mùa hè'),
(131, 9, '2026-12-20', '2027-01-05', 300000.00, 'Lễ cuối năm'),
(132, 7, '2026-12-20', '2027-01-05', 750000.00, 'Lễ cuối năm'),
(133, 8, '2026-12-20', '2027-01-05', 900000.00, 'Lễ cuối năm'),
(134, 10, '2026-12-20', '2027-01-05', 1125000.00, 'Lễ cuối năm'),
(135, 1, '2026-12-20', '2027-01-05', 1200000.00, 'Lễ cuối năm'),
(136, 11, '2026-12-20', '2027-01-05', 1200000.00, 'Lễ cuối năm'),
(137, 33, '2026-12-20', '2027-01-05', 1275000.00, 'Lễ cuối năm'),
(138, 6, '2026-12-20', '2027-01-05', 1350000.00, 'Lễ cuối năm'),
(139, 12, '2026-12-20', '2027-01-05', 1350000.00, 'Lễ cuối năm'),
(140, 13, '2026-12-20', '2027-01-05', 1425000.00, 'Lễ cuối năm'),
(141, 14, '2026-12-20', '2027-01-05', 1500000.00, 'Lễ cuối năm'),
(142, 15, '2026-12-20', '2027-01-05', 1575000.00, 'Lễ cuối năm'),
(143, 16, '2026-12-20', '2027-01-05', 1650000.00, 'Lễ cuối năm'),
(144, 17, '2026-12-20', '2027-01-05', 1725000.00, 'Lễ cuối năm'),
(145, 2, '2026-12-20', '2027-01-05', 1800000.00, 'Lễ cuối năm'),
(146, 18, '2026-12-20', '2027-01-05', 1800000.00, 'Lễ cuối năm'),
(147, 19, '2026-12-20', '2027-01-05', 1875000.00, 'Lễ cuối năm'),
(148, 41, '2026-12-20', '2027-01-05', 1905000.00, 'Lễ cuối năm'),
(149, 20, '2026-12-20', '2027-01-05', 1950000.00, 'Lễ cuối năm'),
(150, 42, '2026-12-20', '2027-01-05', 2010000.00, 'Lễ cuối năm'),
(151, 21, '2026-12-20', '2027-01-05', 2025000.00, 'Lễ cuối năm'),
(152, 22, '2026-12-20', '2027-01-05', 2100000.00, 'Lễ cuối năm'),
(153, 64, '2026-12-20', '2027-01-05', 2115000.00, 'Lễ cuối năm'),
(154, 23, '2026-12-20', '2027-01-05', 2175000.00, 'Lễ cuối năm'),
(155, 43, '2026-12-20', '2027-01-05', 2220000.00, 'Lễ cuối năm'),
(156, 24, '2026-12-20', '2027-01-05', 2250000.00, 'Lễ cuối năm'),
(157, 25, '2026-12-20', '2027-01-05', 2325000.00, 'Lễ cuối năm'),
(158, 44, '2026-12-20', '2027-01-05', 2325000.00, 'Lễ cuối năm'),
(159, 26, '2026-12-20', '2027-01-05', 2400000.00, 'Lễ cuối năm'),
(160, 45, '2026-12-20', '2027-01-05', 2430000.00, 'Lễ cuối năm'),
(161, 27, '2026-12-20', '2027-01-05', 2475000.00, 'Lễ cuối năm'),
(162, 46, '2026-12-20', '2027-01-05', 2535000.00, 'Lễ cuối năm'),
(163, 28, '2026-12-20', '2027-01-05', 2550000.00, 'Lễ cuối năm'),
(164, 29, '2026-12-20', '2027-01-05', 2625000.00, 'Lễ cuối năm'),
(165, 47, '2026-12-20', '2027-01-05', 2640000.00, 'Lễ cuối năm'),
(166, 30, '2026-12-20', '2027-01-05', 2700000.00, 'Lễ cuối năm'),
(167, 48, '2026-12-20', '2027-01-05', 2745000.00, 'Lễ cuối năm'),
(168, 31, '2026-12-20', '2027-01-05', 2775000.00, 'Lễ cuối năm'),
(169, 32, '2026-12-20', '2027-01-05', 2850000.00, 'Lễ cuối năm'),
(170, 49, '2026-12-20', '2027-01-05', 2850000.00, 'Lễ cuối năm'),
(171, 50, '2026-12-20', '2027-01-05', 2955000.00, 'Lễ cuối năm'),
(172, 51, '2026-12-20', '2027-01-05', 3060000.00, 'Lễ cuối năm'),
(173, 52, '2026-12-20', '2027-01-05', 3165000.00, 'Lễ cuối năm'),
(174, 53, '2026-12-20', '2027-01-05', 3270000.00, 'Lễ cuối năm'),
(175, 4, '2026-12-20', '2027-01-05', 3300000.00, 'Lễ cuối năm'),
(176, 54, '2026-12-20', '2027-01-05', 3375000.00, 'Lễ cuối năm'),
(177, 55, '2026-12-20', '2027-01-05', 3480000.00, 'Lễ cuối năm'),
(178, 56, '2026-12-20', '2027-01-05', 3585000.00, 'Lễ cuối năm'),
(179, 57, '2026-12-20', '2027-01-05', 3690000.00, 'Lễ cuối năm'),
(180, 3, '2026-12-20', '2027-01-05', 3750000.00, 'Lễ cuối năm'),
(181, 58, '2026-12-20', '2027-01-05', 3795000.00, 'Lễ cuối năm'),
(182, 59, '2026-12-20', '2027-01-05', 3900000.00, 'Lễ cuối năm'),
(183, 72, '2026-12-20', '2027-01-05', 3900000.00, 'Lễ cuối năm'),
(184, 60, '2026-12-20', '2027-01-05', 4005000.00, 'Lễ cuối năm'),
(185, 73, '2026-12-20', '2027-01-05', 4050000.00, 'Lễ cuối năm'),
(186, 61, '2026-12-20', '2027-01-05', 4110000.00, 'Lễ cuối năm'),
(187, 95, '2026-12-20', '2027-01-05', 4200000.00, 'Lễ cuối năm'),
(188, 62, '2026-12-20', '2027-01-05', 4215000.00, 'Lễ cuối năm'),
(189, 63, '2026-12-20', '2027-01-05', 4320000.00, 'Lễ cuối năm'),
(190, 74, '2026-12-20', '2027-01-05', 4350000.00, 'Lễ cuối năm'),
(191, 75, '2026-12-20', '2027-01-05', 4500000.00, 'Lễ cuối năm'),
(192, 76, '2026-12-20', '2027-01-05', 4650000.00, 'Lễ cuối năm'),
(193, 103, '2026-12-20', '2027-01-05', 4680000.00, 'Lễ cuối năm'),
(194, 77, '2026-12-20', '2027-01-05', 4800000.00, 'Lễ cuối năm'),
(195, 104, '2026-12-20', '2027-01-05', 4860000.00, 'Lễ cuối năm'),
(196, 78, '2026-12-20', '2027-01-05', 4950000.00, 'Lễ cuối năm'),
(197, 126, '2026-12-20', '2027-01-05', 5040000.00, 'Lễ cuối năm'),
(198, 79, '2026-12-20', '2027-01-05', 5100000.00, 'Lễ cuối năm'),
(199, 105, '2026-12-20', '2027-01-05', 5220000.00, 'Lễ cuối năm'),
(200, 80, '2026-12-20', '2027-01-05', 5250000.00, 'Lễ cuối năm'),
(201, 81, '2026-12-20', '2027-01-05', 5400000.00, 'Lễ cuối năm'),
(202, 106, '2026-12-20', '2027-01-05', 5400000.00, 'Lễ cuối năm'),
(203, 82, '2026-12-20', '2027-01-05', 5550000.00, 'Lễ cuối năm'),
(204, 107, '2026-12-20', '2027-01-05', 5580000.00, 'Lễ cuối năm'),
(205, 83, '2026-12-20', '2027-01-05', 5700000.00, 'Lễ cuối năm'),
(206, 108, '2026-12-20', '2027-01-05', 5760000.00, 'Lễ cuối năm'),
(207, 84, '2026-12-20', '2027-01-05', 5850000.00, 'Lễ cuối năm'),
(208, 109, '2026-12-20', '2027-01-05', 5940000.00, 'Lễ cuối năm'),
(209, 85, '2026-12-20', '2027-01-05', 6000000.00, 'Lễ cuối năm'),
(210, 110, '2026-12-20', '2027-01-05', 6120000.00, 'Lễ cuối năm'),
(211, 86, '2026-12-20', '2027-01-05', 6150000.00, 'Lễ cuối năm'),
(212, 87, '2026-12-20', '2027-01-05', 6300000.00, 'Lễ cuối năm'),
(213, 111, '2026-12-20', '2027-01-05', 6300000.00, 'Lễ cuối năm'),
(214, 88, '2026-12-20', '2027-01-05', 6450000.00, 'Lễ cuối năm'),
(215, 112, '2026-12-20', '2027-01-05', 6480000.00, 'Lễ cuối năm'),
(216, 89, '2026-12-20', '2027-01-05', 6600000.00, 'Lễ cuối năm'),
(217, 113, '2026-12-20', '2027-01-05', 6660000.00, 'Lễ cuối năm'),
(218, 90, '2026-12-20', '2027-01-05', 6750000.00, 'Lễ cuối năm'),
(219, 114, '2026-12-20', '2027-01-05', 6840000.00, 'Lễ cuối năm'),
(220, 91, '2026-12-20', '2027-01-05', 6900000.00, 'Lễ cuối năm'),
(221, 115, '2026-12-20', '2027-01-05', 7020000.00, 'Lễ cuối năm'),
(222, 92, '2026-12-20', '2027-01-05', 7050000.00, 'Lễ cuối năm'),
(223, 93, '2026-12-20', '2027-01-05', 7200000.00, 'Lễ cuối năm'),
(224, 116, '2026-12-20', '2027-01-05', 7200000.00, 'Lễ cuối năm'),
(225, 94, '2026-12-20', '2027-01-05', 7350000.00, 'Lễ cuối năm'),
(226, 117, '2026-12-20', '2027-01-05', 7380000.00, 'Lễ cuối năm'),
(227, 5, '2026-12-20', '2027-01-05', 7500000.00, 'Lễ cuối năm'),
(228, 118, '2026-12-20', '2027-01-05', 7560000.00, 'Lễ cuối năm'),
(229, 119, '2026-12-20', '2027-01-05', 7740000.00, 'Lễ cuối năm'),
(230, 120, '2026-12-20', '2027-01-05', 7920000.00, 'Lễ cuối năm'),
(231, 121, '2026-12-20', '2027-01-05', 8100000.00, 'Lễ cuối năm'),
(232, 122, '2026-12-20', '2027-01-05', 8280000.00, 'Lễ cuối năm'),
(233, 123, '2026-12-20', '2027-01-05', 8460000.00, 'Lễ cuối năm'),
(234, 124, '2026-12-20', '2027-01-05', 8640000.00, 'Lễ cuối năm'),
(235, 125, '2026-12-20', '2027-01-05', 8820000.00, 'Lễ cuối năm');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `room_supplies`
--

CREATE TABLE `room_supplies` (
  `id` int(10) UNSIGNED NOT NULL,
  `room_type_id` int(10) UNSIGNED NOT NULL,
  `name` varchar(200) NOT NULL,
  `unit` varchar(50) DEFAULT NULL,
  `quantity` int(11) NOT NULL DEFAULT 1,
  `price_per_unit` decimal(12,2) NOT NULL DEFAULT 0.00,
  `category` enum('AMENITY','ELECTRONICS','FURNITURE','FOOD','LINEN','OTHER') NOT NULL DEFAULT 'OTHER',
  `notes` text DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT NULL ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Vật tư/trang thiết bị theo từng loại phòng';

--
-- Đang đổ dữ liệu cho bảng `room_supplies`
--

INSERT INTO `room_supplies` (`id`, `room_type_id`, `name`, `unit`, `quantity`, `price_per_unit`, `category`, `notes`, `created_at`, `updated_at`) VALUES
(1, 7, 'Dầu gội', 'chai', 2, 15000.00, 'AMENITY', NULL, '2026-05-09 01:23:27', NULL),
(2, 7, 'Xà phòng tắm', 'cục', 2, 10000.00, 'AMENITY', NULL, '2026-05-09 01:23:27', NULL),
(3, 7, 'Remote TV', 'cái', 1, 150000.00, 'ELECTRONICS', NULL, '2026-05-09 01:23:27', NULL),
(4, 7, 'Khăn mặt', 'chiếc', 2, 50000.00, 'LINEN', NULL, '2026-05-09 01:23:27', NULL),
(5, 7, 'Khăn tắm', 'chiếc', 2, 80000.00, 'LINEN', NULL, '2026-05-09 01:23:27', NULL),
(6, 8, 'Nước suối', 'chai', 2, 20000.00, 'FOOD', NULL, '2026-05-09 01:23:27', NULL),
(7, 8, 'Dầu gội', 'chai', 2, 15000.00, 'AMENITY', NULL, '2026-05-09 01:23:27', NULL),
(8, 46, 'Điều khiển tv', 'Cái', 1, 50000.00, 'AMENITY', 'Quý khách làm mất sẽ phải đền', '2026-05-09 01:24:31', NULL),
(9, 1, 'Ấm siêu tốc', 'cái', 1, 350000.00, 'ELECTRONICS', 'Kiểm tra khi khách trả phòng', '2026-11-29 14:36:40', NULL),
(10, 1, 'Cà phê hòa tan G7', 'gói', 2, 5000.00, 'FOOD', 'Miễn phí theo tiêu chuẩn phòng', '2026-11-29 14:36:40', NULL),
(11, 2, 'Áo choàng tắm', 'cái', 2, 250000.00, 'LINEN', NULL, '2026-11-29 14:36:40', NULL),
(12, 2, 'Máy sấy tóc Panasonic', 'cái', 1, 450000.00, 'ELECTRONICS', NULL, '2026-11-29 14:36:40', NULL),
(13, 3, 'Minibar rượu vang Đà Lạt', 'chai', 1, 320000.00, 'FOOD', 'Tính phí nếu mở nắp', '2026-11-29 14:36:40', NULL),
(14, 4, 'Khăn đi biển', 'chiếc', 2, 120000.00, 'LINEN', NULL, '2026-11-29 14:36:40', NULL),
(15, 5, 'Máy pha cà phê viên nén', 'máy', 1, 2500000.00, 'ELECTRONICS', 'Tài sản giá trị cao', '2026-11-29 14:36:40', NULL);

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `room_types`
--

CREATE TABLE `room_types` (
  `id` int(10) UNSIGNED NOT NULL,
  `hotel_id` int(10) UNSIGNED NOT NULL,
  `name` varchar(150) NOT NULL COMMENT 'Ví dụ: Standard, Deluxe, Suite',
  `description` text DEFAULT NULL,
  `max_guests` tinyint(4) NOT NULL DEFAULT 2,
  `bed_type` varchar(80) DEFAULT NULL,
  `area_sqm` decimal(6,2) DEFAULT NULL,
  `base_price` decimal(12,2) NOT NULL COMMENT 'Giá mặc định/đêm (VNĐ)',
  `total_rooms` smallint(6) NOT NULL DEFAULT 1,
  `available_rooms` smallint(6) NOT NULL DEFAULT 1,
  `status` enum('ACTIVE','INACTIVE') NOT NULL DEFAULT 'ACTIVE',
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT NULL ON UPDATE current_timestamp()
) ;

--
-- Đang đổ dữ liệu cho bảng `room_types`
--

INSERT INTO `room_types` (`id`, `hotel_id`, `name`, `description`, `max_guests`, `bed_type`, `area_sqm`, `base_price`, `total_rooms`, `available_rooms`, `status`, `created_at`, `updated_at`) VALUES
(1, 1, 'Standard Double', 'Phòng tiêu chuẩn view thành phố', 2, 'Double', 25.00, 800000.00, 10, 9, 'ACTIVE', '2026-04-09 23:21:40', '2026-11-29 14:36:40'),
(2, 1, 'Deluxe King', 'Phòng Deluxe với bồn tắm', 2, 'King', 35.00, 1200000.00, 6, 6, 'ACTIVE', '2026-04-09 23:21:40', NULL),
(3, 1, 'Suite', 'Phòng Suite có phòng khách riêng', 4, 'King', 60.00, 2500000.00, 2, 2, 'ACTIVE', '2026-04-09 23:21:40', NULL),
(4, 2, 'Ocean View Room', 'View biển trực tiếp', 2, 'King', 40.00, 2200000.00, 20, 20, 'ACTIVE', '2026-04-09 23:21:40', NULL),
(5, 2, 'Premier Suite', 'Suite sang trọng tầng cao', 3, 'King', 80.00, 5000000.00, 5, 5, 'ACTIVE', '2026-04-09 23:21:40', NULL),
(6, 3, 'Deluxe Room', 'Decor cổ trấn Hội An', 2, 'Double', 28.00, 900000.00, 8, 8, 'ACTIVE', '2026-04-09 23:21:40', NULL),
(7, 4, 'Vip', '', 2, 'Single', 25.00, 500000.00, 1, 1, 'ACTIVE', '2026-04-18 01:17:51', '2026-05-05 09:11:51'),
(8, 4, 'Vip2', '', 2, 'Double', NULL, 600000.00, 1, 1, 'ACTIVE', '2026-04-18 02:07:31', '2026-04-18 02:14:21'),
(9, 4, 'đểu', '', 2, 'Single', NULL, 200000.00, 1, 0, 'ACTIVE', '2026-04-18 02:29:25', '2026-05-09 00:47:27'),
(10, 1, 'Standard Room 1', NULL, 2, 'Double', 25.00, 750000.00, 10, 10, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(11, 2, 'Standard Room 2', NULL, 2, 'Double', 25.00, 800000.00, 10, 10, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(12, 4, 'Standard Room 4', NULL, 2, 'Double', 25.00, 900000.00, 10, 10, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(13, 5, 'Standard Room 5', NULL, 2, 'Double', 25.00, 950000.00, 10, 7, 'ACTIVE', '2026-04-27 00:07:21', '2026-12-02 14:27:49'),
(14, 6, 'Standard Room 6', NULL, 2, 'Double', 25.00, 1000000.00, 10, 10, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(15, 7, 'Standard Room 7', '', 2, 'Double', 25.00, 1050000.00, 10, 7, 'ACTIVE', '2026-04-27 00:07:21', '2026-05-19 09:47:13'),
(16, 8, 'Standard Room 8', 'View biển, massage', 2, 'Double', 25.00, 1100000.00, 10, 10, 'ACTIVE', '2026-04-27 00:07:21', '2026-05-19 10:07:39'),
(17, 9, 'Standard Room 9', NULL, 2, 'Double', 25.00, 1150000.00, 10, 10, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(18, 10, 'Standard Room 10', NULL, 2, 'Double', 25.00, 1200000.00, 10, 10, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(19, 11, 'Standard Room 11', NULL, 2, 'Double', 25.00, 1250000.00, 10, 10, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(20, 12, 'Standard Room 12', NULL, 2, 'Double', 25.00, 1300000.00, 10, 10, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(21, 13, 'Standard Room 13', NULL, 2, 'Double', 25.00, 1350000.00, 10, 10, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(22, 14, 'Standard Room 14', NULL, 2, 'Double', 25.00, 1400000.00, 10, 10, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(23, 15, 'Standard Room 15', NULL, 2, 'Double', 25.00, 1450000.00, 10, 10, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(24, 16, 'Standard Room 16', NULL, 2, 'Double', 25.00, 1500000.00, 10, 10, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(25, 17, 'Standard Room 17', NULL, 2, 'Double', 25.00, 1550000.00, 10, 10, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(26, 18, 'Standard Room 18', NULL, 2, 'Double', 25.00, 1600000.00, 10, 10, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(27, 19, 'Standard Room 19', NULL, 2, 'Double', 25.00, 1650000.00, 10, 10, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(28, 20, 'Standard Room 20', NULL, 2, 'Double', 25.00, 1700000.00, 10, 10, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(29, 21, 'Standard Room 21', NULL, 2, 'Double', 25.00, 1750000.00, 10, 10, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(30, 22, 'Standard Room 22', NULL, 2, 'Double', 25.00, 1800000.00, 10, 10, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(31, 23, 'Standard Room 23', NULL, 2, 'Double', 25.00, 1850000.00, 10, 10, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(32, 24, 'Standard Room 24', NULL, 2, 'Double', 25.00, 1900000.00, 10, 10, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(33, 3, 'Standard Room 3', NULL, 2, 'Double', 25.00, 850000.00, 10, 10, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(41, 1, 'Deluxe Room 1', NULL, 2, 'King', 35.00, 1270000.00, 8, 8, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(42, 2, 'Deluxe Room 2', NULL, 2, 'King', 35.00, 1340000.00, 8, 8, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(43, 4, 'Deluxe Room 4', NULL, 2, 'King', 35.00, 1480000.00, 8, 8, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(44, 5, 'Deluxe Room 5', NULL, 2, 'King', 35.00, 1550000.00, 8, 8, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(45, 6, 'Deluxe Room 6', NULL, 2, 'King', 35.00, 1620000.00, 8, 8, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(46, 7, 'Deluxe Room 7', NULL, 2, 'King', 35.00, 1690000.00, 8, 8, 'ACTIVE', '2026-04-27 00:07:21', '2026-05-18 00:15:38'),
(47, 8, 'Deluxe Room 8', NULL, 2, 'King', 35.00, 1760000.00, 8, 8, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(48, 9, 'Deluxe Room 9', NULL, 2, 'King', 35.00, 1830000.00, 8, 8, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(49, 10, 'Deluxe Room 10', NULL, 2, 'King', 35.00, 1900000.00, 8, 8, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(50, 11, 'Deluxe Room 11', NULL, 2, 'King', 35.00, 1970000.00, 8, 8, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(51, 12, 'Deluxe Room 12', NULL, 2, 'King', 35.00, 2040000.00, 8, 8, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(52, 13, 'Deluxe Room 13', NULL, 2, 'King', 35.00, 2110000.00, 8, 8, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(53, 14, 'Deluxe Room 14', NULL, 2, 'King', 35.00, 2180000.00, 8, 8, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(54, 15, 'Deluxe Room 15', NULL, 2, 'King', 35.00, 2250000.00, 8, 8, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(55, 16, 'Deluxe Room 16', NULL, 2, 'King', 35.00, 2320000.00, 8, 8, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(56, 17, 'Deluxe Room 17', NULL, 2, 'King', 35.00, 2390000.00, 8, 8, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(57, 18, 'Deluxe Room 18', NULL, 2, 'King', 35.00, 2460000.00, 8, 8, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(58, 19, 'Deluxe Room 19', NULL, 2, 'King', 35.00, 2530000.00, 8, 8, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(59, 20, 'Deluxe Room 20', NULL, 2, 'King', 35.00, 2600000.00, 8, 8, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(60, 21, 'Deluxe Room 21', NULL, 2, 'King', 35.00, 2670000.00, 8, 8, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(61, 22, 'Deluxe Room 22', NULL, 2, 'King', 35.00, 2740000.00, 8, 8, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(62, 23, 'Deluxe Room 23', NULL, 2, 'King', 35.00, 2810000.00, 8, 8, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(63, 24, 'Deluxe Room 24', NULL, 2, 'King', 35.00, 2880000.00, 8, 8, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(64, 3, 'Deluxe Room 3', NULL, 2, 'King', 35.00, 1410000.00, 8, 8, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(72, 1, 'Suite 1', NULL, 4, 'King', 60.00, 2600000.00, 5, 5, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(73, 2, 'Suite 2', NULL, 4, 'King', 60.00, 2700000.00, 5, 5, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(74, 4, 'Suite 4', NULL, 4, 'King', 60.00, 2900000.00, 5, 5, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(75, 5, 'Suite 5', NULL, 4, 'King', 60.00, 3000000.00, 5, 5, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(76, 6, 'Suite 6', NULL, 4, 'King', 60.00, 3100000.00, 5, 5, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(77, 7, 'Suite 7', NULL, 4, 'King', 60.00, 3200000.00, 5, 5, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(78, 8, 'Suite 8', NULL, 4, 'King', 60.00, 3300000.00, 5, 5, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(79, 9, 'Suite 9', NULL, 4, 'King', 60.00, 3400000.00, 5, 5, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(80, 10, 'Suite 10', NULL, 4, 'King', 60.00, 3500000.00, 5, 5, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(81, 11, 'Suite 11', NULL, 4, 'King', 60.00, 3600000.00, 5, 5, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(82, 12, 'Suite 12', NULL, 4, 'King', 60.00, 3700000.00, 5, 5, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(83, 13, 'Suite 13', NULL, 4, 'King', 60.00, 3800000.00, 5, 5, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(84, 14, 'Suite 14', NULL, 4, 'King', 60.00, 3900000.00, 5, 5, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(85, 15, 'Suite 15', NULL, 4, 'King', 60.00, 4000000.00, 5, 5, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(86, 16, 'Suite 16', NULL, 4, 'King', 60.00, 4100000.00, 5, 5, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(87, 17, 'Suite 17', NULL, 4, 'King', 60.00, 4200000.00, 5, 5, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(88, 18, 'Suite 18', NULL, 4, 'King', 60.00, 4300000.00, 5, 5, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(89, 19, 'Suite 19', NULL, 4, 'King', 60.00, 4400000.00, 5, 5, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(90, 20, 'Suite 20', NULL, 4, 'King', 60.00, 4500000.00, 5, 5, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(91, 21, 'Suite 21', NULL, 4, 'King', 60.00, 4600000.00, 5, 5, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(92, 22, 'Suite 22', NULL, 4, 'King', 60.00, 4700000.00, 5, 5, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(93, 23, 'Suite 23', NULL, 4, 'King', 60.00, 4800000.00, 5, 5, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(94, 24, 'Suite 24', NULL, 4, 'King', 60.00, 4900000.00, 5, 5, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(95, 3, 'Suite 3', NULL, 4, 'King', 60.00, 2800000.00, 5, 5, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(103, 1, 'Family Room 1', NULL, 5, 'Double', 70.00, 3120000.00, 3, 3, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(104, 2, 'Family Room 2', NULL, 5, 'Double', 70.00, 3240000.00, 3, 3, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(105, 4, 'Family Room 4', NULL, 5, 'Double', 70.00, 3480000.00, 3, 3, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(106, 5, 'Family Room 5', NULL, 5, 'Double', 70.00, 3600000.00, 3, 3, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(107, 6, 'Family Room 6', NULL, 5, 'Double', 70.00, 3720000.00, 3, 3, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(108, 7, 'Family Room 7', NULL, 5, 'Double', 70.00, 3840000.00, 3, 3, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(109, 8, 'Family Room 8', NULL, 5, 'Double', 70.00, 3960000.00, 3, 3, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(110, 9, 'Family Room 9', NULL, 5, 'Double', 70.00, 4080000.00, 3, 3, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(111, 10, 'Family Room 10', NULL, 5, 'Double', 70.00, 4200000.00, 3, 3, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(112, 11, 'Family Room 11', NULL, 5, 'Double', 70.00, 4320000.00, 3, 3, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(113, 12, 'Family Room 12', NULL, 5, 'Double', 70.00, 4440000.00, 3, 3, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(114, 13, 'Family Room 13', NULL, 5, 'Double', 70.00, 4560000.00, 3, 3, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(115, 14, 'Family Room 14', NULL, 5, 'Double', 70.00, 4680000.00, 3, 3, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(116, 15, 'Family Room 15', NULL, 5, 'Double', 70.00, 4800000.00, 3, 3, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(117, 16, 'Family Room 16', NULL, 5, 'Double', 70.00, 4920000.00, 3, 3, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(118, 17, 'Family Room 17', NULL, 5, 'Double', 70.00, 5040000.00, 3, 3, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(119, 18, 'Family Room 18', NULL, 5, 'Double', 70.00, 5160000.00, 3, 3, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(120, 19, 'Family Room 19', NULL, 5, 'Double', 70.00, 5280000.00, 3, 3, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(121, 20, 'Family Room 20', NULL, 5, 'Double', 70.00, 5400000.00, 3, 3, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(122, 21, 'Family Room 21', NULL, 5, 'Double', 70.00, 5520000.00, 3, 3, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(123, 22, 'Family Room 22', NULL, 5, 'Double', 70.00, 5640000.00, 3, 3, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(124, 23, 'Family Room 23', NULL, 5, 'Double', 70.00, 5760000.00, 3, 3, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(125, 24, 'Family Room 24', NULL, 5, 'Double', 70.00, 5880000.00, 3, 3, 'ACTIVE', '2026-04-27 00:07:21', NULL),
(126, 3, 'Family Room 3', NULL, 5, 'Double', 70.00, 3360000.00, 3, 3, 'ACTIVE', '2026-04-27 00:07:21', NULL);

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `room_type_images`
--

CREATE TABLE `room_type_images` (
  `id` int(10) UNSIGNED NOT NULL,
  `room_type_id` int(10) UNSIGNED NOT NULL,
  `image_url` varchar(500) NOT NULL,
  `is_primary` tinyint(1) NOT NULL DEFAULT 0,
  `sort_order` smallint(6) NOT NULL DEFAULT 0,
  `uploaded_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `room_type_images`
--

INSERT INTO `room_type_images` (`id`, `room_type_id`, `image_url`, `is_primary`, `sort_order`, `uploaded_at`) VALUES
(1, 15, '/hotel-images/rooms/15/5b45a3aa-4a19-4a33-8889-3c1cd0d2839c.jpg', 1, 0, '2026-04-27 22:52:42'),
(3, 15, '/hotel-images/rooms/15/f1145e55-75fd-43a0-9e38-813dcd7f5ae8.jpg', 0, 0, '2026-04-27 22:53:47'),
(4, 16, '/hotel-images/rooms/16/71218f79-8964-4fc2-b242-1b5d63f145be.webp', 1, 0, '2026-05-19 10:07:22'),
(5, 1, '/hotel-images/rooms/1/room-image-5.jpg', 1, 0, '2026-11-29 14:36:40'),
(6, 2, '/hotel-images/rooms/2/room-image-6.jpg', 1, 0, '2026-11-29 14:36:40'),
(7, 3, '/hotel-images/rooms/3/room-image-7.jpg', 1, 0, '2026-11-29 14:36:40'),
(8, 4, '/hotel-images/rooms/4/room-image-8.jpg', 1, 0, '2026-11-29 14:36:40'),
(9, 5, '/hotel-images/rooms/5/room-image-9.jpg', 1, 0, '2026-11-29 14:36:40'),
(10, 6, '/hotel-images/rooms/6/room-image-10.jpg', 1, 0, '2026-11-29 14:36:40'),
(11, 7, '/hotel-images/rooms/7/room-image-11.jpg', 1, 0, '2026-11-29 14:36:40'),
(12, 8, '/hotel-images/rooms/8/room-image-12.jpg', 1, 0, '2026-11-29 14:36:40'),
(13, 9, '/hotel-images/rooms/9/room-image-13.jpg', 1, 0, '2026-11-29 14:36:40'),
(14, 106, '/hotel-images/rooms/106/aa64a5a3-e1d7-4d0e-8223-a5bc245fded0.jpg', 1, 0, '2026-12-03 15:27:23'),
(15, 107, '/hotel-images/rooms/107/6b8f573c-54a8-4886-ae51-929638b8eb67.jpg', 1, 0, '2026-12-03 15:27:23'),
(16, 108, '/hotel-images/rooms/108/9eaeef9d-851a-4110-a5f6-a5a8e2cacdfa.jpg', 1, 0, '2026-12-03 15:27:23'),
(17, 109, '/hotel-images/rooms/109/ff189732-b494-4275-bbd7-14d23f311e3e.jpg', 1, 0, '2026-12-03 15:27:23'),
(18, 13, '/hotel-images/rooms/13/ee0c5ea3-1944-42ce-af92-1998513f1fbd.jpg', 1, 0, '2026-12-03 15:27:23'),
(19, 14, '/hotel-images/rooms/14/be4b19c9-538c-4307-a037-00085ddf59b7.jpg', 1, 0, '2026-12-03 15:27:23'),
(20, 44, '/hotel-images/rooms/44/377b3c43-7491-4556-b6ed-6188259cb8c7.jpg', 1, 0, '2026-12-03 15:27:23'),
(21, 45, '/hotel-images/rooms/45/39438d8a-a7c7-4d65-9138-bfc72766d66f.jpg', 1, 0, '2026-12-03 15:27:23'),
(22, 46, '/hotel-images/rooms/46/aa59797a-c956-44bd-8a37-a2ef346b7fe7.jpg', 1, 0, '2026-12-03 15:27:23'),
(23, 47, '/hotel-images/rooms/47/0ac3d05b-41d5-4607-b71c-44be4170e209.jpg', 1, 0, '2026-12-03 15:27:23'),
(24, 75, '/hotel-images/rooms/75/9a42089e-a449-4e10-a34e-6a1a382b0f0d.jpg', 1, 0, '2026-12-03 15:27:23'),
(25, 76, '/hotel-images/rooms/76/8a525e8e-3d62-4d85-872e-58f4f3c7bb44.jpg', 1, 0, '2026-12-03 15:27:23'),
(26, 77, '/hotel-images/rooms/77/f236db0d-b769-4ec0-8f4f-6c54591ba4c6.jpg', 1, 0, '2026-12-03 15:27:23'),
(27, 78, '/hotel-images/rooms/78/574a365a-71d7-4380-a6ab-bf80e8a21812.jpg', 1, 0, '2026-12-03 15:27:23');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `users`
--

CREATE TABLE `users` (
  `id` int(10) UNSIGNED NOT NULL,
  `full_name` varchar(150) NOT NULL,
  `email` varchar(191) NOT NULL,
  `password_hash` varchar(255) NOT NULL COMMENT 'BCrypt hash',
  `phone` varchar(20) DEFAULT NULL,
  `avatar_url` varchar(500) DEFAULT NULL,
  `role` enum('CUSTOMER','HOTEL_OWNER','ADMIN') NOT NULL DEFAULT 'CUSTOMER',
  `status` enum('ACTIVE','INACTIVE','BANNED') NOT NULL DEFAULT 'ACTIVE',
  `email_verified` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT NULL ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Tất cả người dùng: customer, hotel_owner, admin';

--
-- Đang đổ dữ liệu cho bảng `users`
--

INSERT INTO `users` (`id`, `full_name`, `email`, `password_hash`, `phone`, `avatar_url`, `role`, `status`, `email_verified`, `created_at`, `updated_at`) VALUES
(1, 'Quản trị viên', 'admin@hotel.vn', '$2a$12$.xA9QcAIuUt12U2.XUolQukM.x6UAfh/cLl6kMCVL2vp61o.t8hKe', '0901000001', NULL, 'ADMIN', 'ACTIVE', 1, '2026-04-09 23:21:40', '2026-12-02 14:14:48'),
(2, 'Nguyễn Văn A', 'owner1@hotel.vn', '$2a$12$.xA9QcAIuUt12U2.XUolQukM.x6UAfh/cLl6kMCVL2vp61o.t8hKe', '0901000002', NULL, 'HOTEL_OWNER', 'ACTIVE', 1, '2026-04-09 23:21:40', '2026-12-02 14:26:09'),
(3, 'Trần Thị B', 'owner2@hotel.vn', '$2a$10$v0jpQ3Kn6OSYN2WImBsHcexMH6I9LQ54lY.RVRxImUoEMSNlu9V7e', '0901000003', NULL, 'HOTEL_OWNER', 'ACTIVE', 1, '2026-04-09 23:21:40', '2026-04-27 22:28:58'),
(4, 'Lê Văn C', 'customer1@gm.com', '$2a$12$examplehashCUST000000000000000000000000000000000', '0901000004', NULL, 'CUSTOMER', 'ACTIVE', 1, '2026-04-09 23:21:40', NULL),
(5, 'Phạm Thị D', 'customer2@gm.com', '$2a$12$examplehashCUST200000000000000000000000000000000', '0901000005', NULL, 'CUSTOMER', 'ACTIVE', 1, '2026-04-09 23:21:40', NULL),
(6, 'Lê Văn Cu', 'customerTest', '12345', '0901000004', NULL, 'CUSTOMER', 'ACTIVE', 1, '2026-04-14 01:03:33', NULL),
(7, 'Nguyen Viet Dat', 'vietdat1665@gmail.com', '$2a$12$MkviRVBCdkL44aNG4UlkJO8Ld12Mj6Qcntwk6Vjer8lNKvR6dIBT.', '0328822590', NULL, 'CUSTOMER', 'ACTIVE', 0, '2026-04-14 01:05:23', NULL),
(8, 'Nguyen Viet Dat', 'vietdat@gmail.com', '$2a$12$./rgSNuW8HMLxWG52MQRXu0IfrpyZwhY69Tc.A5RjtUIoFt9LTi4O', '0328822590', NULL, 'HOTEL_OWNER', 'ACTIVE', 0, '2026-04-15 13:02:22', NULL),
(9, 'AdminTest', 'admin@gmail.com', '$2a$10$mWTdaMluMrPznxd1rGCoPexEtb/.q58FytiZRpJcnxiNTefZq1Lr6', '039584534', NULL, 'ADMIN', 'ACTIVE', 1, '2026-04-17 22:40:00', '2026-04-17 23:56:53'),
(10, 'Owner 3', 'owner3@hotel.vn', '$2a$12$hash', '0901000006', NULL, 'HOTEL_OWNER', 'ACTIVE', 1, '2026-04-27 00:07:21', NULL),
(11, 'Owner 4', 'owner4@hotel.vn', '$2a$10$v0jpQ3Kn6OSYN2WImBsHcexMH6I9LQ54lY.RVRxImUoEMSNlu9V7e', '0901000007', NULL, 'HOTEL_OWNER', 'ACTIVE', 1, '2026-04-27 00:07:21', '2026-04-27 22:26:52'),
(12, 'Owner 5', 'owner5@hotel.vn', '$2a$12$hash', '0901000008', NULL, 'HOTEL_OWNER', 'ACTIVE', 1, '2026-04-27 00:07:21', NULL),
(13, 'Owner 6', 'owner6@hotel.vn', '$2a$12$hash', '0901000009', NULL, 'HOTEL_OWNER', 'ACTIVE', 1, '2026-04-27 00:07:21', NULL),
(14, 'Owner 7', 'owner7@hotel.vn', '$2a$12$hash', '0901000010', NULL, 'HOTEL_OWNER', 'ACTIVE', 1, '2026-04-27 00:07:21', NULL),
(15, 'Test Owner', 'owner_test@example.com', '$2a$12$jSGrDNtHwc2CnycRcs3S7OAhC456S4W715j1n4cD0XAMSt6eOp8fG', '0912345678', NULL, 'HOTEL_OWNER', 'ACTIVE', 0, '2026-05-07 14:52:12', NULL),
(16, 'test', 'test@gmail.com', '$2a$12$qUvj5SDwko6Y8bmu8TEehOP4xeji/kVtZlm5pQqPgdoVovJ23QTHa', '', NULL, 'CUSTOMER', 'ACTIVE', 0, '2026-05-09 01:27:26', '2026-05-09 01:27:40'),
(17, 'Super Admin Vỹ', 'superadmin@hotel.vn', '$2a$12$R9h/cIPz0gi.URNNX3kh2OPST9/PgBkqquzi.Ss7KIUgO2t0jWMUW', '0988888888', NULL, 'ADMIN', 'ACTIVE', 1, '2026-11-29 14:36:40', NULL),
(18, 'moi', 'a@hotel.com', '$2a$12$.xA9QcAIuUt12U2.XUolQukM.x6UAfh/cLl6kMCVL2vp61o.t8hKe', '0912414523', NULL, 'CUSTOMER', 'ACTIVE', 0, '2026-12-02 14:12:47', NULL);

--
-- Chỉ mục cho các bảng đã đổ
--

--
-- Chỉ mục cho bảng `admin_revenue`
--
ALTER TABLE `admin_revenue`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_booking` (`booking_id`),
  ADD KEY `fk_ar_hotel` (`hotel_id`);

--
-- Chỉ mục cho bảng `areas`
--
ALTER TABLE `areas`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `slug` (`slug`);

--
-- Chỉ mục cho bảng `audit_logs`
--
ALTER TABLE `audit_logs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_al_actor` (`actor_id`),
  ADD KEY `idx_al_action` (`action`),
  ADD KEY `idx_al_target` (`target_table`,`target_id`);

--
-- Chỉ mục cho bảng `bookings`
--
ALTER TABLE `bookings`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_bk_customer` (`customer_id`),
  ADD KEY `idx_bk_hotel` (`hotel_id`),
  ADD KEY `idx_bk_room_type` (`room_type_id`),
  ADD KEY `idx_bk_room` (`room_id`),
  ADD KEY `idx_bk_status` (`status`),
  ADD KEY `idx_bk_dates` (`check_in`,`check_out`);

--
-- Chỉ mục cho bảng `booking_rooms`
--
ALTER TABLE `booking_rooms`
  ADD PRIMARY KEY (`booking_id`,`room_id`),
  ADD KEY `idx_booking_rooms_room` (`room_id`);

--
-- Chỉ mục cho bảng `complaints`
--
ALTER TABLE `complaints`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `booking_id` (`booking_id`),
  ADD KEY `idx_cp_customer` (`customer_id`),
  ADD KEY `idx_cp_hotel` (`hotel_id`),
  ADD KEY `idx_cp_status` (`status`),
  ADD KEY `idx_cp_admin` (`admin_id`);

--
-- Chỉ mục cho bảng `complaint_logs`
--
ALTER TABLE `complaint_logs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_cl_complaint` (`complaint_id`),
  ADD KEY `idx_cl_actor` (`actor_id`);

--
-- Chỉ mục cho bảng `hotels`
--
ALTER TABLE `hotels`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_hotels_owner` (`owner_id`),
  ADD KEY `idx_hotels_area` (`area_id`),
  ADD KEY `idx_hotels_status` (`status`),
  ADD KEY `idx_hotels_rating` (`avg_rating`);

--
-- Chỉ mục cho bảng `hotel_amenities`
--
ALTER TABLE `hotel_amenities`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_ha_hotel` (`hotel_id`);

--
-- Chỉ mục cho bảng `hotel_images`
--
ALTER TABLE `hotel_images`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_hi_hotel` (`hotel_id`);

--
-- Chỉ mục cho bảng `notifications`
--
ALTER TABLE `notifications`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_notif_user` (`user_id`),
  ADD KEY `idx_notif_read` (`user_id`,`is_read`);

--
-- Chỉ mục cho bảng `payments`
--
ALTER TABLE `payments`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `booking_id` (`booking_id`),
  ADD KEY `idx_pay_status` (`status`);

--
-- Chỉ mục cho bảng `reviews`
--
ALTER TABLE `reviews`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `booking_id` (`booking_id`),
  ADD KEY `idx_rv_hotel` (`hotel_id`),
  ADD KEY `idx_rv_customer` (`customer_id`),
  ADD KEY `idx_rv_rating` (`rating`);

--
-- Chỉ mục cho bảng `rooms`
--
ALTER TABLE `rooms`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_hotel_room_number` (`hotel_id`,`room_number`),
  ADD KEY `fk_rooms_room_type` (`room_type_id`);

--
-- Chỉ mục cho bảng `room_prices`
--
ALTER TABLE `room_prices`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_rp_room` (`room_type_id`),
  ADD KEY `idx_rp_dates` (`date_from`,`date_to`);

--
-- Chỉ mục cho bảng `room_supplies`
--
ALTER TABLE `room_supplies`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_rs_room_type` (`room_type_id`),
  ADD KEY `idx_rs_category` (`category`);

--
-- Chỉ mục cho bảng `room_types`
--
ALTER TABLE `room_types`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_rt_hotel` (`hotel_id`),
  ADD KEY `idx_rt_price` (`base_price`),
  ADD KEY `idx_rt_status` (`status`);

--
-- Chỉ mục cho bảng `room_type_images`
--
ALTER TABLE `room_type_images`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_rti_room` (`room_type_id`);

--
-- Chỉ mục cho bảng `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `email` (`email`),
  ADD KEY `idx_users_role` (`role`),
  ADD KEY `idx_users_status` (`status`);

--
-- AUTO_INCREMENT cho các bảng đã đổ
--

--
-- AUTO_INCREMENT cho bảng `admin_revenue`
--
ALTER TABLE `admin_revenue`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT cho bảng `areas`
--
ALTER TABLE `areas`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT cho bảng `audit_logs`
--
ALTER TABLE `audit_logs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT cho bảng `bookings`
--
ALTER TABLE `bookings`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT cho bảng `complaints`
--
ALTER TABLE `complaints`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT cho bảng `complaint_logs`
--
ALTER TABLE `complaint_logs`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT cho bảng `hotels`
--
ALTER TABLE `hotels`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=25;

--
-- AUTO_INCREMENT cho bảng `hotel_amenities`
--
ALTER TABLE `hotel_amenities`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=130;

--
-- AUTO_INCREMENT cho bảng `hotel_images`
--
ALTER TABLE `hotel_images`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=15;

--
-- AUTO_INCREMENT cho bảng `notifications`
--
ALTER TABLE `notifications`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=26;

--
-- AUTO_INCREMENT cho bảng `payments`
--
ALTER TABLE `payments`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=28;

--
-- AUTO_INCREMENT cho bảng `reviews`
--
ALTER TABLE `reviews`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT cho bảng `rooms`
--
ALTER TABLE `rooms`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=679;

--
-- AUTO_INCREMENT cho bảng `room_prices`
--
ALTER TABLE `room_prices`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT cho bảng `room_supplies`
--
ALTER TABLE `room_supplies`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=16;

--
-- AUTO_INCREMENT cho bảng `room_types`
--
ALTER TABLE `room_types`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT cho bảng `room_type_images`
--
ALTER TABLE `room_type_images`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=28;

--
-- AUTO_INCREMENT cho bảng `users`
--
ALTER TABLE `users`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=19;

--
-- Các ràng buộc cho các bảng đã đổ
--

--
-- Các ràng buộc cho bảng `admin_revenue`
--
ALTER TABLE `admin_revenue`
  ADD CONSTRAINT `fk_ar_booking` FOREIGN KEY (`booking_id`) REFERENCES `bookings` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_ar_hotel` FOREIGN KEY (`hotel_id`) REFERENCES `hotels` (`id`) ON DELETE CASCADE;

--
-- Các ràng buộc cho bảng `audit_logs`
--
ALTER TABLE `audit_logs`
  ADD CONSTRAINT `fk_al_actor` FOREIGN KEY (`actor_id`) REFERENCES `users` (`id`) ON DELETE SET NULL;

--
-- Các ràng buộc cho bảng `bookings`
--
ALTER TABLE `bookings`
  ADD CONSTRAINT `fk_bk_customer` FOREIGN KEY (`customer_id`) REFERENCES `users` (`id`),
  ADD CONSTRAINT `fk_bk_hotel` FOREIGN KEY (`hotel_id`) REFERENCES `hotels` (`id`),
  ADD CONSTRAINT `fk_bk_room` FOREIGN KEY (`room_id`) REFERENCES `rooms` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `fk_bk_room_type` FOREIGN KEY (`room_type_id`) REFERENCES `room_types` (`id`);

--
-- Các ràng buộc cho bảng `booking_rooms`
--
ALTER TABLE `booking_rooms`
  ADD CONSTRAINT `fk_booking_rooms_booking` FOREIGN KEY (`booking_id`) REFERENCES `bookings` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_booking_rooms_room` FOREIGN KEY (`room_id`) REFERENCES `rooms` (`id`) ON DELETE CASCADE;

--
-- Các ràng buộc cho bảng `complaints`
--
ALTER TABLE `complaints`
  ADD CONSTRAINT `fk_cp_admin` FOREIGN KEY (`admin_id`) REFERENCES `users` (`id`),
  ADD CONSTRAINT `fk_cp_booking` FOREIGN KEY (`booking_id`) REFERENCES `bookings` (`id`),
  ADD CONSTRAINT `fk_cp_customer` FOREIGN KEY (`customer_id`) REFERENCES `users` (`id`),
  ADD CONSTRAINT `fk_cp_hotel` FOREIGN KEY (`hotel_id`) REFERENCES `hotels` (`id`);

--
-- Các ràng buộc cho bảng `complaint_logs`
--
ALTER TABLE `complaint_logs`
  ADD CONSTRAINT `fk_cl_actor` FOREIGN KEY (`actor_id`) REFERENCES `users` (`id`),
  ADD CONSTRAINT `fk_cl_complaint` FOREIGN KEY (`complaint_id`) REFERENCES `complaints` (`id`) ON DELETE CASCADE;

--
-- Các ràng buộc cho bảng `hotels`
--
ALTER TABLE `hotels`
  ADD CONSTRAINT `fk_hotels_area` FOREIGN KEY (`area_id`) REFERENCES `areas` (`id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_hotels_owner` FOREIGN KEY (`owner_id`) REFERENCES `users` (`id`) ON UPDATE CASCADE;

--
-- Các ràng buộc cho bảng `hotel_amenities`
--
ALTER TABLE `hotel_amenities`
  ADD CONSTRAINT `fk_ha_hotel` FOREIGN KEY (`hotel_id`) REFERENCES `hotels` (`id`) ON DELETE CASCADE;

--
-- Các ràng buộc cho bảng `hotel_images`
--
ALTER TABLE `hotel_images`
  ADD CONSTRAINT `fk_hi_hotel` FOREIGN KEY (`hotel_id`) REFERENCES `hotels` (`id`) ON DELETE CASCADE;

--
-- Các ràng buộc cho bảng `notifications`
--
ALTER TABLE `notifications`
  ADD CONSTRAINT `fk_notif_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Các ràng buộc cho bảng `payments`
--
ALTER TABLE `payments`
  ADD CONSTRAINT `fk_pay_booking` FOREIGN KEY (`booking_id`) REFERENCES `bookings` (`id`) ON DELETE CASCADE;

--
-- Các ràng buộc cho bảng `reviews`
--
ALTER TABLE `reviews`
  ADD CONSTRAINT `fk_rv_booking` FOREIGN KEY (`booking_id`) REFERENCES `bookings` (`id`),
  ADD CONSTRAINT `fk_rv_customer` FOREIGN KEY (`customer_id`) REFERENCES `users` (`id`),
  ADD CONSTRAINT `fk_rv_hotel` FOREIGN KEY (`hotel_id`) REFERENCES `hotels` (`id`);

--
-- Các ràng buộc cho bảng `rooms`
--
ALTER TABLE `rooms`
  ADD CONSTRAINT `fk_rooms_hotel` FOREIGN KEY (`hotel_id`) REFERENCES `hotels` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_rooms_room_type` FOREIGN KEY (`room_type_id`) REFERENCES `room_types` (`id`) ON DELETE CASCADE;

--
-- Các ràng buộc cho bảng `room_prices`
--
ALTER TABLE `room_prices`
  ADD CONSTRAINT `fk_rp_room` FOREIGN KEY (`room_type_id`) REFERENCES `room_types` (`id`) ON DELETE CASCADE;

--
-- Các ràng buộc cho bảng `room_supplies`
--
ALTER TABLE `room_supplies`
  ADD CONSTRAINT `fk_rs_room_type` FOREIGN KEY (`room_type_id`) REFERENCES `room_types` (`id`) ON DELETE CASCADE;

--
-- Các ràng buộc cho bảng `room_types`
--
ALTER TABLE `room_types`
  ADD CONSTRAINT `fk_rt_hotel` FOREIGN KEY (`hotel_id`) REFERENCES `hotels` (`id`) ON DELETE CASCADE;

--
-- Các ràng buộc cho bảng `room_type_images`
--
ALTER TABLE `room_type_images`
  ADD CONSTRAINT `fk_rti_room` FOREIGN KEY (`room_type_id`) REFERENCES `room_types` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
