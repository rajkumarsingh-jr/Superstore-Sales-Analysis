USE SuperstoreDB;
GO

-- 1. Total Records
SELECT COUNT(*) AS Total_Records
FROM dbo.Superstore_Sales;
GO

-- 2. First 10 Records
SELECT TOP 10 *
FROM dbo.Superstore_Sales;
GO

-- 3. Overall Sales, Profit and Quantity
SELECT
    SUM(TRY_CONVERT(DECIMAL(18,2), Sales)) AS Total_Sales,
    SUM(TRY_CONVERT(DECIMAL(18,2), Profit)) AS Total_Profit,
    SUM(TRY_CONVERT(INT, Quantity)) AS Total_Quantity
FROM dbo.Superstore_Sales;
GO

-- 4. Category-wise Sales and Profit
SELECT
    Category,
    SUM(TRY_CONVERT(DECIMAL(18,2), Sales)) AS Total_Sales,
    SUM(TRY_CONVERT(DECIMAL(18,2), Profit)) AS Total_Profit
FROM dbo.Superstore_Sales
GROUP BY Category
ORDER BY Total_Sales DESC;
GO

-- 5. Sub-Category-wise Sales and Profit
SELECT
    Sub_Category,
    SUM(TRY_CONVERT(DECIMAL(18,2), Sales)) AS Total_Sales,
    SUM(TRY_CONVERT(DECIMAL(18,2), Profit)) AS Total_Profit
FROM dbo.Superstore_Sales
GROUP BY Sub_Category
ORDER BY Total_Sales DESC;
GO

-- 6. Region-wise Sales and Profit
SELECT
    Region,
    SUM(TRY_CONVERT(DECIMAL(18,2), Sales)) AS Total_Sales,
    SUM(TRY_CONVERT(DECIMAL(18,2), Profit)) AS Total_Profit
FROM dbo.Superstore_Sales
GROUP BY Region
ORDER BY Total_Sales DESC;
GO

-- 7. Top 10 Products by Sales
SELECT TOP 10
    Product_Name,
    SUM(TRY_CONVERT(DECIMAL(18,2), Sales)) AS Total_Sales
FROM dbo.Superstore_Sales
GROUP BY Product_Name
ORDER BY Total_Sales DESC;
GO

-- 8. Monthly Sales Analysis
SELECT
    YEAR(TRY_CONVERT(DATE, Order_Date)) AS Sales_Year,
    MONTH(TRY_CONVERT(DATE, Order_Date)) AS Sales_Month,
    SUM(TRY_CONVERT(DECIMAL(18,2), Sales)) AS Total_Sales
FROM dbo.Superstore_Sales
WHERE TRY_CONVERT(DATE, Order_Date) IS NOT NULL
GROUP BY
    YEAR(TRY_CONVERT(DATE, Order_Date)),
    MONTH(TRY_CONVERT(DATE, Order_Date))
ORDER BY Sales_Year, Sales_Month;
GO

-- 9. Top 10 Customers by Sales
SELECT TOP 10
    Customer_ID,
    Customer_Name,
    SUM(TRY_CONVERT(DECIMAL(18,2), Sales)) AS Total_Sales
FROM dbo.Superstore_Sales
GROUP BY Customer_ID, Customer_Name
ORDER BY Total_Sales DESC;
GO

-- 10. Ship Mode Analysis
SELECT
    Ship_Mode,
    COUNT(*) AS Total_Orders,
    SUM(TRY_CONVERT(DECIMAL(18,2), Sales)) AS Total_Sales
FROM dbo.Superstore_Sales
GROUP BY Ship_Mode
ORDER BY Total_Sales DESC;
GO

-- 11. Loss-Making Products
SELECT
    Product_Name,
    SUM(TRY_CONVERT(DECIMAL(18,2), Sales)) AS Total_Sales,
    SUM(TRY_CONVERT(DECIMAL(18,2), Profit)) AS Total_Profit
FROM dbo.Superstore_Sales
GROUP BY Product_Name
HAVING SUM(TRY_CONVERT(DECIMAL(18,2), Profit)) < 0
ORDER BY Total_Profit ASC;
GO

-- 12. Segment-wise Sales and Profit
SELECT
    Segment,
    COUNT(DISTINCT Customer_ID) AS Total_Customers,
    SUM(TRY_CONVERT(DECIMAL(18,2), Sales)) AS Total_Sales,
    SUM(TRY_CONVERT(DECIMAL(18,2), Profit)) AS Total_Profit
FROM dbo.Superstore_Sales
GROUP BY Segment
ORDER BY Total_Sales DESC;
GO

-- 13. Profit Rank by Sub-Category
SELECT
    Category,
    Sub_Category,
    SUM(TRY_CONVERT(DECIMAL(18,2), Profit)) AS Total_Profit,
    RANK() OVER (
        PARTITION BY Category
        ORDER BY SUM(TRY_CONVERT(DECIMAL(18,2), Profit)) DESC
    ) AS Profit_Rank
FROM dbo.Superstore_Sales
GROUP BY Category, Sub_Category
ORDER BY Category, Profit_Rank;
GO

-- 14. Top 5 Customers Using ROW_NUMBER
WITH Customer_Ranking AS (
    SELECT
        Customer_Name,
        SUM(TRY_CONVERT(DECIMAL(18,2), Sales)) AS Total_Sales,
        ROW_NUMBER() OVER (
            ORDER BY SUM(TRY_CONVERT(DECIMAL(18,2), Sales)) DESC
        ) AS Row_Num
    FROM dbo.Superstore_Sales
    GROUP BY Customer_Name
)
SELECT *
FROM Customer_Ranking
WHERE Row_Num <= 5;
GO

-- 15. Category Sales Percentage
SELECT
    Category,
    SUM(TRY_CONVERT(DECIMAL(18,2), Sales)) AS Total_Sales,
    CAST(
        SUM(TRY_CONVERT(DECIMAL(18,2), Sales)) * 100.0 /
        SUM(SUM(TRY_CONVERT(DECIMAL(18,2), Sales))) OVER ()
        AS DECIMAL(10,2)
    ) AS Sales_Percentage
FROM dbo.Superstore_Sales
GROUP BY Category
ORDER BY Total_Sales DESC;
GO

-- 16. High Discount Analysis
SELECT
    Discount,
    COUNT(*) AS Total_Records,
    AVG(TRY_CONVERT(DECIMAL(18,2), Profit)) AS Average_Profit
FROM dbo.Superstore_Sales
GROUP BY Discount
ORDER BY Discount;
GO

-- 17. Year-wise Sales and Profit
SELECT
    YEAR(TRY_CONVERT(DATE, Order_Date)) AS Sales_Year,
    SUM(TRY_CONVERT(DECIMAL(18,2), Sales)) AS Total_Sales,
    SUM(TRY_CONVERT(DECIMAL(18,2), Profit)) AS Total_Profit
FROM dbo.Superstore_Sales
WHERE TRY_CONVERT(DATE, Order_Date) IS NOT NULL
GROUP BY YEAR(TRY_CONVERT(DATE, Order_Date))
ORDER BY Sales_Year;
GO

-- 18. Orders with Negative Profit
SELECT
    Order_ID,
    Product_Name,
    Sales,
    Profit,
    Category,
    Region
FROM dbo.Superstore_Sales
WHERE TRY_CONVERT(DECIMAL(18,2), Profit) < 0
ORDER BY TRY_CONVERT(DECIMAL(18,2), Profit);
GO
