
# DAX Measures

The Power BI file (`logistics_delivery_dashboard.pbix`) is a binary file, so we cannot see the formulas directly on GitHub. That's why I created this page to show all the calculated columns and measures used in the dashboard, including their formulas and what they do.

## Notes

- All measures follow the rules explained in `docs/business_questions_and_kpis.md`. An order is counted as delivered only if it has a delivery date. An order is considered late if it arrives after the estimated delivery date. The dates are compared by day.
- I created the measures one by one and checked the results using card visuals in Power BI. I also compared the numbers with the SQL results to make sure everything was correct before using them in the charts.
- Review scores range from 1 to 5. In the CSV file, I saved them as whole numbers, like 5 instead of 5.0. This is because Power BI on computers with Indonesian regional settings can read the dot in 5.0 as a thousands separator.
- I also added minimum order limits for rankings. States and categories need at least 100 orders, while sellers need at least 50 orders.
- If your Power BI uses semicolons instead of commas in formulas, just change the commas between arguments to semicolons.
- There are three main tables in this model:
  - `orders_clean`: contains one row for each order.
  - `order_seller`: contains order and seller information.
  - `order_category`: contains order and category information.

  The seller and category tables are connected to `orders_clean` through `order_id`. One order can appear in more than one row in the seller or category tables.

## Calculated columns (table `orders_clean`)

**1. Purchase Month**

```dax
Purchase Month = DATE(YEAR(orders_clean[purchase_date]), MONTH(orders_clean[purchase_date]), 1)
```

This column shows the month when an order was placed. It uses the first day of each month so the data can be grouped by month in the trend chart. The format is yyyy-mm.

**2. Delivery Status**

```dax
Delivery Status = IF(orders_clean[is_late] = 1, "Late", "On time")
```

This column simply shows whether an order arrived late or on time. I use it in the review charts.

**3. Delay Group**

```dax
Delay Group =
SWITCH(
    TRUE(),
    orders_clean[is_late] = 0, "On time or early",
    orders_clean[delay_days] <= 3, "1 to 3 days late",
    orders_clean[delay_days] <= 7, "4 to 7 days late",
    "8 or more days late"
)
```

This column puts orders into groups based on how many days late they arrived. For example, orders that were 1 to 3 days late go into the second group. The numbers at the beginning of each group name help Power BI show them in the correct order.

## Measures on `orders_clean`

| Measure | Formula | Expected value |
|---|---|---|
| Delivered Orders | `COUNTROWS(orders_clean)` | 96,470 |
| Late Orders | `CALCULATE(COUNTROWS(orders_clean), orders_clean[is_late] = 1)` | 6,534 |
| Late Rate | `DIVIDE([Late Orders], [Delivered Orders])` | 6.77% |
| On-Time Rate | `DIVIDE([Delivered Orders] - [Late Orders], [Delivered Orders])` | 93.23% |
| Avg Delivery Days | `AVERAGE(orders_clean[delivery_days])` | 12.50 |
| Median Delivery Days | `MEDIAN(orders_clean[delivery_days])` | 10 |
| Avg Delay Days (Late Orders) | `CALCULATE(AVERAGE(orders_clean[delay_days]), orders_clean[is_late] = 1)` | 10.62 |
| Median Delay Days (Late Orders) | `CALCULATE(MEDIAN(orders_clean[delay_days]), orders_clean[is_late] = 1)` | 7 |
| Avg Review Score | `AVERAGE(orders_clean[review_score])` | Between 1 and 5 (4.29 for on-time orders, 2.27 for late orders) |
| Reviewed Orders | `COUNT(orders_clean[review_score])` | 95,824 |
| Review Coverage | `DIVIDE([Reviewed Orders], [Delivered Orders])` | 99.33% |
| Late Rate (min 100 orders) | `IF([Delivered Orders] >= 100, [Late Rate], BLANK())` | Blank for groups with fewer than 100 orders |

**Low Score Share**

This measure shows how many reviewed orders received a score of 1 or 2. Orders without a review score are not included in the calculation.

