# Piece 5 — Nagorik Bazar | SQL Reporting Pack (Sample Data Project)

![Nagorik Bazar logo: lowercase wordmark with a teal leaf in the o](brand/logo.png)

Database files for the SQL reporting pack.

**Sample data project.** A normalised MySQL 8 database built from the Piece 1
Nagorik Bazar Bangladeshi retail sample data (12 Nagorik Bazar stores, 1 Jan 2024 –
31 Dec 2025, amounts in BDT), so Md. Rafijur Rahman can load it into MySQL
himself and run reporting queries for his portfolio. Nagorik Bazar is a
fictional brand created for this sample project. It is not real client data
and must be labelled "Sample Data" wherever it is shown.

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

## Files

| File | Rows | What it is |
|---|---:|---|
| `schema.sql` | – | Creates the `bd_retail_sales` database and all five tables |
| `load_data.sql` | – | `LOAD DATA LOCAL INFILE` statements for the five CSVs, plus verification queries |
| `customers.csv` | 8,000 | One row per customer (from Piece 1 `dim_customer`) |
| `products.csv` | 300 | One row per product, with cost and list price (from `dim_product`) |
| `stores.csv` | 12 | One row per store (from `dim_store`) |
| `orders.csv` | 49,809 | One row per basket: `order_id, order_date, customer_id, store_id, payment_method` |
| `order_items.csv` | 50,052 | One row per product line: `order_item_id, order_id, product_id, quantity, unit_price, discount_pct` |

## Database design

This is a normalised relational design, not a flat file: the order header
(`orders`) is separate from its product lines (`order_items`), and customers,
products and stores are their own tables joined by foreign keys.

- `customers(customer_id PK, customer_name, gender, age_group, city, signup_date)`
- `products(product_id PK, product_name, category, subcategory, brand, cost_price, list_price)`
- `stores(store_id PK, store_name UNIQUE, city, region)`
- `orders(order_id PK, order_date, customer_id FK, store_id FK, payment_method)`
- `order_items(order_item_id PK, order_id FK, product_id FK, quantity, unit_price, discount_pct, line_revenue)`

Details worth knowing before writing queries:

- `discount_pct` is a **percentage**: `10` means 10% off.
  Revenue per line = `quantity * unit_price * (1 - discount_pct / 100)`.
  The schema also stores this as a generated column, `order_items.line_revenue`,
  so `SUM(line_revenue)` gives revenue directly.
- All tables are InnoDB, `utf8mb4` (product names contain en dashes and
  apostrophes), with indexes on the foreign keys and on `orders.order_date`.
- Check constraints keep quantity positive, prices non-negative and
  `discount_pct` between 0 and 100.

### How orders were derived (read this before quoting basket numbers)

Piece 1 `fact_sales` is line-level and has no basket/order ID. Orders here were
derived by grouping lines with the **same customer + same date + same store**
into one basket, keeping every line exactly as it was. Nothing was invented,
merged across customers or dates, or dropped:

- 49,809 orders from 50,052 lines: 49,570 single-item baskets, 235 with
  2 items, 4 with 3 items (average 1.005 items per order).
- That is far more orders than the roughly 15,000–20,000 originally targeted,
  because in the source data the same customer almost never bought twice at the
  same store on the same day. Reaching 15,000–20,000 baskets would have meant
  merging lines across different dates, stores or customers and rewriting their
  dates or owners, which would have broken the reconciliation below. The exact
  grouping was kept instead, so every total still matches Piece 1.
- One consequence: `payment_method` sits on the order, taken from the basket's
  first line. In 239 multi-line baskets, 177 lines originally carried a
  different payment method from their basket's first line, so payment-method
  revenue shares differ very slightly from Piece 1. Total revenue is unaffected.
- If a future version needs realistic multi-item baskets (2–3 items per order),
  Piece 1 should be regenerated with a basket ID in `fact_sales` rather than
  re-basketing these lines after the fact.

