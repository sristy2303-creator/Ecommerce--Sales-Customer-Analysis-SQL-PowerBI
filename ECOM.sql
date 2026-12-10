CREATE DATABASE Ecommerce_db;
USE Ecommerce_db;

CREATE TABLE online_retailData(
Invoice INT,
Stock_code VARCHAR(20),
Description VARCHAR(255),
Quantity INT,
Invoice_date DATETIME,
Unit_price DECIMAL(10,2) ,
Customer_id INT,
Country VARCHAR(100)
);
SELECT * FROM online_retailData;

SHOW VARIABLES LIKE 'LOCAL_INFILE';
SET GLOBAL LOCAL_INFILE = 1;
LOAD DATA LOCAL INFILE
'C:/Users/Sristy/Desktop/online_retail.csv'
INTO TABLE online_retailData
CHARACTER SET latin1
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

-- 1. Explore your dataset --

-- View all records
SELECT *
FROM online_retailData
LIMIT 10;

-- Total number of records
SELECT COUNT(*) AS total_records
FROM online_retailData;

-- Number of unique customers
SELECT COUNT(DISTINCT Customer_id) AS total_customers
FROM online_retailData;

-- Number of unique products
SELECT COUNT(DISTINCT Stock_Code) AS total_products
FROM online_retailData;

-- Check missing values
SELECT
    SUM(CASE WHEN Customer_ID IS NULL THEN 1 ELSE 0 END)
    AS missing_customers,
    SUM(CASE WHEN Description IS NULL THEN 1 ELSE 0 END)
    AS missing_descriptions
FROM online_retailData;


-- Perform data cleaning --
-- 1. Missing values
SELECT * FROM online_retailData
WHERE customer_id  IS NULL;

-- 2. For sales analysis, exclude cancelled invoices, invalid quantities, and invalid prices.--
CREATE TABLE clean_sales AS
SELECT 
    Invoice, 
    stock_code, 
    description, 
    quantity, 
    Invoice_date, 
    unit_price, 
    customer_id, 
    country
FROM online_retailData
WHERE Invoice NOT LIKE 'C%'
  AND quantity > 0
  AND unit_price > 0
  AND Invoice_date IS NOT NULL
  AND Invoice_date > '1900-01-01';
  
  SELECT COUNT(*) AS cleaned_records
FROM clean_sales;
SELECT *
FROM clean_sales;

-- Checking difference--
SELECT COUNT(*) AS cancelled_records
FROM online_retailData
WHERE Invoice LIKE 'C%';
SELECT COUNT(*) AS negative_quantity
FROM online_retailData
WHERE Quantity < 0;
SELECT COUNT(*) AS zero_quantity
FROM online_retailData
WHERE Quantity = 0;
SELECT COUNT(*) AS invalid_prices
FROM online_retailData
WHERE Unit_Price <= 0;
SELECT COUNT(*) AS missing_dates
FROM online_retailData
WHERE Invoice_Date IS NULL;

-- Now Creating new Final table which will use for data prepration --

CREATE TABLE final_sales AS
SELECT *
FROM online_retailData
WHERE Invoice NOT LIKE 'C%'
  AND Quantity > 0
  AND Unit_Price > 0
  AND Invoice_Date IS NOT NULL
  AND Invoice_date > '1900-01-01'
  AND Description IS NOT NULL
  AND TRIM(Description) <> ''; 
  Select count(*) from final_sales;

-- Performing SQL analysis--
-- Query 1: Total Revenue (4673318.65)--
SELECT ROUND(SUM(Quantity * unit_price),2)
AS Total_Revenue
FROM final_sales
WHERE Quantity > 0
AND unit_price > 0 ;

-- Query 2: Total orders (227703) --
SELECT COUNT(INVOICE) From final_sales;

-- Top 10 selling Products --
SELECT description, SUM(quantity) AS TOTAL_QUANTITIES
FROM final_sales
WHERE quantity > 0 
GROUP BY Description
ORDER BY TOTAL_QUANTITIES DESC
LIMIT 10;

-- Monthly Revenue

SELECT date_format(INVOICE_DATE, '%Y-%M')
AS sales_month,
ROUND( SUM( QUANTITY * UNIT_PRICE), 2)
AS Monthly_Revenue
FROM final_sales
WHERE QUANTITY > 0
GROUP BY sales_month
order by sales_month;

-- Top 10 customers

SELECT Customer_id,
ROUND(SUM(QUANTITY * UNIT_PRICE),2)
AS TOTAL_SPEND
FROM final_sales
WHERE customer_id IS NOT NULL
AND quantity > 0
group by customer_id
ORDER BY TOTAL_SPEND desc
LIMIT 10;

-- Revenue by Country --
SELECT COUNTRY, 
ROUND(SUM(QUANTITY * UNIT_PRICE),2)
AS  REVENUE
FROM FINAL_SALES
WHERE QUANTITY > 0
GROUP BY COUNTRY
ORDER BY REVENUE DESC;

-- Rank products by revenue --

With product_sales AS(
SELECT description,
SUM(Quantity * unit_price) AS revenue
FROM FINAL_SALES
WHERE QUANTITY > 0
GROUP BY Description )
SELECT DESCRIPTION, REVENUE, Rank() OVER (
ORDER BY REVENUE DESC
) AS PRODUCT_RANK
FROM PRODUCT_SALES
LIMIT 10;















