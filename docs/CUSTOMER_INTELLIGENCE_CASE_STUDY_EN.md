# Case Study — Customer Intelligence 2.0

## Scenario
NileMart is a fictional retail business represented by fully synthetic data covering 2023-01-01 through 2025-12-31.

## Business question
How can transaction-level sales and customer master data be converted into a practical view of historical customer value, repeat purchasing, customer cohorts, and re-engagement priorities?

## Scope
- Analyzed 99,606 sales lines while counting orders with DISTINCT OrderID.
- Built a customer-level snapshot for 7,981 purchasing customers.
- Applied quintile-based RFM scoring.
- Assigned customers to eight RFM segments.
- Built monthly cohort retention based on first observed purchase month.
- Analyzed customer business segments and acquisition sources.
- Added reconciliation checks for net sales and gross profit.

## Simulation results
- 7,981 purchasing customers out of 8,000 registered customers.
- 1,288 Champions under the stated RFM rules.
- 1,768 Hibernating customers.
- 4,725 customers flagged as inactive for more than 90 days as of 2025-12-31.
- Historical customer net sales: EGP 279,123,547.74.
- Historical customer gross profit: EGP 87,375,261.13.

## Methodological caveats
- A 90-day inactivity flag is not verified churn.
- Repeat purchase rate is unusually high because of the synthetic data design and is not an industry benchmark.
- Historical gross profit per customer is not predictive Customer Lifetime Value.
- Cohorts are assigned using first observed purchase month, not signup month.

## Tools
SQL Server, Excel, Power BI, and DAX.

## Deliverables
Integrated workbook, customer RFM snapshot, cohort retention data, SQL stored procedure, DAX measures, QA checks, and documentation.
