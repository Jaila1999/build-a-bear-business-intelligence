USE BuildABearBI;
GO

-- Monthly sales trend
SELECT
    OrderYear,
    OrderMonthNumber,
    OrderMonth,
    COUNT(DISTINCT OrderID) AS TotalOrders,
    SUM(NetSales) AS NetSales,
    SUM(GrossProfit) AS GrossProfit
FROM vw_SalesDetail
GROUP BY
    OrderYear,
    OrderMonthNumber,
    OrderMonth
ORDER BY
    OrderYear,
    OrderMonthNumber;
GO

-- Revenue and profit by region
SELECT
    StoreRegion,
    COUNT(DISTINCT OrderID) AS TotalOrders,
    SUM(NetSales) AS NetSales,
    SUM(GrossProfit) AS GrossProfit,
    CAST(
        SUM(GrossProfit)
        / NULLIF(SUM(NetSales), 0)
        * 100
        AS DECIMAL(10,2)
    ) AS GrossMarginPercent
FROM vw_SalesDetail
GROUP BY StoreRegion
ORDER BY NetSales DESC;
GO

-- Top five products
SELECT TOP 5
    ProductName,
    CategoryName,
    UnitsSold,
    NetRevenue,
    GrossProfit
FROM vw_ProductPerformance
ORDER BY GrossProfit DESC;
GO

-- Bottom five products
SELECT TOP 5
    ProductName,
    CategoryName,
    UnitsSold,
    NetRevenue,
    GrossProfit
FROM vw_ProductPerformance
ORDER BY GrossProfit ASC;
GO

-- Loyalty member performance
SELECT
    CASE
        WHEN LoyaltyMember = 1
            THEN 'Loyalty Member'
        ELSE 'Non-Loyalty Customer'
    END AS CustomerType,
    COUNT(DISTINCT OrderID) AS TotalOrders,
    COUNT(DISTINCT CustomerID) AS UniqueCustomers,
    SUM(NetSales) AS NetSales,
    AVG(NetSales) AS AverageLineRevenue
FROM vw_SalesDetail
GROUP BY LoyaltyMember
ORDER BY NetSales DESC;
GO

-- Customer age group analysis
SELECT
    AgeGroup,
    COUNT(DISTINCT CustomerID) AS UniqueCustomers,
    COUNT(DISTINCT OrderID) AS TotalOrders,
    SUM(NetSales) AS NetSales,
    SUM(GrossProfit) AS GrossProfit
FROM vw_SalesDetail
GROUP BY AgeGroup
ORDER BY NetSales DESC;
GO

-- Category performance
SELECT
    CategoryName,
    SUM(Quantity) AS UnitsSold,
    SUM(NetSales) AS NetSales,
    SUM(GrossProfit) AS GrossProfit,
    CAST(
        SUM(GrossProfit)
        / NULLIF(SUM(NetSales), 0)
        * 100
        AS DECIMAL(10,2)
    ) AS GrossMarginPercent
FROM vw_SalesDetail
GROUP BY CategoryName
ORDER BY NetSales DESC;
GO

-- Promotion performance
SELECT
    CASE
        WHEN o.PromotionID IS NULL
            THEN 'No Promotion'
        ELSE p.PromotionName
    END AS PromotionName,
    COUNT(DISTINCT o.OrderID) AS TotalOrders,
    SUM(o.Subtotal) AS SubtotalSales,
    SUM(o.DiscountAmount) AS TotalDiscounts,
    SUM(o.TotalAmount) AS FinalRevenue
FROM Orders AS o
LEFT JOIN Promotions AS p
    ON o.PromotionID = p.PromotionID
GROUP BY
    CASE
        WHEN o.PromotionID IS NULL
            THEN 'No Promotion'
        ELSE p.PromotionName
    END
ORDER BY FinalRevenue DESC;
GO

-- Inventory summary
SELECT
    CalculatedInventoryStatus,
    COUNT(*) AS InventoryRecords,
    SUM(StockOnHand) AS TotalUnitsAvailable
FROM vw_InventoryStatus
GROUP BY CalculatedInventoryStatus
ORDER BY InventoryRecords DESC;
GO

-- Products requiring reorder
SELECT
    StoreName,
    ProductName,
    CategoryName,
    StockOnHand,
    ReorderLevel,
    ReorderQuantity,
    CalculatedInventoryStatus
FROM vw_InventoryStatus
WHERE CalculatedInventoryStatus IN
(
    'Out of Stock',
    'Reorder Required'
)
ORDER BY
    StockOnHand ASC,
    StoreName,
    ProductName;
GO


