-- Set execution context
USE ROLE SYSADMIN;
USE WAREHOUSE COMMERCIAL_WH;
USE DATABASE COMMERCIAL_ANALYTICS_DB;
USE SCHEMA DBT_DEV_MARTS;

-- Validate company-wide WWI baseline
WITH customer_control AS (

    SELECT
        COUNT(*) AS total_customers
    FROM DIM_CUSTOMER

),

invoice_control AS (

    SELECT
        COUNT(*) AS total_invoices
    FROM FCT_INVOICES

),

order_control AS (

    SELECT
        COUNT(*) AS total_orders,

        SUM(invoiced_order_flag)
            AS invoiced_orders,

        SUM(uninvoiced_order_flag)
            AS uninvoiced_orders,

        ROUND(
            100.0 * SUM(invoiced_order_flag)
            / NULLIF(COUNT(*), 0),
            2
        ) AS invoiced_order_rate_pct,

        SUM(order_value_excl_tax)
            AS total_order_value_excl_tax,

        SUM(invoice_value_excl_tax)
            AS total_invoice_value_excl_tax

    FROM FCT_ORDER_BILLING

)

SELECT
    c.total_customers,
    o.total_orders,
    i.total_invoices,
    o.invoiced_orders,
    o.uninvoiced_orders,
    o.invoiced_order_rate_pct,
    o.total_order_value_excl_tax,
    o.total_invoice_value_excl_tax

FROM customer_control AS c
CROSS JOIN order_control AS o
CROSS JOIN invoice_control AS i;