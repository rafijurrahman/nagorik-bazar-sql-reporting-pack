# Nagorik Bazar SQL Reporting Pack (Sample Data Project)

**Note:** This is a **Sample Data Project**. Nagorik Bazar is a fictional Bangladeshi retail chain created for portfolio demonstration. No real client or company data is used.

## Overview

This project combines a normalized 5-table MySQL database (`customers`, `products`, `stores`, `orders`, `order_items`) with 12 business SQL queries (joins, CTEs, window functions, and RFM segmentation) and a 3-page Power BI report built on the same schema.

## Key Metrics (From Sample Dataset)

* **Total Revenue:** ৳185.2M across 49,809 orders and 50,052 order items
* **Gross Margin:** 37.8%
* **Eid vs Non-Eid Daily Revenue:** ৳348,062/day during Eid shopping periods vs ৳238,711/day otherwise
* **Customer Retention:** 6,578 buying customers, 81.5% repeat purchase rate, 7.6 average orders per buyer
* **Win-Back List:** 3,072 customers inactive for 90+ days

## What Was Built

* **Normalized MySQL Schema & Queries (`dataset/`):** Full DDL (`schema.sql`), data load script (`load_data.sql`), and 12 documented business queries (`queries.sql`) covering monthly trends, cumulative running totals, store share of total %, RFM value segments, 90-day win-back lists, and store-by-category matrices.
* **3-Page Power BI Report:**
  1. `Trends and Eid`: SQL Q1 & Q4 monthly revenue with cumulative running total, SQL Q11 Eid vs non-Eid daily revenue rate, and SQL Q9 store revenue and margin ranking.
  2. `Customers and RFM`: SQL Q12 lifetime revenue and buyer count by value segment (Champions, Loyal, Repeat, One-time), SQL Q2 top 10 customers by lifetime value, and SQL Q3 quiet customers win-back list.
  3. `Category and Store Mix`: SQL Q5 top 10 products by revenue and SQL Q10 store x category revenue matrix.

## Dashboard Screenshots

### 1. Trends and Eid
![Trends and Eid](screenshots/01-trends-and-eid.png)

### 2. Customers and RFM
![Customers and RFM](screenshots/02-customers-and-rfm.png)

### 3. Category and Store Mix
![Category and Store Mix](screenshots/03-category-and-store-mix.png)

## Repository Contents

* `pbix/NagorikBazarSQLPack.pbix`: Full Power BI Desktop file
* `pdf/NagorikBazarSQLPack.pdf`: Exported 3-page PDF report
* `screenshots/`: Power BI Desktop window captures for all 3 pages
* `dataset/`: MySQL schema, load scripts, 12 SQL queries, query documentation, and CSV tables (`customers.csv`, `products.csv`, `stores.csv`, `orders.csv`, `order_items.csv`)
