# BIAS | Retail 360

An end-to-end business intelligence project for NileMart, a fictional Egyptian retail and distribution business. It covers the whole path a BI analyst owns: a synthetic data model, a validated SQL Server schema, analytical views, a customer RFM layer, a Power BI semantic model with DAX measures, an Excel executive workbook, and a self-contained HTML dashboard preview.

All company, customer, product, branch and transaction data is synthetic, generated deterministically by `python/generate_data.py` (seed `20261123`). Nothing here comes from a real business, and none of the figures are client results.

![Retail 360 executive dashboard](assets/retail360_dashboard.png)

## The scenario

| | |
|---|---|
| Reporting period | 2023-01-01 to 2025-12-31 (1,096 calendar days) |
| Branches | 15, across Greater Cairo, Alexandria, Delta, Canal and Upper Egypt |
| Products | 500, in five categories |
| Customers | 8,000 fictional |
| Orders | 50,000 |
| Sales lines | 99,606 |
| Inventory snapshots | 270,000 (15 branches x 500 products x 36 months) |
| Currency | EGP (assumed for the simulation) |

Two facts with conformed dimensions: `FactSales` is one row per order line, `FactInventoryMonthly` is a periodic snapshot at branch-product-month. Orders are counted with `DISTINCTCOUNT(OrderID)`, never by row count, and current stock always comes from the latest snapshot alone.

## Repository layout

| Path | Contents |
|---|---|
| `python/generate_data.py` | Deterministic generator for the full dataset (standard library only) |
| `data/` | Data manifest, customer aggregates, and samples of every generated table |
| `sql/` | Database creation, DDL with constraints and indexes, analytical views, validation queries, RFM procedure |
| `powerbi/` | DAX measure sets (sales, financial, customer) and the report theme |
| `excel/` | Executive workbook: KPI summary, financial analysis, planning budget and scenarios |
| `previews/` | Two offline HTML dashboard previews, no server needed |
| `docs/` | Data dictionary, model guide, data quality results, business case, case studies, Arabic guides |

## Data

`data/samples/` holds the first 1,000 rows of every generated table, named `*_sample.csv`. Files with fewer than 1,000 rows are complete. The samples are for inspection and quick loading; they are not referentially complete, so the validation queries will not pass against them.

To get the full dataset:

```bash
python python/generate_data.py
```

Python 3.9 or later, standard library only. The script writes the complete CSV set to `data/` in about a minute and reproduces the row counts in `data/manifest.csv` exactly.

`data/customer_cohort_retention.csv` and `data/customer_monthly_activity.csv` are complete derived outputs (36 months / 36 cohorts). `customer_rfm_snapshot_sample.csv` is a sample of the customer-level RFM snapshot as of 2025-12-31; `sql/05_customer_intelligence.sql` rebuilds the same fields from `FactSales`.

## Building the model in SQL Server

Run in order against SQL Server Developer (2019 or later):

1. `sql/01_create_database.sql` creates `BIAS_Retail360`.
2. `sql/02_create_tables.sql` creates the four dimensions and two facts with primary keys, foreign keys, check constraints and indexes.
3. Load the CSVs from `data/` (import notes are in `docs/IMPORT_DATA_GUIDE_AR.md`).
4. `sql/03_create_views.sql` creates the analytical views: monthly sales, branch, category and channel performance, latest inventory snapshot, inventory health, product profitability.
5. `sql/04_validation.sql` runs the acceptance tests.
6. `sql/05_customer_intelligence.sql` creates `dbo.usp_CustomerRFM`, which builds the customer-level RFM snapshot from `FactSales`.

## Validation

`sql/04_validation.sql` checks internal consistency of the loaded model:

| Check | Expected |
|---|---|
| Row counts against `data/manifest.csv` | Match for all six tables |
| `NetSales = GrossSales - DiscountAmount` and `GrossProfit = NetSales - COGS` | 0 exceptions (tolerance 0.01) |
| `ClosingStock = OpeningStock + ReceivedQty - SoldQty` | 0 exceptions |
| Every sales and inventory row resolves to its dimension keys | 0 missing keys |
| RFM snapshot reconciles to the sales fact | Matching customers, orders, net sales and gross profit |

