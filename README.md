
# Delivery Performance Analysis: Late Deliveries in a Brazilian Online Marketplace

This is a portfolio project about late deliveries in an online marketplace in Brazil.

I used SQL, Python, and Power BI to analyze delivery data and answer a few questions: How often do orders arrive late? Which states, sellers, and product categories have more late deliveries? And do late deliveries have anything to do with customer review scores?

## Summary

For this project, I used the Olist Brazilian E-Commerce Public Dataset from Kaggle.

After cleaning the data, I analyzed 96,470 orders that had a delivery date. Out of these orders, **6.77% (6,534 orders) arrived later than the estimated delivery date.**

I also found that late deliveries do not happen equally across all states and months. Some states have much higher late rates than others, and a large number of late orders happened during just a few months.

There is also a clear difference in customer reviews. Orders that arrived late had an average review score of 2.27, while orders that arrived on time had an average score of 4.29.

The data helps show where and when late deliveries happen, but it does not tell us exactly why. Because of that, my recommendations focus on which areas should be checked first and what should be monitored.

## Business questions

These are the main questions I wanted to answer through this project:

| # | Question |
|---|---|
| Q1 | How many delivered orders arrived later than the estimated delivery date? |
| Q2 | Which customer states have the highest late delivery rates? |
| Q3 | Which sellers and product categories have more late deliveries? |
| Q4 | Do orders that arrive late receive lower review scores? |
| Q5 | How does the late delivery rate change over time? |

The problem statement is available in [`docs/problem_statement.md`](docs/problem_statement.md).

The business questions and KPI definitions are explained in [`docs/business_questions_and_kpis.md`](docs/business_questions_and_kpis.md).

## Key findings

These findings show patterns in the data. They do not prove what causes late deliveries.

- **Overall:** 6.77% of delivered orders arrived late. Orders took 12.5 days to arrive on average, with a median of 10 days. For late orders, the average delay was 10.62 days, while the median was 7 days.

- **States:** Among states with at least 100 orders, late rates range from 2.76% (AM) to 21.41% (AL). SP has the most late orders (1,820), but its late rate is only 4.49%. RJ has the second-highest number of late orders (1,495), with a late rate of 12.11%.

- **Sellers:** Some sellers have very high late rates, but they also have fewer orders, so their results are less certain. One seller appears in both top-20 rankings for the highest late rate and the highest number of late orders. This seller has 389 orders, with 74 arriving late (19.02%).

- **Categories:** Among 51 categories with at least 100 orders, late rates range from 2.52% to 11.78%. Audio has the highest rate at 11.78%. The categories with the most late orders have rates close to the overall average. This is mainly because they have more orders.

- **Reviews:** Late orders have an average review score of 2.27, compared with 4.29 for on-time orders. Also, 62.40% of reviewed late orders received a score of 1 or 2, compared with 9.27% of on-time orders. The longer the delay, the lower the average score: 3.29 for 1 to 3 days late, 2.10 for 4 to 7 days late, and 1.70 for 8 or more days late.

- **Over time:** During many months in 2017, the late rate was around 3%. However, it increased to 12.40% in November 2017, 14.13% in February 2018, and 18.96% in March 2018. These three months account for about 48% of all late orders. The number of orders alone does not explain these increases, and the data does not show what caused them.

For more details, see [`docs/findings_draft.md`](docs/findings_draft.md).

## Recommendations

Based on the findings, here are the main things I think should be checked first:

1. Check states based on both their late rates and the number of late orders. RJ should be checked first.
2. Take a closer look at certain sellers, starting with the one that appears in both rankings.
3. Check the audio category to understand why its late rate is higher than other categories.
4. Keep track of the late rate every month and look into the months with unusually high rates.
5. Pay more attention to orders that arrive 8 or more days late because they have the lowest review scores.
6. Collect more delivery information, such as delivery company details, shipping updates, and reasons for delays.

These are suggestions based on the data, not proven solutions.

For the full explanation, see [`docs/recommendations.md`](docs/recommendations.md).

## Dashboard

I also built a Power BI dashboard with three pages using the cleaned data. Each page focuses on a different part of the analysis.

The DAX formulas used in the dashboard are available in [`dashboard/dax_measures.md`](dashboard/dax_measures.md).

I also included a PDF version of the dashboard in [`dashboard/dashboard.pdf`](dashboard/dashboard.pdf).

**Overview**

This page shows the overall delivery performance, including the number of orders, late delivery rate, and monthly delivery trends.

![Overview page](dashboard/page1_overview.png)

**Delay drivers**

This page looks at late deliveries by state, seller, and product category.

![Delay drivers page](dashboard/page2_delay_drivers.png)

**Customer impact**

This page shows how late deliveries are related to customer review scores and how scores change based on the number of delay days.

![Customer impact page](dashboard/page3_customer_impact.png)

## How I worked

Here is how I worked on this project, from the beginning until the final dashboard:

- **Understanding the data:** Before starting the analysis, I checked the data for duplicate records, missing values, incorrect dates, and relationships between tables. I also wrote down what I found and the decisions I made in [`data_notes/exploration_log.md`](data_notes/exploration_log.md).

- **Documentation:** I created an ERD ([`docs/erd.png`](docs/erd.png)) to show how the tables are connected, along with a data dictionary ([`data_notes/data_dictionary.md`](data_notes/data_dictionary.md)) to explain the columns.

- **SQL:** I created views to keep the calculation rules in one place. Then I wrote queries for Q1 to Q5 and saved the results next to each query.

