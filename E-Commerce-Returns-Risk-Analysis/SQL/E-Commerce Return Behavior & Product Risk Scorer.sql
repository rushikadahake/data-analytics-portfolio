USE ecommerce_returns_db;


USE SOHEMAS;
SHOW TABLES;
 
DESCRIBE Orders;
DESCRIBE Products;
DESCRIBE Order_items;
DESCRIBE Returns;


SELECT * FROM Orders LIMIT 10;
SELECT * FROM Products LIMIT 10;
SELECT * FROM Order_items LIMIT 10;
SELECT * FROM Returns LIMIT 10;


SELECT COUNT(*) AS total_orders
FROM Orders;
SELECT COUNT(*) AS total_products
FROM Products;
SELECT COUNT(*) AS total_order_items
FROM Order_items;
SELECT COUNT(*) AS total_returns
FROM Returns;


SELECT order_id, COUNT(*)
FROM Orders
GROUP BY order_id
HAVING COUNT(*) > 1;
SELECT product_id, COUNT(*)
FROM Products
GROUP BY product_id
HAVING COUNT(*) > 1;

ALTER TABLE Products
CHANGE COLUMN `ï»¿product_id` product_id TEXT;

SELECT COUNT(*) AS total_products
FROM Products;

SELECT *
FROM vw_product_return_analysis
LIMIT 10;

SELECT
    product_name,
    sold_quantity,
    returned_quantity,
    return_rate,
    revenue_lost
FROM vw_product_return_analysis
ORDER BY return_rate DESC
LIMIT 10;

SELECT
    product_name,
    sold_quantity,
    returned_quantity,
    ROUND(return_rate, 2) AS return_rate,
    ROUND(revenue_lost, 2) AS revenue_lost
FROM vw_product_return_analysis
ORDER BY return_rate DESC
LIMIT 10;

SELECT
    product_name,
    category,
    sold_quantity,
    returned_quantity,
    ROUND(return_rate, 2) AS return_rate,
    CASE
        WHEN return_rate >= 20 THEN 'High Risk'
        WHEN return_rate >= 10 THEN 'Medium Risk'
        ELSE 'Low Risk'
    END AS product_risk
FROM vw_product_return_analysis
ORDER BY return_rate DESC;

DESCRIBE Order_items;
SELECT * FROM Order_items LIMIT 5;

ALTER TABLE Order_items
CHANGE COLUMN `ï»¿order_item_id` order_item_id TEXT;

ALTER TABLE Returns
CHANGE COLUMN `ï»¿return_id` return_id TEXT;

#Total sales by category
SELECT
    p.category,
    SUM(oi.line_total_usd) AS total_sales
FROM Products p
JOIN Order_items oi
    ON p.product_id = oi.product_id
GROUP BY p.category
ORDER BY total_sales DESC;

#Total returned quantity by category
SELECT
    p.category,
    SUM(r.quantity_returned) AS total_returned_quantity
FROM Products p
JOIN Returns r
    ON p.product_id = r.product_id
GROUP BY p.category
ORDER BY total_returned_quantity DESC;

#Return rate by product
WITH Sales AS (
    SELECT
        product_id,
        SUM(quantity) AS total_sold
    FROM Order_items
    GROUP BY product_id
),
Returned AS (
    SELECT
        product_id,
        SUM(quantity_returned) AS total_returned
    FROM Returns
    GROUP BY product_id
)
SELECT
    p.product_id,
    p.product_name,
    COALESCE(s.total_sold, 0) AS total_sold,
    COALESCE(r.total_returned, 0) AS total_returned,
    ROUND(
        COALESCE(r.total_returned, 0) * 100.0 /
        NULLIF(s.total_sold, 0), 2
    ) AS return_rate_percentage
FROM Products p
LEFT JOIN Sales s
    ON p.product_id = s.product_id
LEFT JOIN Returned r
    ON p.product_id = r.product_id
ORDER BY return_rate_percentage DESC;

#Top 10 returned products
SELECT
    p.product_id,
    p.product_name,
    p.category,
    SUM(r.quantity_returned) AS total_returned
FROM Products p
JOIN Returns r
    ON p.product_id = r.product_id
GROUP BY
    p.product_id,
    p.product_name,
    p.category
ORDER BY total_returned DESC
LIMIT 10;

#Monthly return trends
SELECT
    return_month,
    COUNT(return_id) AS total_returns,
    SUM(quantity_returned) AS total_returned_quantity,
    SUM(refund_amount_usd) AS total_refund_usd
FROM Returns
GROUP BY return_month
ORDER BY return_month;

#Most common return reasons
SELECT
    return_reason,
    COUNT(*) AS total_returns,
    SUM(quantity_returned) AS total_returned_quantity
FROM Returns
GROUP BY return_reason
ORDER BY total_returns DESC;

#Return rate by region
SELECT
    o.shipping_region,
    SUM(r.quantity_returned) AS returned_quantity,
    SUM(oi.quantity) AS ordered_quantity,
    ROUND(
        SUM(r.quantity_returned) * 100.0 /
        NULLIF(SUM(oi.quantity), 0), 2
    ) AS return_rate_percentage
FROM Returns r
JOIN Orders o
    ON r.order_id = o.order_id
JOIN Order_items oi
    ON r.order_item_id = oi.order_item_id
GROUP BY o.shipping_region
ORDER BY return_rate_percentage DESC;

