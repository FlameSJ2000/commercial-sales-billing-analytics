USE ROLE SYSADMIN;
USE WAREHOUSE COMMERCIAL_WH;
USE DATABASE COMMERCIAL_ANALYTICS_DB;
USE SCHEMA DBT_DEV_MARTS;

SELECT
    MIN(CALENDAR_DATE) AS start_date,
    MAX(CALENDAR_DATE) AS end_date,
    COUNT(*) AS total_dates,
    COUNT(DISTINCT CALENDAR_DATE) AS distinct_dates,

    DATEDIFF(
        DAY,
        MIN(CALENDAR_DATE),
        MAX(CALENDAR_DATE)
    ) + 1 AS expected_dates,

    CASE
        WHEN COUNT(*) = COUNT(DISTINCT CALENDAR_DATE)
            AND COUNT(*) = DATEDIFF(
                DAY,
                MIN(CALENDAR_DATE),
                MAX(CALENDAR_DATE)
            ) + 1
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status

FROM DIM_DATE;


WITH date_roles AS (

    SELECT
        'FCT_ORDER_BILLING' AS table_name,
        date_role,
        date_value
    FROM FCT_ORDER_BILLING
    UNPIVOT INCLUDE NULLS (
        date_value FOR date_role IN (
            ORDER_DATE,
            EXPECTED_DELIVERY_DATE,
            FIRST_INVOICE_DATE,
            LAST_INVOICE_DATE
        )
    )

    UNION ALL

    SELECT
        'FCT_INVOICES',
        date_role,
        date_value
    FROM FCT_INVOICES
    UNPIVOT INCLUDE NULLS (
        date_value FOR date_role IN (
            INVOICE_DATE
        )
    )

    UNION ALL

    SELECT
        'FCT_OPPORTUNITY_BILLING',
        date_role,
        date_value
    FROM FCT_OPPORTUNITY_BILLING
    UNPIVOT INCLUDE NULLS (
        date_value FOR date_role IN (
            CLOSE_DATE,
            FIRST_MAPPED_ORDER_DATE,
            LAST_MAPPED_ORDER_DATE,
            FIRST_INVOICE_DATE,
            LAST_INVOICE_DATE
        )
    )

    UNION ALL

    SELECT
        'FCT_CRM_ORDER_BILLING',
        date_role,
        date_value
    FROM FCT_CRM_ORDER_BILLING
    UNPIVOT INCLUDE NULLS (
        date_value FOR date_role IN (
            CLOSE_DATE,
            ORDER_DATE,
            EXPECTED_DELIVERY_DATE,
            FIRST_INVOICE_DATE,
            LAST_INVOICE_DATE
        )
    )

),

date_bounds AS (

    SELECT
        MIN(CALENDAR_DATE) AS min_date,
        MAX(CALENDAR_DATE) AS max_date
    FROM DIM_DATE

)

SELECT
    r.table_name,
    r.date_role,
    MIN(r.date_value) AS earliest_date,
    MAX(r.date_value) AS latest_date,
    COUNT(*) AS total_rows,
    COUNT(*) - COUNT(r.date_value) AS null_dates,

    COUNT(
        CASE
            WHEN r.date_value < b.min_date
                OR r.date_value > b.max_date
            THEN 1
        END
    ) AS outside_date_dimension

FROM date_roles r
CROSS JOIN date_bounds b

GROUP BY
    r.table_name,
    r.date_role

ORDER BY
    r.table_name,
    r.date_role;

SELECT
    'Company-wide WWI' AS analysis_scope,
    BILLING_STATUS,
    COUNT(*) AS order_count,
    SUM(INVOICED_ORDER_FLAG) AS invoiced_orders,
    SUM(UNINVOICED_ORDER_FLAG) AS uninvoiced_orders

FROM FCT_ORDER_BILLING

GROUP BY BILLING_STATUS

UNION ALL

SELECT
    'Salesforce CRM Sample',
    BILLING_STATUS,
    COUNT(*),
    SUM(INVOICED_ORDER_FLAG),
    SUM(UNINVOICED_ORDER_FLAG)

FROM FCT_CRM_ORDER_BILLING

GROUP BY BILLING_STATUS

ORDER BY
    analysis_scope,
    BILLING_STATUS;

    SELECT
    OPPORTUNITY_NAME,
    STAGE,
    OPPORTUNITY_MAPPING_STATUS,
    CRM_BILLING_STATUS,
    CLOSED_WON_FLAG,
    OPEN_OPPORTUNITY_FLAG,
    HAS_MAPPED_ORDER_FLAG,
    MAPPED_ORDER_COUNT,
    INVOICED_ORDER_COUNT,
    UNINVOICED_ORDER_COUNT,
    SALES_REVIEW_FLAG,
    BILLING_REVIEW_FLAG

FROM FCT_OPPORTUNITY_BILLING

ORDER BY OPPORTUNITY_NAME;