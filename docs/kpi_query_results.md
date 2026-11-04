# KPI Query Results — Olist E-Commerce Sales & Customer Performance Analytics

**Document status:** Results recorded from the supplied SQL output files; review and validation still required  
**Project:** Olist E-Commerce Sales & Customer Performance Analytics  
**Target path:** `docs/kpi_query_results.md`  
**Source SQL:** `06_KPI_Mapping.sql`  
**Purpose:** Match each exported PostgreSQL result to the query that produced it, record the returned values, and document interpretation notes and limitations.

>---

## 1. Result-matching method

The result ZIP contains seven CSV files. The files have generated timestamp-based names rather than descriptive query names. They have therefore been matched to the SQL statements using the returned column aliases and, where aliases are missing, the SELECT-column order and query sequence.

| SQL query in `06_KPI_Mapping.sql` | Matching evidence |
|---|---|---|
| Count distinct eligible orders | Output column `total_orders` |
| Item revenue and freight cost | Two aggregate columns `sum` and `sum-2`, matching `SUM(price)` then `SUM(freight_value)` |
| Average order value | Output column `item_aov` |
| On-time delivery rate |Output columns `eligiblie_delivered_orders`, `on_time_delivery`, `on_time_rate` |
| Delivery group review score| Output columns `delivery_group`, `sample_size`, `count`, `review_score` |
| Repeat-customer rate | Output columns `eligible_orders`, `repeat_customers`, `repeat_customer_rate` |
| Seller-associated delivered orders | Output columns `seller_id`, `seller_associated_delivered_orders`, `shared_multi_seller_orders`, `percentage_compromised_delivery_date` |

The additional column-inspection and table-preview statements at the end of the SQL file do not have corresponding exported CSV files in the supplied ZIP.

---

## 2. Query results

### 2.1 Total eligible orders

**SQL query purpose:** Count distinct orders after excluding `unavailable` and `canceled` statuses.

| Output alias | Returned value |
|---|---:|
| `total_orders` | 98,207 |

**Interpretation:** The query returned **98,207 eligible orders** under the status exclusions written in the SQL.

**Calculation used:**
```sql
SELECT COUNT(DISTINCT order_id) AS total_orders
FROM staging.orders
WHERE order_status NOT IN ('unavailable', 'canceled');
```

**Validation note:** This value depends on the status-exclusion policy in the query. The output alone does not show the status distribution or prove that these are the final approved business exclusions.

### 2.2 Item revenue and freight charges

**SQL query purpose:** Sum product item prices and freight values separately across `staging.order_items`.

| SELECT expression | Exported column | Returned value |
|---|---|---:|
| `SUM(price)` | `sum` | 13,591,643.70 |
| `SUM(freight_value)` | `sum-2` | 2,251,909.54 |

**Interpretation:**
- **Item revenue:** 13,591,643.70
- **Freight charges:** 2,251,909.54

The CSV headers `sum` and `sum-2` were generated because the SQL expressions do not have explicit aliases. Their mapping is based on the order of the two expressions in the SELECT statement.

**Calculation used:**
```sql
SELECT
    SUM(price),
    SUM(freight_value)
FROM staging.order_items;
```

**Validation notes:**
- These totals are calculated over all rows in `staging.order_items`; this query does not join to orders or apply the eligible-order status filter.
- Item revenue excludes freight. Freight is reported separately.
- The output does not establish whether these totals reconcile to a separately built analytics table or payment totals.
- For clearer future exports, use explicit aliases such as `item_revenue` and `freight_charges`.

### 2.3 Average order value (AOV)

**SQL query purpose:** Aggregate item prices to one row per order, retain eligible orders, and divide the summed item revenue by the number of eligible orders that have an item-value row.


| Output alias | Returned value |
|---|---:|
| `item_aov` | 137.4189221886169920 |

**Reported AOV (rounded for presentation):** **137.42**

**Interpretation:** The query returned an average item revenue of approximately **137.42 per included order**. Freight is not included.

