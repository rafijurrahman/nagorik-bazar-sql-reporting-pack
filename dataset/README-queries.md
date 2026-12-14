# Piece 5 — Nagorik Bazar | SQL Reporting Pack (Sample Data Project): Queries

![Nagorik Bazar logo: lowercase wordmark with a teal leaf in the o](brand/logo.png)

Twelve named business queries (MySQL 8.0) over the normalised version of the
Piece 1 Nagorik Bazar Bangladeshi retail data (Nagorik Bazar is a fictional
brand created for this sample project; the data is sample data): `customers`, `products`, `stores`, `orders`
(49,809 orders, grouped from fact_sales by customer + date + store) and
`order_items` (50,052 line items). Sample data, Jan 2024 – Dec 2025.

Revenue per line = `quantity * unit_price * (1 - discount_pct / 100)`.
Total revenue reconciles to **BDT 185,214,098**, exactly matching Piece 1.

Run `queries.sql` in MySQL Workbench after loading the schema/data files in
this folder. Expected top rows for every query are in `query_results.md` —
if your numbers match those, the load is correct.

## Brand and theme

Nagorik Bazar is a fictional brand, not a real client; keep "(Sample Data)"
or "(Sample Data Project)" wherever this pack is shown. Brand assets are in
the `brand/` folder in this dataset folder: `logo.png` (final logo,
transparent, 2000 × 500: lowercase "nagorik bazar" wordmark with a teal
leaf in the "o", amber "i" dot and arc, no tagline; write Nagorik Bazar
in text), `logo-icon.png` (leaf-"o" icon), `logo.svg` (vector master),
`nagorik-bazar-powerbi-theme.json` (Power BI theme "Nagorik Bazar", import
via **View → Themes → Browse for themes** if the results are ever charted in
Power BI), and `brand.md` (full guide). Palette from the logo: deep green
`#0B5D3B`, dark green `#073B26`, amber `#F2A900`, teal `#15917B`, cream
`#F7F3E8`. Use the logo at the top-left of any cover/header image on a
white or cream background, aspect ratio locked (4:1; for example
220 × 55 px in a dashboard-style header, minimum 200 × 50 px). Portfolio title: **Nagorik Bazar | SQL Reporting
Pack (Sample Data Project)**.

## The 12 queries

| # | Query | Business question | SQL technique |
|---|-------|-------------------|---------------|
| 1 | Monthly revenue trend | How is revenue trending month by month? | GROUP BY month, DATE_FORMAT |
| 2 | Top 10 customers by lifetime value | Who are our 10 most valuable customers? | JOIN + SUM + LIMIT |
| 3 | Customers who have not ordered in the last 90 days | Which active customers have gone quiet (win-back list)? | NOT EXISTS, DATE_SUB |
| 4 | Running total of monthly revenue | How does cumulative revenue build up? | Window SUM() OVER |
| 5 | Top 10 products ranked within each category | Which products lead each category? | RANK() OVER PARTITION BY |
| 6 | Month-over-month revenue growth % | How fast is revenue growing vs last month? | LAG window function |
| 7 | Repeat purchase rate | What share of customers buy more than once? | CTE + CASE |
| 8 | Average days between orders per customer | How often does each repeat customer return? | LAG per customer, DATEDIFF |
| 9 | Revenue and margin by store/region, share of total | Which stores drive revenue and profit? | Window SUM() OVER () |
| 10 | Top product category per store | What is the best-selling category in each store? | CTE + ROW_NUMBER |
| 11 | Eid vs non-Eid revenue comparison | How much stronger are Eid shopping periods? | CASE WHEN date windows |
| 12 | Customer segments by frequency and spend | How do customers split into value segments? | CASE buckets + window share |

## Headline findings (from the tested run)

- Peak month: **Mar 2025, BDT 10.82M** (Eid al-Fitr shopping rush).
- Eid periods earn **BDT 348,062/day vs BDT 238,711/day** outside Eid
  (+46%), across 98 Eid-window days; average discount 8.7% in Eid windows.
- Top customer lifetime value: **BDT 308,386** (46 orders).
- Repeat purchase rate: **81.5%** of the 6,578 customers who bought;
  average 7.57 orders per buying customer.
- 3,072 customers had not ordered in the final 90 days (win-back list).
- Nagorik Bazar Dhanmondi Flagship is the top store: **BDT 26.84M (14.5% of
  revenue)**, 37.5% gross margin. Fashion is its top category.
- "Champions" (10+ orders, BDT 50k+ spend) are 980 customers (14.9%) but
  **52.9% of revenue**.

## Portfolio presentation

Screenshot 3–4 of the strongest queries in MySQL Workbench (query + result
grid visible): Q4 or Q6 (window functions), Q5 (RANK), Q11 (Eid CASE),
Q12 (segmentation). Window functions and CTEs are the differentiator —
most entry-level competitors only show basic SELECT/WHERE.

Label honestly as sample data, e.g. "Nagorik Bazar | SQL Reporting Pack
(Sample Data Project) — MySQL: 12 business queries over a normalised retail
database (49,809 orders, 50,052 line items), covering joins, CTEs and
window functions for revenue trends, customer value and Eid seasonality."
