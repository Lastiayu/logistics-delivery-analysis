# Findings and Analysis

This analysis is based on the results from `sql/03_analysis.sql`, covering **96,470 delivered orders** with a recorded delivery date.

For this analysis, an order is considered late if it arrives after the estimated delivery date. The comparison is based on calendar dates. All findings show relationships between variables, not direct causes.

## Answers to the Business Questions

| # | Question | Findings | Evidence | Notes and Limitations |
| --- | --- | --- | --- | --- |
| **Q1** | What share of delivered orders arrive late? | Out of 96,470 delivered orders, **6,534 (6.77%)** arrived late, while the remaining **93.23%** arrived on time or earlier than expected. On average, orders took 12.5 days to arrive, with a median of 10 days. For late orders, the average delay was 10.62 days, while the median was 7 days. | Q1a, Q1b, and notebook results for medians | Orders that were not delivered or did not have a delivery date were excluded. The average delivery time is higher than the median because some orders took much longer than usual. For example, 298 orders took more than 60 days to arrive, and the longest delivery took 210 days. Because of this, the median gives a better idea of the typical delivery time. |
| **Q2** | Which customer states have the highest late delivery rates? | Delivery performance varies across states. Among states with at least 100 orders, AL has the highest late rate at **21.41%**, followed by MA (17.43%), SE (15.22%), PI (13.87%), and CE (13.76%). On the other hand, AM (2.76%), RO (2.88%), PR (4.04%), SP (4.49%), and MG (4.57%) have the lowest rates. SP has the highest order volume, with 40,494 orders, and also the highest number of late orders (1,820). However, its late rate is still below the overall average. RJ comes second in the number of late orders, with 1,495 orders and a late rate of 12.11%. | Q2 | States with fewer than 100 orders (RR, AP, and AC) were excluded from the ranking. Although AM has a low late rate, it only has 145 orders, including 4 late orders, so the result should be interpreted carefully. Average delay is also less reliable for states with only a small number of late orders. |
| **Q3** | Which sellers and product categories are most associated with late deliveries? | For sellers with at least 50 orders, the three highest late rates are 30.14% (73 orders), 23.44% (64 orders), and 21.88% (96 orders). When looking at the total number of late orders, the top seller has 172 late orders out of 1,772 orders, giving a late rate of 9.71%. One seller appears in both top-20 lists, with 74 late orders out of 389 orders (19.02%). Around 86% of sellers (2,545 sellers) have fewer than 50 orders and were excluded from the ranking. For product categories, late rates range from 2.52% for construction\_tools\_safety to 11.78% for audio, based on 51 categories with at least 100 orders. Most categories have late rates between 4% and 8%. Categories such as bed\_bath\_table (689 late orders), health\_beauty (649), and sports\_leisure (495) have the highest numbers of late orders, but their late rates are still close to the overall average. This suggests that their high numbers are mainly related to having more orders. Orders without a recorded category have a late rate of 7.26% (1,392 orders). | Q3a to Q3e | These results show an association, not proof that a seller or category causes delays. Some sellers have high late rates but relatively few orders, making their results less reliable. For example, a seller with 73 orders has an estimated margin of error of around 10 percentage points. Also, delivery dates are recorded at the order level, so it is difficult to identify which seller was responsible when an order contains products from multiple sellers. |
| **Q4** | Are late deliveries associated with lower review scores? | Yes. There is a clear difference in review scores between late and on-time orders. Late orders have an average review score of **2.27**, while on-time orders have an average of **4.29**. Around 62.40% of late orders received a score of 1 or 2, compared with only 9.27% of on-time orders. Review scores also get lower as delivery delays become longer: 3.29 for orders delayed by 1–3 days, 2.10 for delays of 4–7 days, and 1.70 for delays of 8 days or more. | Q4a to Q4c | Only orders with review scores were included. Out of 96,470 delivered orders, 95,824 had reviews, while 646 did not. These results show a strong relationship between delivery delays and lower customer ratings, but they do not prove that late delivery is the only reason for lower scores. |
| **Q5** | How has the late delivery rate changed over time? | During many months in 2017, the late delivery rate stayed around 3%. However, it increased to **12.40% in November 2017, 14.13% in February 2018, and 18.96% in March 2018**. The rate then dropped to 4.50% in April 2018. Interestingly, these three months (November 2017, February 2018, and March 2018) account for 3,158 of all late orders, or around 48%, even though they represent only about 22% of total orders. | Q5a, Q5b | The increase cannot be explained by order volume alone. February and March 2018 had roughly the same number of orders as January and April 2018. However, the available data does not explain what caused these increases. September and October 2018 had very few orders and no completed deliveries, so they were excluded from the trend analysis. |

## Key Takeaways

After looking at all five business questions, a few things stood out from the analysis:

1. **Late deliveries are not evenly distributed.** Some states have much higher late rates than others. The highest rates are mostly found in states such as AL, MA, and SE. Meanwhile, SP and RJ have the largest numbers of late orders because they handle a much higher volume of orders.
2. **A large share of late orders happened in just three months.** November 2017, February 2018, and March 2018 together account for almost half of all late deliveries. This makes these months worth looking into further.
3. **Late deliveries are strongly linked to lower customer ratings.** Customers who received their orders late were much more likely to give low review scores. The longer the delay, the lower the average review score.
4. **Differences between product categories are not as large as differences between states.** Most categories have late rates between 4% and 8%, while some states have much higher rates.

Overall, the results suggest that delivery performance and customer satisfaction are closely related. Late deliveries may be one of the important factors behind negative customer experiences.

## Limitations of the Analysis

Although the analysis shows several interesting patterns, there are some things that cannot be explained using the available data:

- **The reasons behind late deliveries are unknown.** The dataset shows when an order arrived, but it does not explain why it was late or what happened during the months with unusually high late rates.
- **It is difficult to identify which seller or carrier caused a delay.** Some orders contain products from multiple sellers, while the delivery date is only recorded once for the entire order.
- **The relationship between late deliveries and low review scores does not automatically mean one causes the other.** Other factors, such as product quality, customer service, or issues during delivery, may also affect customer ratings.
- **Some seller and state results are based on a small number of orders.** These results should be treated carefully because a few late orders can have a big impact on the percentage.

## Additional Check: Undelivered Orders

I also checked the percentage of orders that had not been delivered to see whether they could affect the late delivery trend.

From mid-2017 onward, the share of undelivered orders stayed between around 1% and 4%. In August 2018, for example, the percentage was 2.47%.

This suggests that orders still in transit are unlikely to have a major impact on the late delivery rates in the most recent months. However, this does not completely rule out their influence.

## Final Conclusion

Based on the analysis, most delivered orders arrived on time, with only **6.77%** arriving later than expected. However, delivery performance was not consistent across all states and months.

The most interesting finding is the relationship between delivery delays and customer satisfaction. Late orders received noticeably lower review scores, and longer delays were associated with even lower ratings.

For the business, this suggests that improving delivery performance could be an important area to focus on when trying to improve customer experience. However, further analysis would be needed to understand the actual reasons behind delivery delays and their impact on customer satisfaction.
