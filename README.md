# Logistics Delivery Exception & Operational Risk Analysis

 ## Executive Summary

This project analyzes delivery exceptions and operational risk signals for a mid-sized logistics company using SQL and Power BI. The goal was to identify where late deliveries, dispatch delays, carrier inefficiencies, and unexplained delivery gaps were concentrated. The goal was to understand where delivery delays are happening and which operational factors are most associated with poor shipping performance. The analysis found that California recorded the highest number of late deliveries, Fulfillment Center warehouses had the longest average dispatch lead time, and Rail shipments showed the highest average transit days. Carrier and mode comparisons also showed that longer delays were not always explained by route distance alone, suggesting potential operational inefficiencies in certain shipping methods and warehouse processes.


 ## Why This Project Supports My Data Quality and Risk Positioning

Although this is not a fraud analytics project, it demonstrates the same analytical pattern used in risk and anomaly detection work: define expected performance, identify exceptions, compare patterns across operational dimensions, and recommend follow-up.

The project focuses on late-delivery flags, dispatch delays, carrier performance gaps, and cases where distance alone does not explain delivery delays.

 ## Business Problem:
A mid-sized logistics company has been receiving more customer complaints about delayed deliveries and inconsistent shipping performance. Management wants to understand which factors are most associated with late shipments, whether delays are concentrated in certain regions, carriers, warehouses, or shipping modes, and where operational improvements should be prioritized.

 ## KPI focus
- On-time delivery rate
- Average delivery delay in days
- Average dispatch lead time
- Late-delivery rate by carrier
- Late-delivery rate by region or warehouse

 ## Dataset Overview

- 1 row represents shipping information for 1 order
- 5000 rows 28 columns
- Date range: 2023-2026

 ## Tools & Skills Used

- **SQL (MySQL)** → Data cleaning & transformation
- **Power BI** → Analysis & visualization
- **Exploratory Data Analysis (EDA)**
- **Business Problem Framing**
- **Data-to-Insight Translation**

 ## Cleaning Summary

- Standardize Categorical value into a proper format
- Standardize the date format on order_date, dispatch_date, estimated_delivery, actual_delivery column
- Replacing inconsistent values (blank, unknown, symbols) into NULL values
- Fixing data type so it’s in line with the value
 
 ## Key Metrics Created
- **Dispatch Lead Time** → Days between order and dispatch
- **Transit Time** → Days between dispatch and delivery
- **Delivery Delay Days** → Actual delivery date – estimated delivery date
- **Late Delivery Flag** → Whether shipment was delivered late
 
 ## Key Decisions & Assumptions
- Delivery Category classification is based on business assumptions

 ## Exploratory Analysis

  **Key questions explored:**
  1. What percentage of shipments are delivered late?
  2. Which regions have the highest late delivery rates?
  3. Do certain carriers have worse delay performance?
  4. Does shipping mode impact delivery speed?
  5. Are delays caused more by dispatch issues or transit inefficiencies?
  6. Do warehouse types affect dispatch speed?

 ## Key Findings

1. Late deliveries are a significant issue. Almost 63% of orders are delivered after the estimated date, confirming customer complaints. And 91% of late deliveries are delivered more than 7 days from estimated date.

    <img width="664" height="281" alt="1 1" src="https://github.com/user-attachments/assets/65d59d48-b61c-41b7-bba6-8a91bf132348" />

    <img width="454" height="422" alt="1 2" src="https://github.com/user-attachments/assets/df866da0-c0be-4e2a-8a48-111e8fb98141" />
    

    <img width="436" height="315" alt="1 3" src="https://github.com/user-attachments/assets/52720072-e52f-42ab-9250-39370e7876f9" />



2. Some regions (California, Texas, Florida, etc) show high numbers of late deliveries, but this is partly driven by higher shipment volume.

   <img width="826" height="265" alt="2 1" src="https://github.com/user-attachments/assets/3e9aadc0-bf83-4c68-9514-2de9c3505e5e" />


    


3. Fulfillment Centers show higher **dispatch lead time.** This could be because of some internal processing inefficiencies before shipments are sent out
    
    <img width="1078" height="477" alt="3 1" src="https://github.com/user-attachments/assets/76bca2e3-9005-4394-a1d3-1eb5910fd0d0" />

    

