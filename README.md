<p align="left">
  <img src="assets/logo.png" alt="Nagorik Bazar logo (fictional brand)" width="220" />
</p>

# Nagorik Bazar SQL Reporting Pack & BI Dashboard

## Business Problem

In day-to-day analytics roles, business data lives inside normalized relational tables before it ever reaches a visual canvas. Operations, marketing, and finance leaders at Nagorik Bazar needed reproducible SQL answers across 2024–2025 transactions, reconciled cleanly against a 5-table MySQL 8.0 schema:

* How fast is cumulative revenue growing month by month, and how sharp is the daily revenue lift during Eid shopping periods compared to normal weeks?
* Which stores drive the strongest share of company revenue and profit margin, and which category leads inside each store?
* Who are the chain's highest lifetime value buyers, how frequently do repeat buyers reorder, and which once-active customers have gone quiet over the last 90 days?
* How heavily does revenue depend on top VIP buyers versus one-time shoppers?

I designed the 5-table normalized MySQL schema (`customers`, `products`, `stores`, `orders`, `order_items`), wrote 12 analytical queries using joins, CTEs, window functions (`SUM() OVER`, `RANK()`, `LAG()`, `ROW_NUMBER()`), and date-window logic, reconciled total revenue to the exact taka (৳185,214,098), and surfaced the results in an interactive 3-page Power BI report.

---

## Key Analytical Findings

### 1. Full SQL-to-BI financial reconciliation
Grouping Nagorik Bazar's 50,052 `order_items` across 49,809 distinct `orders` reconciles to exactly ৳185,214,098 in total revenue and ৳69,979,138 in gross profit (37.8% margin). Monthly cumulative revenue climbs steadily across 24 months, peaking in March 2025 (৳10.82M).

### 2. Eid shopping surges +45.8% per day over normal periods
SQL Query 11 isolates 98 Eid-window shopping days across 2024–2025. Average daily revenue jumps to ৳348,062/day during Eid windows compared to ৳238,711/day outside Eid periods, even with average Eid discounts rising to 8.7%.

### 3. Pareto VIP concentration: 14.9% of buyers drive 52.9% of revenue
SQL Queries 7 and 12 uncover extreme concentration inside the active customer base:
* Buying customers: 6,578 (81.5% repeat purchase rate, averaging 7.6 orders per buyer)
* Champions (10+ orders, BDT 50k+ spend): roughly 980 buyers (~1.0K), generating ৳98.1M (52.9% of total revenue)
* Loyal (5–9 orders): ~2.1K buyers generating ৳57.9M
* Repeat (2–4 orders): ~2.3K buyers generating ৳24.8M
* One-time buyers: ~1.2K buyers generating only ৳4.5M

At the individual level (SQL Q2), *Shahin Mridha* (Cumilla, 46 orders) leads all buyers at ৳308,386 lifetime spend, closely followed by *Omar Tripura* (Barishal, 47 orders, ৳304,545) and *Iqbal Rahman* (Dhaka, 32 orders, ৳296,480). The top 10 buyers alone generate ৳2,726,454 across 413 orders.

### 4. Actionable 90-day win-back list of 3,072 quiet buyers
SQL Query 3 (`NOT EXISTS` against a 90-day `DATE_SUB` window) flags 3,072 previously active buyers who have not placed an order in the final 90 days of the dataset, led by *Sadia Bappy* (Mymensingh, last order 2024-01-01, 730 days quiet) and *Vasanti Khatun* (Dhaka, 729 days quiet).

### 5. Uniform margin discipline across all 12 stores and 5 categories
SQL Queries 9 and 10 break down store revenue and category mix (`৳185,214,098` grand total across Accessories `৳16.56M`, Electronics `৳52.92M`, Fashion `৳72.87M`, Footwear `৳11.01M`, and Home & Living `৳31.86M`). *Nagorik Bazar Dhanmondi Flagship* contributes 14.5% of chain revenue (৳26,837,423, 7,078 orders, 37.5% margin), followed by *Uttara* (11.1%, ৳20,542,413) and *Chattogram GEC* (10.4%, ৳19,254,242). Fashion ranks #1 inside every single one of the 12 stores, while gross margin stays remarkably consistent between 37.2% and 38.6%.

---

## Business Recommendations

