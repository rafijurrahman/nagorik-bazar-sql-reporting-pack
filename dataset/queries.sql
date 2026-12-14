-- ============================================================
-- Piece 5: SQL Database Reporting Pack
-- Bangladeshi retail chain, Jan 2024 - Dec 2025 (sample data)
-- MySQL 8.0. Tables: customers, products, stores, orders, order_items
-- Revenue per line = quantity * unit_price * (1 - discount_pct / 100)
-- Total revenue reconciles to BDT 185,214,098 (Piece 1 fact_sales).
-- ============================================================

-- 1. Monthly revenue trend
-- Business question: How is revenue trending month by month over the two years?
SELECT DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,
       COUNT(DISTINCT o.order_id) AS orders,
       SUM(oi.quantity) AS units_sold,
       ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0))) AS revenue_bdt
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
ORDER BY sales_month;

-- 2. Top 10 customers by lifetime value
-- Business question: Who are our 10 most valuable customers of all time?
SELECT c.customer_id, c.customer_name, c.city,
       COUNT(DISTINCT o.order_id) AS orders,
       ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0))) AS lifetime_value_bdt
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY c.customer_id, c.customer_name, c.city
ORDER BY lifetime_value_bdt DESC
LIMIT 10;

-- 3. Customers who have not ordered in the last 90 days
-- Business question: Which previously active customers have gone quiet in the last 90 days of the data (win-back list)?
SELECT c.customer_id, c.customer_name, c.city,
       MAX(o.order_date) AS last_order_date,
       DATEDIFF((SELECT MAX(order_date) FROM orders), MAX(o.order_date)) AS days_since_last_order,
       COUNT(DISTINCT o.order_id) AS lifetime_orders
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
WHERE NOT EXISTS (
    SELECT 1 FROM orders recent
    WHERE recent.customer_id = c.customer_id
      AND recent.order_date > DATE_SUB((SELECT MAX(order_date) FROM orders), INTERVAL 90 DAY)
)
GROUP BY c.customer_id, c.customer_name, c.city
ORDER BY days_since_last_order DESC;

-- 4. Running total of monthly revenue
-- Business question: How does cumulative revenue build up over the two years? (window function)
WITH monthly AS (
    SELECT DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,
           SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0)) AS revenue
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
)
SELECT sales_month,
       ROUND(revenue) AS revenue_bdt,
       ROUND(SUM(revenue) OVER (ORDER BY sales_month)) AS running_total_bdt
FROM monthly
ORDER BY sales_month;

-- 5. Top 10 products ranked within each category
-- Business question: Which products lead each category by revenue? (RANK within category)
WITH product_revenue AS (
    SELECT p.category, p.product_name,
           SUM(oi.quantity) AS units_sold,
           SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0)) AS revenue
    FROM products p
    JOIN order_items oi ON oi.product_id = p.product_id
    GROUP BY p.category, p.product_name
),
ranked AS (
    SELECT category, product_name, units_sold, revenue,
           RANK() OVER (PARTITION BY category ORDER BY revenue DESC) AS rank_in_category
    FROM product_revenue
)
SELECT category, rank_in_category, product_name, units_sold,
       ROUND(revenue) AS revenue_bdt
FROM ranked
WHERE rank_in_category <= 10
ORDER BY category, rank_in_category;

-- 6. Month-over-month revenue growth %
-- Business question: How fast is revenue growing or shrinking versus the previous month? (LAG)
WITH monthly AS (
    SELECT DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,
           SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0)) AS revenue
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
)
SELECT sales_month,
       ROUND(revenue) AS revenue_bdt,
       ROUND(LAG(revenue) OVER (ORDER BY sales_month)) AS prev_month_bdt,
       ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY sales_month))
             / LAG(revenue) OVER (ORDER BY sales_month), 1) AS mom_growth_pct
FROM monthly
ORDER BY sales_month;

-- 7. Repeat purchase rate
-- Business question: What share of our customers come back and buy more than once? (CTE)
WITH customer_orders AS (
    SELECT customer_id, COUNT(DISTINCT order_id) AS order_count
    FROM orders
    GROUP BY customer_id
)
SELECT COUNT(*) AS customers_who_bought,
       SUM(CASE WHEN order_count > 1 THEN 1 ELSE 0 END) AS repeat_customers,
       ROUND(100.0 * SUM(CASE WHEN order_count > 1 THEN 1 ELSE 0 END) / COUNT(*), 1)
           AS repeat_purchase_rate_pct,
       ROUND(AVG(order_count), 2) AS avg_orders_per_customer
FROM customer_orders;

