USE ROLE SYSADMIN;
USE WAREHOUSE COMMERCIAL_WH;
USE DATABASE COMMERCIAL_ANALYTICS_DB;
USE SCHEMA DBT_DEV_MARTS;

WITH relationship_validation AS (

    -- Customer relationships

    SELECT
        'ORDER_TO_CUSTOMER' AS relationship_name,
        COUNT(*) AS total_rows,
        COUNT(*) - COUNT(f.CUSTOMER_ID) AS null_keys,
        COUNT(f.CUSTOMER_ID) - COUNT(d.CUSTOMER_ID) AS orphan_keys
    FROM FCT_ORDER_BILLING f
    LEFT JOIN DIM_CUSTOMER d
        ON f.CUSTOMER_ID = d.CUSTOMER_ID

    UNION ALL

    SELECT
        'INVOICE_TO_CUSTOMER',
        COUNT(*),
        COUNT(*) - COUNT(f.CUSTOMER_ID),
        COUNT(f.CUSTOMER_ID) - COUNT(d.CUSTOMER_ID)
    FROM FCT_INVOICES f
    LEFT JOIN DIM_CUSTOMER d
        ON f.CUSTOMER_ID = d.CUSTOMER_ID

    UNION ALL

    SELECT
        'OPPORTUNITY_TO_CUSTOMER',
        COUNT(*),
        COUNT(*) - COUNT(f.CUSTOMER_ID),
        COUNT(f.CUSTOMER_ID) - COUNT(d.CUSTOMER_ID)
    FROM FCT_OPPORTUNITY_BILLING f
    LEFT JOIN DIM_CUSTOMER d
        ON f.CUSTOMER_ID = d.CUSTOMER_ID

    UNION ALL

    SELECT
        'CRM_ORDER_TO_CUSTOMER',
        COUNT(*),
        COUNT(*) - COUNT(f.CUSTOMER_ID),
        COUNT(f.CUSTOMER_ID) - COUNT(d.CUSTOMER_ID)
    FROM FCT_CRM_ORDER_BILLING f
    LEFT JOIN DIM_CUSTOMER d
        ON f.CUSTOMER_ID = d.CUSTOMER_ID

    -- Date relationships

    UNION ALL

    SELECT
        'ORDER_TO_ORDER_DATE',
        COUNT(*),
        COUNT(*) - COUNT(f.ORDER_DATE_KEY),
        COUNT(f.ORDER_DATE_KEY) - COUNT(d.DATE_KEY)
    FROM FCT_ORDER_BILLING f
    LEFT JOIN DIM_DATE d
        ON f.ORDER_DATE_KEY = d.DATE_KEY

    UNION ALL

    SELECT
        'INVOICE_TO_INVOICE_DATE',
        COUNT(*),
        COUNT(*) - COUNT(f.INVOICE_DATE_KEY),
        COUNT(f.INVOICE_DATE_KEY) - COUNT(d.DATE_KEY)
    FROM FCT_INVOICES f
    LEFT JOIN DIM_DATE d
        ON f.INVOICE_DATE_KEY = d.DATE_KEY

    UNION ALL

    SELECT
        'OPPORTUNITY_TO_CLOSE_DATE',
        COUNT(*),
        COUNT(*) - COUNT(f.CLOSE_DATE),
        COUNT(f.CLOSE_DATE) - COUNT(d.CALENDAR_DATE)
    FROM FCT_OPPORTUNITY_BILLING f
    LEFT JOIN DIM_DATE d
        ON f.CLOSE_DATE = d.CALENDAR_DATE

    UNION ALL

    SELECT
        'CRM_ORDER_TO_ORDER_DATE',
        COUNT(*),
        COUNT(*) - COUNT(f.ORDER_DATE_KEY),
        COUNT(f.ORDER_DATE_KEY) - COUNT(d.DATE_KEY)
    FROM FCT_CRM_ORDER_BILLING f
    LEFT JOIN DIM_DATE d
        ON f.ORDER_DATE_KEY = d.DATE_KEY

    -- Alternate relationship roles

    UNION ALL

    SELECT
        'ORDER_TO_EXPECTED_DELIVERY_DATE',
        COUNT(*),
        COUNT(*) - COUNT(f.EXPECTED_DELIVERY_DATE_KEY),
        COUNT(f.EXPECTED_DELIVERY_DATE_KEY) - COUNT(d.DATE_KEY)
    FROM FCT_ORDER_BILLING f
    LEFT JOIN DIM_DATE d
        ON f.EXPECTED_DELIVERY_DATE_KEY = d.DATE_KEY

    UNION ALL

    SELECT
        'INVOICE_TO_BILL_TO_CUSTOMER',
        COUNT(*),
        COUNT(*) - COUNT(f.BILL_TO_CUSTOMER_ID),
        COUNT(f.BILL_TO_CUSTOMER_ID) - COUNT(d.CUSTOMER_ID)
    FROM FCT_INVOICES f
    LEFT JOIN DIM_CUSTOMER d
        ON f.BILL_TO_CUSTOMER_ID = d.CUSTOMER_ID

    -- Cross-system and transactional integrity

    UNION ALL

    SELECT
        'CRM_ORDER_TO_OPPORTUNITY',
        COUNT(*),
        COUNT(*) - COUNT(f.OPPORTUNITY_ID),
        COUNT(f.OPPORTUNITY_ID) - COUNT(o.OPPORTUNITY_ID)
    FROM FCT_CRM_ORDER_BILLING f
    LEFT JOIN FCT_OPPORTUNITY_BILLING o
        ON f.OPPORTUNITY_ID = o.OPPORTUNITY_ID

    UNION ALL

    SELECT
        'CRM_ORDER_TO_WWI_ORDER',
        COUNT(*),
        COUNT(*) - COUNT(f.ORDER_ID),
        COUNT(f.ORDER_ID) - COUNT(o.ORDER_ID)
    FROM FCT_CRM_ORDER_BILLING f
    LEFT JOIN FCT_ORDER_BILLING o
        ON f.ORDER_ID = o.ORDER_ID

    UNION ALL

    SELECT
        'INVOICE_TO_ORDER',
        COUNT(*),
        COUNT(*) - COUNT(f.ORDER_ID),
        COUNT(f.ORDER_ID) - COUNT(o.ORDER_ID)
    FROM FCT_INVOICES f
    LEFT JOIN FCT_ORDER_BILLING o
        ON f.ORDER_ID = o.ORDER_ID

)

SELECT
    relationship_name,
    total_rows,
    total_rows - null_keys - orphan_keys AS matched_rows,
    null_keys,
    orphan_keys,

    CASE
        WHEN null_keys = 0
            AND orphan_keys = 0
        THEN 'PASS'
        ELSE 'REVIEW'
    END AS validation_status

FROM relationship_validation
ORDER BY relationship_name;