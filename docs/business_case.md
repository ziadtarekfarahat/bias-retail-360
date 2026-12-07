# Business Case — NileMart Retail (Fictional)

## Context
NileMart is a fictional Egyptian retail and distribution business with 15 branches, 500 products, and a mixed customer base. The scenario covers the 2023–2025 period.

## Management problem
Management receives sales and stock files from multiple locations, making it difficult to compare branch performance, understand discounts and gross margin, identify product-level trends, and monitor inventory health consistently.

## Project objective
Build a reproducible Business Intelligence solution that consolidates sales and monthly stock data into a governed analytical model and presents decision-ready KPIs.

## Stakeholders and questions

| Stakeholder | Example questions |
|---|---|
| CEO / General Manager | How are net sales and gross profit trending? Which regions contribute most? |
| Sales Director | Which branches, products, and channels drive sales? |
| Finance Manager | What are gross margin and discount trends? |
| Inventory Manager | Which branch-product combinations are below reorder point? |
| Customer Insights | How do customer segments and acquisition channels differ? |

## Scope for this portfolio release
- Sales transaction analysis at order-line grain.
- Monthly inventory analysis at branch-product-month grain.
- Shared dimensions for date, branch, product, and customer.
- Power BI executive and operational reports.
- Data quality and reconciliation checks.

## Out of scope for this release
- Real payment processing or customer PII.
- Real company integrations.
- Live operational replenishment or automated purchase orders.
- Causal claims that the synthetic data cannot support.

## Success criteria
1. All fact rows resolve to valid dimension keys.
2. Sales arithmetic reconciles within 0.01 currency units.
3. KPI definitions are documented and consistent.
4. The report exposes filters for date, branch, product category, and sales channel.
5. Inventory KPIs use the latest snapshot when describing current stock.
