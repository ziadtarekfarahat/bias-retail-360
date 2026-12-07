/*
  BIAS Retail 360 | Customer Intelligence 2.0
  Builds a customer-level RFM snapshot from FactSales.
  Frequency counts DISTINCT OrderID (not order lines).
  Run after 01_create_database.sql, 02_create_tables.sql and data loading.
*/
USE BIAS_Retail360;
GO

CREATE OR ALTER PROCEDURE dbo.usp_CustomerRFM
    @AsOfDate DATE = '20251231'
AS
BEGIN
    SET NOCOUNT ON;

    ;WITH CustomerAgg AS (
        SELECT
            s.CustomerKey,
            COUNT(DISTINCT s.OrderID) AS FrequencyOrders,
            MIN(d.FullDate) AS FirstPurchaseDate,
            MAX(d.FullDate) AS LastPurchaseDate,
            SUM(s.NetSales) AS MonetaryNetSales,
            SUM(s.GrossProfit) AS HistoricalGrossProfit
        FROM dbo.FactSales AS s
        INNER JOIN dbo.DimDate AS d
            ON s.DateKey = d.DateKey
        GROUP BY s.CustomerKey
    ),
    RFMBase AS (
        SELECT
            c.CustomerKey,
            c.CustomerID,
            c.City,
            c.CustomerSegment AS BusinessSegment,
            c.AcquisitionChannel,
            c.SignupDate,
            a.FirstPurchaseDate,
            a.LastPurchaseDate,
            DATEDIFF(DAY, a.LastPurchaseDate, @AsOfDate) AS RecencyDays,
            a.FrequencyOrders,
            a.MonetaryNetSales,
            a.HistoricalGrossProfit,
            CAST(a.MonetaryNetSales / NULLIF(a.FrequencyOrders, 0) AS DECIMAL(18,2))
                AS AverageOrderValue
        FROM dbo.DimCustomer AS c
        INNER JOIN CustomerAgg AS a
            ON c.CustomerKey = a.CustomerKey
    ),
    RFMScored AS (
        SELECT *,
            6 - NTILE(5) OVER (
                ORDER BY RecencyDays ASC, CustomerKey ASC
            ) AS RScore,
            6 - NTILE(5) OVER (
                ORDER BY FrequencyOrders DESC, CustomerKey ASC
            ) AS FScore,
            6 - NTILE(5) OVER (
                ORDER BY MonetaryNetSales DESC, CustomerKey ASC
            ) AS MScore
        FROM RFMBase
    )
    SELECT
        *,
        CONCAT(RScore, FScore, MScore) AS RFMScore,
        CASE
            WHEN RScore >= 4 AND FScore >= 4 AND MScore >= 4 THEN 'Champions'
            WHEN RScore <= 2 AND FScore >= 4 AND MScore >= 4 THEN 'Cannot Lose Them'
            WHEN RScore <= 2 AND FScore >= 3 THEN 'At Risk'
            WHEN RScore <= 2 AND FScore <= 2 THEN 'Hibernating'
            WHEN RScore >= 4 AND FScore >= 2 THEN 'Potential Loyalists'
            WHEN FScore >= 4 THEN 'Loyal Customers'
            WHEN RScore >= 4 AND FScore = 1 THEN 'New Customers'
            ELSE 'Needs Attention'
        END AS RFMSegment,
        CASE WHEN RecencyDays > 90 THEN 1 ELSE 0 END AS Inactive90D_Flag,
        CASE WHEN FrequencyOrders >= 2 THEN 1 ELSE 0 END AS RepeatBuyer_Flag
    FROM RFMScored
    ORDER BY CustomerKey;
END;
GO

/* Reconciliation query: output must tie to the sales fact. */
SELECT
    COUNT(DISTINCT CustomerKey) AS PurchasingCustomers,
    COUNT(DISTINCT OrderID) AS DistinctOrders,
    SUM(NetSales) AS NetSales_EGP,
    SUM(GrossProfit) AS GrossProfit_EGP
FROM dbo.FactSales;
GO
