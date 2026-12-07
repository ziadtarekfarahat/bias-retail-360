# BIAS | RETAIL 360 — Enterprise BI Case Study

## Executive summary
A portfolio-grade Business Intelligence simulation for NileMart, a fictional Egyptian retail and distribution business. The solution consolidates transactional sales and monthly inventory snapshots into a governed analytical model, validates key business rules, and delivers management-ready KPI summaries.

## Scope and data
- Reporting period: 1 January 2023 – 31 December 2025.
- 15 branches, 500 products and 8,000 synthetic customers.
- 99,606 order lines across 50,000 orders.
- 270,000 monthly branch-product inventory snapshots.
- Five product categories and multiple sales channels.

## Model results (synthetic)
- Net sales: EGP 279,123,547.74.
- Gross profit: EGP 87,375,261.13.
- Gross margin: 31.30%.
- Orders: 50,000.
- Units sold: 174,315.
- Average order value: EGP 5,582.47.
- Latest snapshot stock value (2025-12-01): EGP 210,316,968.33.
- Low-stock branch-product combinations in latest snapshot: 425 of 7,500.

## Data quality
- Sales arithmetic exceptions: 0.
- Inventory balance exceptions: 0.
- Sales foreign-key exceptions: 0.
- Included SQL checks reconcile row counts, arithmetic, inventory movements, and dimension keys.

## Selected findings
- Highest net-sales category: Electronics.
- Highest net-sales branch: Nasr City Main.
- Highest net-sales channel: In-Store.
- Gross margin is relatively close across product categories; discount mix and product mix should be investigated before recommending pricing changes.

## Tooling
SQL Server, Power BI, Excel, Power Query, DAX and Python.

## Limitations
NileMart and all branch, customer, product and transaction data are synthetic. This case study demonstrates a technical workflow; it is not evidence of client work or realized financial outcomes.