- **Python:** I used a cleaning notebook to prepare the data. I also checked whether the results from Python matched the SQL results.

- **Power BI:** I built the data model and created DAX measures for the dashboard. I checked the numbers against the SQL results before using them in the visuals.

- **Project management:** I used a Trello board to keep track of tasks, problems, decisions, and possible risks. I also wrote down the problems I found and how I fixed them.

## Definitions and method

To make the analysis easier to understand, here are the rules I used:

- **Orders analyzed:** I only included delivered orders that had a delivery date. There were 96,470 such orders out of 99,441 orders.

- **Late:** An order is counted as late if its actual delivery date is after the estimated delivery date. I compared the dates by day, not by time. This is important because all estimated delivery dates are saved at midnight. Comparing the exact time could incorrectly mark orders delivered on the same day as late.

- **Unit of analysis:** I counted each order once. However, an order with more than one seller or product category can appear under each seller or category. This applies to 1.32% and 0.75% of delivered orders, respectively.

- **Reviews:** I used one review per order, keeping the latest review. Orders without a review were only left out of the review analysis. They were still included in the other calculations.

- **Minimum sample sizes:** To avoid ranking groups with too few orders, I only ranked states and categories with at least 100 orders and sellers with at least 50 orders.

## Limitations

There are a few things to keep in mind when looking at the results:

- The data shows patterns, not the actual reasons behind late deliveries. There is no information about delivery companies, routes, or shipping events, so I cannot tell exactly why an order arrived late or why the late rate increased in certain months.

- Delivery dates are only available for each order, not for each seller. If an order has more than one seller, I cannot tell which seller caused the delay.

- The review analysis only includes orders that have a review. This covers 99.33% of the analyzed orders.

- Sellers, states, and categories with fewer orders than the minimum requirements are not included in the rankings. Because of this, some smaller groups are not covered.

- I did not analyze trends before January 2017 because there were very few orders during that period. The available delivered orders also end in August 2018.

- The data comes from one Brazilian online marketplace and covers the period from 2016 to 2018. The results may be different for other marketplaces, countries, or time periods.

## Repository structure

Here is how the project files are organized:

```text
logistics-delivery-analysis/
├── README.md
├── requirements.txt
├── docs/
│   ├── problem_statement.md
│   ├── business_questions_and_kpis.md
│   ├── findings_draft.md
│   ├── recommendations.md
│   ├── erd.png
│   └── erd.dbml
├── data_notes/
│   ├── data_dictionary.md
│   ├── exploration_log.md
│   ├── data_exploration_summary.md
│   └── analysis_results_notes.txt
├── sql/
│   ├── 00_setup_indexes.sql
│   ├── 00_setup_translations.sql
│   ├── 01_data_exploration.sql
│   ├── 02_views.sql
│   └── 03_analysis.sql
├── notebooks/
│   └── 01_cleaning.ipynb
└── dashboard/
    ├── logistics_delivery_dashboard.pbix
    ├── dashboard.pdf
    ├── dax_measures.md
    ├── page1_overview.png
    ├── page2_delay_drivers.png
    └── page3_customer_impact.png
```

## How to run this project

The raw dataset is not included in this repository, so you need to download it first if you want to run the project yourself.

### 1. Download the data

Download the dataset from [Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) and extract the files.

### 2. Create the database

Open SQLite using a tool such as DB Browser for SQLite.

Create a database at `data/logistics.db` and import these seven CSV files as tables:

- `orders`
- `customers`
- `order_items`
- `order_reviews`
- `products`
- `sellers`
- `product_category_translation`

The `geolocation` and `order_payments` files are not used in this project.

### 3. Set up the database

Run these SQL files:

- `sql/00_setup_indexes.sql`
- `sql/00_setup_translations.sql`
- `sql/02_views.sql`

The notebook also creates the views, so you can set them up there as well.

### 4. Clean the data

First, install the required Python packages and create a virtual environment:

```bash
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
```

Then open `notebooks/01_cleaning.ipynb` and run all cells.

The cleaned files will be saved in `data/processed/`.

### 5. Run the analysis

Open `sql/03_analysis.sql` and run the queries one by one.

The results from my analysis are written as comments next to each query, so you can compare your results with mine.

### 6. Open the dashboard

Open `dashboard/logistics_delivery_dashboard.pbix` using Power BI Desktop on Windows.

The file already contains the saved data. If you want to refresh it, go to **Transform data**, then **Data source settings**.

Update each data source so it points to the matching CSV file in `data/processed/`. The saved file paths currently point to my computer, so you will need to change them.

## Data and license

- **Data:** [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) on Kaggle. This is a public dataset with anonymized order information from a Brazilian online marketplace between 2016 and 2018.

- **License:** [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/).

- The original dataset is not included in this repository. The Power BI file contains a cleaned version of the data. It is shared under the same license for non-commercial, learning, and portfolio purposes. Credit for the original data goes to Olist.

## About me

I'm Lasti, a fresh graduate in Applied Informatics Engineering.

I'm currently looking for opportunities as a System Analyst, Data Analyst, Business Analyst, IT Project Coordinator, or Management Trainee.

Through this project, I wanted to show how I approach a data project, starting from understanding the problem and checking the data, then cleaning and analyzing it, building a dashboard, and documenting the results.

I also included the problems I found, the decisions I made, and the limitations of the analysis instead of only showing the final results.

You can find me on GitHub: [Lastiayu](https://github.com/Lastiayu).
