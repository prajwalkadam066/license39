-- =================================================
-- COMPLETE MYSQL DATABASE SETUP SCRIPT
-- License Management System - LicenseHub Enterprise
-- Updated: October 28, 2025
-- Based on Current Production Schema with All Fixes
-- =================================================

-- Database Configuration (Run these if creating new database)
-- CREATE DATABASE cybaemtechnet_LMS_Project CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
-- USE cybaemtechnet_LMS_Project;

-- Use your database
-- IMPORTANT: Change the database name below to match your database
-- USE cybaemtechnet_LMS_Project;

-- =================================================
-- DROP TABLES (for clean setup - use with caution!)
-- =================================================
-- WARNING: This will delete ALL existing data!
-- Comment out this section if you want to keep existing data
DROP TABLE IF EXISTS license_usage_logs;
DROP TABLE IF EXISTS notification_settings;
DROP TABLE IF EXISTS email_notifications;
DROP TABLE IF EXISTS license_allocations;
DROP TABLE IF EXISTS license_purchases;
DROP TABLE IF EXISTS tools;
DROP TABLE IF EXISTS vendors;
DROP TABLE IF EXISTS clients;
DROP TABLE IF EXISTS currencies;
DROP TABLE IF EXISTS users;

-- =================================================
-- 1. USERS TABLE
-- Authentication and user management
-- =================================================
CREATE TABLE users (
    id CHAR(36) PRIMARY KEY DEFAULT (UUID()),
    email VARCHAR(255) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    role ENUM('admin', 'accounts', 'user') NOT NULL DEFAULT 'user',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_users_email (email),
    INDEX idx_users_role (role)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =================================================
-- 2. CURRENCIES TABLE
-- Multi-currency support with exchange rates
-- =================================================
CREATE TABLE currencies (
    id CHAR(36) PRIMARY KEY DEFAULT (UUID()),
    code VARCHAR(10) NOT NULL UNIQUE,
    name VARCHAR(100) NOT NULL,
    symbol VARCHAR(10) NOT NULL,
    exchange_rate_to_inr DECIMAL(10,4) NOT NULL DEFAULT 1.0000,
    is_default BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_currencies_code (code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =================================================
-- 3. CLIENTS TABLE
-- Customer/client information with GST details
-- =================================================
CREATE TABLE clients (
    id CHAR(36) PRIMARY KEY DEFAULT (UUID()),
    serial_no INT AUTO_INCREMENT UNIQUE,
    user_id CHAR(36) NOT NULL,
    name VARCHAR(255) NOT NULL,
    contact_person VARCHAR(255),
    phone VARCHAR(50),
    email VARCHAR(255),
    address TEXT,
    company_name VARCHAR(255),
    gst_treatment VARCHAR(100),
    source_of_supply VARCHAR(100),
    gst VARCHAR(15),
    currency_id CHAR(36),
    mode_of_payment VARCHAR(100),
    amount DECIMAL(15,2),
    quantity INT,
    status ENUM('active', 'inactive') DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (currency_id) REFERENCES currencies(id) ON DELETE SET NULL,
    INDEX idx_clients_user_id (user_id),
    INDEX idx_clients_name (name),
    INDEX idx_clients_email (email),
    INDEX idx_clients_gst (gst)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =================================================
-- 4. VENDORS TABLE
-- Vendor/supplier information with GST details
-- =================================================
CREATE TABLE vendors (
    id CHAR(36) PRIMARY KEY DEFAULT (UUID()),
    name VARCHAR(255) NOT NULL,
    contact_person VARCHAR(255),
    email VARCHAR(255),
    phone VARCHAR(50),
    address TEXT,
    company_name VARCHAR(255),
    gst_treatment VARCHAR(100),
    source_of_supply VARCHAR(100),
    gst VARCHAR(15),
    currency_id CHAR(36),
    mode_of_payment VARCHAR(100),
    amount DECIMAL(15,2),
    quantity INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (currency_id) REFERENCES currencies(id) ON DELETE SET NULL,
    INDEX idx_vendors_name (name),
    INDEX idx_vendors_email (email),
    INDEX idx_vendors_gst (gst)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =================================================
-- 5. TOOLS TABLE
-- Software tools catalog
-- =================================================
CREATE TABLE tools (
    id CHAR(36) PRIMARY KEY DEFAULT (UUID()),
    name VARCHAR(255) NOT NULL,
    description TEXT,
    vendor VARCHAR(255),
    cost_per_user DECIMAL(10,2) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_tools_name (name),
    INDEX idx_tools_vendor (vendor)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =================================================
-- 6. LICENSE PURCHASES TABLE
-- Core license tracking with complete vendor details
-- CRITICAL: tool_name column is NOT NULL (required field)
-- =================================================
CREATE TABLE license_purchases (
    id CHAR(36) PRIMARY KEY DEFAULT (UUID()),
    user_id CHAR(36),
    client_id CHAR(36),
    tool_name VARCHAR(255) NOT NULL,
    make VARCHAR(255),
    model VARCHAR(255),
    version VARCHAR(100),
    vendor VARCHAR(255),
    contact_person VARCHAR(255),
    email VARCHAR(255),
    phone VARCHAR(50),
    company VARCHAR(255),
    address TEXT,
    gst_treatment VARCHAR(100),
    source_of_supply VARCHAR(100),
    gst VARCHAR(15),
    cost_per_user DECIMAL(10,2) NOT NULL,
    quantity INT NOT NULL DEFAULT 1,
    total_cost DECIMAL(10,2) NOT NULL,
    total_cost_inr DECIMAL(10,2),
    purchase_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    expiration_date TIMESTAMP NOT NULL,
    invoice_no VARCHAR(100),
    serial_no VARCHAR(255) UNIQUE,
    currency_code VARCHAR(10) DEFAULT 'INR',
    original_amount DECIMAL(10,2),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL,
    FOREIGN KEY (client_id) REFERENCES clients(id) ON DELETE SET NULL,
    INDEX idx_license_purchases_user_id (user_id),
    INDEX idx_license_purchases_client_id (client_id),
    INDEX idx_license_purchases_tool_name (tool_name),
    INDEX idx_license_purchases_vendor (vendor),
    INDEX idx_license_purchases_expiration (expiration_date),
    INDEX idx_license_purchases_serial_no (serial_no),
    INDEX idx_license_purchases_invoice_no (invoice_no)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =================================================
-- 7. LICENSE ALLOCATIONS TABLE
-- License assignment tracking
-- =================================================
CREATE TABLE license_allocations (
    id CHAR(36) PRIMARY KEY DEFAULT (UUID()),
    purchase_id CHAR(36),
    assigned_to VARCHAR(255) NOT NULL,
    allocated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status ENUM('active', 'revoked', 'expired') NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (purchase_id) REFERENCES license_purchases(id) ON DELETE CASCADE,
    INDEX idx_license_allocations_purchase_id (purchase_id),
    INDEX idx_license_allocations_status (status),
    INDEX idx_license_allocations_assigned_to (assigned_to)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =================================================
-- 8. EMAIL NOTIFICATIONS TABLE
-- Email notification history with full details
-- Includes all notification types: 45, 30, 15, 7, 5, 1, 0 days
-- =================================================
CREATE TABLE email_notifications (
    id CHAR(36) PRIMARY KEY DEFAULT (UUID()),
    user_id CHAR(36),
    license_id CHAR(36),
    notification_type ENUM('45_days', '30_days', '15_days', '7_days', '5_days', '1_day', '0_days', 'expired') NOT NULL,
    email_sent_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    email_status ENUM('sent', 'failed', 'pending') NOT NULL DEFAULT 'sent',
    email_subject VARCHAR(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
    email_body TEXT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
    recipient_email VARCHAR(255),
    tool_name VARCHAR(255),
    vendor VARCHAR(255),
    expiration_date TIMESTAMP NULL,
    client_name VARCHAR(255),
    client_email VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (license_id) REFERENCES license_purchases(id) ON DELETE CASCADE,
    INDEX idx_email_notifications_user_id (user_id),
    INDEX idx_email_notifications_license_id (license_id),
    INDEX idx_email_notifications_type (notification_type),
    INDEX idx_email_notifications_status (email_status),
    INDEX idx_email_notifications_sent_at (email_sent_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =================================================
-- 9. NOTIFICATION SETTINGS TABLE
-- User notification preferences with all notification intervals
-- Includes: 45, 30, 15, 7, 5, 1, 0 days before expiration
-- =================================================
CREATE TABLE notification_settings (
    id CHAR(36) PRIMARY KEY DEFAULT (UUID()),
    user_id CHAR(36) UNIQUE,
    email_notifications_enabled BOOLEAN DEFAULT TRUE,
    notify_45_days BOOLEAN DEFAULT TRUE,
    notify_30_days BOOLEAN DEFAULT TRUE,
    notify_15_days BOOLEAN DEFAULT TRUE,
    notify_7_days BOOLEAN DEFAULT TRUE,
    notify_5_days BOOLEAN DEFAULT TRUE,
    notify_1_day BOOLEAN DEFAULT TRUE,
    notify_0_days BOOLEAN DEFAULT TRUE,
    notification_time TIME DEFAULT '09:00:00',
    timezone VARCHAR(50) DEFAULT 'UTC',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_notification_settings_user_id (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =================================================
-- 10. LICENSE USAGE LOGS TABLE
-- Track license usage and access
-- =================================================
CREATE TABLE license_usage_logs (
    id CHAR(36) PRIMARY KEY DEFAULT (UUID()),
    license_id CHAR(36),
    user_id CHAR(36),
    ip_address VARCHAR(45),
    user_agent TEXT,
    accessed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (license_id) REFERENCES license_purchases(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL,
    INDEX idx_license_usage_logs_license_id (license_id),
    INDEX idx_license_usage_logs_user_id (user_id),
    INDEX idx_license_usage_logs_accessed_at (accessed_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =================================================
-- INSERT DEFAULT DATA
-- =================================================

-- Insert Default Users
-- Password: "password" for all users (hashed with bcrypt)
-- IMPORTANT: Change these passwords immediately after first login!
INSERT INTO users (id, email, password, role) VALUES 
(UUID(), 'rohan.bhosale@cybaemtech.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'admin'),
(UUID(), 'accounts@cybaemtech.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'accounts'),
(UUID(), 'user@cybaemtech.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'user');

-- Insert Default Currencies with Current Exchange Rates (as of October 2025)
INSERT INTO currencies (id, code, name, symbol, exchange_rate_to_inr, is_default) VALUES 
(UUID(), 'INR', 'Indian Rupee', '₹', 1.0000, TRUE),
(UUID(), 'USD', 'US Dollar', '$', 88.2500, FALSE),
(UUID(), 'EUR', 'Euro', '€', 96.5000, FALSE),
(UUID(), 'GBP', 'British Pound', '£', 113.5000, FALSE),
(UUID(), 'AED', 'UAE Dirham', 'د.إ', 24.0200, FALSE),
(UUID(), 'JPY', 'Japanese Yen', '¥', 0.5850, FALSE),
(UUID(), 'SGD', 'Singapore Dollar', 'S$', 66.2000, FALSE),
(UUID(), 'CAD', 'Canadian Dollar', 'C$', 64.5000, FALSE),
(UUID(), 'AUD', 'Australian Dollar', 'A$', 57.8000, FALSE),
(UUID(), 'CHF', 'Swiss Franc', 'CHF', 102.5000, FALSE);

-- Insert Default Notification Settings for Admin User
-- This ensures notifications work immediately after setup
INSERT INTO notification_settings (id, user_id, email_notifications_enabled, notify_45_days, notify_30_days, notify_15_days, notify_7_days, notify_5_days, notify_1_day, notify_0_days)
SELECT 
    UUID(),
    id,
    TRUE,
    TRUE,
    TRUE,
    TRUE,
    TRUE,
    TRUE,
    TRUE,
    TRUE
FROM users 
WHERE email = 'rohan.bhosale@cybaemtech.com' 
LIMIT 1;

-- =================================================
-- VERIFY SETUP
-- =================================================

-- Show all created tables
SHOW TABLES;

-- Show record counts
SELECT 'users' as table_name, COUNT(*) as record_count FROM users
UNION ALL
SELECT 'currencies', COUNT(*) FROM currencies
UNION ALL
SELECT 'clients', COUNT(*) FROM clients
UNION ALL
SELECT 'vendors', COUNT(*) FROM vendors
UNION ALL
SELECT 'tools', COUNT(*) FROM tools
UNION ALL
SELECT 'license_purchases', COUNT(*) FROM license_purchases
UNION ALL
SELECT 'license_allocations', COUNT(*) FROM license_allocations
UNION ALL
SELECT 'email_notifications', COUNT(*) FROM email_notifications
UNION ALL
SELECT 'notification_settings', COUNT(*) FROM notification_settings
UNION ALL
SELECT 'license_usage_logs', COUNT(*) FROM license_usage_logs;

-- =================================================
-- DEFAULT LOGIN CREDENTIALS
-- =================================================
-- Admin Account:
--   Email: rohan.bhosale@cybaemtech.com
--   Password: password
-- 
-- Accounts Account:
--   Email: accounts@cybaemtech.com  
--   Password: password
--
-- User Account:
--   Email: user@cybaemtech.com  
--   Password: password
--
-- ⚠️ CRITICAL: Change these passwords immediately after first login!
-- Use a strong password with at least 12 characters, including
-- uppercase, lowercase, numbers, and special characters.
-- =================================================

-- =================================================
-- IMPORTANT NOTES AND FEATURES
-- =================================================
-- 1. UTF8MB4 Character Set: Full Unicode support including emojis
-- 2. UUID Primary Keys: CHAR(36) for globally unique identifiers
-- 3. Auto-increment Serial Number: Clients table has serial_no for easy reference
-- 4. GST Support: VARCHAR(15) to support all Indian GST number formats
-- 5. Notification Intervals: 45, 30, 15, 7, 5, 1, 0 days before expiration
-- 6. Foreign Keys: Proper CASCADE and SET NULL rules for data integrity
-- 7. Auto-update Timestamps: All tables have updated_at auto-update
-- 8. Optimized Indexes: For common query patterns and performance
-- 9. Multi-currency: Support for 10 major currencies with exchange rates
-- 10. Email Tracking: Complete email notification history with status
-- 
-- =================================================
-- KNOWN ISSUES FIXED IN THIS VERSION
-- =================================================
-- ✅ FIXED: "Column 'tool_name' cannot be null" error
--    - tool_name is now explicitly NOT NULL in license_purchases
--    - Server code uses nullish coalescing (??) instead of logical OR (||)
--
-- ✅ FIXED: Missing notification types
--    - Added 45_days and 7_days to notification enums
--
-- ✅ FIXED: Missing indexes
--    - Added indexes for email, invoice_no, and other commonly queried fields
--
-- ✅ FIXED: Missing serial_no in clients table
--    - Auto-increment serial_no now included in default schema
-- 
-- =================================================
-- POST-INSTALLATION STEPS
-- =================================================
-- 1. Change default passwords immediately
-- 2. Configure MySQL environment variables:
--    - MYSQL_HOST
--    - MYSQL_USER
--    - MYSQL_PASSWORD
--    - MYSQL_DATABASE
-- 3. Test database connection from your application
-- 4. Import any existing data if migrating from another system
-- 5. Set up automated backups for production use
-- 6. Configure email settings for notifications
-- 7. Update currency exchange rates regularly (or use API)
-- 8. Review and adjust notification settings per user
-- 
-- =================================================
-- MAINTENANCE COMMANDS
-- =================================================
-- 
-- Check database size:
-- SELECT table_name, 
--        ROUND(((data_length + index_length) / 1024 / 1024), 2) AS `Size (MB)` 
-- FROM information_schema.TABLES 
-- WHERE table_schema = 'cybaemtechnet_LMS_Project' 
-- ORDER BY (data_length + index_length) DESC;
--
-- Optimize all tables:
-- OPTIMIZE TABLE users, clients, vendors, tools, license_purchases, 
--                license_allocations, email_notifications, 
--                notification_settings, license_usage_logs, currencies;
--
-- Check for missing indexes:
-- SELECT DISTINCT
--     TABLE_NAME,
--     COLUMN_NAME
-- FROM INFORMATION_SCHEMA.COLUMNS
-- WHERE TABLE_SCHEMA = 'cybaemtechnet_LMS_Project'
--     AND COLUMN_NAME LIKE '%_id'
--     AND COLUMN_NAME NOT IN (
--         SELECT COLUMN_NAME
--         FROM INFORMATION_SCHEMA.STATISTICS
--         WHERE TABLE_SCHEMA = 'cybaemtechnet_LMS_Project'
--     );
--
-- =================================================
-- END OF SETUP SCRIPT
-- =================================================