-- 8. Average days between orders per customer
-- Business question: How often does each repeat customer come back, on average? (LAG per customer)
WITH order_gaps AS (
    SELECT customer_id, order_date,
           LAG(order_date) OVER (PARTITION BY customer_id ORDER BY order_date) AS prev_order_date
    FROM orders
)
SELECT c.customer_id, c.customer_name,
       COUNT(*) + 1 AS total_orders,
       ROUND(AVG(DATEDIFF(g.order_date, g.prev_order_date)), 1) AS avg_days_between_orders
FROM order_gaps g
JOIN customers c ON c.customer_id = g.customer_id
WHERE g.prev_order_date IS NOT NULL
GROUP BY c.customer_id, c.customer_name
ORDER BY total_orders DESC, avg_days_between_orders ASC;

-- 9. Revenue and margin by store and region, with share of total
-- Business question: Which stores and regions drive revenue and profit, and what share is each? (window share of total)
WITH store_sales AS (
    SELECT s.region, s.store_name,
           COUNT(DISTINCT o.order_id) AS orders,
           SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0)) AS revenue,
           SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0) - oi.quantity * p.cost_price) AS gross_profit
    FROM stores s
    JOIN orders o ON o.store_id = s.store_id
    JOIN order_items oi ON oi.order_id = o.order_id
    JOIN products p ON p.product_id = oi.product_id
    GROUP BY s.region, s.store_name
)
SELECT region, store_name, orders,
       ROUND(revenue) AS revenue_bdt,
       ROUND(100.0 * revenue / SUM(revenue) OVER (), 1) AS share_of_total_pct,
       ROUND(gross_profit) AS gross_profit_bdt,
       ROUND(100.0 * gross_profit / revenue, 1) AS gross_margin_pct
FROM store_sales
ORDER BY revenue DESC;

-- 10. Top product category per store
-- Business question: What is the best-selling category in each store? (CTE + ROW_NUMBER)
WITH store_category AS (
    SELECT s.store_name, p.category,
           SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0)) AS revenue
    FROM stores s
    JOIN orders o ON o.store_id = s.store_id
    JOIN order_items oi ON oi.order_id = o.order_id
    JOIN products p ON p.product_id = oi.product_id
    GROUP BY s.store_name, p.category
),
ranked AS (
    SELECT store_name, category, revenue,
           ROW_NUMBER() OVER (PARTITION BY store_name ORDER BY revenue DESC) AS rn
    FROM store_category
)
SELECT store_name, category AS top_category, ROUND(revenue) AS revenue_bdt
FROM ranked
WHERE rn = 1
ORDER BY revenue DESC;

-- 11. Eid vs non-Eid revenue comparison
-- Business question: How much stronger are Eid shopping periods than normal trading days? (CASE WHEN)
SELECT CASE WHEN (o.order_date BETWEEN '2024-03-12' AND '2024-04-09'
        OR o.order_date BETWEEN '2024-05-27' AND '2024-06-15'
        OR o.order_date BETWEEN '2025-03-01' AND '2025-03-29'
        OR o.order_date BETWEEN '2025-05-17' AND '2025-06-05') THEN 'Eid shopping period' ELSE 'Non-Eid period' END AS period_type,
       COUNT(DISTINCT o.order_date) AS trading_days,
       COUNT(DISTINCT o.order_id) AS orders,
       ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0))) AS revenue_bdt,
       ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0)) / COUNT(DISTINCT o.order_date)) AS revenue_per_day_bdt,
       ROUND(AVG(oi.discount_pct), 1) AS avg_discount_pct
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY period_type
ORDER BY revenue_per_day_bdt DESC;

-- 12. Customer segments by order frequency and spend
-- Business question: How do customers split into value segments, and what is each segment worth? (CASE buckets)
WITH customer_value AS (
    SELECT c.customer_id,
           COUNT(DISTINCT o.order_id) AS order_count,
           SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0)) AS lifetime_value
    FROM customers c
    JOIN orders o ON o.customer_id = c.customer_id
    JOIN order_items oi ON oi.order_id = o.order_id
    GROUP BY c.customer_id
),
segmented AS (
    SELECT CASE
               WHEN order_count >= 10 AND lifetime_value >= 50000 THEN 'Champions (10+ orders, BDT 50k+)'
               WHEN order_count >= 5 THEN 'Loyal (5-9 orders)'
               WHEN order_count >= 2 THEN 'Repeat (2-4 orders)'
               ELSE 'One-time buyers'
           END AS segment,
           lifetime_value
    FROM customer_value
)
SELECT segment,
       COUNT(*) AS customers,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_of_customers,
       ROUND(SUM(lifetime_value)) AS segment_revenue_bdt,
       ROUND(100.0 * SUM(lifetime_value) / SUM(SUM(lifetime_value)) OVER (), 1) AS pct_of_revenue,
       ROUND(AVG(lifetime_value)) AS avg_customer_value_bdt
FROM segmented
GROUP BY segment
ORDER BY segment_revenue_bdt DESC;
