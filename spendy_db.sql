-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Dec 04, 2025 at 11:00 AM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.0.30

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `spendy_db`
--

-- --------------------------------------------------------

--
-- Table structure for table `activity_log`
--

CREATE TABLE `activity_log` (
  `activity_id` varchar(40) NOT NULL,
  `user_id` varchar(20) NOT NULL,
  `related_table` varchar(50) DEFAULT NULL,
  `related_record_id` varchar(30) DEFAULT NULL,
  `action_type` varchar(100) NOT NULL,
  `action_description` text NOT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `user_agent` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `activity_log`
--

INSERT INTO `activity_log` (`activity_id`, `user_id`, `related_table`, `related_record_id`, `action_type`, `action_description`, `ip_address`, `user_agent`, `created_at`) VALUES
('ACT17648334961084', 'user001', 'savings', 'sav001', 'remaining_budget_savings', 'AMOUNT:5000.00|Saved ₱5,000.00 from Remaining Budget to savings plan sav001 (Transaction: log002)', NULL, NULL, '2025-12-04 07:31:36'),
('ACT17648335309341', 'user001', 'savings', 'sav001', 'main_wallet_withdrawal', 'AMOUNT:5000.00|Withdrew ₱5,000.00 from savings plan sav001 to Main Wallet (Transaction: log003)', NULL, NULL, '2025-12-04 07:32:10'),
('actdeposit_392a4c8a', 'user001', 'savings', 'sav001', 'deposit', 'Deposited ₱1,500.00 to savings plan', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36', '2025-12-04 07:27:01'),
('actdeposit_4595e3af', 'user001', 'savings', 'sav001', 'deposit', 'Deposited ₱5,000.00 to savings plan', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36', '2025-12-04 07:31:36'),
('actsavingscreate_4b90d950', 'user001', 'savings', 'sav001', 'savingscreate', 'Created new savings plan: laptop', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36', '2025-12-04 07:26:44'),
('actwithdraw_f96634c3', 'user001', 'savings', 'sav001', 'withdraw', 'Withdrew ₱5,000.00 from savings plan', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36', '2025-12-04 07:32:10');

-- --------------------------------------------------------

--
-- Table structure for table `expenses`
--

CREATE TABLE `expenses` (
  `expense_id` varchar(20) NOT NULL,
  `user_id` varchar(20) NOT NULL,
  `category` varchar(50) DEFAULT NULL,
  `amount` decimal(10,2) NOT NULL,
  `note` varchar(255) DEFAULT NULL,
  `fund_source` varchar(50) DEFAULT NULL,
  `date` date NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Triggers `expenses`
--
DELIMITER $$
CREATE TRIGGER `trg_expense_after_delete` AFTER DELETE ON `expenses` FOR EACH ROW BEGIN
    INSERT INTO activity_log (
        activity_id,
        user_id,
        related_table,
        related_record_id,
        action_type,
        action_description,
        created_at
    ) VALUES (
        CONCAT('actexpensedel_', UNIX_TIMESTAMP(), '_', FLOOR(RAND() * 10000)),
        OLD.user_id,
        'expenses',
        OLD.expense_id,
        'expense_delete',
        CONCAT('Deleted expense record: ', COALESCE(OLD.category, 'Uncategorized'), ' - ₱', FORMAT(OLD.amount, 2)),
        NOW()
    );
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_expense_after_insert` AFTER INSERT ON `expenses` FOR EACH ROW BEGIN
    INSERT INTO activity_log (
        activity_id,
        user_id,
        related_table,
        related_record_id,
        action_type,
        action_description,
        created_at
    ) VALUES (
        CONCAT('actexpenseadd_', UNIX_TIMESTAMP(), '_', FLOOR(RAND() * 10000)),
        NEW.user_id,
        'expenses',
        NEW.expense_id,
        'expense_create',
        CONCAT('Added expense: ', COALESCE(NEW.category, 'Uncategorized'), ' - ₱', FORMAT(NEW.amount, 2),
               CASE WHEN NEW.note IS NOT NULL AND NEW.note != '' THEN CONCAT(' (', NEW.note, ')') ELSE '' END),
        NOW()
    );
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_expense_after_update` AFTER UPDATE ON `expenses` FOR EACH ROW BEGIN
    INSERT INTO activity_log (
        activity_id,
        user_id,
        related_table,
        related_record_id,
        action_type,
        action_description,
        created_at
    ) VALUES (
        CONCAT('actexpenseupd_', UNIX_TIMESTAMP(), '_', FLOOR(RAND() * 10000)),
        NEW.user_id,
        'expenses',
        NEW.expense_id,
        'expense_update',
        CONCAT('Updated expense record: ', COALESCE(NEW.category, 'Uncategorized'), ' - ₱', FORMAT(NEW.amount, 2)),
        NOW()
    );
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `income`
--

CREATE TABLE `income` (
  `income_id` varchar(20) NOT NULL,
  `user_id` varchar(20) NOT NULL,
  `category` varchar(50) DEFAULT NULL,
  `amount` decimal(10,2) NOT NULL,
  `note` varchar(255) DEFAULT NULL,
  `fund_source` varchar(50) DEFAULT NULL,
  `date` date NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `income`
--

INSERT INTO `income` (`income_id`, `user_id`, `category`, `amount`, `note`, `fund_source`, `date`, `created_at`) VALUES
('INC17648331731487', 'user001', 'Salary', 20000.00, 'sweldo', NULL, '2025-12-04', '2025-12-04 07:26:13');

--
-- Triggers `income`
--
DELIMITER $$
CREATE TRIGGER `trg_income_after_delete` AFTER DELETE ON `income` FOR EACH ROW BEGIN
    INSERT INTO activity_log (
        activity_id,
        user_id,
        related_table,
        related_record_id,
        action_type,
        action_description,
        created_at
    ) VALUES (
        CONCAT('actincomedel_', UNIX_TIMESTAMP(), '_', FLOOR(RAND() * 10000)),
        OLD.user_id,
        'income',
        OLD.income_id,
        'income_delete',
        CONCAT('Deleted income record: ', COALESCE(OLD.category, 'Uncategorized'), ' - ₱', FORMAT(OLD.amount, 2)),
        NOW()
    );
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_income_after_insert` AFTER INSERT ON `income` FOR EACH ROW BEGIN
    INSERT INTO activity_log (
        activity_id,
        user_id,
        related_table,
        related_record_id,
        action_type,
        action_description,
        created_at
    ) VALUES (
        CONCAT('actincomeadd_', UNIX_TIMESTAMP(), '_', FLOOR(RAND() * 10000)),
        NEW.user_id,
        'income',
        NEW.income_id,
        'income_create',
        CONCAT('Added income: ', COALESCE(NEW.category, 'Uncategorized'), ' - ₱', FORMAT(NEW.amount, 2), 
               CASE WHEN NEW.note IS NOT NULL AND NEW.note != '' THEN CONCAT(' (', NEW.note, ')') ELSE '' END),
        NOW()
    );
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_income_after_update` AFTER UPDATE ON `income` FOR EACH ROW BEGIN
    INSERT INTO activity_log (
        activity_id,
        user_id,
        related_table,
        related_record_id,
        action_type,
        action_description,
        created_at
    ) VALUES (
        CONCAT('actincomeupd_', UNIX_TIMESTAMP(), '_', FLOOR(RAND() * 10000)),
        NEW.user_id,
        'income',
        NEW.income_id,
        'income_update',
        CONCAT('Updated income record: ', COALESCE(NEW.category, 'Uncategorized'), ' - ₱', FORMAT(NEW.amount, 2)),
        NOW()
    );
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `password_reset_tokens`
--

CREATE TABLE `password_reset_tokens` (
  `id` int(11) NOT NULL,
  `user_id` varchar(20) NOT NULL,
  `token` varchar(64) NOT NULL,
  `expires_at` datetime NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `used` tinyint(1) DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Triggers `password_reset_tokens`
--
DELIMITER $$
CREATE TRIGGER `trg_password_reset_after_insert` AFTER INSERT ON `password_reset_tokens` FOR EACH ROW BEGIN
    INSERT INTO activity_log (
        activity_id,
        user_id,
        related_table,
        related_record_id,
        action_type,
        action_description,
        created_at
    ) VALUES (
        CONCAT('actpassreset_', UNIX_TIMESTAMP(), '_', FLOOR(RAND() * 10000)),
        NEW.user_id,
        'password_reset_tokens',
        CAST(NEW.id AS CHAR),
        'password_reset_request',
        CONCAT('Password reset token requested (expires: ', DATE_FORMAT(NEW.expires_at, '%Y-%m-%d %H:%i:%s'), ')'),
        NOW()
    );
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_password_reset_after_update` AFTER UPDATE ON `password_reset_tokens` FOR EACH ROW BEGIN
    -- Only log when token is marked as used
    IF OLD.used = 0 AND NEW.used = 1 THEN
        INSERT INTO activity_log (
            activity_id,
            user_id,
            related_table,
            related_record_id,
            action_type,
            action_description,
            created_at
        ) VALUES (
            CONCAT('actpassresetused_', UNIX_TIMESTAMP(), '_', FLOOR(RAND() * 10000)),
            NEW.user_id,
            'password_reset_tokens',
            CAST(NEW.id AS CHAR),
            'password_reset_completed',
            'Password reset token used successfully',
            NOW()
        );
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `savings`
--

CREATE TABLE `savings` (
  `savings_id` varchar(20) NOT NULL,
  `user_id` varchar(20) NOT NULL,
  `plan_name` varchar(100) NOT NULL,
  `goal_amount` decimal(10,2) NOT NULL,
  `saved_amount` decimal(10,2) DEFAULT 0.00,
  `start_date` date DEFAULT NULL,
  `end_date` date DEFAULT NULL,
  `duration` varchar(20) DEFAULT NULL,
  `status` varchar(20) DEFAULT 'Active',
  `is_locked` tinyint(1) DEFAULT 0,
  `monthly_budget` decimal(10,2) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `savings`
--

INSERT INTO `savings` (`savings_id`, `user_id`, `plan_name`, `goal_amount`, `saved_amount`, `start_date`, `end_date`, `duration`, `status`, `is_locked`, `monthly_budget`, `created_at`, `updated_at`) VALUES
('sav001', 'user001', 'laptop', 20000.00, 1500.00, '2025-12-04', '2025-12-28', '24 Days', 'Active', 0, NULL, '2025-12-04 07:26:44', '2025-12-04 07:32:10');

--
-- Triggers `savings`
--
DELIMITER $$
CREATE TRIGGER `trg_savings_after_delete` AFTER DELETE ON `savings` FOR EACH ROW BEGIN
    INSERT INTO activity_log (
        activity_id,
        user_id,
        related_table,
        related_record_id,
        action_type,
        action_description,
        created_at
    ) VALUES (
        CONCAT('actsavingsdel_', UNIX_TIMESTAMP(), '_', FLOOR(RAND() * 10000)),
        OLD.user_id,
        'savings',
        OLD.savings_id,
        'savings_delete',
        CONCAT('Deleted savings plan: ', OLD.plan_name, ' (Goal: ₱', FORMAT(OLD.goal_amount, 2), ')'),
        NOW()
    );
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_savings_after_insert` AFTER INSERT ON `savings` FOR EACH ROW BEGIN
    INSERT INTO activity_log (
        activity_id,
        user_id,
        related_table,
        related_record_id,
        action_type,
        action_description,
        created_at
    ) VALUES (
        CONCAT('actsavingscreate_', UNIX_TIMESTAMP(), '_', FLOOR(RAND() * 10000)),
        NEW.user_id,
        'savings',
        NEW.savings_id,
        'savings_create',
        CONCAT('Created new savings plan: ', NEW.plan_name, ' (Goal: ₱', FORMAT(NEW.goal_amount, 2), ')'),
        NOW()
    );
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_savings_after_update` AFTER UPDATE ON `savings` FOR EACH ROW BEGIN
    DECLARE changes TEXT DEFAULT '';
    
    -- Track what fields changed
    IF OLD.plan_name != NEW.plan_name THEN
        SET changes = CONCAT(changes, 'Plan name, ');
    END IF;
    IF OLD.goal_amount != NEW.goal_amount THEN
        SET changes = CONCAT(changes, 'Goal amount, ');
    END IF;
    IF OLD.start_date != NEW.start_date THEN
        SET changes = CONCAT(changes, 'Start date, ');
    END IF;
    IF OLD.end_date != NEW.end_date THEN
        SET changes = CONCAT(changes, 'End date, ');
    END IF;
    IF OLD.duration != NEW.duration THEN
        SET changes = CONCAT(changes, 'Duration, ');
    END IF;
    IF OLD.status != NEW.status THEN
        SET changes = CONCAT(changes, 'Status (', OLD.status, ' → ', NEW.status, '), ');
    END IF;
    IF OLD.is_locked != NEW.is_locked THEN
        SET changes = CONCAT(changes, 'Lock status (', IF(OLD.is_locked, 'Locked', 'Unlocked'), ' → ', IF(NEW.is_locked, 'Locked', 'Unlocked'), '), ');
    END IF;
    IF OLD.monthly_budget != NEW.monthly_budget THEN
        SET changes = CONCAT(changes, 'Monthly budget, ');
    END IF;
    
    -- Remove trailing comma and space
    IF LENGTH(changes) > 0 THEN
        SET changes = LEFT(changes, LENGTH(changes) - 2);
        
        INSERT INTO activity_log (
            activity_id,
            user_id,
            related_table,
            related_record_id,
            action_type,
            action_description,
            created_at
        ) VALUES (
            CONCAT('actsavingsupd_', UNIX_TIMESTAMP(), '_', FLOOR(RAND() * 10000)),
            NEW.user_id,
            'savings',
            NEW.savings_id,
            'savings_update',
            CONCAT('Updated savings plan: ', NEW.plan_name, ' - Changed: ', changes),
            NOW()
        );
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `settings`
--

CREATE TABLE `settings` (
  `settings_id` varchar(20) NOT NULL,
  `user_id` varchar(20) NOT NULL,
  `verified_email` tinyint(1) DEFAULT 0,
  `recovery_email` varchar(100) DEFAULT NULL,
  `recovery_email_2` varchar(100) DEFAULT NULL,
  `recovery_phone_1` varchar(20) DEFAULT NULL,
  `recovery_phone_2` varchar(20) DEFAULT NULL,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Triggers `settings`
--
DELIMITER $$
CREATE TRIGGER `trg_settings_after_update` AFTER UPDATE ON `settings` FOR EACH ROW BEGIN
    DECLARE changes TEXT DEFAULT '';
    
    -- Track what fields changed
    IF OLD.verified_email != NEW.verified_email THEN
        SET changes = CONCAT(changes, 'Email verification status, ');
    END IF;
    IF OLD.recovery_email != NEW.recovery_email THEN
        SET changes = CONCAT(changes, 'Recovery email, ');
    END IF;
    IF OLD.recovery_email_2 != NEW.recovery_email_2 THEN
        SET changes = CONCAT(changes, 'Recovery email 2, ');
    END IF;
    IF OLD.recovery_phone_1 != NEW.recovery_phone_1 THEN
        SET changes = CONCAT(changes, 'Recovery phone 1, ');
    END IF;
    IF OLD.recovery_phone_2 != NEW.recovery_phone_2 THEN
        SET changes = CONCAT(changes, 'Recovery phone 2, ');
    END IF;
    
    -- Remove trailing comma and space
    IF LENGTH(changes) > 0 THEN
        SET changes = LEFT(changes, LENGTH(changes) - 2);
        
        INSERT INTO activity_log (
            activity_id,
            user_id,
            related_table,
            related_record_id,
            action_type,
            action_description,
            created_at
        ) VALUES (
            CONCAT('actsettingsupd_', UNIX_TIMESTAMP(), '_', FLOOR(RAND() * 10000)),
            NEW.user_id,
            'settings',
            NEW.settings_id,
            'settings_update',
            CONCAT('Updated settings: ', changes),
            NOW()
        );
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `transaction_log`
--

CREATE TABLE `transaction_log` (
  `transaction_id` varchar(20) NOT NULL,
  `savings_id` varchar(20) NOT NULL,
  `transaction_type` varchar(20) NOT NULL,
  `amount` decimal(10,2) NOT NULL,
  `date` date DEFAULT curdate(),
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `transaction_log`
--

INSERT INTO `transaction_log` (`transaction_id`, `savings_id`, `transaction_type`, `amount`, `date`, `created_at`) VALUES
('log001', 'sav001', 'deposit', 1500.00, '2025-12-04', '2025-12-04 07:27:01'),
('log002', 'sav001', 'deposit', 5000.00, '2025-12-04', '2025-12-04 07:31:36'),
('log003', 'sav001', 'withdraw', 5000.00, '2025-12-04', '2025-12-04 07:32:10');

--
-- Triggers `transaction_log`
--
DELIMITER $$
CREATE TRIGGER `trg_transaction_log_after_insert` AFTER INSERT ON `transaction_log` FOR EACH ROW BEGIN
    DECLARE v_user_id VARCHAR(20);
    DECLARE v_plan_name VARCHAR(100);
    
    -- Get user_id and plan_name from savings table
    SELECT user_id, plan_name INTO v_user_id, v_plan_name
    FROM savings
    WHERE savings_id = NEW.savings_id;
    
    INSERT INTO activity_log (
        activity_id,
        user_id,
        related_table,
        related_record_id,
        action_type,
        action_description,
        created_at
    ) VALUES (
        CONCAT('acttrans', NEW.transaction_type, '_', UNIX_TIMESTAMP(), '_', FLOOR(RAND() * 10000)),
        v_user_id,
        'transaction_log',
        NEW.transaction_id,
        NEW.transaction_type,
        CONCAT(UCASE(LEFT(NEW.transaction_type, 1)), SUBSTRING(NEW.transaction_type, 2), 
               ' ₱', FORMAT(NEW.amount, 2), ' from/to savings plan: ', v_plan_name),
        NOW()
    );
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `user_id` varchar(20) NOT NULL,
  `first_name` varchar(50) NOT NULL,
  `last_name` varchar(50) NOT NULL,
  `email` varchar(100) NOT NULL,
  `password` varchar(255) NOT NULL,
  `birthday` date DEFAULT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `gender` varchar(10) DEFAULT NULL,
  `nationality` varchar(50) DEFAULT NULL,
  `address` varchar(100) DEFAULT NULL,
  `profile_photo` text DEFAULT NULL,
  `google_id` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`user_id`, `first_name`, `last_name`, `email`, `password`, `birthday`, `phone`, `gender`, `nationality`, `address`, `profile_photo`, `google_id`, `created_at`) VALUES
('user001', 'Carla', 'Pontanan', 'carla@example.com', '$2y$10$VSG7EItken7i5yd2iaa5i.WQXJTl6CatI7vAeHgzFrGAj5nKjfw/O', '2005-02-13', '+63 997 6430394', 'Female', 'Filipino', 'Dr.T.S. Kintanar St. Canbanua, Argao, Cebu', 'data:image/jpeg;base64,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', NULL, '2025-12-04 05:20:34');

--
-- Triggers `users`
--
DELIMITER $$
CREATE TRIGGER `trg_user_after_insert` AFTER INSERT ON `users` FOR EACH ROW BEGIN
    INSERT INTO activity_log (
        activity_id,
        user_id,
        related_table,
        related_record_id,
        action_type,
        action_description,
        created_at
    ) VALUES (
        CONCAT('actuserreg_', UNIX_TIMESTAMP(), '_', FLOOR(RAND() * 10000)),
        NEW.user_id,
        'users',
        NEW.user_id,
        'user_registration',
        CONCAT('New user registered: ', NEW.first_name, ' ', NEW.last_name, ' (', NEW.email, ')'),
        NOW()
    );
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_user_after_update` AFTER UPDATE ON `users` FOR EACH ROW BEGIN
    DECLARE changes TEXT DEFAULT '';
    
    -- Track what fields changed
    IF OLD.first_name != NEW.first_name THEN
        SET changes = CONCAT(changes, 'First name, ');
    END IF;
    IF OLD.last_name != NEW.last_name THEN
        SET changes = CONCAT(changes, 'Last name, ');
    END IF;
    IF OLD.email != NEW.email THEN
        SET changes = CONCAT(changes, 'Email, ');
    END IF;
    IF OLD.phone != NEW.phone THEN
        SET changes = CONCAT(changes, 'Phone, ');
    END IF;
    IF OLD.birthday != NEW.birthday THEN
        SET changes = CONCAT(changes, 'Birthday, ');
    END IF;
    IF OLD.gender != NEW.gender THEN
        SET changes = CONCAT(changes, 'Gender, ');
    END IF;
    IF OLD.nationality != NEW.nationality THEN
        SET changes = CONCAT(changes, 'Nationality, ');
    END IF;
    IF OLD.address != NEW.address THEN
        SET changes = CONCAT(changes, 'Address, ');
    END IF;
    IF (OLD.profile_photo IS NULL AND NEW.profile_photo IS NOT NULL) OR 
       (OLD.profile_photo IS NOT NULL AND NEW.profile_photo IS NULL) OR
       (OLD.profile_photo != NEW.profile_photo) THEN
        SET changes = CONCAT(changes, 'Profile photo, ');
    END IF;
    
    -- Remove trailing comma and space
    IF LENGTH(changes) > 0 THEN
        SET changes = LEFT(changes, LENGTH(changes) - 2);
        
        INSERT INTO activity_log (
            activity_id,
            user_id,
            related_table,
            related_record_id,
            action_type,
            action_description,
            created_at
        ) VALUES (
            CONCAT('actprofileupd_', UNIX_TIMESTAMP(), '_', FLOOR(RAND() * 10000)),
            NEW.user_id,
            'users',
            NEW.user_id,
            'profile_update',
            CONCAT('Updated profile fields: ', changes),
            NOW()
        );
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Stand-in structure for view `v_active_savings_plans`
-- (See below for the actual view)
--
CREATE TABLE `v_active_savings_plans` (
`savings_id` varchar(20)
,`user_id` varchar(20)
,`plan_name` varchar(100)
,`goal_amount` decimal(10,2)
,`saved_amount` decimal(10,2)
,`progress_percentage` decimal(16,2)
,`start_date` date
,`end_date` date
,`duration` varchar(20)
,`is_locked` tinyint(1)
,`monthly_budget` decimal(10,2)
,`created_at` timestamp
,`updated_at` timestamp
);

-- --------------------------------------------------------

--
-- Stand-in structure for view `v_category_income`
-- (See below for the actual view)
--
CREATE TABLE `v_category_income` (
`user_id` varchar(20)
,`category` varchar(50)
,`total_amount` decimal(32,2)
,`transaction_count` bigint(21)
,`avg_amount` decimal(14,6)
,`first_transaction` date
,`last_transaction` date
);

-- --------------------------------------------------------

--
-- Stand-in structure for view `v_category_spending`
-- (See below for the actual view)
--
CREATE TABLE `v_category_spending` (
`user_id` varchar(20)
,`category` varchar(50)
,`total_amount` decimal(32,2)
,`transaction_count` bigint(21)
,`avg_amount` decimal(14,6)
,`first_transaction` date
,`last_transaction` date
);

-- --------------------------------------------------------

--
-- Stand-in structure for view `v_ended_savings_plans`
-- (See below for the actual view)
--
CREATE TABLE `v_ended_savings_plans` (
`savings_id` varchar(20)
,`user_id` varchar(20)
,`plan_name` varchar(100)
,`goal_amount` decimal(10,2)
,`saved_amount` decimal(10,2)
,`progress_percentage` decimal(16,2)
,`start_date` date
,`end_date` date
,`duration` varchar(20)
,`status` varchar(20)
,`created_at` timestamp
,`updated_at` timestamp
);

-- --------------------------------------------------------

--
-- Stand-in structure for view `v_monthly_expenses`
-- (See below for the actual view)
--
CREATE TABLE `v_monthly_expenses` (
`user_id` varchar(20)
,`month` varchar(7)
,`total_expenses` decimal(32,2)
,`transaction_count` bigint(21)
,`avg_expense` decimal(14,6)
,`min_expense` decimal(10,2)
,`max_expense` decimal(10,2)
);

-- --------------------------------------------------------

--
-- Stand-in structure for view `v_monthly_income`
-- (See below for the actual view)
--
CREATE TABLE `v_monthly_income` (
`user_id` varchar(20)
,`month` varchar(7)
,`total_income` decimal(32,2)
,`transaction_count` bigint(21)
,`avg_income` decimal(14,6)
,`min_income` decimal(10,2)
,`max_income` decimal(10,2)
);

-- --------------------------------------------------------

--
-- Stand-in structure for view `v_savings_plans_detail`
-- (See below for the actual view)
--
CREATE TABLE `v_savings_plans_detail` (
`savings_id` varchar(20)
,`user_id` varchar(20)
,`first_name` varchar(50)
,`last_name` varchar(50)
,`plan_name` varchar(100)
,`goal_amount` decimal(10,2)
,`saved_amount` decimal(10,2)
,`remaining_amount` decimal(11,2)
,`progress_percentage` decimal(16,2)
,`start_date` date
,`end_date` date
,`duration` varchar(20)
,`status` varchar(20)
,`is_locked` tinyint(1)
,`monthly_budget` decimal(10,2)
,`created_at` timestamp
,`updated_at` timestamp
,`transaction_count` bigint(21)
,`total_deposits` decimal(32,2)
,`total_withdrawals` decimal(32,2)
);

-- --------------------------------------------------------

--
-- Stand-in structure for view `v_transaction_history`
-- (See below for the actual view)
--
CREATE TABLE `v_transaction_history` (
`transaction_id` varchar(20)
,`savings_id` varchar(20)
,`plan_name` varchar(100)
,`user_id` varchar(20)
,`first_name` varchar(50)
,`last_name` varchar(50)
,`transaction_type` varchar(20)
,`amount` decimal(10,2)
,`date` date
,`created_at` timestamp
,`plan_status` varchar(20)
,`plan_locked` tinyint(1)
);

-- --------------------------------------------------------

--
-- Stand-in structure for view `v_user_activity_timeline`
-- (See below for the actual view)
--
CREATE TABLE `v_user_activity_timeline` (
`activity_id` varchar(40)
,`user_id` varchar(20)
,`first_name` varchar(50)
,`last_name` varchar(50)
,`email` varchar(100)
,`related_table` varchar(50)
,`related_record_id` varchar(30)
,`action_type` varchar(100)
,`action_description` text
,`ip_address` varchar(45)
,`user_agent` varchar(255)
,`created_at` timestamp
);

-- --------------------------------------------------------

--
-- Stand-in structure for view `v_user_financial_summary`
-- (See below for the actual view)
--
CREATE TABLE `v_user_financial_summary` (
`user_id` varchar(20)
,`first_name` varchar(50)
,`last_name` varchar(50)
,`email` varchar(100)
,`total_income` decimal(32,2)
,`total_expenses` decimal(32,2)
,`total_savings` decimal(32,2)
,`total_savings_goals` decimal(32,2)
,`income_count` bigint(21)
,`expense_count` bigint(21)
,`savings_plan_count` bigint(21)
,`net_balance` decimal(33,2)
);

-- --------------------------------------------------------

--
-- Stand-in structure for view `v_user_profiles`
-- (See below for the actual view)
--
CREATE TABLE `v_user_profiles` (
`user_id` varchar(20)
,`first_name` varchar(50)
,`last_name` varchar(50)
,`email` varchar(100)
,`birthday` date
,`phone` varchar(20)
,`gender` varchar(10)
,`nationality` varchar(50)
,`address` varchar(100)
,`profile_photo` text
,`google_id` varchar(255)
,`user_created_at` timestamp
,`settings_id` varchar(20)
,`verified_email` tinyint(1)
,`recovery_email` varchar(100)
,`recovery_email_2` varchar(100)
,`recovery_phone_1` varchar(20)
,`recovery_phone_2` varchar(20)
,`settings_updated_at` timestamp
);

-- --------------------------------------------------------

--
-- Structure for view `v_active_savings_plans`
--
DROP TABLE IF EXISTS `v_active_savings_plans`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_active_savings_plans`  AS SELECT `savings`.`savings_id` AS `savings_id`, `savings`.`user_id` AS `user_id`, `savings`.`plan_name` AS `plan_name`, `savings`.`goal_amount` AS `goal_amount`, `savings`.`saved_amount` AS `saved_amount`, round(`savings`.`saved_amount` / `savings`.`goal_amount` * 100,2) AS `progress_percentage`, `savings`.`start_date` AS `start_date`, `savings`.`end_date` AS `end_date`, `savings`.`duration` AS `duration`, `savings`.`is_locked` AS `is_locked`, `savings`.`monthly_budget` AS `monthly_budget`, `savings`.`created_at` AS `created_at`, `savings`.`updated_at` AS `updated_at` FROM `savings` WHERE `savings`.`status` = 'Active' ORDER BY `savings`.`created_at` DESC ;

-- --------------------------------------------------------

--
-- Structure for view `v_category_income`
--
DROP TABLE IF EXISTS `v_category_income`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_category_income`  AS SELECT `income`.`user_id` AS `user_id`, `income`.`category` AS `category`, sum(`income`.`amount`) AS `total_amount`, count(0) AS `transaction_count`, avg(`income`.`amount`) AS `avg_amount`, min(`income`.`date`) AS `first_transaction`, max(`income`.`date`) AS `last_transaction` FROM `income` WHERE `income`.`category` is not null GROUP BY `income`.`user_id`, `income`.`category` ;

-- --------------------------------------------------------

--
-- Structure for view `v_category_spending`
--
DROP TABLE IF EXISTS `v_category_spending`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_category_spending`  AS SELECT `expenses`.`user_id` AS `user_id`, `expenses`.`category` AS `category`, sum(`expenses`.`amount`) AS `total_amount`, count(0) AS `transaction_count`, avg(`expenses`.`amount`) AS `avg_amount`, min(`expenses`.`date`) AS `first_transaction`, max(`expenses`.`date`) AS `last_transaction` FROM `expenses` WHERE `expenses`.`category` is not null GROUP BY `expenses`.`user_id`, `expenses`.`category` ;

-- --------------------------------------------------------

--
-- Structure for view `v_ended_savings_plans`
--
DROP TABLE IF EXISTS `v_ended_savings_plans`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_ended_savings_plans`  AS SELECT `savings`.`savings_id` AS `savings_id`, `savings`.`user_id` AS `user_id`, `savings`.`plan_name` AS `plan_name`, `savings`.`goal_amount` AS `goal_amount`, `savings`.`saved_amount` AS `saved_amount`, round(`savings`.`saved_amount` / `savings`.`goal_amount` * 100,2) AS `progress_percentage`, `savings`.`start_date` AS `start_date`, `savings`.`end_date` AS `end_date`, `savings`.`duration` AS `duration`, `savings`.`status` AS `status`, `savings`.`created_at` AS `created_at`, `savings`.`updated_at` AS `updated_at` FROM `savings` WHERE `savings`.`status` <> 'Active' ORDER BY `savings`.`end_date` DESC ;

-- --------------------------------------------------------

--
-- Structure for view `v_monthly_expenses`
--
DROP TABLE IF EXISTS `v_monthly_expenses`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_monthly_expenses`  AS SELECT `expenses`.`user_id` AS `user_id`, date_format(`expenses`.`date`,'%Y-%m') AS `month`, sum(`expenses`.`amount`) AS `total_expenses`, count(0) AS `transaction_count`, avg(`expenses`.`amount`) AS `avg_expense`, min(`expenses`.`amount`) AS `min_expense`, max(`expenses`.`amount`) AS `max_expense` FROM `expenses` GROUP BY `expenses`.`user_id`, date_format(`expenses`.`date`,'%Y-%m') ;

-- --------------------------------------------------------

--
-- Structure for view `v_monthly_income`
--
DROP TABLE IF EXISTS `v_monthly_income`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_monthly_income`  AS SELECT `income`.`user_id` AS `user_id`, date_format(`income`.`date`,'%Y-%m') AS `month`, sum(`income`.`amount`) AS `total_income`, count(0) AS `transaction_count`, avg(`income`.`amount`) AS `avg_income`, min(`income`.`amount`) AS `min_income`, max(`income`.`amount`) AS `max_income` FROM `income` GROUP BY `income`.`user_id`, date_format(`income`.`date`,'%Y-%m') ;

-- --------------------------------------------------------

--
-- Structure for view `v_savings_plans_detail`
--
DROP TABLE IF EXISTS `v_savings_plans_detail`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_savings_plans_detail`  AS SELECT `s`.`savings_id` AS `savings_id`, `s`.`user_id` AS `user_id`, `u`.`first_name` AS `first_name`, `u`.`last_name` AS `last_name`, `s`.`plan_name` AS `plan_name`, `s`.`goal_amount` AS `goal_amount`, `s`.`saved_amount` AS `saved_amount`, `s`.`goal_amount`- `s`.`saved_amount` AS `remaining_amount`, round(`s`.`saved_amount` / `s`.`goal_amount` * 100,2) AS `progress_percentage`, `s`.`start_date` AS `start_date`, `s`.`end_date` AS `end_date`, `s`.`duration` AS `duration`, `s`.`status` AS `status`, `s`.`is_locked` AS `is_locked`, `s`.`monthly_budget` AS `monthly_budget`, `s`.`created_at` AS `created_at`, `s`.`updated_at` AS `updated_at`, count(distinct `tl`.`transaction_id`) AS `transaction_count`, coalesce(sum(case when `tl`.`transaction_type` = 'deposit' then `tl`.`amount` else 0 end),0) AS `total_deposits`, coalesce(sum(case when `tl`.`transaction_type` = 'withdraw' then `tl`.`amount` else 0 end),0) AS `total_withdrawals` FROM ((`savings` `s` left join `users` `u` on(`s`.`user_id` = `u`.`user_id`)) left join `transaction_log` `tl` on(`s`.`savings_id` = `tl`.`savings_id`)) GROUP BY `s`.`savings_id`, `s`.`user_id`, `u`.`first_name`, `u`.`last_name`, `s`.`plan_name`, `s`.`goal_amount`, `s`.`saved_amount`, `s`.`start_date`, `s`.`end_date`, `s`.`duration`, `s`.`status`, `s`.`is_locked`, `s`.`monthly_budget`, `s`.`created_at`, `s`.`updated_at` ;

-- --------------------------------------------------------

--
-- Structure for view `v_transaction_history`
--
DROP TABLE IF EXISTS `v_transaction_history`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_transaction_history`  AS SELECT `tl`.`transaction_id` AS `transaction_id`, `tl`.`savings_id` AS `savings_id`, `s`.`plan_name` AS `plan_name`, `s`.`user_id` AS `user_id`, `u`.`first_name` AS `first_name`, `u`.`last_name` AS `last_name`, `tl`.`transaction_type` AS `transaction_type`, `tl`.`amount` AS `amount`, `tl`.`date` AS `date`, `tl`.`created_at` AS `created_at`, `s`.`status` AS `plan_status`, `s`.`is_locked` AS `plan_locked` FROM ((`transaction_log` `tl` join `savings` `s` on(`tl`.`savings_id` = `s`.`savings_id`)) join `users` `u` on(`s`.`user_id` = `u`.`user_id`)) ;

-- --------------------------------------------------------

--
-- Structure for view `v_user_activity_timeline`
--
DROP TABLE IF EXISTS `v_user_activity_timeline`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_user_activity_timeline`  AS SELECT `al`.`activity_id` AS `activity_id`, `al`.`user_id` AS `user_id`, `u`.`first_name` AS `first_name`, `u`.`last_name` AS `last_name`, `u`.`email` AS `email`, `al`.`related_table` AS `related_table`, `al`.`related_record_id` AS `related_record_id`, `al`.`action_type` AS `action_type`, `al`.`action_description` AS `action_description`, `al`.`ip_address` AS `ip_address`, `al`.`user_agent` AS `user_agent`, `al`.`created_at` AS `created_at` FROM (`activity_log` `al` join `users` `u` on(`al`.`user_id` = `u`.`user_id`)) ORDER BY `al`.`created_at` DESC ;

-- --------------------------------------------------------

--
-- Structure for view `v_user_financial_summary`
--
DROP TABLE IF EXISTS `v_user_financial_summary`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_user_financial_summary`  AS SELECT `u`.`user_id` AS `user_id`, `u`.`first_name` AS `first_name`, `u`.`last_name` AS `last_name`, `u`.`email` AS `email`, coalesce(sum(distinct `i`.`amount`),0) AS `total_income`, coalesce(sum(distinct `e`.`amount`),0) AS `total_expenses`, coalesce(sum(distinct `s`.`saved_amount`),0) AS `total_savings`, coalesce(sum(distinct `s`.`goal_amount`),0) AS `total_savings_goals`, count(distinct `i`.`income_id`) AS `income_count`, count(distinct `e`.`expense_id`) AS `expense_count`, count(distinct `s`.`savings_id`) AS `savings_plan_count`, coalesce(sum(distinct `i`.`amount`),0) - coalesce(sum(distinct `e`.`amount`),0) AS `net_balance` FROM (((`users` `u` left join `income` `i` on(`u`.`user_id` = `i`.`user_id`)) left join `expenses` `e` on(`u`.`user_id` = `e`.`user_id`)) left join `savings` `s` on(`u`.`user_id` = `s`.`user_id`)) GROUP BY `u`.`user_id`, `u`.`first_name`, `u`.`last_name`, `u`.`email` ;

-- --------------------------------------------------------

--
-- Structure for view `v_user_profiles`
--
DROP TABLE IF EXISTS `v_user_profiles`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_user_profiles`  AS SELECT `u`.`user_id` AS `user_id`, `u`.`first_name` AS `first_name`, `u`.`last_name` AS `last_name`, `u`.`email` AS `email`, `u`.`birthday` AS `birthday`, `u`.`phone` AS `phone`, `u`.`gender` AS `gender`, `u`.`nationality` AS `nationality`, `u`.`address` AS `address`, `u`.`profile_photo` AS `profile_photo`, `u`.`google_id` AS `google_id`, `u`.`created_at` AS `user_created_at`, `s`.`settings_id` AS `settings_id`, `s`.`verified_email` AS `verified_email`, `s`.`recovery_email` AS `recovery_email`, `s`.`recovery_email_2` AS `recovery_email_2`, `s`.`recovery_phone_1` AS `recovery_phone_1`, `s`.`recovery_phone_2` AS `recovery_phone_2`, `s`.`updated_at` AS `settings_updated_at` FROM (`users` `u` left join `settings` `s` on(`u`.`user_id` = `s`.`user_id`)) ;

--
-- Indexes for dumped tables
--

--
-- Indexes for table `activity_log`
--
ALTER TABLE `activity_log`
  ADD PRIMARY KEY (`activity_id`),
  ADD KEY `idx_user_id` (`user_id`),
  ADD KEY `idx_related_table` (`related_table`),
  ADD KEY `idx_action_type` (`action_type`),
  ADD KEY `idx_created_at` (`created_at`);

--
-- Indexes for table `expenses`
--
ALTER TABLE `expenses`
  ADD PRIMARY KEY (`expense_id`),
  ADD KEY `idx_user_id` (`user_id`),
  ADD KEY `idx_date` (`date`),
  ADD KEY `idx_category` (`category`);

--
-- Indexes for table `income`
--
ALTER TABLE `income`
  ADD PRIMARY KEY (`income_id`),
  ADD KEY `idx_user_id` (`user_id`),
  ADD KEY `idx_date` (`date`),
  ADD KEY `idx_category` (`category`);

--
-- Indexes for table `password_reset_tokens`
--
ALTER TABLE `password_reset_tokens`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `token` (`token`),
  ADD KEY `idx_user_id` (`user_id`),
  ADD KEY `idx_token` (`token`),
  ADD KEY `idx_expires_at` (`expires_at`);

--
-- Indexes for table `savings`
--
ALTER TABLE `savings`
  ADD PRIMARY KEY (`savings_id`),
  ADD KEY `idx_user_id` (`user_id`),
  ADD KEY `idx_status` (`status`);

--
-- Indexes for table `settings`
--
ALTER TABLE `settings`
  ADD PRIMARY KEY (`settings_id`),
  ADD UNIQUE KEY `user_id` (`user_id`),
  ADD KEY `idx_user_id` (`user_id`);

--
-- Indexes for table `transaction_log`
--
ALTER TABLE `transaction_log`
  ADD PRIMARY KEY (`transaction_id`),
  ADD KEY `idx_savings_id` (`savings_id`),
  ADD KEY `idx_date` (`date`),
  ADD KEY `idx_transaction_type` (`transaction_type`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`user_id`),
  ADD UNIQUE KEY `email` (`email`),
  ADD KEY `idx_email` (`email`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `password_reset_tokens`
--
ALTER TABLE `password_reset_tokens`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `activity_log`
--
ALTER TABLE `activity_log`
  ADD CONSTRAINT `activity_log_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE;

--
-- Constraints for table `expenses`
--
ALTER TABLE `expenses`
  ADD CONSTRAINT `expenses_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE;

--
-- Constraints for table `income`
--
ALTER TABLE `income`
  ADD CONSTRAINT `income_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE;

--
-- Constraints for table `password_reset_tokens`
--
ALTER TABLE `password_reset_tokens`
  ADD CONSTRAINT `password_reset_tokens_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE;

--
-- Constraints for table `savings`
--
ALTER TABLE `savings`
  ADD CONSTRAINT `savings_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE;

--
-- Constraints for table `settings`
--
ALTER TABLE `settings`
  ADD CONSTRAINT `settings_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE;

--
-- Constraints for table `transaction_log`
--
ALTER TABLE `transaction_log`
  ADD CONSTRAINT `transaction_log_ibfk_1` FOREIGN KEY (`savings_id`) REFERENCES `savings` (`savings_id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
