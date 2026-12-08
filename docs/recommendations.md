
# Recommendations (Draft)

These recommendations are based on the results in `findings_draft.md` and the dashboard. They show which problems should be checked first and what needs to be watched over time.

These are only suggestions. They are not guaranteed solutions because the data can show where late deliveries happen, but it cannot tell us exactly why they happen. If the data does not give an answer, I have written "not known" instead of guessing.

All results are based on 96,470 orders that have a delivery date. Out of these orders, 6,534 arrived late, giving an overall late rate of 6.77%.

## 1. Check the states with the most late deliveries

**Finding:**

The number of late deliveries is quite different across states. Among states with at least 100 orders, these five have the highest late rates:

- AL: 21.41% (397 orders)
- MA: 17.43% (717 orders)
- SE: 15.22% (335 orders)
- PI: 13.87% (476 orders)
- CE: 13.76% (1,279 orders)

SP has the highest number of late orders (1,820), but its late rate is only 4.49%, which is lower than the overall rate.

RJ has the second-highest number of late orders (1,495), and its late rate is also high at 12.11%. This makes RJ one of the main states that needs attention.

**Likely cause:**

Not known. The data does not include delivery company names, routes, or delivery distances, so it is not possible to know what causes the delays.

**Recommended action:**

I would start with RJ because it has both a high late rate and a high number of late orders.

After that, I would check AL, MA, SE, PI, and CE because they also have high late rates.

It is also important to check whether the estimated delivery times for these states are realistic. Making the estimated delivery time longer could make the late rate look better, even if the actual delivery time does not improve. So, any changes to delivery estimates should also be checked against the actual delivery time.

**How to measure it:**

Check the late rate and average delivery time for each state every month. Compare them with the overall results. The target should be decided together with the operations manager.

## 2. Check sellers with a lot of late deliveries

**Finding:**

One seller (06a2c3af..., 389 orders) appears in both top-20 rankings. This seller has 74 late orders, with a late rate of 19.02%.

The sellers with the highest numbers of late orders are:

- 4a3ca931...: 172 late orders out of 1,772 orders (9.71%).
- 1f50f920...: 124 late orders out of 1,399 orders (8.86%).
- 4869f7a5...: 118 late orders out of 1,124 orders (10.50%).

Their late rates are not too far from the overall average.

Some other sellers have higher late rates, but they do not have many orders. For example, the seller with the highest rate (54965bbe...) has a late rate of 30.14% from only 73 orders. This result is not very certain because the margin of error is about 10 percentage points.

There are also 2,545 sellers (about 86%) with fewer than 50 orders. These sellers are not included in the rankings.

**Likely cause:**

Not known. The delivery date is recorded for each order, not for each seller. Also, 1.32% of orders have more than one seller. Because of this, the data cannot tell us which seller caused the delay in those orders.

**Recommended action:**

I would check seller 06a2c3af... first because it appears in both rankings.

After that, I would check the three sellers with the highest numbers of late orders. Even a small improvement from these sellers could help reduce many late deliveries.

For sellers with high late rates but fewer orders, I would keep watching their results before deciding that they have a delivery problem.

**How to measure it:**

Check each seller's late rate every month. Only include sellers with at least 50 orders. Also, keep track of which sellers appear in the top rankings.

## 3. Take a closer look at the audio category

**Finding:**

There are 51 categories with at least 100 orders. Their late rates range from 2.52% to 11.78%. Most categories have late rates between around 4% and 8%.

Audio has the highest late rate at 11.78%. It has 348 orders, and 41 of them arrived late.

The categories with the most late orders are:

- bed_bath_table: 689 late orders (7.43%).
- health_beauty: 649 late orders (7.51%).
- sports_leisure: 495 late orders (6.57%).

However, their late rates are still close to the overall rate. Their high numbers of late orders are mostly because they have more orders.

There are also 1,392 orders without a category. Their late rate is 7.26%.

