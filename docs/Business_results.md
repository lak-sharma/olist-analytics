# Olist E-commerce Analytics – KPI and SQL Query Results

> **Purpose:** This document records the results for the business questions in `sql/07 Answer business questions.sql`. Place this file in the project's `docs/` folder.  
> **Validation status:** The figures below were independently recalculated from the supplied Olist CSV files using the same business definitions and filters visible in the SQL file. They are **CSV-based validation results**, not a claim that the queries were executed against the user's PostgreSQL database. Before publishing, compare them with the actual PostgreSQL query output.

## 1. Scope and business definitions

- **Eligible orders:** Orders whose status is not `canceled` or `unavailable`.
- **Item revenue:** Sum of `order_items.price` for eligible orders. Freight charges are excluded.
- **Freight revenue:** Sum of `order_items.freight_value`, reported separately from item revenue.
- **Repeat customer:** A distinct `customer_unique_id` with more than one eligible order.
- **On-time delivery:** A delivered order where the actual delivery timestamp is earlier than or equal to the estimated delivery timestamp.
- **Delivery/review comparison:** Delivered orders with both delivery dates and at least one valid review score (1–5). Multiple reviews for an order are averaged before comparing groups.
- **Seller delivery outcome:** One row per seller/order pair. This is an order-level delivery outcome associated with orders containing that seller's item; it does not prove that the seller personally caused a delay.

## 2. Executive KPI summary

| KPI | Validated result |
|---|---:|
| Eligible orders | 98,207 |
| Eligible item revenue | R$13,494,400.74 |
| Eligible freight revenue | R$2,241,126.29 |
| Customers (distinct `customer_unique_id`) | 94,990 |
| Repeat customers | 2,888 |
| Repeat customer rate | 3.04% |
| Delivered orders with both actual and estimated dates | 96,470 |
| On-time or early delivered orders | 88,644 |
| Late delivered orders | 7,826 |
| On-time delivery rate | 91.89% |

## 3. Results by business question

### Question 1 – How many eligible orders and how much item revenue does the business generate?

- Eligible orders: **98,207**
- Eligible item revenue: **R$13,494,400.74**
- Eligible freight revenue, shown separately: **R$2,241,126.29**

**Interpretation:** Item revenue is the value of products sold, excluding freight. Freight should not be silently added to item revenue. If total customer charges are needed, show item revenue and freight as separate components and clearly label their sum.

### Question 2 – Which product categories contribute the most item revenue?

Top 10 categories, ranked by eligible item revenue:

| Rank | Product category | Item revenue (R$) | Freight revenue (R$) | Orders | Revenue share |
|---:|---|---:|---:|---:|---:|
| 1 | health_beauty | 1,255,695.13 | 181,970.65 | 8,800 | 9.31% |
| 2 | watches_gifts | 1,198,185.21 | 100,107.26 | 5,604 | 8.88% |
| 3 | bed_bath_table | 1,035,964.06 | 204,422.07 | 9,399 | 7.68% |
| 4 | sports_leisure | 979,740.92 | 167,503.71 | 7,673 | 7.26% |
| 5 | computers_accessories | 904,322.02 | 146,619.56 | 6,654 | 6.70% |
| 6 | furniture_decor | 727,465.05 | 172,160.99 | 6,425 | 5.39% |
| 7 | housewares | 626,825.80 | 145,209.34 | 5,847 | 4.65% |
| 8 | cool_stuff | 620,770.49 | 83,315.75 | 3,616 | 4.60% |
| 9 | auto | 586,585.73 | 92,020.91 | 3,872 | 4.35% |
| 10 | garden_tools | 481,009.94 | 98,515.26 | 3,505 | 3.56% |

**Interpretation:** `health_beauty` is the highest-revenue category in this calculation. `housewares` ranks seventh, with R$626,825.80 in item revenue. A Power BI visual configured to show only the Top 5 categories will not display housewares; use Top 10 or remove the Top N restriction if you want it visible.

### Question 3 – Which customer states contribute the most item revenue?

Top 10 states:

| Rank | Customer state | Item revenue (R$) | Orders |
|---:|---|---:|---:|
| 1 | SP | 5,163,867.22 | 41,127 |
| 2 | RJ | 1,811,623.42 | 12,698 |
| 3 | MG | 1,573,508.20 | 11,496 |
| 4 | RS | 742,559.78 | 5,417 |
| 5 | PR | 676,883.06 | 4,983 |
| 6 | SC | 518,578.28 | 3,600 |
| 7 | BA | 507,108.83 | 3,344 |
| 8 | DF | 300,886.45 | 2,121 |
| 9 | GO | 287,870.46 | 1,998 |
| 10 | ES | 273,532.13 | 2,018 |

**Interpretation:** São Paulo (SP) contributes the largest item revenue in the supplied data. This is a revenue total, not revenue per customer or per order.

### Question 4 – How concentrated is item revenue across product categories?

The category Pareto calculation gives the following cumulative shares:

| Category rank | Category | Revenue share | Cumulative share |
|---:|---|---:|---:|
| 1 | health_beauty | 9.31% | 9.31% |
| 2 | watches_gifts | 8.88% | 18.18% |
| 3 | bed_bath_table | 7.68% | 25.86% |
| 4 | sports_leisure | 7.26% | 33.12% |
| 5 | computers_accessories | 6.70% | 39.82% |
| 6 | furniture_decor | 5.39% | 45.21% |
| 7 | housewares | 4.65% | 49.86% |
| 8 | cool_stuff | 4.60% | 54.46% |
| 9 | auto | 4.35% | 58.81% |
| 10 | garden_tools | 3.56% | 62.37% |