1. Trigger automated reactivation campaigns for the 3,072 win-back customers. With an 81.5% historical repeat rate and Champions averaging 10+ orders, converting even 10% of the Q3 win-back cohort back before Eid windows unlocks substantial high-margin repeat revenue without paid acquisition cost.
2. Assign VIP tier retention benefits to the 980 Champions generating ৳98.1M. Protecting 14.9% of buyers who drive 52.9% of revenue with early Eid collection previews and free priority delivery locks in the store's core cash flow.
3. Cross-sell Home & Living and Footwear to single-category Fashion buyers. Since Fashion leads all 12 branches (৳72.87M), targeted post-purchase vouchers on Footwear (currently ৳11.01M) or Accessories (৳16.56M) raise basket breadth across Dhanmondi, Uttara, and Chattogram GEC.

---

## SQL Queries & Data Model (`dataset/`)

The MySQL database (`dataset/schema.sql`, `dataset/load_data.sql`) normalizes Piece 1 transaction lines into 5 tables (`customers` 8,000 rows, `products` 300 rows, `stores` 12 rows, `orders` 49,809 rows, `order_items` 50,052 rows).

`dataset/queries.sql` answers 12 business questions, verified row-by-row against `dataset/query_results.md`:
* **Q1 & Q4 (Monthly Trend & Running Total):** `DATE_FORMAT`, `GROUP BY`, and window `SUM(revenue) OVER (ORDER BY sales_month)`
* **Q2 (Top 10 Customer LTV):** Multi-table `JOIN` across `customers`, `orders`, and `order_items`
* **Q3 (90-Day Win-Back List):** Correlated `NOT EXISTS` subquery anchored to `MAX(order_date)` so historical snapshots stay reproducible.
* **Q5 & Q10 (Category & Store Leaders):** CTEs paired with `RANK() OVER (PARTITION BY category ORDER BY revenue DESC)` and `ROW_NUMBER()`
* **Q6 & Q8 (MoM Growth % & Inter-Order Gaps):** `LAG()` window functions paired with `DATEDIFF()`
* **Q7, Q9, Q11, Q12 (Retention, Store Share, Eid vs Non-Eid, RFM Segments):** CTEs, `SUM(revenue) OVER ()` share calculations, and `CASE WHEN` classifications

The Power BI model mirrors those exact SQL aggregates cleanly inside interactive DAX visuals styled with `assets/nagorik-bazar-powerbi-theme.json`.

---

## Report Pages & Power BI Desktop Captures

### 1. Trends and Eid (SQL Q1, Q4, Q9, Q11)
Monthly revenue bars with cumulative running total curve, Eid vs non-Eid daily revenue comparison (৳348,062 vs ৳238,711), and 12-store revenue, share %, gross profit, and margin table.

![Trends and Eid](screenshots/01-trends-and-eid.png)

### 2. Customers and RFM (SQL Q2, Q3, Q7, Q12)
Buying customer count (6,578), repeat rate (81.5%), avg orders per buyer (7.6), win-back count (3,072), top LTV (৳308,386), RFM value segments, top 10 buyers, and the 90+ day win-back table.

![Customers and RFM](screenshots/02-customers-and-rfm.png)

### 3. Category and Store Mix (SQL Q5, Q10)
Top 10 products by revenue (sliceable by category and region) alongside the complete 12-store x 5-category revenue matrix totaling ৳185,214,098.

![Category and Store Mix](screenshots/03-category-and-store-mix.png)

---

## How to Open & Files Included

1. **MySQL:** Execute `dataset/schema.sql`, `dataset/load_data.sql`, and `dataset/queries.sql` in MySQL Workbench; match output tables against `dataset/query_results.md`.
2. **Power BI:** Download `pbix/NagorikBazarSQLPack.pbix` and open it in Power BI Desktop, or view `pdf/NagorikBazarSQLPack.pdf`.

```text
nagorik-bazar-sql-reporting-pack/
├── assets/          # Brand logos (PNG/SVG) and Power BI theme JSON
├── dataset/         # schema.sql, load_data.sql, queries.sql, query_results.md, CSVs, docs
├── pbix/            # NagorikBazarSQLPack.pbix
├── pdf/             # NagorikBazarSQLPack.pdf (3-page export)
├── screenshots/     # Power BI Desktop window captures (3 pages)
└── README.md
```

---

> **Sample Data Notice:** This is a Sample Data Project. Nagorik Bazar is a fictional Bangladeshi retail chain created for portfolio demonstration. Store names, customer records, and transactions are synthetic sample data. No real business or customer data is used.