## Reconciliation against Piece 1

Verified before delivery (Python + SQLite foreign-key check):

| Check | Result |
|---|---|
| Row counts | customers 8,000; products 300; stores 12; orders 49,809; order_items 50,052 |
| Order items vs `fact_sales` lines | 50,052 = 50,052, no lines lost or added |
| Total revenue | BDT 185,214,097.85 in both (rounds to BDT 185,214,098) |
| Total units | 74,562 in both |
| Foreign keys | No violations; every order and item resolves |
| Order dates | 2024-01-01 to 2025-12-31 |

## Load it in MySQL Workbench, step by step

You need MySQL Server 8.0 and MySQL Workbench, and the five CSV files plus the
two `.sql` files in one folder on your computer.

### 1. Allow local file loading (one-time setup)

`LOAD DATA LOCAL INFILE` reads the CSVs from your computer, so both the server
and the Workbench connection must allow it.

1. In Workbench, connect to your local MySQL server and run:
   `SHOW VARIABLES LIKE 'local_infile';`
   If it shows `OFF`, run `SET GLOBAL local_infile = 1;`
   (needs an admin account; on a home install your root user can do this.
   To make it permanent, add `local_infile=1` under `[mysqld]` in `my.ini`
   and restart the MySQL service.)
2. Close the connection tab. On the Workbench home screen, right-click your
   connection and choose **Edit Connection**, open the **Advanced** tab, and
   tick **Allow LOAD DATA LOCAL INFILE** if the checkbox is there. In versions
   without the checkbox, type `OPT_LOCAL_INFILE=1` in the **Others** box.
   Save, then reconnect.

### 2. Create the database and tables

1. **File → Open SQL Script**, choose `schema.sql`, then click the lightning
   bolt (Execute). This creates the `bd_retail_sales` database and the five
   tables. Note: it drops and recreates those five tables if they already
   exist, so re-running it wipes previously loaded data in them.
2. Refresh the **Schemas** panel; `bd_retail_sales` should appear with
   `customers`, `products`, `stores`, `orders` and `order_items`.

### 3. Point the loader at your CSV folder

1. Open `load_data.sql` in Workbench.
2. Replace `YOUR_FOLDER_PATH` in all five file paths with the full path of the
   folder holding the CSVs. Use forward slashes even on Windows, for example:
   `'C:/Users/YourName/Downloads/05-sql-reporting-pack/customers.csv'`
   (Tip: in Windows Explorer, Shift + right-click the folder and choose
   **Copy as path**, paste it in, then change the backslashes to `/` and remove
   the surrounding quotes.)

### 4. Load the data

1. Execute the whole `load_data.sql` script. The five files load in
   foreign-key order: customers, products, stores, orders, order_items.
2. The script ends with two verification queries. You should see:

   | table_name | row_count |
   |---|---:|
   | customers | 8,000 |
   | products | 300 |
   | stores | 12 |
   | orders | 49,809 |
   | order_items | 50,052 |

   and `total_revenue_bdt = 185214097.85`, `total_units = 74562`.

3. If those numbers match, the database is loaded correctly and ready for the
   reporting queries.

### Troubleshooting

- **Error 3948, "Loading local data is disabled"** — the server side is off;
  do step 1.1 (`SET GLOBAL local_infile = 1;`), then reconnect.
- **Error 1148, "The used command is not allowed with this MySQL version"** —
  the Workbench connection is not allowing local files; do step 1.2 and
  reconnect. The setting only applies to new connections.
- **Error 2 / "File not found"** — the path in `load_data.sql` is wrong.
  Check the folder path, keep forward slashes, and make sure the CSVs are
  really in that folder.
- **Duplicate entry errors on a second run** — the tables already hold the
  data. Re-run `schema.sql` first (it drops and recreates the tables), then
  `load_data.sql`.
- **Garbled product names** — make sure you ran the supplied scripts as-is;
  they set `utf8mb4` on the database, tables, connection and file load.
