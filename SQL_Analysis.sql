
-- =====================================================
-- PROJECT: E-COMMERCE SALES ANALYSIS
-- TOOL: MySQL
-- DATABASE: ecommerce_project
-- =====================================================

USE ecommerce_project;


-- =====================================================
-- 1. VIEW TABLES AND STRUCTURES
-- =====================================================

SHOW TABLES;

DESCRIBE Customers;
DESCRIBE Products;
DESCRIBE Orders;
DESCRIBE Payments;


-- =====================================================
-- 2. DATASET SIZE
-- =====================================================

SELECT COUNT(*) AS Total_Customers FROM Customers;

SELECT COUNT(*) AS Total_Products FROM Products;

SELECT COUNT(*) AS Total_Orders FROM Orders;

SELECT COUNT(*) AS Total_Payments FROM Payments;


-- =====================================================
-- 3. DATA QUALITY CHECKS
-- =====================================================

-- Check blank customer emails
SELECT *
FROM Customers
WHERE Email IS NULL OR TRIM(Email) = '';

-- Check duplicate customers
SELECT Customer_ID, COUNT(*) AS Duplicate_Count
FROM Customers
GROUP BY Customer_ID
HAVING COUNT(*) > 1;

-- Check duplicate products
SELECT Product_ID, COUNT(*) AS Duplicate_Count
FROM Products
GROUP BY Product_ID
HAVING COUNT(*) > 1;

-- Check duplicate orders
SELECT Order_ID, COUNT(*) AS Duplicate_Count
FROM Orders
GROUP BY Order_ID
HAVING COUNT(*) > 1;

-- Check missing delivery dates
SELECT COUNT(*) AS Missing_Delivery_Dates
FROM Orders
WHERE Delivery_Date IS NULL
   OR Delivery_Date = '0000-00-00';

-- Check missing payment dates
SELECT COUNT(*) AS Missing_Payment_Dates
FROM Payments
WHERE Payment_Date IS NULL;

-- Clean hidden carriage return characters
UPDATE Orders
SET Return_Status = REPLACE(Return_Status, CHAR(13), '');


-- =====================================================
-- 4. BASIC SALES ANALYSIS
-- =====================================================

-- Total number of orders
SELECT COUNT(*) AS Total_Orders
FROM Orders;

-- Total order value
SELECT SUM(Net_Amount_INR) AS Total_Order_Value
FROM Orders;

-- Average order value
SELECT AVG(Net_Amount_INR) AS Average_Order_Value
FROM Orders;

-- Minimum and maximum order value
SELECT
    MIN(Net_Amount_INR) AS Minimum_Order_Value,
    MAX(Net_Amount_INR) AS Maximum_Order_Value
FROM Orders;


-- =====================================================
-- 5. ORDER STATUS ANALYSIS
-- =====================================================

-- Count orders by status
SELECT
    Order_Status,
    COUNT(*) AS Total_Orders
FROM Orders
GROUP BY Order_Status;

-- Order status percentage
SELECT
    Order_Status,
    COUNT(*) AS Total_Orders,
    COUNT(*) * 100.0 /
    (SELECT COUNT(*) FROM Orders) AS Percentage
FROM Orders
GROUP BY Order_Status;

-- Order value by status
SELECT
    Order_Status,
    SUM(Net_Amount_INR) AS Total_Order_Value
FROM Orders
GROUP BY Order_Status;


-- =====================================================
-- 6. CUSTOMER ANALYSIS
-- =====================================================

-- Customer-wise total spending
SELECT
    c.Customer_ID,
    c.Customer_Name,
    SUM(o.Net_Amount_INR) AS Total_Spending
FROM Customers c
JOIN Orders o
    ON c.Customer_ID = o.Customer_ID
GROUP BY c.Customer_ID, c.Customer_Name
ORDER BY Total_Spending DESC;

-- Customers with highest spending
SELECT
    c.Customer_Name,
    SUM(o.Net_Amount_INR) AS Total_Spending
FROM Customers c
JOIN Orders o
    ON c.Customer_ID = o.Customer_ID
GROUP BY c.Customer_ID, c.Customer_Name
ORDER BY Total_Spending DESC
LIMIT 10;

-- Repeat and one-time customers
SELECT
    Customer_ID,
    CASE
        WHEN COUNT(Order_ID) > 1
        THEN 'Repeat Customer'
        ELSE 'One-time Customer'
    END AS Customer_Type
FROM Orders
GROUP BY Customer_ID;


-- =====================================================
-- 7. PRODUCT ANALYSIS
-- =====================================================

-- Product-wise revenue
SELECT
    p.Product_Name,
    SUM(o.Net_Amount_INR) AS Total_Revenue
FROM Products p
JOIN Orders o
    ON p.Product_ID = o.Product_ID
GROUP BY p.Product_ID, p.Product_Name
ORDER BY Total_Revenue DESC;

-- Top 5 products by revenue
SELECT
    p.Product_Name,
    SUM(o.Net_Amount_INR) AS Total_Revenue
FROM Products p
JOIN Orders o
    ON p.Product_ID = o.Product_ID
GROUP BY p.Product_ID, p.Product_Name
ORDER BY Total_Revenue DESC
LIMIT 5;

