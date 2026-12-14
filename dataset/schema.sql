-- ============================================================
-- Piece 5: SQL Database Reporting Pack
-- Normalised MySQL 8 schema built from Piece 1 retail sample data
-- Bangladeshi retail chain, 1 Jan 2024 - 31 Dec 2025, amounts in BDT
-- Sample data for portfolio demonstration; not real client data.
--
-- Run this file first, then load_data.sql.
-- WARNING: the DROP TABLE statements below delete any existing
-- tables with these names in the bd_retail_sales database.
-- ============================================================

CREATE DATABASE IF NOT EXISTS bd_retail_sales
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_ai_ci;

USE bd_retail_sales;

SET NAMES utf8mb4;

DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS stores;
DROP TABLE IF EXISTS customers;

-- ------------------------------------------------------------
-- Dimension / reference tables
-- ------------------------------------------------------------

CREATE TABLE customers (
    customer_id   INT UNSIGNED NOT NULL,
    customer_name VARCHAR(100) NOT NULL,
    gender        ENUM('Male', 'Female') NOT NULL,
    age_group     VARCHAR(10) NOT NULL,
    city          VARCHAR(50) NOT NULL,
    signup_date   DATE NOT NULL,
    PRIMARY KEY (customer_id),
    KEY idx_customers_city (city),
    KEY idx_customers_signup_date (signup_date)
) ENGINE = InnoDB
  DEFAULT CHARACTER SET = utf8mb4
  COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE products (
    product_id   INT UNSIGNED NOT NULL,
    product_name VARCHAR(255) NOT NULL,
    category     VARCHAR(50) NOT NULL,
    subcategory  VARCHAR(50) NOT NULL,
    brand        VARCHAR(50) NOT NULL,
    cost_price   DECIMAL(10, 2) NOT NULL,
    list_price   DECIMAL(10, 2) NOT NULL,
    PRIMARY KEY (product_id),
    KEY idx_products_category (category),
    KEY idx_products_brand (brand),
    CONSTRAINT chk_products_cost_price_nonnegative
        CHECK (cost_price >= 0),
    CONSTRAINT chk_products_list_price_nonnegative
        CHECK (list_price >= 0),
    CONSTRAINT chk_products_list_price_covers_cost
        CHECK (list_price >= cost_price)
) ENGINE = InnoDB
  DEFAULT CHARACTER SET = utf8mb4
  COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE stores (
    store_id   INT UNSIGNED NOT NULL,
    store_name VARCHAR(100) NOT NULL,
    city       VARCHAR(50) NOT NULL,
    region     VARCHAR(50) NOT NULL,
    PRIMARY KEY (store_id),
    UNIQUE KEY uq_stores_store_name (store_name),
    KEY idx_stores_region (region),
    KEY idx_stores_city (city)
) ENGINE = InnoDB
  DEFAULT CHARACTER SET = utf8mb4
  COLLATE = utf8mb4_0900_ai_ci;

-- ------------------------------------------------------------
-- Transaction tables
-- One orders row is one basket; one order_items row is one
-- product line inside that basket.
-- ------------------------------------------------------------

CREATE TABLE orders (
    order_id       INT UNSIGNED NOT NULL AUTO_INCREMENT,
    order_date     DATE NOT NULL,
    customer_id    INT UNSIGNED NOT NULL,
    store_id       INT UNSIGNED NOT NULL,
    payment_method ENUM('Cash', 'Card', 'bKash', 'Nagad') NOT NULL,
    PRIMARY KEY (order_id),
    KEY idx_orders_order_date (order_date),
    KEY idx_orders_customer_id (customer_id),
    KEY idx_orders_store_id (store_id),
    KEY idx_orders_customer_date (customer_id, order_date),
    KEY idx_orders_store_date (store_id, order_date),
    CONSTRAINT fk_orders_customer
        FOREIGN KEY (customer_id) REFERENCES customers (customer_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_orders_store
        FOREIGN KEY (store_id) REFERENCES stores (store_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE = InnoDB
  DEFAULT CHARACTER SET = utf8mb4
  COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE order_items (
    order_item_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    order_id      INT UNSIGNED NOT NULL,
    product_id    INT UNSIGNED NOT NULL,
    quantity      INT UNSIGNED NOT NULL,
    unit_price    DECIMAL(10, 2) NOT NULL,
    discount_pct  DECIMAL(5, 2) NOT NULL DEFAULT 0.00,
    -- discount_pct is a percentage: 10 means 10% off.
    line_revenue  DECIMAL(12, 2) GENERATED ALWAYS AS
        (quantity * unit_price * (1 - discount_pct / 100)) STORED,
    PRIMARY KEY (order_item_id),
    KEY idx_order_items_order_id (order_id),
    KEY idx_order_items_product_id (product_id),
    CONSTRAINT fk_order_items_order
        FOREIGN KEY (order_id) REFERENCES orders (order_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_order_items_product
        FOREIGN KEY (product_id) REFERENCES products (product_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT chk_order_items_quantity_positive
        CHECK (quantity > 0),
    CONSTRAINT chk_order_items_unit_price_nonnegative
        CHECK (unit_price >= 0),
    CONSTRAINT chk_order_items_discount_pct_range
        CHECK (discount_pct >= 0 AND discount_pct <= 100)
) ENGINE = InnoDB
  DEFAULT CHARACTER SET = utf8mb4
  COLLATE = utf8mb4_0900_ai_ci;
