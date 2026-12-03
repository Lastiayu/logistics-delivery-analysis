-- 03_analysis.sql
-- Answers to Q1 to Q5 (docs/business_questions_and_kpis.md).
-- Uses the views from sql/02_views.sql, so every query follows the same rules:
-- delivered orders with a delivery date (96,470), late = delivered date after stimated date (by calendar date), and the latest review per order.
--
-- Run one query at a time. The "Result" notes are what I got when I ran each
-- query. The full result tables are saved in data_notes/analysis_results_notes.txt.


-- Q1a: Overall picture
-- Result: 96,470 delivered orders | 6,534 late | 6.77% late | 93.23% on time |
--         average delivery time 12.5 days
SELECT COUNT(*) AS delivered_orders,
       SUM(is_late) AS late_orders,
       ROUND(100.0 * SUM(is_late) / COUNT(*), 2) AS late_pct,
       ROUND(100.0 * (COUNT(*) - SUM(is_late)) / COUNT(*), 2) AS on_time_pct,
       ROUND(AVG(delivery_days), 2) AS avg_delivery_days
FROM v_orders_clean;

-- Q1b: How late are the late orders? (late orders only)
-- Result: 10.62 days on average
SELECT ROUND(AVG(delay_days), 2) AS avg_delay_days_late_only
FROM v_orders_clean
WHERE is_late = 1;

-- Q2: Late rate by customer state
-- States with fewer than 100 orders are flagged and not ranked
-- Result: 27 states, 24 ranked and 3 low sample (RR 41 orders, AP 67, AC 80).
--         Highest late rate (ranked): AL 21.41% (397 orders), MA 17.43% (717),
--         SE 15.22% (335), PI 13.87% (476), CE 13.76% (1,279).
--         Lowest late rate (ranked): AM 2.76% (145 orders), RO 2.88% (243),
--         PR 4.04% (4,923), SP 4.49% (40,494), MG 4.57% (11,354).
--         Most late orders: SP 1,820 | RJ 1,495 (12.11%) | MG 519.
--         The average delay of late orders is based on very few orders in
--         small states (for example AM: 4 late orders, average 30.25 days),
--         so it is not reliable there.
SELECT customer_state,
       COUNT(*) AS orders,
       SUM(is_late) AS late_orders,
       ROUND(100.0 * SUM(is_late) / COUNT(*), 2) AS late_pct,
       ROUND(AVG(CASE WHEN is_late = 1 THEN delay_days END), 2) AS avg_delay_days_late_only,
       CASE WHEN COUNT(*) >= 100 THEN 'ranked' ELSE 'low sample' END AS sample_flag
FROM v_orders_clean
GROUP BY customer_state
ORDER BY (COUNT(*) >= 100) DESC, late_pct DESC;

-- Q3a: Sellers with the highest late rate (at least 50 orders)
-- Result: top 3 are 54965bbe... 30.14% (73 orders, 22 late), beadbee3... 23.44%
--         (64 orders, 15 late), a49928bc... 21.88% (96 orders, 21 late).
--         These sellers have few orders, so their rates are uncertain (for 73
--         orders the margin of error is about 10 points). Treat them as
--         sellers to look at, not as proven problems.
SELECT seller_id,
       COUNT(*) AS orders,
       SUM(is_late) AS late_orders,
       ROUND(100.0 * SUM(is_late) / COUNT(*), 2) AS late_pct
FROM v_order_seller
GROUP BY seller_id
HAVING COUNT(*) >= 50
ORDER BY late_pct DESC
LIMIT 20;

-- Q3b: Sellers with the most late orders (at least 50 orders)
-- Result: top 3 are 4a3ca931... 172 late of 1,772 orders (9.71%), 1f50f920...
--         124 late of 1,399 (8.86%), 4869f7a5... 118 late of 1,124 (10.50%).
--         Only one seller is in both top-20 lists: 06a2c3af... (389 orders,
--         74 late, 19.02%).
SELECT seller_id,
       COUNT(*) AS orders,
       SUM(is_late) AS late_orders,
       ROUND(100.0 * SUM(is_late) / COUNT(*), 2) AS late_pct
FROM v_order_seller
GROUP BY seller_id
HAVING COUNT(*) >= 50
ORDER BY late_orders DESC
LIMIT 20;

-- Q3c: How many sellers (and orders) fall below the threshold and are not ranked?
-- Result: 2,545 sellers below 50 orders (about 86% of sellers) |
--         23,832 seller-order pairs
SELECT COUNT(*) AS sellers_below_50, SUM(orders) AS seller_order_pairs
FROM (
  SELECT seller_id, COUNT(*) AS orders
  FROM v_order_seller
  GROUP BY seller_id
  HAVING COUNT(*) < 50
);

