# Query results (sanity-check reference)

Top rows of each query, run against the Piece 1 data loaded into the normalised schema (customers 8,000; products 300; stores 12; orders 49,809 grouped by customer + date + store; order_items 50,052). Total revenue reconciles to **BDT 185,214,098**. Use these numbers to confirm your MySQL Workbench run matches.

## 1. Monthly revenue trend

Business question: How is revenue trending month by month over the two years?

Result rows: 24

| sales_month | orders | units_sold | revenue_bdt |
|---|---|---|---|
| 2024-01 | 1,532 | 2,264 | 5,723,345 |
| 2024-02 | 1,227 | 1,848 | 4,689,619 |
| 2024-03 | 2,524 | 3,711 | 9,366,892 |
| 2024-04 | 1,874 | 2,798 | 7,486,662 |
| 2024-05 | 1,954 | 2,920 | 7,596,469 |
| 2024-06 | 2,232 | 3,389 | 8,383,377 |
| 2024-07 | 1,521 | 2,286 | 5,474,000 |
| 2024-08 | 1,225 | 1,820 | 4,696,543 |
| 2024-09 | 1,718 | 2,538 | 6,278,701 |
| 2024-10 | 1,978 | 2,913 | 7,429,161 |

_(first 10 of 24 rows shown)_

## 2. Top 10 customers by lifetime value

Business question: Who are our 10 most valuable customers of all time?

Result rows: 10

| customer_id | customer_name | city | orders | lifetime_value_bdt |
|---|---|---|---|---|
| 4,158 | Shahin Mridha | Cumilla | 46 | 308,386 |
| 6,512 | Omar Tripura | Barishal | 47 | 304,545 |
| 7,405 | Iqbal Rahman | Dhaka | 32 | 296,480 |
| 4,691 | Yasin Dewan | Dhaka | 30 | 279,611 |
| 3,788 | Wahid Sikder | Dhaka | 47 | 271,509 |
| 4,974 | Omar Nath | Chattogram | 38 | 269,804 |
| 2,737 | Shakib Das | Chattogram | 32 | 265,493 |
| 4,013 | Champa Tripura | Narayanganj | 43 | 248,202 |
| 7,389 | Jannatul Kabir | Chattogram | 49 | 244,240 |
| 1,681 | Gitika Tripura | Cumilla | 49 | 238,184 |

## 3. Customers who have not ordered in the last 90 days

Business question: Which previously active customers have gone quiet in the last 90 days of the data (win-back list)?

Result rows: 3072

| customer_id | customer_name | city | last_order_date | days_since_last_order | lifetime_orders |
|---|---|---|---|---|---|
| 2,384 | Sadia Bappy | Mymensingh | 2024-01-01 | 730 | 1 |
| 4,964 | Vasanti Khatun | Dhaka | 2024-01-02 | 729 | 1 |
| 6,463 | Dilara Sikder | Chattogram | 2024-01-02 | 729 | 1 |
| 7,724 | Sabbir Ahmed | Sylhet | 2024-01-02 | 729 | 1 |
| 4,841 | Sumon Kazi | Rajshahi | 2024-01-03 | 728 | 1 |
| 5,427 | Mahmudul Fakir | Dhaka | 2024-01-03 | 728 | 1 |
| 6,989 | Khadija Sultana | Dhaka | 2024-01-03 | 728 | 1 |
| 2,371 | Abdul Saha | Dhaka | 2024-01-05 | 726 | 1 |
| 6,429 | Jashim Saha | Dhaka | 2024-01-05 | 726 | 1 |
| 7,878 | Al-Amin Rahman | Dhaka | 2024-01-05 | 726 | 1 |

_(first 10 of 3072 rows shown)_

## 4. Running total of monthly revenue

Business question: How does cumulative revenue build up over the two years? (window function)

Result rows: 24

