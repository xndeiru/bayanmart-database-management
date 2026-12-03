-- ============================================================================
-- BayanMart Regional Supermarket Database
-- CS105 - Information Management
-- MySQL / MariaDB import file for phpMyAdmin
--
-- WARNING:
-- Importing this file recreates the eight BayanMart tables and replaces the
-- sample data in those tables. Use it for a fresh project/demo database.
-- ============================================================================

CREATE DATABASE IF NOT EXISTS bayanmart_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE bayanmart_db;

SET NAMES utf8mb4;
SET SQL_MODE = 'STRICT_TRANS_TABLES,NO_ZERO_DATE,NO_ZERO_IN_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION';

-- Drop child tables first so the file can be imported again safely.
SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS order_details;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS inventory;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS employees;
DROP TABLE IF EXISTS suppliers;
DROP TABLE IF EXISTS branches;
SET FOREIGN_KEY_CHECKS = 1;

-- ============================================================================
-- 1. BRANCHES
-- ============================================================================

CREATE TABLE branches (
    branch_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    branch_name VARCHAR(80) NOT NULL,
    city VARCHAR(60) NOT NULL,
    address VARCHAR(160) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Active',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_branches_status
        CHECK (status IN ('Active', 'Inactive'))
) ENGINE = InnoDB;

-- ============================================================================
-- 2. EMPLOYEES
-- ============================================================================

