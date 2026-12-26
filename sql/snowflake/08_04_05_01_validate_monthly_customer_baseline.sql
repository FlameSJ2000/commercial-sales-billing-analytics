USE ROLE SYSADMIN;
USE WAREHOUSE COMMERCIAL_WH;
USE DATABASE COMMERCIAL_ANALYTICS_DB;
USE SCHEMA DBT_DEV_MARTS;

WITH calendar_months AS (

    SELECT DISTINCT
        CALENDAR_YEAR,
        MONTH_NUMBER,
        YEAR_MONTH,
        YEAR_MONTH_KEY

    FROM DIM_DATE

    WHERE CALENDAR_YEAR IN (2015, 2016)

),

monthly_orders AS (

    SELECT
        d.YEAR_MONTH_KEY,
        COUNT(*) AS total_orders,
        COUNT(DISTINCT f.CUSTOMER_ID) AS ordering_customers,
        SUM(f.ORDER_VALUE_EXCL_TAX) AS order_value

    FROM FCT_ORDER_BILLING f

    JOIN DIM_DATE d
        ON f.ORDER_DATE_KEY = d.DATE_KEY

    WHERE d.CALENDAR_YEAR IN (2015, 2016)

    GROUP BY d.YEAR_MONTH_KEY

),

monthly_invoices AS (

    SELECT
        d.YEAR_MONTH_KEY,
        SUM(f.INVOICE_VALUE_EXCL_TAX) AS invoice_value

    FROM FCT_INVOICES f

    JOIN DIM_DATE d
        ON f.INVOICE_DATE_KEY = d.DATE_KEY

    WHERE d.CALENDAR_YEAR IN (2015, 2016)

    GROUP BY d.YEAR_MONTH_KEY

),

monthly_summary AS (

    SELECT
        m.CALENDAR_YEAR,
        m.MONTH_NUMBER,
        m.YEAR_MONTH,
        m.YEAR_MONTH_KEY,

        COALESCE(o.total_orders, 0) AS total_orders,
        COALESCE(o.ordering_customers, 0) AS ordering_customers,
        COALESCE(o.order_value, 0) AS order_value,
        COALESCE(i.invoice_value, 0) AS invoice_value

    FROM calendar_months m

    LEFT JOIN monthly_orders o
        ON m.YEAR_MONTH_KEY = o.YEAR_MONTH_KEY

    LEFT JOIN monthly_invoices i
        ON m.YEAR_MONTH_KEY = i.YEAR_MONTH_KEY

),

ytd_summary AS (

    SELECT
        *,

        SUM(order_value) OVER (
            PARTITION BY CALENDAR_YEAR
            ORDER BY YEAR_MONTH_KEY
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS order_value_ytd,

        SUM(invoice_value) OVER (
            PARTITION BY CALENDAR_YEAR
            ORDER BY YEAR_MONTH_KEY
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS invoice_value_ytd

    FROM monthly_summary

)

SELECT
    YEAR_MONTH,
    total_orders,
    ordering_customers,
    order_value,
    invoice_value,
    order_value_ytd,
    invoice_value_ytd

FROM ytd_summary

WHERE
    (CALENDAR_YEAR = 2015 AND MONTH_NUMBER = 12)
    OR
    (CALENDAR_YEAR = 2016 AND MONTH_NUMBER <= 5)

ORDER BY YEAR_MONTH_KEY;