#Products with high sales and high return rates
WITH Product_Metrics AS (
    SELECT
        p.product_id,
        p.product_name,
        p.category,

        SUM(oi.line_total_usd) AS total_sales,
        SUM(oi.quantity) AS total_sold,

        COALESCE(SUM(r.returned_qty), 0) AS total_returned

    FROM Products p

    JOIN Order_items oi
        ON p.product_id = oi.product_id

    LEFT JOIN (
        SELECT
            product_id,
            SUM(quantity_returned) AS returned_qty
        FROM Returns
        GROUP BY product_id
    ) r
        ON p.product_id = r.product_id

    GROUP BY
        p.product_id,
        p.product_name,
        p.category
),
Metrics AS (
    SELECT
        *,
        total_returned * 100.0 /
        NULLIF(total_sold, 0) AS return_rate
    FROM Product_Metrics
)
SELECT *
FROM Metrics
WHERE total_sales > (
    SELECT AVG(total_sales) FROM Metrics
)
AND return_rate > (
    SELECT AVG(return_rate) FROM Metrics
)
ORDER BY total_sales DESC;

#Revenue lost due to returns
SELECT
    SUM(refund_amount_usd) AS total_revenue_lost
FROM Returns;
#For a category-wise
SELECT
    p.category,
    SUM(r.refund_amount_usd) AS revenue_lost_usd
FROM Returns r
JOIN Products p
    ON r.product_id = p.product_id
GROUP BY p.category
ORDER BY revenue_lost_usd DESC;

#Product ranking using DENSE_RANK()
WITH Product_Sales AS (
    SELECT
        p.product_id,
        p.product_name,
        p.category,
        SUM(oi.line_total_usd) AS total_sales
    FROM Products p
    JOIN Order_items oi
        ON p.product_id = oi.product_id
    GROUP BY
        p.product_id,
        p.product_name,
        p.category
)
SELECT
    product_id,
    product_name,
    category,
    total_sales,
    DENSE_RANK() OVER (
        PARTITION BY category
        ORDER BY total_sales DESC
    ) AS product_rank

FROM Product_Sales
ORDER BY category, product_rank;

#Check invalid quantities
-- Check invalid order quantities
SELECT *
FROM Order_items
WHERE quantity <= 0
   OR quantity IS NULL;
-- Check invalid returned quantities
SELECT *
FROM Returns
WHERE quantity_returned <= 0
   OR quantity_returned IS NULL;

#Check returned quantities greater than ordered quantities
SELECT
    r.return_id,
    r.order_item_id,
    r.quantity_returned,
    oi.quantity AS ordered_quantity
FROM Returns r
JOIN Order_items oi
    ON r.order_item_id = oi.order_item_id
WHERE r.quantity_returned > oi.quantity;

#Return rate by region
WITH Regional_Returns AS (
    SELECT
        o.shipping_region,
        SUM(r.quantity_returned) AS returned_quantity
    FROM Returns r
    JOIN Orders o
        ON r.order_id = o.order_id
    GROUP BY o.shipping_region
),
Regional_Sales AS (
    SELECT
        o.shipping_region,
        SUM(oi.quantity) AS ordered_quantity
    FROM Orders o
    JOIN Order_items oi
        ON o.order_id = oi.order_id
    GROUP BY o.shipping_region
)
SELECT
    s.shipping_region,
    s.ordered_quantity,
    COALESCE(r.returned_quantity, 0) AS returned_quantity,
    ROUND(
        COALESCE(r.returned_quantity, 0) * 100.0 /
        NULLIF(s.ordered_quantity, 0), 2
    ) AS return_rate_percentage
FROM Regional_Sales s
LEFT JOIN Regional_Returns r
    ON s.shipping_region = r.shipping_region
ORDER BY return_rate_percentage DESC;

#Before executing all queries
SELECT COUNT(*) AS total_products FROM Products;
SELECT COUNT(*) AS total_orders FROM Orders;
SELECT COUNT(*) AS total_order_items FROM Order_items;
SELECT COUNT(*) AS total_returns FROM Returns;

#Create SQL views for Power BI
CREATE OR REPLACE VIEW vw_product_return_analysis AS
WITH Sales AS (
    SELECT
        product_id,
        SUM(quantity) AS sold_quantity,
        SUM(line_total_usd) AS total_sales
    FROM Order_items
    GROUP BY product_id
),
Returned AS (
    SELECT
        product_id,
        SUM(quantity_returned) AS returned_quantity,
        SUM(refund_amount_usd) AS total_refund
    FROM Returns
    GROUP BY product_id
)
SELECT
    p.product_id,
    p.product_name,
    p.category,
    p.subcategory,
    COALESCE(s.sold_quantity, 0) AS sold_quantity,
    COALESCE(s.total_sales, 0) AS total_sales,
    COALESCE(r.returned_quantity, 0) AS returned_quantity,
    ROUND(
        COALESCE(r.returned_quantity, 0) * 100.0 /
        NULLIF(s.sold_quantity, 0), 2
    ) AS return_rate,
    COALESCE(r.total_refund, 0) AS revenue_lost
FROM Products p
LEFT JOIN Sales s
    ON p.product_id = s.product_id
LEFT JOIN Returned r
    ON p.product_id = r.product_id;

SELECT *
FROM vw_product_return_analysis
LIMIT 10;

SELECT COUNT(*) FROM Products;


