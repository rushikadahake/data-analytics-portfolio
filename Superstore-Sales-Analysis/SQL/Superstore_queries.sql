Show databases;
Use dbpractice;
Show tables;
describe cust_orders;
describe products;
describe product_id;
describe sales;

#Total Sales 
SELECT 
     SUM(c.quantity * p.price) as Total_Sales
FROM cust_orders c 
INNER JOIN products p 
ON c.product_id = p.product_id;

#Sales by Category
SELECT 
     p.category,
     SUM(c.quantity * p.price) as Total_Sales
FROM cust_orders c 
INNER JOIN products p 
ON c.product_id = p.product_id
GROUP BY p.category
ORDER BY Total_Sales DESC;

#Top 10 Proudcts
SELECT 
     p.product_name,
     SUM(c.quantity) AS Total_Quantity,
     SUM(c.quantity * p.price) AS Total_Sales
FROM cust_orders c
INNER JOIN products p
ON c.product_id = p.product_id
GROUP BY p.product_id , p.product_name
ORDER BY Total_Sales DESC
LIMIT 10; 

#Monthly Sales
SELECT
     MONTH(c.order_date) AS Month_Number,
     MONTHNAME(c.order_date) AS Month_Name,
     SUM(c.quantity * p.price) AS Total_Sales
FROM cust_orders c 
INNER JOIN products p 
ON c.product_id = p.product_id
GROUP BY
      MONTH(c.order_date),
      MONTHNAME(c.order_date)
ORDER BY Month_Name;

# Profit by Region
SHOW TABLES;
DESCRIBE customers;
DESCRIBE cust_orders;
DESCRIBE sales;

#Revenue by Region 
SELECT 
     region,
     SUM(quantity * unit_price) AS Total_sales
FROM sales
GROUP BY region
ORDER BY Total_Sales DESC;

#profit by region 
select 
       region,
       SUM(quantity * unit_price) AS 
Total_Profit
FROM sales
GROUP BY region
ORDER BY Total_Profit DESC;
