<p align="left">
  <img src="assets/logo.png" alt="Nagorik Bazar logo (fictional brand)" width="220" />
</p>

# Nagorik Bazar SQL Reporting Pack & Power BI Dashboard: Case Study (Sample Data Project)

> **Sample Data Notice:** This is a **Sample Data Project**. Nagorik Bazar is a fictional Bangladeshi retail chain created for portfolio demonstration. Store names, customer records, and transactions are synthetic sample data. No real business or customer data is used.

## 1. Business Problem

In production analytics, data rarely starts as a flat CSV. Analysts extract metrics from normalized relational databases using SQL (joins, CTEs, window functions, date-window comparisons) and then publish executive views in Power BI.

This case study models Nagorik Bazar's 2024–2025 retail operations as a **5-table normalized MySQL 8.0 database**, answers 12 business questions in SQL (`dataset/queries.sql`), reconciles every figure to the penny (**BDT 185,214,098**), and presents the results in a 3-page Power BI report.

## 2. Normalized MySQL Schema

The database (`dataset/schema.sql`) separates order headers from line items across 5 relational tables:

| Table | Rows | Purpose & Keys |
|---|---|---|
| `stores` | 12 | `store_id` (PK), `store_name`, `city`, `region` |
| `products` | 300 | `product_id` (PK), `product_name`, `category`, `subcategory`, `brand`, `cost_price`, `list_price` |
| `customers` | 8,000 | `customer_id` (PK), `customer_name`, `gender`, `age_group`, `city`, `signup_date` |
| `orders` | 49,809 | `order_id` (PK), `customer_id` (FK), `store_id` (FK), `order_date`, `payment_method` |
| `order_items` | 50,052 | `order_item_id` (PK), `order_id` (FK), `product_id` (FK), `quantity`, `unit_price`, `discount_pct` |

## 3. The 12 Business SQL Queries (`dataset/queries.sql`)

| # | Business Question | SQL Techniques Used |
|---|---|---|
| Q1 | Monthly revenue trend (2024–2025) | `DATE_FORMAT`, `GROUP BY`, `SUM` |
| Q2 | Top 10 customers by lifetime value (LTV) | Multi-table `JOIN`, `SUM`, `ORDER BY`, `LIMIT` |
| Q3 | Quiet customers inactive for 90+ days (win-back list) | `NOT EXISTS` / `MAX(order_date)`, `DATE_SUB` |
| Q4 | Cumulative running total of monthly revenue | Window function `SUM(...) OVER (ORDER BY month)` |
| Q5 | Top 10 products ranked within each category | `RANK() OVER (PARTITION BY category ORDER BY revenue DESC)` |
| Q6 | Month-over-month (MoM) revenue growth % | `LAG()` window function |
| Q7 | Repeat purchase rate across buying customers | CTE + `CASE` |
| Q8 | Average days between orders per repeat customer | `LAG()` per customer + `DATEDIFF()` |
| Q9 | Store/region revenue, share of total %, and gross margin | Window `SUM() OVER ()` |
| Q10 | Top product category per store & store x category matrix | CTE + `ROW_NUMBER()` |
| Q11 | Eid shopping period vs non-Eid daily revenue rate | `CASE WHEN` date-window classification |
| Q12 | Customer value segmentation (Champions, Loyal, Repeat, One-time) | `CASE` buckets + window share % |

Expected output rows for all 12 queries are documented in `dataset/query_results.md` for reproducibility.

## 4. Key Analytical Findings

1. **Eid Shopping Surge (+45.8% Daily Rate):** Across 98 Eid-window days, daily revenue averages **৳348,062/day** compared to **৳238,711/day** outside Eid periods, with peak monthly revenue hitting **৳10.82M in March 2025**.
2. **High Retention & Pareto Customer Value:** Out of 6,578 buying customers, **81.5%** are repeat buyers averaging **7.6 orders per buyer**. *Champions* (10+ orders, BDT 50k+ spend) represent 980 customers (14.9% of buyers) but generate **৳98.1M (52.9% of total revenue)**.
3. **Actionable Win-Back Cohort:** **3,072 customers** have not placed an order in the last 90 days, giving the CRM team a prioritized reactivation list ranked by days inactive and historical orders.
4. **Consistent Store Margins:** Across all 12 branches, gross margin stays tightly clustered between **37.2% and 38.6%** (overall **37.8%**, ৳69,979,138 gross profit), with *Dhanmondi Flagship* leading at **৳26,837,423 (14.5% share)**.

## 5. Business Recommendations

* **Launch a 90-Day Win-Back Campaign:** Target the 3,072 inactive buyers (Q3 list) with personalized SMS/bKash voucher offers before the next Eid cycle.
* **Protect VIP Champions:** Assign dedicated retention perks to the 980 Champions (Q12) who generate over half of company revenue.

## 6. Report Pages & Power BI Desktop Captures

### Page 1: Trends and Eid (SQL Q1, Q4, Q9, Q11)
Monthly revenue bars with cumulative running total line, Eid vs non-Eid daily revenue rate, and 12-store revenue, share %, and gross margin ranking.

![Trends and Eid](screenshots/01-trends-and-eid.png)

### Page 2: Customers and RFM (SQL Q2, Q3, Q7, Q12)
Lifetime revenue and buyer count by value segment, top 10 customers by LTV (led by *Shahin Mridha* at ৳308,386), and the 90+ day quiet customers win-back list.

![Customers and RFM](screenshots/02-customers-and-rfm.png)

### Page 3: Category and Store Mix (SQL Q5, Q10)
Top 10 products by revenue (sliceable by category) paired with a full 12-store x 5-category revenue matrix totaling ৳185,214,098.

![Category and Store Mix](screenshots/03-category-and-store-mix.png)

## 7. How to Open & Explore

1. **MySQL:** Run `dataset/schema.sql`, `dataset/load_data.sql`, and `dataset/queries.sql` in MySQL Workbench; verify against `dataset/query_results.md`.
2. **Power BI:** Open `pbix/NagorikBazarSQLPack.pbix` in **Power BI Desktop**.
3. **PDF:** Open `pdf/NagorikBazarSQLPack.pdf` for a static 3-page export.

## Repository Structure

```text
nagorik-bazar-sql-reporting-pack/
├── assets/          # Brand logos (PNG/SVG) and Power BI theme JSON
├── dataset/         # schema.sql, load_data.sql, queries.sql, query_results.md, CSVs, docs
├── pbix/            # NagorikBazarSQLPack.pbix
├── pdf/             # NagorikBazarSQLPack.pdf (3-page export)
├── screenshots/     # Power BI Desktop window captures (3 pages)
└── README.md
```
