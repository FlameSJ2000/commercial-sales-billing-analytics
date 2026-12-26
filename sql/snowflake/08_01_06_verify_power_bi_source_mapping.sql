USE ROLE SYSADMIN;
USE WAREHOUSE COMMERCIAL_WH;
USE DATABASE COMMERCIAL_ANALYTICS_DB;
USE SCHEMA DBT_DEV_MARTS;

WITH crm_order_summary AS (

    SELECT
        OPPORTUNITY_ID,
        COUNT(*) AS mapped_orders,
        SUM(INVOICED_ORDER_FLAG) AS invoiced_orders,
        SUM(UNINVOICED_ORDER_FLAG) AS uninvoiced_orders,
        SUM(INVOICE_COUNT) AS mapped_invoices,
        SUM(ORDER_VALUE_EXCL_TAX) AS order_value,
        SUM(INVOICE_VALUE_EXCL_TAX) AS invoice_value

    FROM FCT_CRM_ORDER_BILLING

    GROUP BY OPPORTUNITY_ID

)

SELECT
    o.OPPORTUNITY_NAME,

    o.MAPPED_ORDER_COUNT AS expected_mapped_orders,
    COALESCE(s.mapped_orders, 0) AS actual_mapped_orders,

    o.MAPPED_ORDER_VALUE_EXCL_TAX AS expected_order_value,
    COALESCE(s.order_value, 0) AS actual_order_value,

    o.MAPPED_INVOICE_VALUE_EXCL_TAX AS expected_invoice_value,
    COALESCE(s.invoice_value, 0) AS actual_invoice_value,

    CASE
        WHEN o.MAPPED_ORDER_COUNT
            = COALESCE(s.mapped_orders, 0)

            AND o.INVOICED_ORDER_COUNT
                = COALESCE(s.invoiced_orders, 0)

            AND o.UNINVOICED_ORDER_COUNT
                = COALESCE(s.uninvoiced_orders, 0)

            AND o.MAPPED_INVOICE_COUNT
                = COALESCE(s.mapped_invoices, 0)

            AND o.MAPPED_ORDER_VALUE_EXCL_TAX
                = COALESCE(s.order_value, 0)

            AND o.MAPPED_INVOICE_VALUE_EXCL_TAX
                = COALESCE(s.invoice_value, 0)

        THEN 'PASS'
        ELSE 'FAIL'

    END AS validation_status

FROM FCT_OPPORTUNITY_BILLING o

LEFT JOIN crm_order_summary s
    ON o.OPPORTUNITY_ID = s.OPPORTUNITY_ID

ORDER BY o.OPPORTUNITY_NAME;