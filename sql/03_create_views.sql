/* BIAS Retail 360 | analytical views */
USE BIAS_Retail360;
GO

CREATE OR ALTER VIEW dbo.vw_MonthlySales AS
SELECT d.[Year], d.MonthNumber, d.YearMonth,
       SUM(s.GrossSales) AS GrossSales,
       SUM(s.DiscountAmount) AS DiscountAmount,
       SUM(s.NetSales) AS NetSales,
       SUM(s.COGS) AS COGS,
       SUM(s.GrossProfit) AS GrossProfit,
       COUNT(DISTINCT s.OrderID) AS Orders,
       COUNT(DISTINCT s.CustomerKey) AS ActiveCustomers,
       SUM(s.Quantity) AS UnitsSold
FROM dbo.FactSales AS s
JOIN dbo.DimDate AS d ON s.DateKey = d.DateKey
GROUP BY d.[Year], d.MonthNumber, d.YearMonth;
GO

CREATE OR ALTER VIEW dbo.vw_BranchPerformance AS
SELECT b.BranchKey, b.BranchName, b.City, b.Region,
       COUNT(DISTINCT s.OrderID) AS Orders,
       COALESCE(SUM(s.NetSales), 0) AS NetSales,
       COALESCE(SUM(s.GrossProfit), 0) AS GrossProfit,
       CASE WHEN COALESCE(SUM(s.NetSales), 0) = 0 THEN 0
            ELSE SUM(s.GrossProfit) / SUM(s.NetSales) END AS GrossMargin
FROM dbo.DimBranch AS b
LEFT JOIN dbo.FactSales AS s ON b.BranchKey = s.BranchKey
GROUP BY b.BranchKey, b.BranchName, b.City, b.Region;
GO

CREATE OR ALTER VIEW dbo.vw_CategoryPerformance AS
SELECT p.Category,
       COUNT(DISTINCT s.OrderID) AS Orders,
       SUM(s.Quantity) AS UnitsSold,
       SUM(s.NetSales) AS NetSales,
       SUM(s.GrossProfit) AS GrossProfit,
       CASE WHEN SUM(s.NetSales) = 0 THEN 0
            ELSE SUM(s.GrossProfit) / SUM(s.NetSales) END AS GrossMargin
FROM dbo.FactSales AS s
JOIN dbo.DimProduct AS p ON s.ProductKey = p.ProductKey
GROUP BY p.Category;
GO

CREATE OR ALTER VIEW dbo.vw_ChannelPerformance AS
SELECT s.SalesChannel,
       COUNT(DISTINCT s.OrderID) AS Orders,
       COUNT(DISTINCT s.CustomerKey) AS Customers,
       SUM(s.NetSales) AS NetSales,
       SUM(s.GrossProfit) AS GrossProfit,
       CASE WHEN SUM(s.NetSales) = 0 THEN 0
            ELSE SUM(s.GrossProfit) / SUM(s.NetSales) END AS GrossMargin
FROM dbo.FactSales AS s
GROUP BY s.SalesChannel;
GO

/* Current inventory means the latest global snapshot only. */
CREATE OR ALTER VIEW dbo.vw_LatestInventory AS
WITH LatestSnapshot AS (
    SELECT MAX(SnapshotDateKey) AS SnapshotDateKey
    FROM dbo.FactInventoryMonthly
)
SELECT i.SnapshotDateKey, d.FullDate AS SnapshotDate,
       b.BranchKey, b.BranchName, b.City, b.Region,
       p.ProductKey, p.SKU, p.ProductName, p.Category,
       i.ClosingStock, i.ReorderPoint, i.StockValue, i.StockStatus
FROM dbo.FactInventoryMonthly AS i
JOIN LatestSnapshot AS ls ON i.SnapshotDateKey = ls.SnapshotDateKey
JOIN dbo.DimDate AS d ON i.SnapshotDateKey = d.DateKey
JOIN dbo.DimBranch AS b ON i.BranchKey = b.BranchKey
JOIN dbo.DimProduct AS p ON i.ProductKey = p.ProductKey;
GO

CREATE OR ALTER VIEW dbo.vw_InventoryHealthByBranch AS
SELECT BranchKey, BranchName, City, Region,
       COUNT_BIG(*) AS SKUBranchCombinations,
       SUM(ClosingStock) AS ClosingUnits,
       SUM(StockValue) AS StockValue,
       SUM(CASE WHEN StockStatus = 'HEALTHY' THEN 1 ELSE 0 END) AS HealthyItems,
       SUM(CASE WHEN StockStatus = 'LOW_STOCK' THEN 1 ELSE 0 END) AS LowStockItems,
       SUM(CASE WHEN StockStatus = 'OUT_OF_STOCK' THEN 1 ELSE 0 END) AS OutOfStockItems
FROM dbo.vw_LatestInventory
GROUP BY BranchKey, BranchName, City, Region;
GO

CREATE OR ALTER VIEW dbo.vw_ProductProfitability AS
SELECT p.ProductKey, p.SKU, p.ProductName, p.Category, p.Subcategory, p.Brand,
       SUM(s.Quantity) AS UnitsSold,
       SUM(s.NetSales) AS NetSales,
       SUM(s.COGS) AS COGS,
       SUM(s.GrossProfit) AS GrossProfit,
       CASE WHEN SUM(s.NetSales) = 0 THEN 0
            ELSE SUM(s.GrossProfit) / SUM(s.NetSales) END AS GrossMargin
FROM dbo.DimProduct AS p
LEFT JOIN dbo.FactSales AS s ON p.ProductKey = s.ProductKey
GROUP BY p.ProductKey, p.SKU, p.ProductName, p.Category, p.Subcategory, p.Brand;
GO
