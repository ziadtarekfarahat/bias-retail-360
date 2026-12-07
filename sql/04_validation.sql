/* BIAS Retail 360 | acceptance tests and data-quality checks */
USE BIAS_Retail360;
GO

-- 1) Row counts: reconcile to data/manifest.csv.
SELECT 'DimDate' AS TableName, COUNT_BIG(*) AS RowCount FROM dbo.DimDate
UNION ALL SELECT 'DimBranch', COUNT_BIG(*) FROM dbo.DimBranch
UNION ALL SELECT 'DimProduct', COUNT_BIG(*) FROM dbo.DimProduct
UNION ALL SELECT 'DimCustomer', COUNT_BIG(*) FROM dbo.DimCustomer
UNION ALL SELECT 'FactSales', COUNT_BIG(*) FROM dbo.FactSales
UNION ALL SELECT 'FactInventoryMonthly', COUNT_BIG(*) FROM dbo.FactInventoryMonthly;
GO

-- 2) Sales arithmetic exceptions; expected result = 0 rows.
SELECT TOP (100) *
FROM dbo.FactSales
WHERE ABS(NetSales - (GrossSales - DiscountAmount)) > 0.01
   OR ABS(GrossProfit - (NetSales - COGS)) > 0.01;
GO

-- 3) Inventory movement exceptions; expected result = 0 rows.
SELECT TOP (100) *
FROM dbo.FactInventoryMonthly
WHERE OpeningStock + ReceivedQty - SoldQty <> ClosingStock;
GO

-- 4) Missing dimension keys in sales; expected all zeros.
SELECT
    SUM(CASE WHEN d.DateKey IS NULL THEN 1 ELSE 0 END) AS MissingDate,
    SUM(CASE WHEN b.BranchKey IS NULL THEN 1 ELSE 0 END) AS MissingBranch,
    SUM(CASE WHEN p.ProductKey IS NULL THEN 1 ELSE 0 END) AS MissingProduct,
    SUM(CASE WHEN c.CustomerKey IS NULL THEN 1 ELSE 0 END) AS MissingCustomer
FROM dbo.FactSales s
LEFT JOIN dbo.DimDate d ON s.DateKey = d.DateKey
LEFT JOIN dbo.DimBranch b ON s.BranchKey = b.BranchKey
LEFT JOIN dbo.DimProduct p ON s.ProductKey = p.ProductKey
LEFT JOIN dbo.DimCustomer c ON s.CustomerKey = c.CustomerKey;
GO

-- 5) Missing dimension keys in inventory; expected all zeros.
SELECT
    SUM(CASE WHEN d.DateKey IS NULL THEN 1 ELSE 0 END) AS MissingDate,
    SUM(CASE WHEN b.BranchKey IS NULL THEN 1 ELSE 0 END) AS MissingBranch,
    SUM(CASE WHEN p.ProductKey IS NULL THEN 1 ELSE 0 END) AS MissingProduct
FROM dbo.FactInventoryMonthly i
LEFT JOIN dbo.DimDate d ON i.SnapshotDateKey = d.DateKey
LEFT JOIN dbo.DimBranch b ON i.BranchKey = b.BranchKey
LEFT JOIN dbo.DimProduct p ON i.ProductKey = p.ProductKey;
GO

-- 6) First management readouts.
SELECT TOP (12) * FROM dbo.vw_MonthlySales ORDER BY [Year], MonthNumber;
SELECT * FROM dbo.vw_InventoryHealthByBranch ORDER BY LowStockItems DESC;
GO