**Interpretation:** The top 10 categories account for approximately **62.37%** of eligible item revenue. This is a category concentration view; it is not the same as an individual-product ranking.

### Question 5 – How do delivery outcomes relate to customer review scores?

| Delivery group | Reviewed orders | Average review score |
|---|---:|---:|
| Late | 7,661 | 2.57 / 5 |
| On time or early | 88,163 | 4.29 / 5 |

**Interpretation:** In the supplied data, late deliveries are associated with a lower average review score than on-time or early deliveries. This is an observed relationship and does not, by itself, prove causation.

### Question 6 – How do sellers compare on order-level on-time delivery outcomes?

The SQL query returns a row for every seller, sorted by on-time rate. The first 10 rows from the CSV-based recalculation are shown below:

| Seller ID | Delivered seller-orders | On-time rate |
|---|---:|---:|
| 0015a82c2db000af6aaaf3ae2ecb0532 | 3 | 100.00% |
| 003554e2dce176b5555353e4f3555ac8 | 1 | 100.00% |
| 00ab3eff1b5192e5f1a63bcecfee11c8 | 1 | 100.00% |
| 00d8b143d12632bad99c0ad66ad52825 | 1 | 100.00% |
| 010543a62bd80aa422851e79a3bc7540 | 2 | 100.00% |
| 010da0602d7774602cd1b3f5fb7b709e | 1 | 100.00% |
| 011b0eaba87386a2ae96a7d32bb531d1 | 1 | 100.00% |
| 01266d4c46afa519678d16a8b683d325 | 3 | 100.00% |
| 013900e863eace745d3ec7614cab5b1a | 23 | 100.00% |
| 014d9a685fd57276679edd00e07089e5 | 11 | 100.00% |

**Important limitation:** A 100% rate based on one or two orders is not strong evidence of consistently high performance. In a dashboard, consider displaying the delivered seller-order count alongside the rate and applying a minimum sample-size filter (for example, at least 20 or 50 delivered seller-orders). The threshold should be stated as an analysis choice, not treated as part of the original SQL query.

### Question 7 – How many customers place repeat orders?

- Distinct customers: **94,990**
- Repeat customers: **2,888**
- Repeat customer rate: **3.04%**

**Interpretation:** Approximately 3.04% of distinct customers in the eligible-order dataset placed more than one eligible order. The customer count is based on `customer_unique_id`, not the individual order-specific `customer_id`.

## 4. Monthly item revenue trend

The monthly results below use eligible orders and item revenue only. Months with no eligible orders are not shown by the source query because it groups existing order records.

| Month | Eligible orders | Item revenue (R$) |
|---|---:|---:|
| 2016-09 | 2 | 207.86 |
| 2016-10 | 293 | 44,507.30 |
| 2016-12 | 1 | 10.90 |
| 2017-01 | 787 | 120,098.27 |
| 2017-02 | 1,718 | 244,959.35 |
| 2017-03 | 2,617 | 368,341.32 |
| 2017-04 | 2,377 | 353,842.98 |
| 2017-05 | 3,640 | 503,159.19 |
| 2017-06 | 3,205 | 429,916.61 |
| 2017-07 | 3,946 | 492,287.30 |
| 2017-08 | 4,272 | 568,245.79 |
| 2017-09 | 4,227 | 621,415.91 |
| 2017-10 | 4,547 | 660,179.62 |
| 2017-11 | 7,423 | 1,003,862.14 |
| 2017-12 | 5,620 | 742,183.79 |
| 2018-01 | 7,187 | 945,456.29 |
| 2018-02 | 6,625 | 837,895.43 |
| 2018-03 | 7,168 | 981,051.06 |
| 2018-04 | 6,919 | 993,592.98 |
| 2018-05 | 6,833 | 992,871.75 |
| 2018-06 | 6,145 | 863,265.53 |
| 2018-07 | 6,233 | 878,044.27 |
| 2018-08 | 6,421 | 848,860.10 |
| 2018-09 | 1 | 145.00 |

## 5. Category Pareto versus individual-product contribution

The category-level Pareto analysis is query 8 in `sql/07 Answer business questions.sql`. It ranks **categories**, not individual products. Query 9 in that SQL file now separately calculates individual-product contribution using `product_id` and category.

The source product table does not provide a human-readable product name, so the product-level result is identified by `product_id` unless a separate, reliable product-name source is added. Run query 9 to produce the current product-level output; no product-level result table is claimed in this document.

## 6. Final validation checklist before publishing

- [ ] Run `sql/07 Answer business questions.sql` against your PostgreSQL database.
- [ ] Compare the PostgreSQL output with the CSV-based figures in this document.
- [ ] If figures differ, check that staging tables were loaded from the same CSV files and that the same order-status filter and revenue definition were applied.
- [ ] Confirm that `analytics.order_value` contains one row per order and sums item prices only, not freight.
- [ ] Save the actual query output or export it as CSV if you want a reproducible evidence file.
- [ ] Add the product-level query only if individual-product contribution is part of your final project questions.
- [ ] Keep the PBIX report's Top N filter consistent with the categories you want displayed (for example, Top 10 rather than Top 5).

## 7. Source files and reproducibility

This document was prepared by independently recalculating the relevant metrics from the supplied Olist CSV datasets and reviewing `sql/07 Answer business questions.sql`. It should be treated as a validation companion to the SQL script. It is not a substitute for the database's own query output, and the final GitHub version should be updated after PostgreSQL results have been checked.
