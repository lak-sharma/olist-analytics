# Data dictionary and table grain

The source dataset contains nine CSV files. The raw schema preserves imported source values as text; the staging schema applies data types and constraints. This is a high-level guide to the key entities, not an exhaustive list of every source column.

| Source file / table | Intended grain | Key analytical use |
|---|---|---|
| `olist_orders_dataset.csv` / `orders` | One row per order | Status, purchase timestamp, delivery timestamps, customer relationship |
| `olist_order_items_dataset.csv` / `order_items` | One row per item line within an order | Product revenue, freight, seller and product analysis |
| `olist_order_payments_dataset.csv` / `order_payments` | One row per payment record within an order | Payment method and total payment value |
| `olist_order_reviews_dataset.csv` / `order_reviews` | One row per review record | Review score and delivery experience comparison |
| `olist_customers_dataset.csv` / `customers` | One row per customer/order-specific customer ID | Customer location and stable `customer_unique_id` |
| `olist_sellers_dataset.csv` / `sellers` | One row per seller | Seller location and seller-order analysis |
| `olist_products_dataset.csv` / `products` | One row per product | Product attributes and category |
| `olist_geolocation_dataset.csv` / `geolocation` | One row per geolocation record | Raw geographic reference; not currently staged into analytics views |
| `product_category_name_translation.csv` / `category_translation` | One row per category translation | Portuguese-to-English category labels |

## Important identifiers and grains

- `order_id`: identifies an order. It can appear in multiple item, payment and review rows.
- `order_item_id`: identifies an item line within an order; use the composite `(order_id, order_item_id)` when checking item-line uniqueness.
- `customer_id`: source customer record key; it is not the stable repeat-customer identifier.
- `customer_unique_id`: stable customer identity used for repeat-customer calculations.
- `product_id`: identifies a product. A product may appear in many order-item rows.
- `seller_id`: identifies a seller. An order may involve multiple sellers.

## Analytical view grains

| View | Intended grain |
|---|---|
| `analytics.order_value` | One row per order with aggregated item revenue, freight and item-line count |
| `analytics.payment_by_order` | One row per order with aggregated payment value |
| `analytics.order_analysis` | One row per order, joining order, customer, order value and payment summaries |
| `analytics.dim_products` | One row per product |
| `analytics.dim_order_items` | One row per order-item line |
| `analytics.order_review` | One row per order with review average and review count |
| `analytics.customer_order_summary` | One row per nonblank stable customer ID |

The geolocation source is loaded to `raw.geolocation`, but this project version intentionally does not create a staging geolocation table because the current analytical views do not use it.