4. Rail and FTL shipping mode is associated with longer transit times. Particularly inefficient for short-distance deliveries. While some shipping mode (Air, LTL, Rail) shows higher delivery gap from expected delivery.
    
    <img width="1092" height="379" alt="4 1" src="https://github.com/user-attachments/assets/4a328ff8-8c02-4fcd-9729-39bdfcd8c5b7" />

    <img width="1089" height="373" alt="4 2" src="https://github.com/user-attachments/assets/202adc3b-c1c0-42f7-b477-f4fb492282d1" />

    <img width="1096" height="380" alt="4 3" src="https://github.com/user-attachments/assets/8836db19-c7dc-4b8f-905d-4964fe740943" />

    <img width="663" height="246" alt="4 4" src="https://github.com/user-attachments/assets/8071a8d7-4d46-4421-a702-58a48d6784d3" />


5. Carrier performance varies significantly. Some carriers consistently show longer transit times and higher delivery gap from expected delivery. This could indicates operational differences in routing, scheduling, or capacity

    <img width="969" height="377" alt="5 1" src="https://github.com/user-attachments/assets/2edf65da-70fb-4219-bb14-7a3f2a309fa8" />

    <img width="972" height="389" alt="5 2" src="https://github.com/user-attachments/assets/4129dfe8-e6fb-4f35-a7b0-21990a55a007" />

    <img width="965" height="387" alt="5 3" src="https://github.com/user-attachments/assets/e1f002bb-e0bd-4aa9-bdd6-b0370b8d5f3a" />

    <img width="973" height="378" alt="5 4" src="https://github.com/user-attachments/assets/3f6bb519-d40d-44e1-aa7d-a772b10cf388" />

    <img width="1054" height="365" alt="5 5" src="https://github.com/user-attachments/assets/7f16f30f-622a-415d-91f6-56cd7b73b53b" />

    <img width="962" height="386" alt="5 6" src="https://github.com/user-attachments/assets/42e228e9-7fb8-493c-931f-23723e177871" />

    <img width="1064" height="372" alt="5 7" src="https://github.com/user-attachments/assets/29c1874f-36da-422a-9b9b-1b0781ae3e73" />

    <img width="966" height="381" alt="5 8" src="https://github.com/user-attachments/assets/07f841e5-20ba-4693-9f19-0563c3c555ce" />

    <img width="681" height="236" alt="5 9" src="https://github.com/user-attachments/assets/a7de6822-870b-477c-98e8-2d3957331f34" />

    

6. Distance alone does not explain delays. Some short-distance shipments still experience delays. This suggests inefficiencies beyond geography (process or carrier-related).

    <img width="690" height="234" alt="6 1" src="https://github.com/user-attachments/assets/8242fca3-023b-4357-8163-eec95abe5f17" />

    <img width="538" height="454" alt="6 2" src="https://github.com/user-attachments/assets/a14f8d9e-926e-4914-adc6-919b32a94a35" />

    <img width="540" height="452" alt="6 3" src="https://github.com/user-attachments/assets/cb1bf344-eff8-42f5-a0eb-b633799b2bd1" />

  Ground Carrier have the highest transit time (17 days) but only with average route of 683,68 miles, while the highest average route is by Next Day Carrier with 772,24 miles with only 13 days of transit time.
      <img width="863" height="528" alt="6 4" src="https://github.com/user-attachments/assets/7833488f-359e-4a1e-b7d5-0670f48aa191" />


 ## Recommended Next Steps

1. Investigate Dispatch Delays at Fulfillment Centers
    - Analyze internal processing time between order creation and dispatch
    - Identify bottlenecks in warehouse operations
2. Evaluate Shipping Mode Efficiency
    - Compare performance of Ground, Rail, and other shipping modes
    - Assess whether certain modes are less suitable for specific routes or distances
3. Review Carrier Performance in Detail
    - Analyze delivery performance by carrier across different regions and shipping modes
    - Identify patterns of consistently high transit times or delays
4. Analyze Short-Distance Delays
    - Investigate cases where shipments with shorter routes still experience delays
    - Explore potential operational or routing inefficiencies