| sales_month | revenue_bdt | running_total_bdt |
|---|---|---|
| 2024-01 | 5,723,345 | 5,723,345 |
| 2024-02 | 4,689,619 | 10,412,963 |
| 2024-03 | 9,366,892 | 19,779,855 |
| 2024-04 | 7,486,662 | 27,266,517 |
| 2024-05 | 7,596,469 | 34,862,986 |
| 2024-06 | 8,383,377 | 43,246,363 |
| 2024-07 | 5,474,000 | 48,720,363 |
| 2024-08 | 4,696,543 | 53,416,906 |
| 2024-09 | 6,278,701 | 59,695,607 |
| 2024-10 | 7,429,161 | 67,124,768 |

_(first 10 of 24 rows shown)_

## 5. Top 10 products ranked within each category

Business question: Which products lead each category by revenue? (RANK within category)

Result rows: 50

| category | rank_in_category | product_name | units_sold | revenue_bdt |
|---|---|---|---|---|
| Accessories | 1 | Sunglasses – Sky Blue | 3,217 | 5,104,703 |
| Accessories | 2 | Analog Wrist Watch – Beige | 1,203 | 2,924,494 |
| Accessories | 3 | Tote Bag – Indigo | 2,387 | 1,118,184 |
| Accessories | 4 | Men's Wallet – Mustard | 365 | 919,808 |
| Accessories | 5 | Hair Dryer – Burgundy | 510 | 719,070 |
| Accessories | 6 | Digital Watch – Sky Blue | 760 | 715,484 |
| Accessories | 7 | Perfume 100ml – Maroon | 329 | 619,590 |
| Accessories | 8 | Analog Wrist Watch – Indigo | 416 | 581,762 |
| Accessories | 9 | Analog Wrist Watch – Ash Grey | 176 | 418,583 |
| Accessories | 10 | Sunglasses – Indigo | 406 | 415,416 |

_(first 10 of 50 rows shown)_

## 6. Month-over-month revenue growth %

Business question: How fast is revenue growing or shrinking versus the previous month? (LAG)

Result rows: 24

| sales_month | revenue_bdt | prev_month_bdt | mom_growth_pct |
|---|---|---|---|
| 2024-01 | 5,723,345 |  |  |
| 2024-02 | 4,689,619 | 5,723,345 | -18.1 |
| 2024-03 | 9,366,892 | 4,689,619 | 99.7 |
| 2024-04 | 7,486,662 | 9,366,892 | -20.1 |
| 2024-05 | 7,596,469 | 7,486,662 | 1.5 |
| 2024-06 | 8,383,377 | 7,596,469 | 10.4 |
| 2024-07 | 5,474,000 | 8,383,377 | -34.7 |
| 2024-08 | 4,696,543 | 5,474,000 | -14.2 |
| 2024-09 | 6,278,701 | 4,696,543 | 33.7 |
| 2024-10 | 7,429,161 | 6,278,701 | 18.3 |

_(first 10 of 24 rows shown)_

## 7. Repeat purchase rate

Business question: What share of our customers come back and buy more than once? (CTE)

Result rows: 1

| customers_who_bought | repeat_customers | repeat_purchase_rate_pct | avg_orders_per_customer |
|---|---|---|---|
| 6,578 | 5,363 | 81.5 | 7.6 |

## 8. Average days between orders per customer

Business question: How often does each repeat customer come back, on average? (LAG per customer)

Result rows: 5363

| customer_id | customer_name | total_orders | avg_days_between_orders |
|---|---|---|---|
| 1,122 | Chumki Khatun | 55 | 12.3 |
| 532 | Jahidul Ghosh | 55 | 12.9 |
| 3,031 | Shirin Mondal | 54 | 12.8 |
| 2,144 | Kawsar Molla | 54 | 13 |
| 4,526 | Gulshan Ghosh | 51 | 13.4 |
| 2,088 | Khadija Ali | 51 | 14.2 |
| 3,462 | Didar Mridha | 50 | 12.5 |
| 3,651 | Gulshan Saha | 50 | 13.9 |
| 3,423 | Parvez Hasan | 50 | 14.1 |
| 399 | Nargis Dey | 50 | 14.4 |

_(first 10 of 5363 rows shown)_

## 9. Revenue and margin by store and region, with share of total

Business question: Which stores and regions drive revenue and profit, and what share is each? (window share of total)

Result rows: 12

