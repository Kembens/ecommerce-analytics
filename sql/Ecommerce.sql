CREATE DATABASE Ecommerce;
# 1 Create the database and import all tables

SELECT * FROM customers;
# 2 Inspect row counts, NULL values and duplicates(Check all the null Values in CUSTOMER TABLE)
SELECT count(*) as Total_Rows,
sum(﻿CustomerID is NULL) as 'Customer ID NULL',
sum(CustomerName is NULL) as 'Customer Name Null',
sum(Country is NULL) as 'Country NULL',
sum(City is NULL) as 'Cit NULL',
sum(Segment is NULL) as 'Segment NULL',
sum(SignupDate is NULL) as 'SignupDate NULL' FROM customers;

SELECT * FROM orders;
# 2 Inspect row counts, NULL values and duplicates(Check all the values null in ORDER TABLE)
SELECT * FROM orders;
SELECT ﻿OrderID FROM orders;


SELECT 
    COUNT(*) AS Total_Rows,
    SUM(﻿﻿﻿﻿﻿﻿OrderID IS NULL) AS 'Order ID NULL',
    SUM(OrderDate IS NULL) AS 'OrderDate Name Null',
    SUM(CustomerID IS NULL) AS 'Country NULL',
    SUM(ProductID IS NULL) AS 'Cit NULL',
    SUM(Category IS NULL) AS 'Segment NULL',
    SUM(Country IS NULL) AS 'SignupDate NULL',
    SUM(Channel IS NULL) AS 'Channel NULL',
    SUM(Quantity IS NULL) AS 'Quantity NULL',
    SUM(UnitPrice IS NULL) AS 'UnitPrice NULL',
    SUM(DiscountPct IS NULL) AS 'Discount Product NULL',
    SUM(SalesAmount IS NULL) AS 'SalesAmount NULL',
    SUM(Cost IS NULL) AS 'Cost NULL',
    SUM(Profit IS NULL) AS 'Profit NULL',
    SUM(CustomerName IS NULL) AS 'CustomerName NULL' FROM orders;
    
    # 2 Inspect row counts, NULL values and duplicates(Check all the values null in Product TABLE)
    SELECT * FROM products;
    
    SELECT count(*) as TotalRows,
    sum(﻿ProductID is  NULL) as 'Product ID NULL',
    sum(ProductName is NULL) as 'Product Name NULL',
    sum(Category is  NULL) as 'Category NULL',
    sum(Supplier is NULL) as 'Supplier NULL',
    sum(StandardCost is  NULL) as 'StandardCost NULL' FROM products;
    
	# 2 Inspect row counts, NULL values and duplicates(Check all the values null in return TABLE)
    SELECT * FROM returns;
    
    SELECT count(*) as TotalRows,
    sum(﻿OrderID is NULL) as 'Order ID NULL',
    sum(CustomerID is NULL) as 'Customer  ID NULL',
    sum(ProductID is NULL) as 'Product ID NULL',
    sum(CustomerName is NULL) as 'Customer Name NULL',
    sum(ReturnReason is NULL) as 'Return Reason NULL',
    sum(RefundAmount IS NULL) AS 'Refund Amount NULL' FROM returns;
    
# 2 Count the Duplicated in the customers
SELECT * FROM customers;

SELECT
   COUNT(*) AS Total_Duplicate_IDs
FROM (
    SELECT ﻿CustomerID
    FROM customers
    WHERE ﻿CustomerID IS NOT NULL
    GROUP BY ﻿CustomerID
    HAVING COUNT(*) > 1
) AS duplicates;

SELECT ﻿OrderID FROM orders;
SELECT * FROM orders;

SELECT * FROM cust;

# 3 Detect orphan `CustomerID` and `ProductID` records using `LEFT JOIN`
SELECT *
FROM `orders`
LEFT JOIN `customers`
    ON `orders`.`CustomerID` = `customers`.`﻿CustomerID`
WHERE `customers`.`﻿CustomerID` IS NULL;

SELECT *
FROM `orders`
LEFT JOIN `products`
    ON `orders`.`ProductID` = `products`.`﻿ProductID`
WHERE `products`.`﻿ProductID` IS NULL;

#4 Use `INNER JOIN` and `LEFT JOIN` to combine Orders, Customers and Products.
SELECT *
FROM `orders`
INNER JOIN `customers`
    ON `orders`.`CustomerID` = `customers`.`﻿CustomerID`
LEFT JOIN `products`
    ON `orders`.`ProductID` = `products`.`﻿ProductID`;
    
#5 Use ​CASE​ to classify orders into discount and profit bands.
SELECT
    `﻿OrderID`,
    `DiscountPct`,
    `Profit`,

    CASE
        WHEN `DiscountPct` = 0 THEN 'No Discount'
        WHEN `DiscountPct` <= 0.10 THEN 'Low Discount'
        WHEN `DiscountPct` <= 0.20 THEN 'Medium Discount'
        ELSE 'High Discount'
    END AS `DiscountBand`,

    CASE
        WHEN `Profit` < 0 THEN 'Loss'
        WHEN `Profit` = 0 THEN 'No Profit'
        WHEN `Profit` <= 100 THEN 'Low Profit'
        WHEN `Profit` <= 500 THEN 'Medium Profit'
        ELSE 'High Profit'
    END AS `ProfitBand`

