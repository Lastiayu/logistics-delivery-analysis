# Data Dictionary

## 1. About this document

This is a guide to the 7 tables (42 columns) I use for the delivery analysis. The data comes from the Olist Brazilian E-Commerce dataset on Kaggle. 
The descriptions are based on the dataset's documentation. The numbers (row counts, missing values, and so on) come from my own queries, which are saved in
`sql/01_data_exploration.sql`, and the results are written up in `exploration_log.md`.

A few things to know before you read the tables:

- Column names are copied exactly as they are in the source, even the misspelled ones (like `product_name_lenght`).
- Dates are stored as plain text in SQLite. That is normal, because SQLite has no date type.
- Every missing value is a NULL. I found no empty strings.
- The "Used?" column tells you whether I use the column in the analysis. KPI numbers point to `business_questions_and_kpis.md`.

| Table | Rows | Columns | Key |
|---|---|---|---|
| orders | 99,441 | 8 | order_id |
| customers | 99,441 | 5 | customer_id |
| order_items | 112,650 | 7 | order_id + order_item_id |
| order_reviews | 99,224 | 7 | no key (order_id is used to join) |
| products | 32,951 | 9 | product_id |
| sellers | 3,095 | 4 | seller_id |
| product_category_translation | 73 | 2 | product_category_name |

## 2. The tables

### 2.1 orders

One row per order. `order_id` is unique (99,441 rows).

| Column | Type | What it is | Missing | Used? | Notes |
|---|---|---|---|---|---|
| order_id | TEXT | The order's unique ID | 0% | Yes, join key | No duplicates |
| customer_id | TEXT | Links the order to its customer record | 0% | Yes, to get the customer's state | A new customer_id is created for every order |
| order_status | TEXT | Where the order is in the process | 0% | Yes, I only analyze delivered orders | delivered 96,478; shipped 1,107; canceled 625; unavailable 609; invoiced 314; processing 301; created 5; approved 2 |
| order_purchase_timestamp | TEXT | When the customer placed the order | 0% | Yes, for delivery days (KPI 3) and the monthly trend | Ranges from 2016-09-04 to 2018-10-17 across all statuses |
| order_approved_at | TEXT | When the payment was approved | 0.16% | No | Not needed for any KPI |
| order_delivered_carrier_date | TEXT | When the seller handed the order to the carrier | 1.79% | No | Not needed for any KPI. 1,350 delivered orders show a carrier date earlier than the approval date, which looks odd but does not affect my results |
| order_delivered_customer_date | TEXT | When the customer actually got the order | 2.98% | Yes, it defines "late" (KPI 1 to 4) | 8 delivered orders have no value, and 6 canceled orders do have one |
| order_estimated_delivery_date | TEXT | The delivery date promised to the customer | 0% | Yes, it defines "late" (KPI 1, 2, 4) | Always at midnight (00:00:00), so I compare "late" by date, not by time |

### 2.2 customers

One row per `customer_id`. Since a new `customer_id` is created for each order, this table has one row per order (99,441 rows).

| Column | Type | What it is | Missing | Used? | Notes |
|---|---|---|---|---|---|
| customer_id | TEXT | The ID that links a customer record to an order | 0% | Yes, join key | 99,441 different values |
| customer_unique_id | TEXT | The ID of the actual person; it stays the same across their orders | 0% | No | 96,096 different values for 99,441 rows, so some people ordered more than once |
| customer_zip_code_prefix | INTEGER | The first digits of the customer's zip code | 0% | No | See the zip code note below |
| customer_city | TEXT | The customer's city | 0% | No | I analyze at state level |
| customer_state | TEXT | The customer's state, as a two-letter code | 0% | Yes, for the regional analysis (Q2) | 27 different values, all two uppercase letters |

**Zip code note:** zip prefixes should have 5 digits, but 23,995 customers (about 24%) have a value below 10,000, and the smallest value is 1003. The
column is stored as a number, so a leading zero was most likely dropped (for example, 01003 became 1003). I don't use zip codes in the analysis, so this 
does not change any result.

### 2.3 order_items

One row per item in an order (112,650 rows). The key is `order_id` and `order_item_id` together.

| Column | Type | What it is | Missing | Used? | Notes |
|---|---|---|---|---|---|
| order_id | TEXT | Which order the item belongs to | 0% | Yes, join key | 1 to 21 items per order |
| order_item_id | INTEGER | The item's number inside its order | 0% | Yes, part of the key | Unique together with order_id |
| product_id | TEXT | Which product was sold | 0% | Yes, to get the product category | All 32,951 products show up here |
| seller_id | TEXT | Which seller sold it | 0% | Yes, for the seller analysis (Q3) | All 3,095 sellers show up here |
| shipping_limit_date | TEXT | The deadline for the seller to hand the item to the carrier | 0% | No | |
| price | REAL | The item's price | 0% | No | 0.85 to 6,735.00 (average 120.65); no zero or negative prices |
| freight_value | REAL | The shipping cost for the item | 0% | No | 0.00 to 409.68; 383 items (about 0.34%) have zero freight |

### 2.4 order_reviews

One row per review (99,224 rows). `review_id` is not unique, so I use `order_id` to connect reviews to orders, and I pick one review per order.

