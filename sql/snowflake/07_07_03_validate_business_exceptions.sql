-- Set execution context
USE ROLE SYSADMIN;
USE WAREHOUSE COMMERCIAL_WH;
USE DATABASE COMMERCIAL_ANALYTICS_DB;
USE SCHEMA DBT_DEV_MARTS;

-- Identify CRM opportunities that require review
SELECT
    opportunity_name,
    account_name,
    stage,
    opportunity_amount,
    mapped_order_count,
    uninvoiced_order_count,
    mapped_order_invoice_value_difference,
    opportunity_mapping_status,
    crm_billing_status,

    CASE
        WHEN sales_review_flag = 1
            AND billing_review_flag = 1
            THEN 'Sales and Billing'
        WHEN sales_review_flag = 1
            THEN 'Sales'
        WHEN billing_review_flag = 1
            THEN 'Billing'
    END AS review_team

FROM FCT_OPPORTUNITY_BILLING

WHERE sales_review_flag = 1
   OR billing_review_flag = 1

ORDER BY opportunity_name;

-- Identify mapped WWI orders without invoices
SELECT
    opportunity_name,
    account_name,
    order_id,
    order_date,
    order_value_excl_tax,
    invoice_value_excl_tax,
    billing_status

FROM FCT_CRM_ORDER_BILLING

WHERE uninvoiced_order_flag = 1

ORDER BY opportunity_name, order_id;