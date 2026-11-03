# Customer Identifier Analysis

**Evidence reviewed:** `sql/03_profilling_data.sql`; 

## Purpose

This note documents the customer identifiers and repeat-order pattern found in the Olist raw data. `customer_id` links an order to a customer record in `raw.customers`; `customer_unique_id` is the identifier used to group customer records for repeat-purchase analysis.

## Verified query results

### Orders table completeness and key counts

| Check | Result | Interpretation |
|---|---:|---|
| Rows in `raw.orders` | 99,441 | The orders table contains 99,441 records in the supplied output. |
| Missing/blank `order_id` values | 0 | No missing or blank order IDs were reported by the supplied check. |
| Distinct `order_id` values | 99,441 | Distinct order IDs equal the row count, supporting uniqueness of `order_id` in this table. |
| Customer rows in `raw.customers` | 99,441 | The customer table contains 99,441 records in the supplied output. |
| Distinct `customer_id` values | 99,441 | Every customer row has a distinct `customer_id` according to the supplied aggregate result. |
| Distinct `customer_unique_id` values | 96,096 | The unique-customer identifier has fewer distinct values than customer records. |

The supplied order-ID result therefore shows 99,441 rows, zero missing/blank order IDs, and 99,441 distinct order IDs. This is evidence for completeness and uniqueness of the order key in the queried `raw.orders` table.

### Order-status distribution

| Order status | Records |
|---|---:|
| delivered | 96,478 |
| shipped | 1,107 |
| canceled | 625 |
| unavailable | 609 |
| invoiced | 314 |
| processing | 301 |
| created | 5 |
| approved | 2 |
| **Total** | **99,441** |

The status counts sum to the total order-row count of 99,441. The dataset is heavily concentrated in `delivered` orders, but other statuses are present and should not be silently excluded from future KPI definitions.

### Purchase timestamp ranges by status

The supplied query groups records by `order_status` and returns the minimum and maximum `order_purchase_timestamp` for each status.

| Status | Earliest purchase timestamp | Latest purchase timestamp |
|---|---|---|
| approved | 2017-02-06 20:18:17 | 2017-04-25 01:25:34 |
| canceled | 2016-09-05 00:15:34 | 2018-10-17 17:30:18 |
| created | 2017-11-06 13:12:34 | 2018-02-09 17:21:04 |
| delivered | 2016-09-15 12:16:38 | 2018-08-29 15:00:37 |
| invoiced | 2016-10-04 13:02:10 | 2018-08-14 18:45:08 |
| processing | 2016-10-05 22:44:13 | 2018-07-23 18:03:03 |
| shipped | 2016-09-04 21:15:19 | 2018-09-03 09:06:57 |
| unavailable | 2016-10-05 14:16:28 | 2018-08-21 12:21:00 |

These are purchase-timestamp ranges grouped by status, not delivery-date ranges. The earliest timestamp in the results is for a `shipped` order on 2016-09-04; the latest is for a `canceled` order on 2018-10-17.

### Orders table column metadata

The supplied `information_schema.columns` output lists eight columns, and all are reported as `text`:

- `order_id`
- `customer_id`
- `order_status`
- `order_purchase_timestamp`
- `order_approved_at`
- `order_delivered_carrier_date`
- `order_delivered_customer_date`
- `order_estimated_delivery_date`

**Implication:** timestamp-like fields are stored as `text` in the current raw table. Before date arithmetic, delivery-delay calculations, or time-series analysis, convert them safely to timestamp/date types in a staging or analytical layer and handle null or malformed values.

## Repeat orders by unique customer

The supplied “Orders per unique customer” query result contains **2,997 rows** and the columns `customer_unique_id` and `order_per_customer`. The result is filtered to unique customers with more than one distinct joined order.

| Orders per unique customer | Number of unique customers |
|---:|---:|
| 2 | 2,745 |
| 3 | 203 |
| 4 | 30 |
| 5 | 8 |
| 6 | 6 |
| 7 | 3 |
| 9 | 1 |
| 17 | 1 |
| **Total** | **2,997** |

The output contains 2,997 distinct `customer_unique_id` values. The maximum `order_per_customer` value is **17**. The distribution above sums to 2,997 customers.

This is evidence that the join between `raw.customers` and `raw.orders` returns 2,997 unique-customer identifiers with more than one distinct order, under the query's current logic. The query joins on `customer_id`, counts distinct `order_id`, and does not filter order statuses or apply a reporting window.

**Do not calculate a repeat-customer rate from this result alone.** The result excludes customers with only one order, so it does not provide the denominator. A rate also requires an agreed definition of eligible orders (including the status policy) and a reporting period.

## SQL review and correction required

In `sql/03_profilling_data.sql`, the two “Flagging data anomalies” queries are duplicates. Both group by `customer_id` and test whether that ID maps to more than one `customer_unique_id`. The second query's comment says it checks the reverse mapping, but its SQL does not do that.

Use the following for the reverse direction:

```sql
-- Flag customer_unique_id values linked to multiple customer_id records
SELECT customer_unique_id,
       COUNT(DISTINCT customer_id) AS customer_ids
FROM raw.customers
GROUP BY customer_unique_id
HAVING COUNT(DISTINCT customer_id) > 1
ORDER BY customer_ids DESC;
```

The first query can remain as the check for a `customer_id` mapping to multiple `customer_unique_id` values, with a clear comment.

## Checks not represented by supplied outputs

The supplied files cover the orders row count, order column metadata, order status counts, order-ID completeness/distinctness, purchase timestamp ranges, customer identifier counts, and the repeat-order result. No separate result export was supplied for either customer-mapping anomaly query. Those results are not claimed as database-verified in this report.

The standalone `SELECT * FROM raw.orders` export contains the order records themselves; it is useful as a query output/data extract but is not an additional aggregate validation result.

## Conclusion

The supplied results support these conclusions:

1. `raw.orders` contains 99,441 rows, with no missing/blank order IDs and 99,441 distinct order IDs.
2. The order-status totals reconcile to 99,441.
3. The customer aggregate reports 99,441 customer rows, 99,441 distinct `customer_id` values, and 96,096 distinct `customer_unique_id` values.
4. The repeat-order query returns 2,997 unique-customer identifiers with more than one joined order; one has 17 orders.
5. All eight listed `raw.orders` columns are currently typed as `text`, including timestamp fields.
6. The two mapping-anomaly queries in `sql/03_profilling_data.sql` need correction because they currently test the same direction.

These are profiling findings, not a complete data-quality sign-off. Correct the duplicated query before relying on it, and document the repeat-order status policy and reporting window before publishing a repeat-customer KPI.