```dax
Low Score Share =
DIVIDE(
    CALCULATE(COUNT(orders_clean[review_score]), orders_clean[review_score] <= 2),
    COUNT(orders_clean[review_score])
)
```

I left out blank review scores because I only want to count orders that actually have a score.

Expected results:
- Late orders: 62.40%
- On-time orders: 9.27%

## Measures on `order_seller`

| Measure | Formula | Expected value |
|---|---|---|
| Seller Orders | `COUNTROWS(order_seller)` | Total orders for each seller |
| Seller Late Orders | `CALCULATE(COUNTROWS(order_seller), order_seller[is_late] = 1)` | Late orders for each seller |
| Seller Late Rate | `DIVIDE([Seller Late Orders], [Seller Orders])` | For example, 30.14% for the seller with the highest rate (73 orders) |
| Seller Late Rate (min 50 orders) | `IF([Seller Orders] >= 50, [Seller Late Rate], BLANK())` | Blank for sellers with fewer than 50 orders |

**Seller Rank by Late Rate**

This measure ranks sellers based on their late delivery percentage. Only sellers with at least 50 orders are included. If two sellers have the same percentage, they get the same rank.

```dax
Seller Rank by Late Rate =
IF(
    [Seller Orders] >= 50,
    RANKX(
        FILTER(ALL(order_seller[seller_id]), [Seller Orders] >= 50),
        [Seller Late Rate],
        ,
        DESC,
        SKIP
    )
)
```

**Seller Rank by Late Orders**

This measure ranks sellers based on how many late orders they have. Sellers need at least 50 orders to be included. If two sellers have the same number of late orders, they get the same rank.

```dax
Seller Rank by Late Orders =
IF(
    [Seller Orders] >= 50,
    RANKX(
        FILTER(ALL(order_seller[seller_id]), [Seller Orders] >= 50),
        [Seller Late Orders],
        ,
        DESC,
        SKIP
    )
)
```

For both seller tables, I only show sellers ranked from 1 to 10. Sellers without a rank are not shown.

I used these ranking measures instead of the Top N filter in Power BI. When I tried using Top N together with another measure filter, the tables showed no results. Using ranking measures solved this problem.

## Measures on `order_category`

| Measure | Formula | Expected value |
|---|---|---|
| Category Orders | `COUNTROWS(order_category)` | Total orders for each category |
| Category Late Orders | `CALCULATE(COUNTROWS(order_category), order_category[is_late] = 1)` | Late orders for each category |
| Category Late Rate | `DIVIDE([Category Late Orders], [Category Orders])` | For example, 11.78% for audio |
| Category Late Rate (min 100 orders) | `IF([Category Orders] >= 100, [Category Late Rate], BLANK())` | Blank for categories with fewer than 100 orders |

Some orders do not have a category. I put these orders into a separate group called "Uncategorized" so they can still be counted, but they are not included in the category rankings.

**Uncategorized Orders**

```dax
Uncategorized Orders = CALCULATE(COUNTROWS(order_category), order_category[category] = "Uncategorized")
```

Expected result: 1,392 orders.

**Uncategorized Late Orders**

```dax
Uncategorized Late Orders = CALCULATE(COUNTROWS(order_category), order_category[category] = "Uncategorized", order_category[is_late] = 1)
```

Expected result: 101 late orders.

**Uncategorized Late Rate**

```dax
Uncategorized Late Rate = DIVIDE([Uncategorized Late Orders], [Uncategorized Orders])
```

Expected result: 7.26%.

## How I checked everything

After creating the measures, I checked the numbers in Power BI and compared them with the results from the SQL queries in `sql/03_analysis.sql` (Q1 to Q5).

I also checked the charts to make sure they showed the same results as the SQL queries:

- State, category, and seller charts were checked against Q2, Q3a, Q3b, and Q3d.
- Review charts were checked against Q4a and Q4b.

While checking everything, I found three problems:

- The review scores were imported with values 10 times higher than they should have been.
- One calculation was also counting orders that did not have a review score.
- One chart caption was still showing numbers from an older version of the measure.

I fixed all three problems and checked the results again against the SQL queries to make sure the numbers matched.