**Likely cause:**

Not known. The delays could be related to the products or the sellers. The data does not have enough information to tell which one is responsible.

**Recommended action:**

I would start by checking the audio category to see whether the high late rate comes from only a few sellers or from most sellers in that category.

For the larger categories, I would not make any big changes yet because their late rates are still close to the overall rate.

**How to measure it:**

Check the audio late rate every month and compare it with the overall late rate.

## 4. Watch the late rate every month

**Finding:**

During many months in 2017, the late rate was around 3%. But it increased quite a lot in these months:

- November 2017: 12.40%.
- February 2018: 14.13%.
- March 2018: 18.96%.

After that, the rate dropped to 4.50% in April 2018.

These three months had 3,158 late orders out of 6,534, which is about 48% of all late orders. They also made up around 22% of all orders.

The increase was not simply because there were more orders. February and March 2018 had about the same number of orders as January and April 2018, but their late rates were much higher.

**Likely cause:**

Not known. There is no information in the dataset that explains why the late rate went up during these months.

**Recommended action:**

I would suggest checking the late rate every month so that any sudden increase can be noticed early.

The operations manager should also help decide when the late rate is high enough to need attention.

For the months with very high late rates, it would be useful to check other information, such as delivery company records and any problems that happened during those weeks. This can help find out what happened before making any conclusions.

**How to measure it:**

Check the late rate every month and see how many of all late orders come from the months with the highest late rates.

## 5. Pay more attention to orders that arrive very late

**Finding:**

Orders that arrive late tend to get lower review scores.

The average review score for late orders is 2.27, while orders that arrive on time have an average score of 4.29.

The difference is also clear when looking at low scores:

- 62.40% of reviewed late orders received a score of 1 or 2.
- Only 9.27% of reviewed on-time orders received a score of 1 or 2.

The longer the delay, the lower the average review score:

- 1 to 3 days late: 3.29.
- 4 to 7 days late: 2.10.
- 8 or more days late: 1.70.

About 44% of reviewed late orders (2,781 out of 6,381) arrived 8 or more days late.

**Likely cause:**

Late deliveries are linked to lower review scores, but this does not mean that late delivery is the only reason for low scores. Other problems with an order could also affect how customers rate their experience.

**Recommended action:**

I would focus on orders that are very late, especially those delayed by 8 days or more.

These orders have the lowest review scores and make up a large part of all late orders.

One idea worth trying is to contact customers when their orders are likely to arrive late. This could help customers know what is happening with their orders. However, this is only an idea to test, not something that has been proven by this analysis.

**How to measure it:**

Check how many orders are delayed by 8 days or more and the average review score of late orders every month.

## 6. Collect more information to understand the reasons for late deliveries

**Finding:**

There are still some things that this analysis cannot explain, such as:

- Why did the late rate increase so much in certain months?
- Which seller caused the delay when an order had more than one seller?
- Were the delays caused by the seller, the delivery company, or the estimated delivery time?

The current data does not have enough information to answer these questions.

**Recommended action:**

For future analysis, I suggest collecting more information about each order, such as:

- The name or ID of the delivery company.
- Shipping updates, such as when the order is handed over to the delivery company and when it arrives in the destination state.
- The reason why an order was delayed.
- Separate delivery dates for each seller when an order has more than one seller.

Zip codes should also be saved as text instead of numbers. This is because some zip codes start with zero, and saving them as numbers removes the first zero.

**How to measure it:**

Check whether these details are available and properly filled in for most orders. Having this information will make it easier to understand why deliveries are late in future analyses.

## What these recommendations do not mean

- They do not mean that we already know why deliveries are late. The current data cannot prove the exact reasons.
- They do not mean that certain sellers or categories are the "worst". They only show which ones are worth checking first. Results from sellers or categories with fewer orders are less certain.
- They do not set any targets for delivery performance. The targets should be discussed and agreed on with the people responsible for managing deliveries.