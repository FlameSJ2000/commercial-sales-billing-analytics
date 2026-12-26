USE ROLE SYSADMIN;
USE WAREHOUSE COMMERCIAL_WH;
USE DATABASE COMMERCIAL_ANALYTICS_DB;
USE SCHEMA DBT_DEV_MARTS;

WITH grain_validation AS (

    SELECT
        'DIM_CUSTOMER' AS table_name,
        'CUSTOMER_ID' AS grain_key,
        663 AS expected_rows,
        COUNT(*) AS actual_rows,
        COUNT(CUSTOMER_ID) AS non_null_keys,
        COUNT(DISTINCT CUSTOMER_ID) AS distinct_keys
    FROM DIM_CUSTOMER

    UNION ALL

    SELECT
        'DIM_DATE',
        'DATE_KEY',
        1461,
        COUNT(*),
        COUNT(DATE_KEY),
        COUNT(DISTINCT DATE_KEY)
    FROM DIM_DATE

    UNION ALL

    SELECT
        'DIM_DATE',
        'CALENDAR_DATE',
        1461,
        COUNT(*),
        COUNT(CALENDAR_DATE),
        COUNT(DISTINCT CALENDAR_DATE)
    FROM DIM_DATE

    UNION ALL

    SELECT
        'FCT_ORDER_BILLING',
        'ORDER_ID',
        73595,
        COUNT(*),
        COUNT(ORDER_ID),
        COUNT(DISTINCT ORDER_ID)
    FROM FCT_ORDER_BILLING

    UNION ALL

    SELECT
        'FCT_INVOICES',
        'INVOICE_ID',
        70510,
        COUNT(*),
        COUNT(INVOICE_ID),
        COUNT(DISTINCT INVOICE_ID)
    FROM FCT_INVOICES

    UNION ALL

    SELECT
        'FCT_OPPORTUNITY_BILLING',
        'OPPORTUNITY_ID',
        5,
        COUNT(*),
        COUNT(OPPORTUNITY_ID),
        COUNT(DISTINCT OPPORTUNITY_ID)
    FROM FCT_OPPORTUNITY_BILLING

    UNION ALL

    SELECT
        'FCT_CRM_ORDER_BILLING',
        'ORDER_ID',
        4,
        COUNT(*),
        COUNT(ORDER_ID),
        COUNT(DISTINCT ORDER_ID)
    FROM FCT_CRM_ORDER_BILLING

)

SELECT
    table_name,
    grain_key,
    expected_rows,
    actual_rows,
    distinct_keys,
    actual_rows - non_null_keys AS null_keys,
    non_null_keys - distinct_keys AS duplicate_keys,

    CASE
        WHEN actual_rows = expected_rows
            AND actual_rows = non_null_keys
            AND non_null_keys = distinct_keys
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status

FROM grain_validation
ORDER BY table_name, grain_key;