SELECT * FROM customers;
select * from orders;
select * from order_item;

-- single raw kpi table 
-- total orders+ total delivered orders + delivered /cancelled/cancelled percentage.
SELECT count(Order_ID) as total_order ,
SUM(CASE WHEN Order_status='Delivered' THEN 1 ELSE 0 END) AS Delivered_orders,
ROUND((SUM(CASE WHEN Order_status='Delivered' THEN 1 ELSE 0 END)/COUNT(Order_ID))*100,2) as Delivered_pct,
ROUND((SUM(CASE WHEN Order_status='Returned' THEN 1 ELSE 0 END)/COUNT(Order_ID))*100,2) as Returned_pct,
ROUND((SUM(CASE WHEN Order_status='Cancelled' THEN 1 ELSE 0 END)/COUNT(Order_ID))*100,2) as cancelled_pct
FROM orders;

-- Total revenue , profit margin and net_profit
select  sum(oi.Profit) as Net_profit , sum(oi.Net_Sales) as revenue , round(sum(oi.profit)/sum(Net_Sales),2) as marge_pct
from order_item oi join orders o using(Order_ID) where o.Order_Status='Delivered';

 -- average order value , average units per orders
 SELECT COUNT(DISTINCT o.Order_ID) AS Delivered_orders ,ROUND((SUM(oi.Net_Sales)/COUNT(DISTINCT o.Order_ID)),2) as AOV , ROUND((sum(oi.Quantity)/COUNT(DISTINCT o.Order_ID)),2) AS avg_unit_per_order FROM order_item oi JOIN orders o USING(Order_ID) WHERE o.Order_Status='Delivered';
-- MOM GROWTH 
WITH growth as ( 
SELECT d.Year_Months,SUM(oi.Net_Sales) as Total_rev FROM order_item oi JOIN orders o USING(Order_ID) JOIN dates d ON o.Order_Date=d.Date_Key  
 WHERE o.Order_Status='Delivered'GROUP BY d.Year_Months)
 SELECT Year_Months,Total_rev,LAG(Total_rev) OVER(ORDER BY Year_Months) AS previous_sales,
 ROUND(((Total_rev-LAG(Total_rev) OVER(ORDER BY Year_Months))/LAG(Total_rev) OVER(ORDER BY Year_Months))*100,2) AS monthly_Growth
 FROM growth ; 

-- festival sales 
select d.Festive_Event,COUNT(distinct o.Order_ID) AS delivared_orders,SUM(oi.Net_Sales) as total_rev from dates d JOIN orders o ON o.Order_Date=d.Date_Key join order_item oi using(Order_ID)WHERE o.Order_Status='Delivered' GROUP BY d.Festive_Event ORDER BY total_rev desc;

-- CATEGORY WISE REVENUE AND PROFIT

SELECT p.Category,sum(oi.Net_Sales) as total_rev ,sum(oi.Profit) as Net_profit FROM orders o join order_item oi using (Order_ID) JOIN product p USING(Product_ID) WHERE o.Order_Status='Delivered' GROUP BY p.Category order by total_rev desc ;

-- region wise revenue and profit

SELECT c.Region,sum(oi.Net_Sales) as total_rev ,sum(oi.Profit) as Net_profit FROM  customers c join orders o USING(Customer_ID) join order_item oi using (Order_ID)  WHERE o.Order_Status='Delivered' GROUP BY c.Region order by total_rev desc ;

-- payment-method wise revenue and profit

SELECT o.Payment_Method,sum(oi.Net_Sales) as total_rev ,sum(oi.Profit) as Net_profit FROM   orders o  join order_item oi using (Order_ID)  WHERE o.Order_Status='Delivered' GROUP BY o.Payment_Method order by total_rev desc ;

