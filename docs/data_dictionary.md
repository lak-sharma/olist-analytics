# Data Dictionary

**Scope:** All columns in the nine supplied CSV files.  
**Type convention:** The raw loader is intended to preserve source fields as text. The type column records the expected typed staging representation where relevant. Exact PostgreSQL raw column types were not re-queried during this audit.

## `orders` — source grain: one row per order_id (observed unique)

| Column | Meaning | Raw / intended type | Key / relationship | Rule / limitation |
|---|---|---|---|---|
| `order_id` | Order identifier | text in raw; text | Candidate primary key; unique in supplied CSV | Required for a valid order; test non-empty |
| `customer_id` | Customer record identifier | text in raw; text | Links to customers.customer_id | One customer record per order in source |
| `order_status` | Current order status | text in raw; text | Status category | Preserve source label; define eligibility policy |
| `order_purchase_timestamp` | Order purchase timestamp | text in raw; timestamp after staging parse | Date role for sales trend | Parse failures must be counted |
| `order_approved_at` | Order approval timestamp | text in raw; timestamp after staging parse | Lifecycle timestamp | Missing values present |
| `order_delivered_carrier_date` | Carrier hand-off timestamp | text in raw; timestamp after staging parse | Delivery chronology | Missing values present |
| `order_delivered_customer_date` | Customer delivery timestamp | text in raw; timestamp after staging parse | Actual delivery date | Missing values are not automatically late |
| `order_estimated_delivery_date` | Estimated delivery timestamp | text in raw; timestamp after staging parse | Comparison date for on-time delivery | Validate chronology and missingness |
## `order_items` — source grain: one row per order_id + order_item_id (expected composite grain)

| Column | Meaning | Raw / intended type | Key / relationship | Rule / limitation |
|---|---|---|---|---|
| `order_id` | Order identifier | text in raw; text | Links to orders.order_id | Multiple item rows per order expected |
| `order_item_id` | Item sequence within order | text in raw; integer after staging cast | Composite key component with order_id | Do not treat as globally unique |
| `product_id` | Product identifier | text in raw; text | Links to products.product_id | Check orphan product IDs |
| `seller_id` | Seller identifier | text in raw; text | Links to sellers.seller_id | Check orphan seller IDs |
| `shipping_limit_date` | Seller shipping deadline | text in raw; timestamp after staging parse | Operational date | Validate parse and chronology |
| `price` | Product item price | text in raw; numeric(12,2) after cast | Item-level measure | Investigate negative values; aggregate at correct grain |
| `freight_value` | Freight charged for item line | text in raw; numeric(12,2) after cast | Item-level measure | Investigate negative values; keep separate from item revenue |
## `order_payments` — source grain: one row per order_id + payment_sequential (expected composite grain)

| Column | Meaning | Raw / intended type | Key / relationship | Rule / limitation |
|---|---|---|---|---|
| `order_id` | Order identifier | text in raw; text | Links to orders.order_id | Multiple payment rows per order expected |
| `payment_sequential` | Payment sequence within order | text in raw; integer after cast | Composite key component | Not globally unique |
| `payment_type` | Payment method | text in raw; text | Categorical | Profile unexpected labels |
| `payment_installments` | Number of installments | text in raw; integer after cast | Payment attribute | Investigate invalid numeric values |
| `payment_value` | Payment amount | text in raw; numeric(12,2) after cast | Payment-row measure | Do not add after item-level join |
## `order_reviews` — source grain: one review record; review_id duplicates observed

| Column | Meaning | Raw / intended type | Key / relationship | Rule / limitation |
|---|---|---|---|---|
| `review_id` | Review identifier | text in raw; text | Candidate key; duplicates observed | 98,410 distinct / 99,224 rows; investigate |
| `order_id` | Order identifier | text in raw; text | Links to orders.order_id | Multiple review rows may occur |
| `review_score` | Customer review score | text in raw; integer after cast | Quality metric | Observed values 1–5; test staging range |
| `review_comment_title` | Review title | text in raw; text | Free text | Many blanks expected |
| `review_comment_message` | Review message | text in raw; text | Free text | Many blanks expected |
| `review_creation_date` | Review creation timestamp | text in raw; timestamp after cast | Review timing | Validate parse |
| `review_answer_timestamp` | Review answer timestamp | text in raw; timestamp after cast | Response timing | Validate parse |
## `customers` — source grain: one row per customer_id (observed unique)