FROM `orders`;

# 6 Use subqueries to identify products performing above average.

SELECT *
FROM `products`
WHERE `StandardCost` > (
    SELECT AVG(`StandardCost`)
    FROM `products`
);

#Intermediate and advanced SQL
#7 Find customers with more than five orders.
SELECT
    `customers`.`﻿CustomerID`,
    COUNT(*) AS `TotalOrders`
FROM `orders`
INNER JOIN `customers`
    ON `orders`.`CustomerID` = `customers`.`﻿CustomerID`
GROUP BY `customers`.`﻿CustomerID`
HAVING COUNT(*) > 5
ORDER BY `TotalOrders` DESC;

SELECT * FROM returns;

#8 Find customers who have never returned an order.

SELECT DISTINCT
    `customers`.`﻿CustomerID`
FROM `customers`
INNER JOIN `orders`
    ON `customers`.`﻿CustomerID` = `orders`.`CustomerID`
LEFT JOIN `returns`
    ON `orders`.`﻿OrderID` = `returns`.`﻿OrderID`
WHERE `returns`.`﻿OrderID` IS NULL;

# 9 Use a CTE to calculate monthly Revenue and Profit.
WITH MonthlySales AS (
    SELECT
        YEAR(`OrderDate`) AS `OrderYear`,
        MONTH(`OrderDate`) AS `OrderMonth`,
        SUM(`SalesAmount`) AS `Revenue`
    FROM `orders`
    GROUP BY
        YEAR(`OrderDate`),
        MONTH(`OrderDate`)
)
SELECT *
FROM MonthlySales
ORDER BY `OrderYear`, `OrderMonth`;

#10 Use ​LAG()​ to calculate month-over-month Revenue growth.
WITH MonthlySales AS (
    SELECT
        YEAR(`OrderDate`) AS `OrderYear`,
        MONTH(`OrderDate`) AS `OrderMonth`,
        SUM(`SalesAmount`) AS `Revenue`
    FROM `orders`
    GROUP BY
        YEAR(`OrderDate`),
        MONTH(`OrderDate`)
),
RevenueGrowth AS (
    SELECT
        `OrderYear`,
        `OrderMonth`,
        `Revenue`,
        LAG(`Revenue`) OVER (
            ORDER BY `OrderYear`, `OrderMonth`
        ) AS `PreviousRevenue`
    FROM MonthlySales
)
SELECT
    `OrderYear`,
    `OrderMonth`,
    `Revenue`,
    `PreviousRevenue`,
    ROUND(
        (`Revenue` - `PreviousRevenue`)
        / NULLIF(`PreviousRevenue`, 0) * 100,
        2
    ) AS `RevenueGrowthPercent`
FROM RevenueGrowth
ORDER BY `OrderYear`, `OrderMonth`;

# 11 Use `ROW_NUMBER()` and `RANK()` to rank products within each Category.
SELECT
    `﻿ProductID`,
    `Category`,
    `StandardCost`,

    ROW_NUMBER() OVER (
        PARTITION BY `Category`
        ORDER BY `StandardCost` DESC
    ) AS `RowNumber`,

    RANK() OVER (
        PARTITION BY `Category`
        ORDER BY `StandardCost` DESC
    ) AS `ProductRank`

FROM `products`
ORDER BY `Category`, `ProductRank`;

# 12 Use window functions to calculate rolling three-month Revenue and Profit.
WITH MonthlySales AS (
    SELECT
        YEAR(`OrderDate`) AS `OrderYear`,
        MONTH(`OrderDate`) AS `OrderMonth`,
        SUM(`SalesAmount`) AS `Revenue`
    FROM `orders`
    GROUP BY
        YEAR(`OrderDate`),
        MONTH(`OrderDate`)
)
SELECT
    `OrderYear`,
    `OrderMonth`,
    `Revenue`,

    SUM(`Revenue`) OVER (
        ORDER BY `OrderYear`, `OrderMonth`
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ) AS `Rolling3MonthRevenue`

FROM MonthlySales
ORDER BY `OrderYear`, `OrderMonth`;

#Data modeling and validation#
#Create reusable SQL views for Orders, Products and Customers.
CREATE OR REPLACE VIEW `OrdersView` AS
SELECT *
FROM `orders`;

CREATE OR REPLACE VIEW `ProductsView` AS
SELECT *
FROM `products`;

CREATE OR REPLACE VIEW `CustomersView` AS
SELECT *
FROM `customers`;

# Compare SQL totals against the Excel validation sheet and document discrepancies.
SELECT
    COUNT(*) AS `TotalOrders`,
    SUM(`SalesAmount`) AS `TotalRevenue`,
    AVG(`SalesAmount`) AS `AverageRevenue`,
    MIN(`OrderDate`) AS `FirstOrderDate`,
    MAX(`OrderDate`) AS `LastOrderDate`
FROM `orders`;
