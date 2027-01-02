-- ============================================================================
-- Cafeteria Order System — Vendor, Menu Catalog & Inventory SQL (Team Haikal)
-- Branch: haikal | Package: com.cafeteria.vendor
-- Requires: database/auth_users.sql (for vendors.owner_id -> users.user_id)
-- Note: stock_logs.order_id is intentionally nullable with NO hard FK until
--       Team Awliya merges the Phase 2 orders table.
-- ============================================================================

CREATE DATABASE IF NOT EXISTS cafeteria_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_ai_ci;

USE cafeteria_db;

-- ----------------------------------------------------------------------------
-- Part A (Phase 1): Vendor & Menu Catalog
-- ----------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS vendors (
    vendor_id   VARCHAR(36)  NOT NULL,
    owner_id    VARCHAR(36)  DEFAULT NULL,
    vendor_name VARCHAR(120) NOT NULL,
    is_open     TINYINT(1)   NOT NULL DEFAULT 1,
    created_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (vendor_id),
    KEY idx_vendors_owner (owner_id),
    CONSTRAINT fk_vendors_owner
        FOREIGN KEY (owner_id) REFERENCES users (user_id)
        ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- If upgrading an existing local categories table created earlier, run:
--   ALTER TABLE categories
--       DROP INDEX uq_categories_name,
--       ADD COLUMN vendor_id VARCHAR(36) DEFAULT NULL
--           COMMENT 'NULL = shared cafeteria category; non-NULL = custom stall category'
--           AFTER category_id,
--       ADD KEY idx_categories_vendor (vendor_id),
--       ADD UNIQUE KEY uq_categories_vendor_name (vendor_id, category_name),
--       ADD CONSTRAINT fk_categories_vendor
--           FOREIGN KEY (vendor_id) REFERENCES vendors (vendor_id) ON DELETE CASCADE;
CREATE TABLE IF NOT EXISTS categories (
    category_id   VARCHAR(36) NOT NULL,
    vendor_id     VARCHAR(36) DEFAULT NULL COMMENT 'NULL = shared cafeteria category; non-NULL = custom stall category',
    category_name VARCHAR(80) NOT NULL,
    PRIMARY KEY (category_id),
    KEY idx_categories_vendor (vendor_id),
    UNIQUE KEY uq_categories_vendor_name (vendor_id, category_name),
    CONSTRAINT fk_categories_vendor
        FOREIGN KEY (vendor_id) REFERENCES vendors (vendor_id)
        ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- If upgrading an existing local menu_items table created earlier, run:
--   ALTER TABLE menu_items
--       ADD COLUMN image_data MEDIUMBLOB DEFAULT NULL,
--       ADD COLUMN image_type VARCHAR(50) DEFAULT NULL;
CREATE TABLE IF NOT EXISTS menu_items (
    item_id             VARCHAR(36)    NOT NULL,
    vendor_id           VARCHAR(36)    NOT NULL,
    category_id         VARCHAR(36)    NOT NULL,
    item_name           VARCHAR(120)   NOT NULL,
    price               DECIMAL(10, 2) NOT NULL,
    description         TEXT           DEFAULT NULL,
    availability_status VARCHAR(20)    NOT NULL DEFAULT 'AVAILABLE',
    image_data          MEDIUMBLOB     DEFAULT NULL,
    image_type          VARCHAR(50)    DEFAULT NULL,
    PRIMARY KEY (item_id),
    KEY idx_menu_items_vendor (vendor_id),
    KEY idx_menu_items_category (category_id),
    CONSTRAINT fk_menu_items_vendor
        FOREIGN KEY (vendor_id) REFERENCES vendors (vendor_id)
        ON DELETE CASCADE,
    CONSTRAINT fk_menu_items_category
        FOREIGN KEY (category_id) REFERENCES categories (category_id)
        ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ----------------------------------------------------------------------------
-- Part B (Phase 3): Inventory, Stock Logs & Low-Stock Alerts
-- ----------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS inventory (
    inventory_id    VARCHAR(36) NOT NULL,
    item_id         VARCHAR(36) NOT NULL,
    vendor_id       VARCHAR(36) NOT NULL,
    current_stock   INT         NOT NULL DEFAULT 0,
    min_stock_level INT         NOT NULL DEFAULT 5,
    PRIMARY KEY (inventory_id),
    UNIQUE KEY uq_inventory_item (item_id),
    KEY idx_inventory_vendor (vendor_id),
    CONSTRAINT fk_inventory_item
        FOREIGN KEY (item_id) REFERENCES menu_items (item_id)
        ON DELETE CASCADE,
    CONSTRAINT fk_inventory_vendor
        FOREIGN KEY (vendor_id) REFERENCES vendors (vendor_id)
        ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS stock_logs (
    log_id           VARCHAR(36)  NOT NULL,
    inventory_id     VARCHAR(36)  NOT NULL,
    order_id         VARCHAR(36)  DEFAULT NULL,
    change_type      VARCHAR(30)  NOT NULL,
    quantity_changed INT          NOT NULL,
    reason           VARCHAR(200) DEFAULT NULL,
    created_at       DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (log_id),
    KEY idx_stock_logs_inventory (inventory_id),
    KEY idx_stock_logs_order (order_id),
    CONSTRAINT fk_stock_logs_inventory
        FOREIGN KEY (inventory_id) REFERENCES inventory (inventory_id)
        ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS low_stock_alerts (
    alert_id      VARCHAR(36)  NOT NULL,
    inventory_id  VARCHAR(36)  NOT NULL,
    alert_message VARCHAR(255) NOT NULL,
    status        VARCHAR(20)  NOT NULL DEFAULT 'ACTIVE',
    created_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    resolved_at   DATETIME     DEFAULT NULL,
    PRIMARY KEY (alert_id),
    KEY idx_low_stock_alerts_inventory (inventory_id),
    KEY idx_low_stock_alerts_status (status),
    CONSTRAINT fk_low_stock_alerts_inventory
        FOREIGN KEY (inventory_id) REFERENCES inventory (inventory_id)
        ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ----------------------------------------------------------------------------
-- Seed Sample Data (Deterministic IDs for cross-team testing)
-- Demo vendor logins (password: 123456): selera, noodle, kopi
-- ----------------------------------------------------------------------------

INSERT IGNORE INTO users (user_id, username, email, phone_no, password, role, account_status, is_verified) VALUES
    ('U-VND001', 'selera', 'selera@cafeteria.local', '0121111001', '123456', 'VENDOR', 'ACTIVE', 1),
    ('U-VND002', 'noodle', 'noodle@cafeteria.local', '0121111002', '123456', 'VENDOR', 'ACTIVE', 1),
    ('U-VND003', 'kopi',   'kopi@cafeteria.local',   '0121111003', '123456', 'VENDOR', 'ACTIVE', 1);

INSERT IGNORE INTO vendors (vendor_id, owner_id, vendor_name, is_open) VALUES
    ('VND-001', 'U-VND001', 'Warung Selera Kampus', 1),
    ('VND-002', 'U-VND002', 'Noodle Express',       1),
    ('VND-003', 'U-VND003', 'Kopi & Chill',         1);

UPDATE vendors SET owner_id = 'U-VND001' WHERE vendor_id = 'VND-001' AND owner_id IS NULL;
UPDATE vendors SET owner_id = 'U-VND002' WHERE vendor_id = 'VND-002' AND owner_id IS NULL;
UPDATE vendors SET owner_id = 'U-VND003' WHERE vendor_id = 'VND-003' AND owner_id IS NULL;

INSERT IGNORE INTO categories (category_id, vendor_id, category_name) VALUES
    ('CAT-001', NULL, 'Rice & Mains'),
    ('CAT-002', NULL, 'Noodles'),
    ('CAT-003', NULL, 'Beverages'),
    ('CAT-004', NULL, 'Snacks & Sides'),
    ('CAT-005', NULL, 'Desserts');

INSERT IGNORE INTO menu_items (item_id, vendor_id, category_id, item_name, price, description, availability_status) VALUES
    ('ITM-001', 'VND-001', 'CAT-001', 'Nasi Lemak Ayam Goreng', 8.50,  'Coconut rice with crispy fried chicken, sambal, egg, and anchovies.', 'AVAILABLE'),
    ('ITM-002', 'VND-001', 'CAT-001', 'Nasi Ayam Penyet',       9.50,  'Smashed fried chicken served with spicy sambal and steamed rice.',      'AVAILABLE'),
    ('ITM-003', 'VND-002', 'CAT-002', 'Mee Goreng Mamak',       7.00,  'Wok-fried yellow noodles with egg, tofu, and spicy soy sauce.',         'AVAILABLE'),
    ('ITM-004', 'VND-002', 'CAT-002', 'Laksa Sarawak',          10.00, 'Aromatic spice broth with rice vermicelli, chicken, and prawns.',       'AVAILABLE'),
    ('ITM-005', 'VND-003', 'CAT-003', 'Iced Kopi Latte',        6.50,  'Freshly brewed local espresso over chilled milk and ice.',              'AVAILABLE'),
    ('ITM-006', 'VND-003', 'CAT-004', 'Karipap Pusing (3 pcs)', 4.50,  'Crispy spiral curry puffs filled with spiced potato and chicken.',      'AVAILABLE');

INSERT IGNORE INTO inventory (inventory_id, item_id, vendor_id, current_stock, min_stock_level) VALUES
    ('INV-001', 'ITM-001', 'VND-001', 25, 5),
    ('INV-002', 'ITM-002', 'VND-001', 20, 5),
    ('INV-003', 'ITM-003', 'VND-002', 18, 5),
    ('INV-004', 'ITM-004', 'VND-002', 15, 5),
    ('INV-005', 'ITM-005', 'VND-003', 3,  5),
    ('INV-006', 'ITM-006', 'VND-003', 30, 5);

INSERT IGNORE INTO stock_logs (log_id, inventory_id, order_id, change_type, quantity_changed, reason) VALUES
    ('LOG-001', 'INV-001', NULL, 'RESTOCK', 25, 'Initial opening stock'),
    ('LOG-002', 'INV-005', NULL, 'DEDUCT',  -7, 'Morning peak sales (sample)');

INSERT IGNORE INTO low_stock_alerts (alert_id, inventory_id, alert_message, status, resolved_at) VALUES
    ('ALT-001', 'INV-005', 'Low stock: Iced Kopi Latte has 3 left (min: 5).', 'ACTIVE', NULL);
