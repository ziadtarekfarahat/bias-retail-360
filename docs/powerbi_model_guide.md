# Power BI model and report guide

## Tables
- `DimDate`: one row per calendar day, 2023-01-01 through 2025-12-31.
- `DimBranch`: 15 retail branches.
- `DimProduct`: 500 products across five categories.
- `DimCustomer`: 8,000 synthetic customers.
- `FactSales`: 99,606 order lines; grain = one row per order line.
- `FactInventoryMonthly`: 270,000 monthly snapshots; grain = one row per branch-product-month.

## Relationship map
Create one-to-many, single-direction relationships:
- `DimDate[DateKey]` → `FactSales[DateKey]`
- `DimBranch[BranchKey]` → `FactSales[BranchKey]`
- `DimProduct[ProductKey]` → `FactSales[ProductKey]`
- `DimCustomer[CustomerKey]` → `FactSales[CustomerKey]`
- `DimDate[DateKey]` → `FactInventoryMonthly[SnapshotDateKey]`
- `DimBranch[BranchKey]` → `FactInventoryMonthly[BranchKey]`
- `DimProduct[ProductKey]` → `FactInventoryMonthly[ProductKey]`

Do not create a direct relationship between the two fact tables. They share conformed dimensions. Keep customer disconnected from inventory: no customer key exists in the inventory snapshot fact.

## Date table
Mark `DimDate` as the date table using `DimDate[FullDate]`. Use `DimDate[FullDate]` for time intelligence. Use `YearMonth` for axis labels and sort it by a numeric year-month key if added; otherwise retain the natural YYYY-MM string ordering.

## Report pages
1. Executive Overview — net sales, gross profit, margin, orders, AOV, YTD and YoY.
2. Sales Performance — trend, sales channel, category, discounts and order volume.
3. Branch Performance — ranking, region, city, margin and order count.
4. Customer Analytics — segment mix, acquisition channel, active customers and sales per customer.
5. Inventory Health — latest snapshot stock value, closing units, low stock, out-of-stock and branch/category comparisons.

## Inventory snapshot caution
`FactInventoryMonthly` is a periodic snapshot. Never sum `ClosingStock` across all months and describe it as on-hand inventory. Use the latest global snapshot for current-stock cards. The supplied DAX includes measures that remove the date slicer for the latest snapshot while preserving branch and product filters.