-- Category-wise revenue
SELECT
    p.Category,
    SUM(o.Net_Amount_INR) AS Total_Revenue
FROM Products p
JOIN Orders o
    ON p.Product_ID = o.Product_ID
GROUP BY p.Category
ORDER BY Total_Revenue DESC;


-- =====================================================
-- 8. REGION-WISE SALES ANALYSIS
-- =====================================================

SELECT
    c.Region,
    SUM(o.Net_Amount_INR) AS Total_Revenue
FROM Customers c
JOIN Orders o
    ON c.Customer_ID = o.Customer_ID
GROUP BY c.Region
ORDER BY Total_Revenue DESC;


-- =====================================================
-- 9. RETURN ANALYSIS
-- =====================================================

-- Count orders by return status
SELECT
    Return_Status,
    COUNT(*) AS Total_Orders
FROM Orders
GROUP BY Return_Status;

-- Calculate return rate
SELECT
    COUNT(CASE
        WHEN Return_Status = 'Returned' THEN 1
    END) AS Returned_Orders,

    COUNT(*) AS Total_Orders,

    COUNT(CASE
        WHEN Return_Status = 'Returned' THEN 1
    END) * 100.0 / COUNT(*) AS Return_Rate
FROM Orders;


-- =====================================================
-- 10. PAYMENT ANALYSIS
-- =====================================================

-- Payment status distribution
SELECT
    Payment_Status,
    COUNT(*) AS Total_Payments
FROM Payments
GROUP BY Payment_Status;

-- Payment mode analysis
SELECT
    Payment_Mode,
    SUM(Payment_Amount) AS Total_Payment_Amount
FROM Payments
GROUP BY Payment_Mode
ORDER BY Total_Payment_Amount DESC;


-- =====================================================
-- 11. DATE ANALYSIS
-- =====================================================

-- Monthly sales
SELECT
    YEAR(Order_Date) AS Order_Year,
    MONTH(Order_Date) AS Order_Month,
    SUM(Net_Amount_INR) AS Monthly_Revenue
FROM Orders
GROUP BY YEAR(Order_Date), MONTH(Order_Date)
ORDER BY Order_Year, Order_Month;


-- =====================================================
-- 12. SUBQUERY ANALYSIS
-- =====================================================

-- Find the highest-value order
SELECT *
FROM Orders
WHERE Net_Amount_INR = (
    SELECT MAX(Net_Amount_INR)
    FROM Orders
);

-- Find the lowest-value order
SELECT *
FROM Orders
WHERE Net_Amount_INR = (
    SELECT MIN(Net_Amount_INR)
    FROM Orders
);


-- =====================================================
-- 13. JOINS
-- =====================================================

-- Customer and order details
SELECT
    c.Customer_Name,
    o.Order_ID,
    o.Order_Date,
    o.Net_Amount_INR
FROM Customers c
INNER JOIN Orders o
    ON c.Customer_ID = o.Customer_ID;

-- Include customers without orders
SELECT
    c.Customer_Name,
    o.Order_ID
FROM Customers c
LEFT JOIN Orders o
    ON c.Customer_ID = o.Customer_ID;


-- =====================================================
-- 14. CTE ANALYSIS
-- =====================================================

WITH Customer_Spending AS (
    SELECT
        Customer_ID,
        SUM(Net_Amount_INR) AS Total_Spending
    FROM Orders
    GROUP BY Customer_ID
)
SELECT *
FROM Customer_Spending
ORDER BY Total_Spending DESC;


-- =====================================================
-- 15. WINDOW FUNCTIONS
-- =====================================================

-- Rank products by revenue
WITH Product_Revenue AS (
    SELECT
        p.Product_Name,
        p.Category,
        SUM(o.Net_Amount_INR) AS Total_Revenue
    FROM Products p
    JOIN Orders o
        ON p.Product_ID = o.Product_ID
    GROUP BY p.Product_ID, p.Product_Name, p.Category
)
SELECT
    Product_Name,
    Category,
    Total_Revenue,
    DENSE_RANK() OVER (
        PARTITION BY Category
        ORDER BY Total_Revenue DESC
    ) AS Product_Rank
FROM Product_Revenue;


-- =====================================================
-- 16. MONTHLY REVENUE GROWTH
-- =====================================================

WITH Monthly_Sales AS (
    SELECT
        YEAR(Order_Date) AS Sales_Year,
        MONTH(Order_Date) AS Sales_Month,
        SUM(Net_Amount_INR) AS Monthly_Revenue
    FROM Orders
    GROUP BY YEAR(Order_Date), MONTH(Order_Date)
),
Sales_With_Previous AS (
    SELECT
        Sales_Year,
        Sales_Month,
        Monthly_Revenue,
        LAG(Monthly_Revenue) OVER (
            ORDER BY Sales_Year, Sales_Month
        ) AS Previous_Month_Revenue
    FROM Monthly_Sales
)
SELECT
    Sales_Year,
    Sales_Month,
    Monthly_Revenue,
    Previous_Month_Revenue,
    Monthly_Revenue - Previous_Month_Revenue AS Revenue_Change
FROM Sales_With_Previous;


-- =====================================================
-- END OF PROJECT
-- =====================================================