-- cod payment method have risk of fraud or not 
select Payment_Method,count(distinct Order_ID) as total_orders, ROUND((count(case when Order_Status='Delivered' then   Order_ID end)/count(distinct Order_ID))*100,2) as Delivered_pct
,ROUND((count(case when Order_Status='Returned' then  Order_ID end)/count(distinct Order_ID))*100,2) as Returned_pct,
ROUND((count(case when Order_Status='Cancelled' then  Order_ID end)/count(distinct Order_ID))*100,2) as Cancelled_pct from orders GROUP BY Payment_Method;

-- Discount trap - revenue increase by discount by profit decrease
select p.Category,oi.Discount_Pct,sum(oi.Profit) as Net_profit, sum(oi.Net_Sales) as total_rev ,sum(oi.Quantity) as total_sold  , round((sum(oi.Profit)/sum(oi.Net_Sales))*100,2)as profit_marge_pct  from order_item oi join orders o using(Order_ID) join product p using(Product_ID) where o.Order_Status='Delivered'group by p.Category,oi.Discount_Pct order by Net_profit asc;

-- by coupne discount trap

select o.Coupon_Code,oi.Discount_Pct,count(distinct oi.Order_ID) as Delivered_orders,sum(oi.Discount_Amount) as total_discount,sum(oi.Profit) as Net_profit, sum(oi.Net_Sales) as total_rev ,sum(oi.Quantity) as total_sold  , round((sum(oi.Profit)/sum(oi.Net_Sales))*100,2)as profit_marge_pct  from order_item oi join orders o using(Order_ID)  where o.Order_Status='Delivered'group by o.Coupon_Code,oi.Discount_Pct order by total_rev desc;

-- best and wrost 10 product by revenue
-- top 10
select p.Product_ID,p.Category,p.Product_Name,p.Brand, sum(oi.Net_Sales) as total_rev,sum(oi.Quantity) as total_sold,
count(distinct o.Order_ID) as total_orders ,sum(oi.Profit) as Net_Profit
from order_item oi join orders o using(Order_ID) join product p using(Product_ID)
 where o.Order_Status='Delivered' GROUP BY p.Product_ID,p.Category, p.Product_Name ,p.Brand order by total_rev desc limit 10;
-- wrost 10
select p.Product_ID,p.Category,p.Product_Name,p.Brand, sum(oi.Net_Sales) as total_rev,sum(oi.Quantity) as total_sold,
count(distinct o.Order_ID) as total_orders ,sum(oi.Profit) as Net_Profit
from order_item oi join orders o using(Order_ID) join product p using(Product_ID)
 where o.Order_Status='Delivered' GROUP BY p.Product_ID,p.Category, p.Product_Name ,p.Brand order by Net_Profit asc limit 10;
 
 --  SERVICE LEVEL AGREEMENT(SLA) DASHBOARD according shipping partner
 
 SELECT  Shipping_Partner,count(distinct Order_ID) as total_orders ,
 sum(case when Actual_Delivery_Days>Promised_Delivery_Days then 1 else 0 end) as late_delivery_days ,
 round(Avg(Actual_Delivery_Days),2) as avg_act_del_days,
 round((sum(case when Actual_Delivery_Days>Promised_Delivery_Days then 1 else 0 end) /count(distinct Order_ID))*100,2) as sla_breach_pct  FROM orders 
 where Actual_Delivery_Days is not null group by Shipping_Partner order by sla_breach_pct desc;

-- LAST DELIVEREY vs retrun_rate and customer_rating
select (case when o.Actual_Delivery_Days>o.Promised_Delivery_Days then 'late_deliverey' else 'on-time' end) as deliverey_cat,
count(distinct o.Order_ID) as total_orders ,round(avg(r.Rating),2) as avg_rating ,
round(sum(case when o.Order_Status='Returned' then 1 else 0 end)/count(distinct o.Order_ID)*100,2) as return_rate
from orders o left join review r using(Order_ID) where o.Actual_Delivery_Days is not null group by deliverey_cat; 

-- find out what the cause of return , refund amount and avg_rating

