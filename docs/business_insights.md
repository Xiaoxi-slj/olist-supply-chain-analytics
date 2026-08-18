# Business Findings

The analysis points to three operational issues: performance volatility during peak periods, geographic concentration of delivery delays, and a small number of category and seller risk pockets.

## Peak-period performance

Overall on-time delivery was 91.89%. The rate fell to 85.69% in November 2017 and 78.64% in March 2018, when 1,496 orders were delivered late. It recovered to 98.64% by June 2018.

The pattern is concentrated in specific months rather than spread evenly across the observation period. Higher order volume coincided with weaker delivery performance, although the dataset is not sufficient to separate the effects of seller capacity, carrier performance, and accumulated backlog. A practical follow-up would be to monitor weekly backlog and dispatch compliance before peak periods and investigate any sustained decline from the portfolio baseline.

## Geographic differences

Among states with at least 500 eligible delivered orders, Maranhão (`MA`) recorded the highest delay rate at 19.67%. This was approximately 2.4 times the portfolio delay rate of 8.11% and 3.3 times São Paulo's (`SP`) 5.89%. Ceará (`CE`), Bahia (`BA`), and Rio de Janeiro (`RJ`) also exceeded 13%.

These differences indicate that a national average does not represent the customer experience in every region. Carrier routes, promise-date settings, and fulfillment coverage in the higher-delay states warrant separate review. The 500-order threshold is retained to reduce the influence of small samples.

## Category and seller risk

`office_furniture` had the longest average delivery time among the qualifying categories at 20.64 days, compared with 12.56 days across the portfolio. The result is consistent with the additional handling and transportation requirements often associated with bulky products, but the available data does not isolate the underlying cause.

Seller performance was also uneven. Among sellers with at least 100 eligible dispatch orders, the lowest dispatch on-time rate was 49.07%; the bottom-ten range was 49.07% to 67.91%. These sellers are suitable candidates for a focused review of processing time and dispatch reliability. Final customer delivery should be assessed separately because it also depends on carriers, destination geography, and promised delivery dates.

## Scope of interpretation

The results describe associations in the historical Olist data and should not be treated as causal estimates. The dataset does not include carrier contracts, warehouse capacity, inventory availability, route distance, or service-level targets. Those fields would be required to confirm the operational drivers behind the observed differences.

