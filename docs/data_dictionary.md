# Retail 360 — Data Dictionary

All datasets are synthetic and generated deterministically for this portfolio simulation. No real person, company, branch, product, or transaction is represented.

## Dataset grain and row counts

| File / table | Grain | Rows |
|---|---|---:|
| `dim_date.csv` / `DimDate` | One row per calendar date | 1,096 |
| `dim_branch.csv` / `DimBranch` | One row per branch | 15 |
| `dim_product.csv` / `DimProduct` | One row per product | 500 |
| `dim_customer.csv` / `DimCustomer` | One row per fictional customer | 8,000 |
| `fact_sales.csv` / `FactSales` | One row per order line | 99,606 |
| `fact_inventory_monthly.csv` / `FactInventoryMonthly` | One row per branch-product-month | 270,000 |

Reporting period: 2023-01-01 through 2025-12-31. Latest inventory snapshot: 2025-12-01.

## Relationship map

- `DimDate[DateKey]` 1 → many `FactSales[DateKey]`
- `DimBranch[BranchKey]` 1 → many `FactSales[BranchKey]`
- `DimProduct[ProductKey]` 1 → many `FactSales[ProductKey]`
- `DimCustomer[CustomerKey]` 1 → many `FactSales[CustomerKey]`
- `DimDate[DateKey]` 1 → many `FactInventoryMonthly[SnapshotDateKey]`
- `DimBranch[BranchKey]` 1 → many `FactInventoryMonthly[BranchKey]`
- `DimProduct[ProductKey]` 1 → many `FactInventoryMonthly[ProductKey]`

Do not create a direct relationship between the two fact tables. They share conformed dimensions. Inventory has no customer key.

## Key field definitions

### DimDate
`DateKey` (YYYYMMDD integer), `FullDate`, `Year`, `Quarter`, `MonthNumber`, `MonthName`, `YearMonth`, `DayOfMonth`, `DayOfWeekNumber`, `DayName`, `IsWeekend`.

### DimBranch
`BranchKey`, `BranchCode`, `BranchName`, `City`, `Region`, `OpeningDate`, `StoreType`.

### DimProduct
`ProductKey`, `SKU`, `ProductName`, `Category`, `Subcategory`, `Brand`, `UnitCost`, `ListPrice`, `LaunchDate`, `IsActive`.

### DimCustomer
`CustomerKey`, `CustomerID`, `CustomerName`, `City`, `CustomerSegment`, `AcquisitionChannel`, `SignupDate`. All names and IDs are generated placeholders.

### FactSales
`OrderID`, `OrderLineNumber`, `DateKey`, `BranchKey`, `ProductKey`, `CustomerKey`, `SalesChannel`, `PaymentMethod`, `Quantity`, `UnitPrice`, `DiscountPct`, `GrossSales`, `DiscountAmount`, `NetSales`, `UnitCost`, `COGS`, `GrossProfit`. Grain is order-line, not order-header.

### FactInventoryMonthly
`SnapshotDateKey`, `BranchKey`, `ProductKey`, `OpeningStock`, `ReceivedQty`, `SoldQty`, `ClosingStock`, `ReorderPoint`, `StockValue`, `StockStatus`. Grain is branch-product-month snapshot.

## Business calculations

- `GrossSales = Quantity × UnitPrice`
- `DiscountAmount = GrossSales × DiscountPct`
- `NetSales = GrossSales − DiscountAmount`
- `COGS = Quantity × UnitCost`
- `GrossProfit = NetSales − COGS`
- `Gross Margin % = GrossProfit ÷ NetSales`
- `ClosingStock = OpeningStock + ReceivedQty − SoldQty`

## Modeling cautions

- `FactSales` is transactional at order-line level. Count orders using `DISTINCTCOUNT(OrderID)`, not row count.
- `FactInventoryMonthly` is a periodic snapshot. Do not sum `ClosingStock` across multiple months and call it current inventory.
- For current-stock KPIs, filter to the latest available snapshot date. The included DAX measures remove the date filter for this purpose while preserving branch and product filters.
- Avoid direct fact-to-fact relationships. Filter both facts through shared dimensions.

## Synthetic-data assumptions

- The currency shown in the portfolio workbook and case study is assumed to be EGP for demonstration.
- Inventory replenishment and reorder points are simulated; they are not recommendations for a real supply chain.
- A 6% share of branch-product records receives a higher simulated safety-stock threshold to produce visible reorder-alert cases.
