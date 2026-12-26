-- Phase 5: Snowflake Setup and Data Loading
-- Step 5.12.1 (A): Primary key validation

USE ROLE SYSADMIN;
USE WAREHOUSE COMMERCIAL_WH;
USE DATABASE COMMERCIAL_ANALYTICS_DB;
USE SCHEMA RAW;


WITH pk_validation AS (

    SELECT
        'CUSTOMERS' AS table_name,
        COUNT(*) AS total_rows,
        COUNT(CUSTOMER_ID) AS non_null_keys,
        COUNT(DISTINCT CUSTOMER_ID) AS unique_keys
    FROM CUSTOMERS

    UNION ALL

    SELECT
        'ORDERS',
        COUNT(*),
        COUNT(ORDER_ID),
        COUNT(DISTINCT ORDER_ID)
    FROM ORDERS

    UNION ALL

    SELECT
        'ORDER_LINES',
        COUNT(*),
        COUNT(ORDER_LINE_ID),
        COUNT(DISTINCT ORDER_LINE_ID)
    FROM ORDER_LINES

    UNION ALL

    SELECT
        'INVOICES',
        COUNT(*),
        COUNT(INVOICE_ID),
        COUNT(DISTINCT INVOICE_ID)
    FROM INVOICES

    UNION ALL

    SELECT
        'INVOICE_LINES',
        COUNT(*),
        COUNT(INVOICE_LINE_ID),
        COUNT(DISTINCT INVOICE_LINE_ID)
    FROM INVOICE_LINES

)

SELECT
    table_name,
    total_rows,
    unique_keys,
    total_rows - non_null_keys AS null_keys,
    non_null_keys - unique_keys AS duplicate_keys,
    CASE
        WHEN total_rows = unique_keys THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM pk_validation
ORDER BY table_name;


-- Step 5.12.1 (B): Nullable column validation

WITH null_validation AS (

    SELECT
        'ORDERS' AS table_name,
        'BACKORDER_ORDER_ID' AS column_name,
        66057 AS expected_nulls,
        COUNT(*) - COUNT(BACKORDER_ORDER_ID) AS actual_nulls
    FROM ORDERS

    UNION ALL

    SELECT
        'ORDER_LINES',
        'UNIT_PRICE',
        0,
        COUNT(*) - COUNT(UNIT_PRICE)
    FROM ORDER_LINES

    UNION ALL

    SELECT
        'INVOICES',
        'ORDER_ID',
        0,
        COUNT(*) - COUNT(ORDER_ID)
    FROM INVOICES

    UNION ALL

    SELECT
        'INVOICE_LINES',
        'UNIT_PRICE',
        0,
        COUNT(*) - COUNT(UNIT_PRICE)
    FROM INVOICE_LINES

)

SELECT
    table_name,
    column_name,
    expected_nulls,
    actual_nulls,
    actual_nulls - expected_nulls AS difference,
    CASE
        WHEN expected_nulls = actual_nulls THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM null_validation
ORDER BY table_name;