-- Q3d: Categories ranked by late rate (at least 100 orders, uncategorized excluded)
-- Result: 51 categories. Highest late rate: audio 11.78% (348 orders),
--         home_confort 9.44% (392), fashion_underwear_beach 9.40% (117),
--         books_technical 8.20% (256), office_furniture 8.05% (1,254).
--         Lowest: construction_tools_safety 2.52% (159), food_drink 3.62% (221),
--         agro_industry_and_commerce 3.95% (177).
--         Most late orders: bed_bath_table 689 (7.43%), health_beauty 649
--         (7.51%), sports_leisure 495 (6.57%). Their rates are close to the
--         overall rate (6.77%), so the counts mostly reflect volume.
--         Category names follow the translation table, including its spelling
--         (for example home_confort and costruction_tools_garden).
SELECT category,
       COUNT(*) AS orders,
       SUM(is_late) AS late_orders,
       ROUND(100.0 * SUM(is_late) / COUNT(*), 2) AS late_pct
FROM v_order_category
WHERE category <> 'Uncategorized'
GROUP BY category
HAVING COUNT(*) >= 100
ORDER BY late_pct DESC;

-- Q3e: Uncategorized orders (reported separately)
-- Result: 1,392 orders | 101 late | 7.26%
SELECT category,
       COUNT(*) AS orders,
       SUM(is_late) AS late_orders,
       ROUND(100.0 * SUM(is_late) / COUNT(*), 2) AS late_pct
FROM v_order_category
WHERE category = 'Uncategorized'
GROUP BY category;

-- Q4a: Review score for late vs on-time orders (reviewed orders only)
-- Result: on time: 89,443 reviewed orders, average score 4.29, 9.27% scored 1 or 2 |
--         late: 6,381 reviewed orders, average score 2.27, 62.40% scored 1 or 2
SELECT CASE WHEN is_late = 1 THEN 'late' ELSE 'on time' END AS delivery,
       COUNT(review_score) AS reviewed_orders,
       ROUND(AVG(review_score), 2) AS avg_review_score,
       ROUND(100.0 * SUM(review_score <= 2) / COUNT(review_score), 2) AS pct_scores_1_or_2
FROM v_orders_clean
WHERE review_score IS NOT NULL
GROUP BY is_late;

-- Q4b: Review score by how late the order was
-- The number at the start of each label only keeps the groups in order.
-- Result: on time or early 4.29 (89,443 orders) | 1 to 3 days late 3.29 (1,852) |
--         4 to 7 days late 2.10 (1,748) | 8 or more days late 1.70 (2,781)
SELECT CASE WHEN is_late = 0 THEN '1 on time or early'
            WHEN delay_days <= 3 THEN '2 1 to 3 days late'
            WHEN delay_days <= 7 THEN '3 4 to 7 days late'
            ELSE '4 8 or more days late' END AS delay_group,
       COUNT(review_score) AS reviewed_orders,
       ROUND(AVG(review_score), 2) AS avg_review_score
FROM v_orders_clean
WHERE review_score IS NOT NULL
GROUP BY delay_group
ORDER BY delay_group;

-- Q4c: Review coverage among the analyzed orders
-- Result: 96,470 delivered orders | 95,824 with a review | 646 without
SELECT COUNT(*) AS delivered_orders,
       COUNT(review_score) AS with_review,
       COUNT(*) - COUNT(review_score) AS without_review
FROM v_orders_clean;

-- Q5a: Late rate by purchase month (January 2017 onward)
-- Result: 20 months, 2017-01 to 2018-08. The late rate is about 3% in many
--         months of 2017 (2.79% to 3.03% in Jan, Feb, May, Jun, Jul, Aug), then:
--         2017-11 12.40% (904 late) | 2018-02 14.13% (926 late) |
--         2018-03 18.96% (1,328 late) | 2018-04 4.50% | 2018-06 1.16% (lowest).
--         These three spike months hold 3,158 of the 6,534 late orders
--         (about 48%) and about 22% of all orders.
SELECT strftime('%Y-%m', purchase_date) AS month,
       COUNT(*) AS orders,
       SUM(is_late) AS late_orders,
       ROUND(100.0 * SUM(is_late) / COUNT(*), 2) AS late_pct
FROM v_orders_clean
WHERE purchase_date >= '2017-01-01'
GROUP BY month
ORDER BY month;

-- Q5b: Check for Q5. How many orders per month are not delivered?
-- Result: the share of orders not delivered is 6.25% in 2017-01 and 7.13% in
--         2017-02, then between about 1% and 4% from mid-2017 on (2.47% in
--         2018-08). 2018-09 has 16 orders and 2018-10 has 4 orders, none
--         delivered, so they are not part of the trend.
SELECT strftime('%Y-%m', order_purchase_timestamp) AS month,
       COUNT(*) AS all_orders,
       SUM(order_status = 'delivered') AS delivered_orders,
       ROUND(100.0 * (COUNT(*) - SUM(order_status = 'delivered')) / COUNT(*), 2) AS pct_not_delivered
FROM orders
WHERE order_purchase_timestamp >= '2017-01-01'
GROUP BY month
ORDER BY month;