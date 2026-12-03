-- 02_views.sql
-- Views that apply the definitions from docs/business_questions_and_kpis.md once, so every query uses the same rules.
-- Run once after 00_setup_indexes.sql and 00_setup_translations.sql.

-- One row per delivered order that has a delivery date (96,470 orders).
-- late = delivered date is after the estimated date, compared by calendar date.
-- delay_days is negative for early deliveries; use it for late orders only (KPI 4).
CREATE VIEW IF NOT EXISTS v_orders_clean AS
WITH latest_review AS (
  SELECT order_id, review_score
  FROM (
    SELECT order_id, review_score,
           ROW_NUMBER() OVER (
             PARTITION BY order_id
             ORDER BY review_creation_date DESC, review_answer_timestamp DESC
           ) AS rn
    FROM order_reviews
  )
  WHERE rn = 1
)
SELECT o.order_id,
       c.customer_state,
       date(o.order_purchase_timestamp)         AS purchase_date,
       date(o.order_delivered_customer_date)    AS delivered_date,
       date(o.order_estimated_delivery_date)    AS estimated_date,
       julianday(date(o.order_delivered_customer_date))
         - julianday(date(o.order_purchase_timestamp))      AS delivery_days,
       julianday(date(o.order_delivered_customer_date))
         - julianday(date(o.order_estimated_delivery_date)) AS delay_days,
       CASE WHEN date(o.order_delivered_customer_date)
                 > date(o.order_estimated_delivery_date) THEN 1 ELSE 0 END AS is_late,
       r.review_score
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
LEFT JOIN latest_review r ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL;

-- One row per order and seller (an order with two sellers appears twice).
CREATE VIEW IF NOT EXISTS v_order_seller AS
SELECT DISTINCT oi.seller_id, oc.order_id, oc.is_late, oc.delay_days
FROM order_items oi
JOIN v_orders_clean oc ON oi.order_id = oc.order_id;

-- One row per order and category (an order with two categories appears twice).
-- Products without a category are labeled 'Uncategorized'.
CREATE VIEW IF NOT EXISTS v_order_category AS
SELECT DISTINCT oc.order_id,
       CASE WHEN p.product_category_name IS NULL THEN 'Uncategorized'
            ELSE COALESCE(t.product_category_name_english, p.product_category_name)
       END AS category,
       oc.is_late, oc.delay_days
FROM order_items oi
JOIN v_orders_clean oc ON oi.order_id = oc.order_id
JOIN products p ON oi.product_id = p.product_id
LEFT JOIN product_category_translation t
  ON p.product_category_name = t.product_category_name;