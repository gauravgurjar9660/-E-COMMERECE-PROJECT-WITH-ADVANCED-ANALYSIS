-- 2 production views for power bi 
CREATE OR REPLACE VIEW ov_summary_order AS 
 SELECT Order_ID,
sum(Quantity) as total_units,round(sum(Gross_Sales),2) as gross_sales,round(sum(Discount_Amount),2) as discount_amount,
round(sum(Net_Sales),2) as Net_Sales , round(sum(Total_Cost),2) as total_cost ,round(sum(Profit),2) as net_profit
FROM order_item group by Order_ID),
reviews as ( select Order_ID,
round(avg(Rating),2) as avg_rating,max(Return_Reason) as return_reason,round(coalesce(sum(Refund_Amount)),2) as refund_amount
from review GROUP BY Order_ID)
SELECT 
o.Order_ID,
    o.Customer_ID,
    o.Order_Date,
    o.Order_Status,
    o.Payment_Method,
    o.Shipping_Partner,
    o.Coupon_Code,
    o.Promised_Delivery_Days,
    o.Actual_Delivery_Days,
    CASE
        WHEN o.Actual_Delivery_Days IS NULL THEN 'Not Delivered'
        WHEN o.Actual_Delivery_Days <= o.Promised_Delivery_Days THEN 'On-Time'
        ELSE 'Late'
    END AS Delivery_SLA_Status,
    it.total_units,
    it.gross_sales,
    it.discount_amount,
    it.Net_Sales,
    it.total_cost,
    it.net_profit,
    rt.avg_rating,
    rt.return_reason,
    COALESCE(rt.refund_amount, 0) AS Refund_Amount
FROM orders o join Item_totals it using(Order_ID) left join reviews rt using(Order_ID) ;




CREATE OR REPLACE VIEW vw_customer_rfm AS
WITH firsts AS (
    SELECT
        o.Customer_ID,
        COUNT(DISTINCT o.Order_ID) AS total_orders,
        ROUND(SUM(oi.Net_Sales), 2) AS total_spend,      
        ROUND(SUM(oi.Profit), 2) AS total_profit,       
        DATEDIFF((SELECT MAX(Order_Date) FROM orders), MAX(o.Order_Date)) AS Recency_Days
    FROM order_item oi
    JOIN orders o USING (Order_ID)
    WHERE o.Order_Status = 'Delivered'
    GROUP BY o.Customer_ID
),
avg_rating AS (
    SELECT
        Customer_ID,
        ROUND(AVG(Rating), 2) AS avg_rating
    FROM review
    GROUP BY Customer_ID
),
seconds AS (
    SELECT
        Customer_ID,
        total_orders,
        total_spend,
        total_profit,                                    
        Recency_Days,
        NTILE(5) OVER (ORDER BY total_orders ASC) AS score_orders,
        NTILE(5) OVER (ORDER BY Recency_Days DESC) AS days,
        NTILE(5) OVER (ORDER BY total_spend ASC) AS score_spend
    FROM firsts
),
FINAL AS (
    SELECT
        CASE
            
            WHEN score_orders >= 4 AND days >= 4 AND score_spend >= 4 THEN 'Champions'
            WHEN days >= 3 AND score_orders >= 3 THEN 'Loyal Customers'
            WHEN days <= 2 AND (score_orders >= 3 OR score_spend >= 4) THEN 'At-Risk High Value'
            WHEN days <= 2 AND score_orders <= 2 THEN 'Hibernating / Lost'
            ELSE 'Regular Customers'
        END AS RFM_segment,
        Customer_ID,
        Recency_Days,
        total_orders,
        total_spend,
        total_profit,
        days AS R_Score,
        score_orders AS F_Score,
        score_spend AS M_Score
    FROM seconds
)
SELECT
    c.Customer_ID,                                       
    c.Customer_Name,
    c.Gender,
    c.Age,
    c.City,
    c.Region,
    c.Signup_Date,
    c.Acquisition_Channel,
    c.Loyalty_Tier,
    r.avg_rating,                                        
    f.Recency_Days,                                      
    COALESCE(f.total_orders, 0) AS total_orders,
    COALESCE(f.total_spend, 0) AS total_spend,
    COALESCE(f.total_profit, 0) AS total_profit,
    f.R_Score,
    f.F_Score,
    f.M_Score,
    COALESCE(f.RFM_segment, 'No Delivered Orders') AS RFM_segment
FROM customers c
LEFT JOIN FINAL f USING (Customer_ID)
LEFT JOIN avg_rating r USING (Customer_ID);

-- Check 1: Exact 10,000 rows aur 571285989.35 revenue aana chahiye
SELECT
    COUNT(*) AS total_customers,
    ROUND(SUM(total_spend), 2) AS check_revenue
FROM vw_customer_rfm;


