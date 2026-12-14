-- ============================================================
-- Piece 5: load the CSV files into bd_retail_sales
-- Run schema.sql first.
--
-- BEFORE RUNNING:
-- 1. Replace YOUR_FOLDER_PATH in every file path below with the
--    full path of the folder containing the five CSV files.
--    On Windows use forward slashes, for example:
--    'C:/Users/YourName/Downloads/05-sql-reporting-pack/customers.csv'
-- 2. LOAD DATA LOCAL INFILE must be allowed on both sides:
--    - MySQL server: local_infile = ON
--      (check with: SHOW VARIABLES LIKE 'local_infile';)
--    - MySQL Workbench connection: enable
--      "Allow LOAD DATA LOCAL INFILE" in the connection's
--      Advanced settings, then reconnect.
--    See README-database.md for the step-by-step version.
--
-- The files are loaded in foreign-key order:
-- customers, products, stores, orders, then order_items.
-- ============================================================

USE bd_retail_sales;

SET NAMES utf8mb4;

LOAD DATA LOCAL INFILE 'YOUR_FOLDER_PATH/customers.csv'
INTO TABLE customers
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(customer_id, customer_name, gender, age_group, city, signup_date);

LOAD DATA LOCAL INFILE 'YOUR_FOLDER_PATH/products.csv'
INTO TABLE products
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(product_id, product_name, category, subcategory, brand, cost_price, list_price);

LOAD DATA LOCAL INFILE 'YOUR_FOLDER_PATH/stores.csv'
INTO TABLE stores
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(store_id, store_name, city, region);

LOAD DATA LOCAL INFILE 'YOUR_FOLDER_PATH/orders.csv'
INTO TABLE orders
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(order_id, order_date, customer_id, store_id, payment_method);

LOAD DATA LOCAL INFILE 'YOUR_FOLDER_PATH/order_items.csv'
INTO TABLE order_items
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(order_item_id, order_id, product_id, quantity, unit_price, discount_pct);

-- ============================================================
-- Verification: expected row counts
-- customers 8,000 | products 300 | stores 12
-- orders 49,809   | order_items 50,052
-- ============================================================

SELECT 'customers' AS table_name, COUNT(*) AS row_count FROM customers
UNION ALL
SELECT 'products', COUNT(*) FROM products
UNION ALL
SELECT 'stores', COUNT(*) FROM stores
UNION ALL
SELECT 'orders', COUNT(*) FROM orders
UNION ALL
SELECT 'order_items', COUNT(*) FROM order_items;

-- Expected total revenue: BDT 185,214,097.85
-- (rounds to BDT 185,214,098, matching Piece 1 fact_sales).
SELECT ROUND(SUM(line_revenue), 2) AS total_revenue_bdt,
       SUM(quantity) AS total_units
FROM order_items;
