-- Production-style ingestion into RAW using an internal stage + COPY INTO.
-- (The local/CI path uses `dbt seed` for the same tables.)
USE DATABASE FIN_WAREHOUSE; USE SCHEMA RAW;
CREATE FILE FORMAT IF NOT EXISTS csv_ff TYPE = CSV SKIP_HEADER = 1 FIELD_OPTIONALLY_ENCLOSED_BY = '"';
CREATE STAGE IF NOT EXISTS raw_stage FILE_FORMAT = csv_ff;
-- From SnowSQL:  PUT file://dbt/seeds/*.csv @raw_stage AUTO_COMPRESS=TRUE;

CREATE TABLE IF NOT EXISTS raw_invoices (invoice_id STRING, po_id STRING, entity_id STRING, vendor_id STRING,
    invoice_date DATE, invoice_amount NUMBER(18,2), updated_at TIMESTAMP_NTZ);
COPY INTO raw_invoices FROM @raw_stage/raw_invoices.csv.gz ON_ERROR = 'ABORT_STATEMENT';
-- Repeat per table (column order matches the CSV headers in dbt/seeds).
