-- Phase 5: Snowflake Setup and Data Loading
-- Step 5.11: Source-to-Snowflake row count reconciliation

USE ROLE SYSADMIN;
USE WAREHOUSE COMMERCIAL_WH;
USE DATABASE COMMERCIAL_ANALYTICS_DB;
USE SCHEMA RAW;


WITH expected_counts AS (

    -- Source baseline established in Phase 3 and Phase 4

    SELECT
        COLUMN1 AS table_name,
        COLUMN2 AS source_rows
    FROM VALUES
        ('CUSTOMERS', 663),
        ('ORDERS', 73595),
        ('ORDER_LINES', 231412),
        ('INVOICES', 70510),
        ('INVOICE_LINES', 228265)

),

actual_counts AS (

    -- Actual record counts from Snowflake raw tables

    SELECT 'CUSTOMERS' AS table_name,
           COUNT(*) AS target_rows
    FROM CUSTOMERS

    UNION ALL

    SELECT 'ORDERS', COUNT(*)
    FROM ORDERS

    UNION ALL

    SELECT 'ORDER_LINES', COUNT(*)
    FROM ORDER_LINES

    UNION ALL

    SELECT 'INVOICES', COUNT(*)
    FROM INVOICES

    UNION ALL

    SELECT 'INVOICE_LINES', COUNT(*)
    FROM INVOICE_LINES

),

reconciliation AS (

    SELECT
        e.table_name,
        e.source_rows,
        a.target_rows
    FROM expected_counts e
    LEFT JOIN actual_counts a
        ON e.table_name = a.table_name

),

reconciliation_with_total AS (

    SELECT
        table_name,
        source_rows,
        target_rows
    FROM reconciliation

    UNION ALL

    SELECT
        'TOTAL',
        SUM(source_rows),
        SUM(target_rows)
    FROM reconciliation

)

SELECT
    table_name,
    source_rows,
    target_rows,
    target_rows - source_rows AS row_difference,
    ROUND(
        target_rows * 100.0 / NULLIF(source_rows, 0),
        2
    ) AS reconciliation_rate,
    CASE
        WHEN source_rows = target_rows THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM reconciliation_with_total
ORDER BY table_name;