SELECT r.Return_Reason,count(distinct r.Review_ID) as total_reviews,
round((count(distinct o.Order_ID)/sum(count(distinct o.Order_ID)) OVER () )*100,2) as return_share_pct,
count(distinct o.Order_ID) as total_orders,round(avg(r.Rating),2) as avg_rating, 
sum(r.Refund_Amount) as total_refund FROM orders o join review r using(Order_ID) 
where o.Order_Status='Returned' group by r.Return_Reason;

-- revenue by channels and quality of  customers and  repat customer overall acquisition channel quality
with csf as (select c.Customer_ID,c.Acquisition_Channel,count(distinct o.Order_ID) as delivered_order ,
sum(oi.Net_Sales) as customer_revenue from customers c join orders o using(Customer_ID) 
join order_item oi using(Order_ID) where o.Order_Status='Delivered' group by c.Customer_ID,c.Acquisition_Channel)
select Acquisition_Channel,sum(customer_revenue) as total_revenue , count(Customer_ID) as active_customer,
round((sum(customer_revenue)/count(Customer_ID))*100,2) as customer_per_rev,
round((sum(case when delivered_order>1 then 1 else 0 end)/count(Customer_ID))*100,2) as repeate_customer_pct
from csf group by Acquisition_Channel order by customer_per_rev desc;

-- top 20% customer and there contribute in revenue

with buck as (select  o.Customer_ID ,sum(oi.Net_Sales) as total_rev,
ntile(5) OVER(ORDER BY sum(oi.Net_Sales) desc) as revenue_bucket 
 from order_item oi join orders o using(Order_ID) where o.Order_Status='Delivered' group by o.Customer_ID)
 select  (case when revenue_bucket=1 then'Top 20% customers' else '80% bottom customers' end) as customer_group,
 count(distinct Customer_ID) as total_customers,sum(total_rev ) as Total_revenue
 , round((sum(total_rev)/(sum(sum(total_rev) )over() ))*100,2) as revenue_contribute_pct
 from buck  group by customer_group;
 
 -- RFM CUSTOMER SEGMENTION ( RFM- RECENECY,FREQUENCY,MONITRING)
with firsts as (select  o.Customer_ID, count(distinct o.Order_ID) as total_orders,
 sum(oi.Net_Sales)as total_spend , 
 round(avg(oi.Quantity),2)as avg_orders , DATEDIFF((SELECT MAX(Order_Date) FROM  orders),MAX(o.Order_Date)) as Recency_Days
 from orders o JOIN order_item oi USING(Order_ID) where o.Order_Status='Delivered' group by o.Customer_ID ),
  seconds as ( SELECT 
  Customer_ID,total_orders,total_spend,Recency_Days,
  NTILE (5) OVER( ORDER BY total_orders ASC) as score_orders,
  NTILE (5) OVER (ORDER BY Recency_Days DESC ) as days,
  NTILE (5) OVER(ORDER BY total_spend ASC ) as score_spend
  FROM firsts )
  SELECT  (case 
  WHEN score_orders >=4 and days>=4 and score_spend>=4 then "Top Champain"
  WHEN days>=4 and score_orders>=3 then "Loyal Customers"
  WHEN days<=2 and ( score_orders>=3 or score_spend>=4) then "High Risk Customers"
  WHEN days<=2 and score_orders<=2 then "Lost Customers"
  else "Regular Customers" end) as RFM_segment,
  COUNT(Customer_ID) AS Customer_Count,
    ROUND(AVG(Recency_Days), 1) AS Avg_Recency_Days,
    ROUND(AVG(total_orders), 2) AS Avg_Orders,
    ROUND(SUM(total_spend), 2) AS Total_Spend
  FROM seconds  GROUP BY RFM_Segment ORDER BY  Total_Spend DESC;
  
  -- TOP 25 HIGH RISK CUSTOMERS 
 with firsts as (select  o.Customer_ID, count(distinct o.Order_ID) as total_orders,
 sum(oi.Net_Sales)as total_spend ,
 round(avg(oi.Quantity),2)as avg_orders , DATEDIFF((SELECT MAX(Order_Date) FROM  orders),MAX(o.Order_Date)) as Recency_Days
 from order_item oi  join orders o USING(Order_ID)  where o.Order_Status='Delivered' group by o.Customer_ID ),
  
  avg_rating as ( select Customer_ID, round(avg(Rating),2) as avg_rating from review group by Customer_ID),
  seconds as ( SELECT 
  Customer_ID,total_orders,total_spend,Recency_Days,
  NTILE (5) OVER( ORDER BY total_orders ASC) as score_orders,
  NTILE (5) OVER (ORDER BY Recency_Days DESC ) as days,
  NTILE (5) OVER(ORDER BY total_spend ASC ) as score_spend
  FROM firsts ),
  FINAL AS (SELECT  (case 
  WHEN score_orders >=4 and days>=4 and score_spend>=4 then "Top Champain"
  WHEN days>=4 and score_orders>=3 then "Loyal Customers"
  WHEN days<=2 and ( score_orders>=3 or score_spend>=4) then "High_Risk_Customers"
  WHEN days<=2 and score_orders<=2 then "Lost Customers"
  else "Regular Customers" end) as RFM_segment,
   Customer_ID, 
    Recency_Days,
    total_orders,
    total_spend
  FROM seconds  GROUP BY RFM_Segment ,Customer_ID ORDER BY  Total_Spend DESC)
  select f.customer_ID,c.Customer_Name,c.City,c.Loyalty_Tier,r.avg_rating,
  f.Recency_Days,f.total_orders,f.total_spend,f.RFM_Segment 
  from FINAL f join customers c using(Customer_ID)  LEFT JOIN avg_rating r using(Customer_ID) where RFM_Segment ='High_Risk_Customers' 
   order by f.total_spend desc limit 25 ; 
  