| region | store_name | orders | revenue_bdt | share_of_total_pct | gross_profit_bdt | gross_margin_pct |
|---|---|---|---|---|---|---|
| Dhaka | Nagorik Bazar Dhanmondi Flagship | 7,078 | 26,837,423 | 14.5 | 10,070,923 | 37.5 |
| Dhaka | Nagorik Bazar Uttara | 5,564 | 20,542,413 | 11.1 | 7,770,583 | 37.8 |
| Chattogram | Nagorik Bazar Chattogram GEC | 4,913 | 19,254,242 | 10.4 | 7,163,842 | 37.2 |
| Dhaka | Nagorik Bazar Mirpur | 5,014 | 18,252,291 | 9.9 | 6,951,241 | 38.1 |
| Dhaka | Nagorik Bazar Motijheel | 4,664 | 17,179,594 | 9.3 | 6,516,574 | 37.9 |
| Chattogram | Nagorik Bazar Chattogram Agrabad | 3,741 | 14,057,234 | 7.6 | 5,260,994 | 37.4 |
| Khulna | Nagorik Bazar Khulna Sonadanga | 3,474 | 12,605,722 | 6.8 | 4,841,712 | 38.4 |
| Sylhet | Nagorik Bazar Sylhet Zindabazar | 3,431 | 12,582,663 | 6.8 | 4,794,273 | 38.1 |
| Dhaka | Nagorik Bazar Narayanganj Chashara | 3,033 | 11,410,307 | 6.2 | 4,294,017 | 37.6 |
| Rajshahi | Nagorik Bazar Rajshahi Shaheb Bazar | 3,236 | 11,395,636 | 6.2 | 4,395,576 | 38.6 |

_(first 10 of 12 rows shown)_

## 10. Top product category per store

Business question: What is the best-selling category in each store? (CTE + ROW_NUMBER)

Result rows: 12

| store_name | top_category | revenue_bdt |
|---|---|---|
| Nagorik Bazar Dhanmondi Flagship | Fashion | 10,239,659 |
| Nagorik Bazar Uttara | Fashion | 8,006,246 |
| Nagorik Bazar Mirpur | Fashion | 7,684,216 |
| Nagorik Bazar Chattogram GEC | Fashion | 7,088,390 |
| Nagorik Bazar Motijheel | Fashion | 6,956,171 |
| Nagorik Bazar Chattogram Agrabad | Fashion | 5,528,045 |
| Nagorik Bazar Khulna Sonadanga | Fashion | 5,167,398 |
| Nagorik Bazar Sylhet Zindabazar | Fashion | 4,987,279 |
| Nagorik Bazar Rajshahi Shaheb Bazar | Fashion | 4,773,227 |
| Nagorik Bazar Narayanganj Chashara | Fashion | 4,287,828 |

_(first 10 of 12 rows shown)_

## 11. Eid vs non-Eid revenue comparison

Business question: How much stronger are Eid shopping periods than normal trading days? (CASE WHEN)

Result rows: 2

| period_type | trading_days | orders | revenue_bdt | revenue_per_day_bdt | avg_discount_pct |
|---|---|---|---|---|---|
| Eid shopping period | 98 | 9,442 | 34,110,104 | 348,062 | 8.7 |
| Non-Eid period | 633 | 40,367 | 151,103,993 | 238,711 | 5.2 |

## 12. Customer segments by order frequency and spend

Business question: How do customers split into value segments, and what is each segment worth? (CASE buckets)

Result rows: 4

| segment | customers | pct_of_customers | segment_revenue_bdt | pct_of_revenue | avg_customer_value_bdt |
|---|---|---|---|---|---|
| Champions (10+ orders, BDT 50k+) | 980 | 14.9 | 98,068,489 | 52.9 | 100,070 |
| Loyal (5-9 orders) | 2,118 | 32.2 | 57,878,218 | 31.2 | 27,327 |
| Repeat (2-4 orders) | 2,265 | 34.4 | 24,791,904 | 13.4 | 10,946 |
| One-time buyers | 1,215 | 18.5 | 4,475,486 | 2.4 | 3,684 |