Observed results for the full dataset are recorded in `docs/DATA_QUALITY_RESULTS.md`: all nine checks pass, with 0 arithmetic, 0 inventory balance and 0 foreign-key exceptions.

## Power BI

`powerbi/Starter_Measures.dax` holds the core sales and inventory measures, including latest-snapshot logic that removes the date filter while keeping branch and product filters. `Financial_Intelligence_2_0_Measures.dax` adds margin, discount, YoY and scenario measures. `Customer_Intelligence_2_0_Measures.dax` covers the RFM snapshot. `BIAS_Retail360_Theme.json` is the report theme.

Model setup, relationships and report page plan are in `docs/powerbi_model_guide.md`. Keep the two facts related only through the shared dimensions; do not add a fact-to-fact relationship.

## Excel and previews

`excel/BIAS_RETAIL_360_Executive_Workbook.xlsx` is the executive workbook: KPI summary, financial analysis, an illustrative planning budget and FY2026 scenarios. The operating expense and budget figures and the forecast scenarios in it are illustrative assumptions, not actuals or guidance.

`previews/demo_dashboard.html` and `previews/customer_intelligence_preview.html` are offline HTML previews of the report pages. Open them directly in a browser; they need no server and no network.

## Customer intelligence

`docs/CUSTOMER_INTELLIGENCE_CASE_STUDY_EN.md` documents the RFM and cohort work: 7,981 purchasing customers out of 8,000, quintile RFM scoring into eight segments, monthly cohort retention, acquisition channel and segment mix. A 90-day inactivity flag is not confirmed churn, and historical gross profit per customer is not a predictive CLV.

## Results from the synthetic run

These are properties of the generated dataset, not business outcomes: net sales EGP 279,123,547.74, gross profit EGP 87,375,261.13 (31.30% margin), 50,000 orders, average order value EGP 5,582.47. In the latest inventory snapshot (2025-12-01), 425 of 7,500 branch-product combinations are below their reorder point and none are out of stock.

## Limitations

- Every record is synthetic. The project demonstrates method, not client delivery or realized results.
- The data quality checks test internal consistency and reconciliation rules. They say nothing about real-world data.
- RFM segments and cohort retention depend on the stated rules (quintile scoring, first observed purchase month, 90-day inactivity window) and shift if the rules change.
- Inventory replenishment and reorder points are simulated and are not supply chain recommendations.

## Documentation

| File | What it covers |
|---|---|
| `docs/data_dictionary.md` | Table grains, fields, relationships, calculation rules, modeling cautions |
| `docs/powerbi_model_guide.md` | Model build, relationships, date table, report pages |
| `docs/business_case.md` | Stakeholders, questions, scope and success criteria |
| `docs/DATA_QUALITY_RESULTS.md` | Validation results and reconciliation rules |
| `docs/CASE_STUDY_EN.md` | Project case study (English) |
| `docs/CUSTOMER_INTELLIGENCE_CASE_STUDY_EN.md` | Customer intelligence case study (English) |
| `docs/IMPORT_DATA_GUIDE_AR.md` | Importing the CSVs into SQL Server (Arabic) |
| `docs/BUILD_POWERBI_GUIDE_AR.md` | Building the Power BI report (Arabic) |
| `docs/FINANCIAL_INTELLIGENCE_2_0_AR.md` | Financial analysis and scenario model (Arabic) |
| `docs/CUSTOMER_INTELLIGENCE_2_0_AR.md` | Customer intelligence method (Arabic) |
| `docs/OFFLINE_USAGE_AR.md` | Using the offline previews (Arabic) |
| `docs/PROJECT_ROADMAP_AR.md` | Delivered releases and next stages (Arabic) |
| `README_AR.md` | Arabic introduction to the project |

The Arabic documents were written for the original package layout and may refer to paths such as `portfolio/` that are not part of this repository.

## Author

Ziad Tarek — [github.com/ziadtarekfarahat](https://github.com/ziadtarekfarahat)
