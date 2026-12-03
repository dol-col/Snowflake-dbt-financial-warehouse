# Power BI Layer

This folder contains the semantic model design for the warehouse: the table relationships, DAX measures, report page layout, and row-level security approach. The `.pbix` file is binary and is not stored in the repository, so the report is built from the steps below.

---

## Building the Report

1. **Connect to the data.** In Power BI Desktop, choose **Get Data > Snowflake** and connect to `FIN_WAREHOUSE` using the `TRANSFORM_WH` warehouse. Import these tables from the `MARTS` schema:

   - `dim_entity`, `dim_vendor`, `dim_date`
   - `fct_invoices`, `fct_claims`
   - `rpt_three_way_match_exceptions`, `rpt_monthly_claims_by_entity`
   - `dq_orphan_claims`

   To work without a Snowflake account, connect to `dbt/target/warehouse.duckdb` through the DuckDB ODBC driver, or export the marts to CSV.

2. **Build the model.** Create the relationships listed at the top of `measures.dax`, then add the measures from the same file.

3. **Add the report pages.**

   | Page | Contents |
   |---|---|
   | Claims overview | Paid amount by month, denial rate, breakdown by funding source |
   | Invoice exceptions | Exception rate, dollars by vendor category, drill-through to individual invoices |
   | Data quality | Orphan claims from `dq_orphan_claims` |

4. **Apply row-level security.** Create the role described at the bottom of `measures.dax`. It filters `dim_entity` by the signed-in user, which mirrors the entity-level row access policy applied in Snowflake.