**Calculation logic:** The `order_value` CTE sums `price` by `order_id`. The `eligible_order` CTE excludes `unavailable` and `canceled` orders. The final inner join includes eligible orders that have a matching row in `order_value`.

**Validation note:** Because the final query uses an inner join, an eligible order without an item row would not be included in the denominator. Confirm whether this is the intended AOV population before approving the KPI.

### 2.4 On-time delivery rate

**SQL query purpose:** Evaluate delivered orders that have both actual and estimated customer-delivery timestamps. An order is counted on time when actual delivery is less than or equal to the estimated delivery timestamp.

| Output alias | Returned value |
|---|---:|
| `eligiblie_delivered_orders` | 96,470 |
| `on_time_delivery` | 88,644 |
| `on_time_rate` | 91.88763346117964133900 |

**Reported on-time delivery rate (rounded):** **91.89%**

**Interpretation:** Of the 96,470 delivered orders with both required timestamps, 88,644 were delivered on or before the estimated delivery timestamp.

**Calculation logic:**
```sql
actual_delivery_timestamp <= estimated_delivery_timestamp
```

**Validation notes:**
- The output column is spelled `eligiblie_delivered_orders` in the SQL. This is a spelling error in the alias; the value itself is recorded as returned.
- The query uses `COUNT(*)`, so the result assumes the filtered `staging.orders` rows represent one row per order. Confirm `order_id` uniqueness.
- Delivered orders missing either timestamp are excluded from this denominator.

### 2.5 Repeat-customer rate

**SQL query purpose:** Group eligible orders by non-null `customer_unique_id`, count distinct orders per customer, then calculate the percentage of customers with more than one eligible order.


| Output alias | Returned value |
|---|---:|
| `eligible_orders` | 94,990 |
| `repeat_customers` | 2,888 |
| `repeat_customer_rate` | 3.04032003368775660600 |

**Reported repeat-customer rate (rounded):** **3.04%**

**Interpretation:** The query found 2,888 repeat customers among 94,990 eligible unique customers, giving a repeat-customer rate of approximately 3.04%.

**Important alias issue:** The SQL labels the first output column `eligible_orders`, but the final query is counting rows from `customer_order`, where each row represents one `customer_unique_id`. Therefore, **94,990 is the number of eligible unique customers, not the number of eligible orders**. The alias should be renamed to `eligible_unique_customers` in the SQL.

**Validation notes:**
- The calculation excludes null `customer_unique_id` values.
- It excludes orders with `unavailable` and `canceled` statuses.
- The denominator is customers with at least one eligible order, not total orders.
- The result should be described as a customer-level repeat rate, not the percentage of orders made by repeat customers.

### 2.6 Delivery group review score

**SQL query purpose:** Group delivered orders with both delivery timestamps and a non-null review score into `early_delivery` or `late`, then calculate the average review score for each group.


| Delivery group | `sample_size` | `count` | Returned `review_score` |
|---|---:|---:|---:|
| `late` | 7,700 | 7,700 | 3 |
| `early_delivery` | 88,653 | 88,653 | 4 |

**Interpretation:**
- Late-delivery group: 7,700 joined rows; average review score rounded to **3**.
- Early/on-time group: 88,653 joined rows; average review score rounded to **4**.

**Calculation logic:** The SQL labels an order `early_delivery` when actual delivery is less than or equal to estimated delivery. Therefore, this group includes orders delivered exactly on the estimated date as well as early deliveries.

**Validation notes:**
- The query uses a `LEFT JOIN` to reviews and then filters to non-null `review_score`; in practice, rows without a review are removed.
- `sample_size` and `COUNT(review_score)` are equal in the returned output because the query filters out null review scores.
- If an order can have multiple review rows, the join can produce multiple rows for an order. The output should therefore be treated as joined review/order rows unless one-review-per-order uniqueness is verified.
- `ROUND(AVG(review_score), 0)` rounds the average to a whole number. The exact unrounded averages are not available in this export.
- This comparison shows an association between delivery group and review score; it does not prove that delivery timing caused the score difference.