CREATE TABLE employees (
    employee_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    branch_id INT UNSIGNED NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    role VARCHAR(30) NOT NULL,
    username VARCHAR(50) NOT NULL UNIQUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_employees_branch
        FOREIGN KEY (branch_id) REFERENCES branches (branch_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE = InnoDB;

-- ============================================================================
-- 3. SUPPLIERS
-- ============================================================================

CREATE TABLE suppliers (
    supplier_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    supplier_name VARCHAR(100) NOT NULL,
    contact_no VARCHAR(20),
    email VARCHAR(100),
    address VARCHAR(160),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE = InnoDB;

-- ============================================================================
-- 4. PRODUCTS
-- ============================================================================

CREATE TABLE products (
    product_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    supplier_id INT UNSIGNED NOT NULL,
    sku VARCHAR(30) NOT NULL UNIQUE,
    product_name VARCHAR(120) NOT NULL,
    category VARCHAR(60) NOT NULL,
    unit_price DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    reorder_level INT UNSIGNED NOT NULL DEFAULT 0,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT chk_products_unit_price
        CHECK (unit_price >= 0),
    CONSTRAINT fk_products_supplier
        FOREIGN KEY (supplier_id) REFERENCES suppliers (supplier_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE = InnoDB;

-- ============================================================================
-- 5. INVENTORY
-- One branch can stock many products, but each branch/product pair is unique.
-- ============================================================================

CREATE TABLE inventory (
    inventory_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    branch_id INT UNSIGNED NOT NULL,
    product_id INT UNSIGNED NOT NULL,
    quantity_on_hand INT UNSIGNED NOT NULL DEFAULT 0,
    last_updated TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT uq_inventory_branch_product
        UNIQUE (branch_id, product_id),
    CONSTRAINT fk_inventory_branch
        FOREIGN KEY (branch_id) REFERENCES branches (branch_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_inventory_product
        FOREIGN KEY (product_id) REFERENCES products (product_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE = InnoDB;

-- ============================================================================
-- 6. CUSTOMERS
-- ============================================================================

CREATE TABLE customers (
    customer_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(20),
    email VARCHAR(100),
    loyalty_points INT UNSIGNED NOT NULL DEFAULT 0,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_customers_loyalty_points
        CHECK (loyalty_points >= 0)
) ENGINE = InnoDB;

-- ============================================================================
-- 7. ORDERS
-- ============================================================================

CREATE TABLE orders (
    order_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    branch_id INT UNSIGNED NOT NULL,
    employee_id INT UNSIGNED NOT NULL,
    customer_id INT UNSIGNED NULL,
    order_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    total_amount DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    CONSTRAINT chk_orders_total_amount
        CHECK (total_amount >= 0),
    CONSTRAINT fk_orders_branch
        FOREIGN KEY (branch_id) REFERENCES branches (branch_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_orders_employee
        FOREIGN KEY (employee_id) REFERENCES employees (employee_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_orders_customer
        FOREIGN KEY (customer_id) REFERENCES customers (customer_id)
        ON UPDATE CASCADE
        ON DELETE SET NULL
) ENGINE = InnoDB;

-- ============================================================================
-- 8. ORDER DETAILS
-- Resolves the many-to-many relationship between orders and products.
-- ============================================================================

CREATE TABLE order_details (
    order_detail_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    order_id INT UNSIGNED NOT NULL,
    product_id INT UNSIGNED NOT NULL,
    quantity INT UNSIGNED NOT NULL,
    unit_price DECIMAL(10, 2) NOT NULL,
    line_total DECIMAL(10, 2) NOT NULL,
    CONSTRAINT chk_order_details_quantity
        CHECK (quantity > 0),
    CONSTRAINT chk_order_details_unit_price
        CHECK (unit_price >= 0),
    CONSTRAINT chk_order_details_line_total
        CHECK (line_total >= 0),
    CONSTRAINT fk_order_details_order
        FOREIGN KEY (order_id) REFERENCES orders (order_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_order_details_product
        FOREIGN KEY (product_id) REFERENCES products (product_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE = InnoDB;

-- ============================================================================
-- SAMPLE DATA
-- ============================================================================

INSERT INTO branches
    (branch_id, branch_name, city, address, status)
VALUES
    (1, 'Main Branch', 'Quezon City', 'BayanMart Main Branch', 'Active'),
    (2, 'North Branch', 'Caloocan', 'BayanMart North Branch', 'Active'),
    (3, 'South Branch', 'Pasay', 'BayanMart South Branch', 'Active');

INSERT INTO employees
    (employee_id, branch_id, full_name, role, username)
VALUES
    (1, 1, 'Ana Santos', 'Manager', 'ana.santos'),
    (2, 1, 'Marco Reyes', 'Cashier', 'marco.reyes'),
    (3, 2, 'Lea Cruz', 'Cashier', 'lea.cruz'),
    (4, 3, 'Jose Garcia', 'Supervisor', 'jose.garcia');

INSERT INTO suppliers
    (supplier_id, supplier_name, contact_no, email, address)
VALUES
    (1, 'Pinoy Harvest Trading', '0917-555-0101',
        'harvest@example.com', 'Quezon City'),
    (2, 'AquaPure Distributors', '0918-555-0102',
        'aquapure@example.com', 'Caloocan'),
    (3, 'Daily Needs Wholesale', '0919-555-0103',
        'dailyneeds@example.com', 'Pasay');

INSERT INTO products
    (product_id, supplier_id, sku, product_name, category, unit_price, reorder_level)
VALUES
    (1, 1, 'BM-1001', 'Premium Rice 5kg', 'Grocery', 315.00, 15),
    (2, 2, 'BM-1002', 'Bottled Water 1L', 'Beverages', 22.00, 20),
    (3, 3, 'BM-1003', 'Canned Sardines 155g', 'Grocery', 38.50, 12),
    (4, 3, 'BM-1004', 'Instant Noodles Pack', 'Grocery', 14.00, 25);

INSERT INTO inventory
    (inventory_id, branch_id, product_id, quantity_on_hand)
VALUES
    (1, 1, 1, 48),
    (2, 1, 2, 9),
    (3, 1, 3, 30),
    (4, 2, 1, 25),
    (5, 2, 2, 36),
    (6, 3, 4, 40);

INSERT INTO customers
    (customer_id, full_name, phone, email, loyalty_points)
VALUES
    (1, 'Maria Dela Cruz', '0917-555-0201', 'maria@example.com', 120),
    (2, 'Daniel Santos', '0918-555-0202', 'daniel@example.com', 80),
    (3, 'Carla Mendoza', '0919-555-0203', 'carla@example.com', 45);

INSERT INTO orders
    (order_id, branch_id, employee_id, customer_id, order_date, total_amount)
VALUES
    (1, 1, 2, 1, '2026-11-30 00:00:00', 381.00),
    (2, 2, 3, 2, '2026-12-01 00:00:00', 121.00),
    (3, 3, 4, 3, '2026-12-02 00:00:00', 70.00);

INSERT INTO order_details
    (order_detail_id, order_id, product_id, quantity, unit_price, line_total)
VALUES
    (1, 1, 1, 1, 315.00, 315.00),
    (2, 1, 2, 3, 22.00, 66.00),
    (3, 2, 3, 2, 38.50, 77.00),
    (4, 2, 2, 2, 22.00, 44.00),
    (5, 3, 4, 5, 14.00, 70.00);

-- ============================================================================
-- OPTIONAL READ-ONLY VIEWS FOR THE PHP DASHBOARD
-- ============================================================================

CREATE OR REPLACE VIEW product_inventory_summary AS
SELECT
    p.product_id,
    p.sku,
    p.product_name,
    p.category,
    p.unit_price,
    p.reorder_level,
    COALESCE(SUM(i.quantity_on_hand), 0) AS total_quantity_on_hand,
    CASE
        WHEN COALESCE(SUM(i.quantity_on_hand), 0) <= p.reorder_level
            THEN 'Low Stock'
        ELSE 'In Stock'
    END AS stock_status
FROM products AS p
LEFT JOIN inventory AS i ON i.product_id = p.product_id
GROUP BY
    p.product_id,
    p.sku,
    p.product_name,
    p.category,
    p.unit_price,
    p.reorder_level;

CREATE OR REPLACE VIEW order_totals_check AS
SELECT
    o.order_id,
    o.order_date,
    o.total_amount AS stored_total,
    COALESCE(SUM(od.line_total), 0.00) AS calculated_total,
    CASE
        WHEN o.total_amount = COALESCE(SUM(od.line_total), 0.00)
            THEN 'OK'
        ELSE 'CHECK TOTAL'
    END AS total_status
FROM orders AS o
LEFT JOIN order_details AS od ON od.order_id = o.order_id
GROUP BY o.order_id, o.order_date, o.total_amount;

-- End of BayanMart database import file.