| Column | Type | What it is | Missing | Used? | Notes |
|---|---|---|---|---|---|
| review_id | TEXT | The review's ID | 0% | No | Not unique: 98,410 different values across 99,224 rows. I don't use it as a key |
| order_id | TEXT | Which order the review is about | 0% | Yes, join key | 0 to 3 reviews per order; 768 orders have none |
| review_score | INTEGER | The customer's rating, from 1 to 5 | 0% | Yes (KPI 5, Q4) | 1: 11,424; 2: 3,151; 3: 8,179; 4: 19,142; 5: 57,328 |
| review_comment_title | TEXT | The title of the written review | 88.34% | No | Most people don't write one |
| review_comment_message | TEXT | The text of the written review | 58.73% | No | |
| review_creation_date | TEXT | When the review survey was created | 0% | Yes, to pick the latest review per order | |
| review_answer_timestamp | TEXT | When the customer answered the survey | 0% | Yes, as a tie-breaker for the latest review | |

### 2.5 products

One row per product. `product_id` is unique (32,951 rows).

| Column | Type | What it is | Missing | Used? | Notes |
|---|---|---|---|---|---|
| product_id | TEXT | The product's unique ID | 0% | Yes, join key | |
| product_category_name | TEXT | The product category, in Portuguese | 1.85% | Yes, for the category analysis (Q3) | 610 products have no category. I report them as "Uncategorized" |
| product_name_lenght | INTEGER | How many characters are in the product name | 1.85% | No | Spelling is the same as the source. Missing for the same 610 products |
| product_description_lenght | INTEGER | How many characters are in the product description | 1.85% | No | Spelling is the same as the source. Missing for the same 610 products |
| product_photos_qty | INTEGER | How many photos the product has | 1.85% | No | Missing for the same 610 products |
| product_weight_g | INTEGER | The product's weight in grams | 0.01% | No | 2 products are missing |
| product_length_cm | INTEGER | The product's length in centimeters | 0.01% | No | 2 products are missing |
| product_height_cm | INTEGER | The product's height in centimeters | 0.01% | No | 2 products are missing |
| product_width_cm | INTEGER | The product's width in centimeters | 0.01% | No | 2 products are missing |

### 2.6 sellers

One row per seller. `seller_id` is unique (3,095 rows).

| Column | Type | What it is | Missing | Used? | Notes |
|---|---|---|---|---|---|
| seller_id | TEXT | The seller's unique ID | 0% | Yes, for the seller analysis (Q3) | Every seller shows up in order_items |
| seller_zip_code_prefix | INTEGER | The first digits of the seller's zip code | 0% | No | 1,027 sellers (about 33%) have a value below 10,000 (smallest is 1001), so a leading zero was most likely dropped, same as in the customers table |
| seller_city | TEXT | The seller's city | 0% | No | |
| seller_state | TEXT | The seller's state, as a two-letter code | 0% | No | 23 different values. I analyze by seller, not by seller state |

### 2.7 product_category_translation

One row per product category (73 rows). `product_category_name` is unique.

| Column | Type | What it is | Missing | Used? | Notes |
|---|---|---|---|---|---|
| product_category_name | TEXT | The category name in Portuguese | 0% | Yes, join key to products | Protected by a unique index |
| product_category_name_english | TEXT | The category name in English | 0% | Yes, for the names shown in reports | Two rows were added by me (see section 4) |

## 3. How the tables connect

| From | To | Column | How many | What I checked |
|---|---|---|---|---|
| orders | customers | customer_id | One to one in this dataset | No customer_id is used by more than one order, and there are no orphan rows. The same person can have several customer_id values, but they share one customer_unique_id |
| order_items | orders | order_id | Many to one (an order has 0 to 21 items) | 775 orders have no items (unavailable 603, canceled 164, created 5, invoiced 2, shipped 1). None of them are delivered |
| order_items | products | product_id | Many to one | All 32,951 products show up in order_items |
| order_items | sellers | seller_id | Many to one | All 3,095 sellers show up in order_items |
| order_reviews | orders | order_id | Many to one (an order has 0 to 3 reviews) | 768 orders have no review |
| products | product_category_translation | product_category_name | Many to one, optional | 610 products have no category. Every product that has a category has a translation |

I found no orphan rows in any of these connections.

## 4. What I changed in the source data

- I added two rows to `product_category_translation`, because these categories had no English name in the original data: `pc_gamer` became `gaming_pc`, and
  `portateis_cozinha_e_preparadores_de_alimentos` became `portable_kitchen_and_food_preparers`. These two translations are mine, not
  part of the original dataset (see `sql/00_setup_translations.sql`).
- I created indexes on the join columns to make queries faster, plus a unique index on `product_category_translation(product_category_name)` (see
  `sql/00_setup_indexes.sql`).
- I did not delete or edit any rows in the other tables.

## 5. Fields I calculate myself

These are defined in `business_questions_and_kpis.md`. I calculate them in queries and notebooks, so they are not stored in the source tables.

| Field | How it is defined |
|---|---|
| late | The delivered date is after the estimated delivery date, comparing calendar dates only |
| delivery days | Calendar days from the purchase date to the delivered date |
| delay days | Calendar days from the estimated date to the delivered date, for late orders only |

## 6. Tables I did not load

- `geolocation`: not needed for the main questions, because I analyze at state level.
- `order_payments`: payments are outside the scope of this delivery analysis.

## 7. Quirks to keep in mind

- `customer_id` is created for every order. To follow a real person across orders, use `customer_unique_id`.
- `review_id` is not unique, so reviews are joined by `order_id`.
- Estimated delivery dates are always at midnight, so "late" is compared by date.
- Zip code prefixes are stored as numbers, so leading zeros were most likely lost (in both the customers and sellers tables).
- Dates are stored as text.
- Two column names are misspelled in the source (`lenght`). I kept them as they are.

## 8. About the ERD

![ERD](../docs/erd.png)

Olist delivery analysis: logical data model (7 tables).

- The imported tables have no enforced keys. The relationships in the diagram are logical, and I checked them with join queries (no orphan rows).
- 775 orders have no items (none of them delivered), and 768 orders have no review.