### 2.7 Seller-associated delivered orders

**SQL query purpose:** For each seller, count distinct delivered orders containing at least one item from that seller, count the seller's orders that involved multiple sellers, and calculate the latter as a percentage of the seller's delivered-order count.

**Export size and summary:**

| Result measure | Value |
|---|---:|
| Seller rows returned | 2,970 |
| Distinct seller IDs in result | 2,970 |
| Sum of seller-associated delivered-order counts | 97,811 |
| Sum of shared multi-seller order counts across sellers | 2,616 |
| Sellers with at least one shared multi-seller order | 823 |
| Sellers with no shared multi-seller orders | 2,147 |
| Highest seller-associated delivered-order count for one seller | 1,819 |
| Highest shared multi-seller order count for one seller | 99 |
| Mean of seller-level shared-order percentages | 3.24% |
| Median of seller-level shared-order percentages | 0.00% |
| Sellers whose seller-level percentage is 100% | 22 |

**Interpretation:** The export contains one result row for each of 2,970 sellers. Across seller rows, there are 97,811 seller-to-delivered-order associations. The sum is not a count of globally distinct orders because an order involving multiple sellers can be counted once for each associated seller.

**Important alias/meaning issue:** The SQL output column `percentage_compromised_delivery_date` is calculated as:

`shared multi-seller delivered orders ÷ seller-associated delivered orders × 100`

This calculation does **not** measure a compromised delivery date. It measures the percentage of that seller's associated delivered orders that were shared multi-seller orders. Rename the alias to something accurate, such as `shared_multi_seller_order_pct`, if this is the intended metric.

**Additional validation notes:**
- The query requires `order_status = 'delivered'` and a non-null actual delivery date. It does not require a non-null estimated delivery date.
- The result is seller-associated order volume, not seller-specific delivery performance. The order-level delivery timestamp cannot identify which seller caused or controlled the delivery outcome.
- The mean of seller-level percentages gives each seller equal weight; it is not the same as the overall shared-order percentage across all seller-order associations.
- The sum of shared multi-seller counts across sellers can count the same multi-seller order more than once.

---

## 3. Consolidated KPI results

| KPI / result | Returned value | Presentation value |
|---|---:|---:|---|
| Total eligible orders | 98,207 | 98,207 |
| Item revenue | 13,591,643.70 | 13,591,643.70 | 
| Freight charges | 2,251,909.54 | 2,251,909.54 |
| Average order value | 137.4189221886169920 | 137.42 | 
| Eligible delivered orders | 96,470 | 96,470 |
| On-time deliveries | 88,644 | 88,644 |
| On-time delivery rate | 91.88763346117964133900 | 91.89% |
| Eligible unique customers (currently mis-aliased as `eligible_orders`) | 94,990 | 94,990 | 
| Repeat customers | 2,888 | 2,888 |
| Repeat-customer rate | 3.04032003368775660600 | 3.04% |
| Late-group review score (rounded) | 3 | 3 |
| Early/on-time-group review score (rounded) | 4 | 4 |
| Seller rows returned | 2,970 | 2,970 |

The item revenue and freight totals are raw item-table aggregates and do not use the eligible-order filter. The AOV, order, delivery, repeat-customer, review, and seller outputs use the populations defined by their respective SQL statements; these populations are not interchangeable.

---

These are documentation findings from comparing the supplied SQL with its exported output. They are not evidence that the SQL was edited or rerun.

---


## 6. Source files and limitations

### Files inspected

- `06_KPI_Mapping.sql` — SQL statements and output aliases used to identify the queries.
- `kpi_definitions(1).md` — the project's KPI definition document, used as the formatting and terminology reference.

---

## 7. Document status

Source SQL reviewed: `06_KPI_Mapping.sql`  
KPI definition reference reviewed: `kpi_definitions(1).md`  

