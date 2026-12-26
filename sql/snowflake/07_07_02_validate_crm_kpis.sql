-- Set execution context
USE ROLE SYSADMIN;
USE WAREHOUSE COMMERCIAL_WH;
USE DATABASE COMMERCIAL_ANALYTICS_DB;
USE SCHEMA DBT_DEV_MARTS;

-- Validate CRM sales KPIs
SELECT
    COUNT(DISTINCT account_id) AS crm_accounts,

    COUNT(*) AS total_opportunities,

    SUM(closed_won_flag) AS closed_won_opportunities,

    SUM(open_opportunity_flag) AS open_opportunities,

    COUNT_IF(
        stage = 'Closed Won'
        AND has_mapped_order_flag = 1
    ) AS mapped_closed_won_opportunities,

    SUM(sales_review_flag)
        AS unmapped_closed_won_opportunities,

    ROUND(
        100.0 * COUNT_IF(
            stage = 'Closed Won'
            AND has_mapped_order_flag = 1
        ) / NULLIF(SUM(closed_won_flag), 0),
        2
    ) AS closed_won_mapping_rate_pct,

    SUM(opportunity_amount)
        AS total_opportunity_amount,

    SUM(
        CASE
            WHEN stage = 'Closed Won'
                THEN opportunity_amount
            ELSE 0
        END
    ) AS closed_won_amount

FROM FCT_OPPORTUNITY_BILLING;

-- Validate billing KPIs for CRM-linked orders
SELECT
    SUM(mapped_order_count) AS mapped_orders,

    SUM(invoiced_order_count) AS invoiced_orders,

    SUM(uninvoiced_order_count) AS uninvoiced_orders,

    SUM(mapped_invoice_count) AS mapped_invoices,

    ROUND(
        100.0 * SUM(invoiced_order_count)
        / NULLIF(SUM(mapped_order_count), 0),
        2
    ) AS mapped_invoiced_order_rate_pct,

    SUM(mapped_order_value_excl_tax)
        AS mapped_order_value,

    SUM(mapped_invoice_value_excl_tax)
        AS mapped_invoice_value,

    SUM(mapped_order_invoice_value_difference)
        AS order_invoice_value_difference,

    SUM(billing_review_flag)
        AS opportunities_requiring_billing_review

FROM FCT_OPPORTUNITY_BILLING;