-- TOP 3 PRODUCT PER CATEGORY 
WITH product_rank as (SELECT p.Category,p.Product_Name,p.Brand, sum(oi.Net_Sales) as total_spend,
round((sum(oi.Profit)/sum(oi.Net_Sales))*100,2) as profit_marge_pct,
dense_rank()over(partition by p.Category order by sum(oi.Net_Sales) desc) as product_rank
 FROM product p join order_item oi using(Product_ID) join orders o using(Order_ID) 
 where o.Order_Status='Delivered' GROUP BY p.Category,p.Product_Name,p.Brand )
 SELECT * FROM product_rank WHERE product_rank<=3 ORDER BY Category asc,product_rank asc;

-- MARKET BASKET CROSS-SELLS(FREQUENTLY BOUGHT TOGETHER)
-- THIS QUERY HANDLE BY TWO PHASE - 1.MARKET BASKET 2.REPEATE PURCHASE CYCLE
-- MARKET BASKET
with teble as (SELECT DISTINCT o.Order_ID,p.Sub_Category FROM orders o JOIN order_item oi using(Order_ID) join product p USING(Product_ID) 
WHERE o.Order_Status='Delivered')
SELECT a.Sub_Category,b.Sub_Category,count(*) as total FROM teble a join teble b 
ON a.Order_ID=b.Order_ID AND a.Sub_Category<b.Sub_Category group by a.Sub_Category,b.Sub_Category ORDER BY count(*) desc limit 10 ;

-- REPEATE PURCHASE CYCLE
with fulls as (SELECT  o.Order_ID, LAG(o.Order_Date)over(PARTITION BY o.Customer_ID order by o.Order_Date,o.Order_ID) as pre_order_date , 
o.Order_Date as cur_order_date  ,c.Loyalty_Tier as loyalty 
FROM orders o  join customers c using(Customer_ID) WHERE o.Order_Status='Delivered') 
select loyalty, count(*) as repeat_orders, round(avg(DATEDIFF(cur_order_date,pre_order_date)),2) as avg_order_day_gap
, max(DATEDIFF(cur_order_date,pre_order_date)) as max_gap FROM fulls  where pre_order_date is not null  group by loyalty order by avg_order_day_gap asc;



