# Data Quality Results — Retail 360

| Test | Expected | Observed | Result |
|---|---:|---:|---|
| DimDate | 1,096 | 1,096 | PASS |
| DimBranch | 15 | 15 | PASS |
| DimProduct | 500 | 500 | PASS |
| DimCustomer | 8,000 | 8,000 | PASS |
| FactSales | 99,606 | 99,606 | PASS |
| FactInventoryMonthly | 270,000 | 270,000 | PASS |
| Sales arithmetic exceptions | 0 | 0 | PASS |
| Inventory movement exceptions | 0 | 0 | PASS |
| Sales foreign-key exceptions | 0 | 0 | PASS |

## Reconciliation rules
- `NetSales = GrossSales - DiscountAmount`
- `GrossProfit = NetSales - COGS`
- `ClosingStock = OpeningStock + ReceivedQty - SoldQty`

## Inventory handling
The latest inventory snapshot is `2025-12-01`. It contains 7,500 branch-product combinations: 7,075 healthy, 425 low stock, and 0 out of stock.

Important: do not sum `ClosingStock` across snapshots to calculate current on-hand inventory. Use the latest snapshot only.