| Column | Meaning | Raw / intended type | Key / relationship | Rule / limitation |
|---|---|---|---|---|
| `customer_id` | Customer record identifier | text in raw; text | Candidate primary key; unique in CSV | Links to orders |
| `customer_unique_id` | Person-level customer identifier | text in raw; text | Repeat-customer key candidate | 96,096 distinct values; repeated across records |
| `customer_zip_code_prefix` | Customer ZIP prefix | text in raw; text | Geographic attribute | Keep as text to preserve leading zeros |
| `customer_city` | Customer city | text in raw; text | Geographic attribute | Standardization not yet defined |
| `customer_state` | Customer state | text in raw; text | Geographic attribute | Profile categories |
## `products` — source grain: one row per product_id (observed unique)

| Column | Meaning | Raw / intended type | Key / relationship | Rule / limitation |
|---|---|---|---|---|
| `product_id` | Product identifier | text in raw; text | Candidate primary key; unique in CSV | Test before relationship use |
| `product_category_name` | Original Portuguese category | text in raw; text | Links to category_translation.product_category_name | 610 blank values; preserve original category |
| `product_name_lenght` | Product name length (source spelling) | text in raw; integer after cast | Product attribute | Source header uses `lenght`; retain mapping |
| `product_description_lenght` | Product description length (source spelling) | text in raw; integer after cast | Product attribute | Source header uses `lenght`; retain mapping |
| `product_photos_qty` | Number of product photos | text in raw; integer after cast | Product attribute | Check missing/negative values |
| `product_weight_g` | Product weight in grams | text in raw; numeric after cast | Product attribute | Missing values present |
| `product_length_cm` | Product length in cm | text in raw; numeric after cast | Product attribute | Missing values present |
| `product_height_cm` | Product height in cm | text in raw; numeric after cast | Product attribute | Missing values present |
| `product_width_cm` | Product width in cm | text in raw; numeric after cast | Product attribute | Missing values present |
## `sellers` — source grain: one row per seller_id (observed unique)

| Column | Meaning | Raw / intended type | Key / relationship | Rule / limitation |
|---|---|---|---|---|
| `seller_id` | Seller identifier | text in raw; text | Candidate primary key; unique in CSV | Links to order_items |
| `seller_zip_code_prefix` | Seller ZIP prefix | text in raw; text | Geographic attribute | Keep as text |
| `seller_city` | Seller city | text in raw; text | Geographic attribute | Standardization not yet defined |
| `seller_state` | Seller state | text in raw; text | Geographic attribute | Profile categories |
## `geolocation` — source grain: ZIP-prefix geolocation records; duplicates present

| Column | Meaning | Raw / intended type | Key / relationship | Rule / limitation |
|---|---|---|---|---|
| `geolocation_zip_code_prefix` | ZIP prefix | text in raw; text | Potential geography join key | Many rows per ZIP prefix |
| `geolocation_lat` | Latitude | text in raw; numeric after validation | Coordinate | Validate range and duplicates |
| `geolocation_lng` | Longitude | text in raw; numeric after validation | Coordinate | Validate range and duplicates |
| `geolocation_city` | City | text in raw; text | Geographic attribute | May have spelling variants |
| `geolocation_state` | State | text in raw; text | Geographic attribute | Profile categories |
## `category_translation` — source grain: category mapping record; key needs test

| Column | Meaning | Raw / intended type | Key / relationship | Rule / limitation |
|---|---|---|---|---|
| `product_category_name` | Original Portuguese category | text in raw; text | Candidate mapping key | Check uniqueness |
| `product_category_name_english` | English category translation | text in raw; text | Translated label | May not cover every product category |

## Notes
- Source spelling such as `product_name_lenght` and `product_description_lenght` is preserved in the raw data. A staging alias may improve readability, but the source-to-alias mapping must be documented.
- ZIP prefixes are identifiers and should remain text, not be treated as ordinary numbers.
- Key labels above are candidate/expected relationships, not database constraints. Only uniqueness counts specifically described as observed were checked from CSV files.
