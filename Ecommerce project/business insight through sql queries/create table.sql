CREATE TABLE customers (
Customer_ID VARCHAR(20),
Customer_Name VARCHAR(50),
Gender VARCHAR(20),
Age INT ,
City VARCHAR(30),
Region VARCHAR(15),
Signup_Date DATE,
Acquisition_Channel VARCHAR(50),
Loyalty_Tier VARCHAR(50) );

CREATE TABLE dates(
Date_Key DATE,
Years DATE,
Quarters VARCHAR(10),
Fiscal_Year VARCHAR(20),
Fiscal_Quarter VARCHAR(10),
Month_Num VARCHAR(5),
Month_Name DATE ,
Year_Months DATE ,
Day_of_Week VARCHAR(25),
Is_Weekend VARCHAR(10),
Festive_Event VARCHAR(50)
);
ALTER TABLE dates RENAME COLUMN Years TO Year;
ALTER TABLE dates RENAME COLUMN Quarters TO Quarter;
SELECT * FROM dates;

CREATE TABLE order_item(
Order_Item_ID VARCHAR(20),
Order_ID VARCHAR(20),
Product_ID VARCHAR(20),
Quantity INT,
Unit_Price DECIMAL(10,2),
Unit_Cost DECIMAL(10,2),
Discount_Pct INT,
Gross_Sales INT,
Discount_Amount DECIMAL(10,2),
Net_Sales DECIMAL(10,2),
Total_Cost DECIMAL(10,2),
Profit   DECIMAL(10,2)
);

CREATE TABLE orders(
Order_ID VARCHAR(15),
Customer_ID VARCHAR(15),
Order_Date DATE,
Order_Status VARCHAR(30),
Payment_Method VARCHAR(30),
Shipping_Partner VARCHAR(30),
Promised_Delivery_Days INT ,
Actual_Delivery_Days INT,
Coupon_Code VARCHAR(30)
);

CREATE TABLE product(
Product_ID VARCHAR(15),
Product_Name VARCHAR(50),
Category VARCHAR(30),
Sub_Category VARCHAR(30),
Brand VARCHAR(30),
Base_Price DECIMAL(10,2),
Unit_Cost DECIMAL(10,2)
);

CREATE TABLE review (
Review_ID varchar(15),
Order_ID VARCHAR(15),
Customer_ID VARCHAR(15),
Rating VARCHAR(2),
Return_Reason VARCHAR(30),
Refund_Amount DECIMAL(10,2)
);
