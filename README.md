<p align="left">
  <img src="assets/logo.png" alt="Nagorik Bazar logo (fictional brand)" width="220" />
</p>

# Nagorik Bazar SQL Reporting Pack & Power BI Dashboard (Sample Data Project)

> **Sample Data Notice:** This is a **Sample Data Project**. Nagorik Bazar is a fictional Bangladeshi retail chain created for portfolio demonstration. No real company, store, or customer data is used.

## Business Context

In production environments, analysts often query normalized relational databases in SQL before visualizing the outputs in BI tools. This project pairs a 5-table MySQL schema (`customers`, `products`, `stores`, `orders`, `order_items`) and 12 business SQL queries with a 3-page Power BI report built on the same dataset.

## Headline Numbers (2024–2025)

| Metric | Value | Notes |
|---|---|---|
| Total Revenue | ৳185,214,098 (৳185.2M) | Across 49,809 orders and 50,052 order items |
| Gross Profit & Margin | ৳69,979,138 (37.8%) | Consistent 37.2%–38.6% margin across all 12 stores |
| Eid vs Non-Eid Daily Revenue | ৳348,062 vs ৳238,711 | +45.8% higher daily revenue rate during Eid shopping periods |
| Buying Customers | 6,578 | 81.5% repeat purchase rate, 7.6 average orders per buyer |
| Top Customer LTV | ৳308,386 | Shahin Mridha (Cumilla, 46 orders) |
| 90-Day Win-Back List | 3,072 customers | Inactive 90+ days, ranked for retention outreach |

## SQL & Power BI Implementation

* **Normalized MySQL Schema (`dataset/schema.sql`):** 5 tables (`customers`, `products`, `stores`, `orders`, `order_items`) with primary/foreign keys and `dataset/load_data.sql` import scripts.
* **12 Named Business Queries (`dataset/queries.sql`):** Covers monthly revenue trends (Q1), top 10 customer LTV (Q2), 90+ day win-back list (Q3), cumulative running total via window functions (Q4), category product leaders (Q5), store revenue & margin ranking (Q9), store x category matrix (Q10), Eid vs non-Eid daily rate (Q11), and RFM value segments (Q12). Expected outputs are documented in `dataset/query_results.md`.
* **Power BI Visual Layer:** Translates the SQL query outputs into interactive Power BI pages with `Year`, `Region`, `City`, `Segment`, and `Category` slicers.

## Report Pages

### 1. Trends and Eid (SQL Q1, Q4, Q9, Q11)
Combines monthly revenue and cumulative running total, Eid vs non-Eid daily revenue comparison, and the 12-store revenue, share %, and gross margin ranking table.

![Trends and Eid](screenshots/01-trends-and-eid.png)

### 2. Customers and RFM (SQL Q2, Q3, Q7, Q12)
Displays lifetime revenue and buyer counts across 4 value segments (`Champions 10+ orders BDT 50k+`, `Loyal 5-9`, `Repeat 2-4`, `One-time`), top 10 customers by LTV, and the 90+ day win-back list.

![Customers and RFM](screenshots/02-customers-and-rfm.png)

### 3. Category and Store Mix (SQL Q5, Q10)
Highlights the top 10 products by revenue (sliceable by category) alongside a full 12-store x 5-category revenue matrix totaling ৳185,214,098.

![Category and Store Mix](screenshots/03-category-and-store-mix.png)

## How to Open & Explore

1. **SQL:** Run `dataset/schema.sql`, `dataset/load_data.sql`, and `dataset/queries.sql` in MySQL, or read `dataset/README-database.md` and `dataset/README-queries.md`.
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
