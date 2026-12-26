-- Final CRM opportunity billing fact
-- Grain: One row per Salesforce opportunity

WITH opportunity_metrics AS (

    SELECT
        o.opportunity_id,
        o.opportunity_name,
        o.account_id,
        o.account_name,
        am.customer_id,
        o.stage,
        o.close_date,
        o.opportunity_amount,

        COALESCE(s.mapped_order_count, 0)
            AS mapped_order_count,

        COALESCE(s.invoiced_order_count, 0)
            AS invoiced_order_count,

        COALESCE(s.uninvoiced_order_count, 0)
            AS uninvoiced_order_count,

        COALESCE(s.mapped_invoice_count, 0)
            AS mapped_invoice_count,

        COALESCE(s.mapped_order_value_excl_tax, 0)
            AS mapped_order_value_excl_tax,

        COALESCE(s.mapped_invoice_value_excl_tax, 0)
            AS mapped_invoice_value_excl_tax,

        COALESCE(s.mapped_tax_amount, 0)
            AS mapped_tax_amount,

        COALESCE(s.mapped_invoice_value_incl_tax, 0)
            AS mapped_invoice_value_incl_tax,

        s.first_mapped_order_date,
        s.last_mapped_order_date,
        s.first_invoice_date,
        s.last_invoice_date

    FROM {{ ref('stg_salesforce__opportunities') }} AS o

    LEFT JOIN {{ ref('stg_crm__account_customer_map') }} AS am
        ON o.account_id = am.account_id

    LEFT JOIN {{ ref('int_crm__opportunity_order_summary') }} AS s
        ON o.opportunity_id = s.opportunity_id

)

SELECT
    opportunity_id,
    opportunity_name,
    account_id,
    account_name,
    customer_id,
    stage,
    close_date,
    opportunity_amount,

    mapped_order_count,
    invoiced_order_count,
    uninvoiced_order_count,
    mapped_invoice_count,

    mapped_order_value_excl_tax,
    mapped_invoice_value_excl_tax,
    mapped_tax_amount,
    mapped_invoice_value_incl_tax,

    first_mapped_order_date,
    last_mapped_order_date,
    first_invoice_date,
    last_invoice_date,

    mapped_order_value_excl_tax
        - mapped_invoice_value_excl_tax
        AS mapped_order_invoice_value_difference,

    CASE
        WHEN stage = 'Closed Won' THEN 1
        ELSE 0
    END AS closed_won_flag,

    CASE
        WHEN stage NOT IN ('Closed Won', 'Closed Lost') THEN 1
        ELSE 0
    END AS open_opportunity_flag,

    CASE
        WHEN mapped_order_count > 0 THEN 1
        ELSE 0
    END AS has_mapped_order_flag,

    CASE
        WHEN stage = 'Closed Won'
            AND mapped_order_count = 0 THEN 1
        ELSE 0
    END AS sales_review_flag,

    CASE
        WHEN uninvoiced_order_count > 0 THEN 1
        ELSE 0
    END AS billing_review_flag,

    CASE
        WHEN stage = 'Closed Won'
            AND mapped_order_count = 0
            THEN 'Closed Won without a mapped WWI order'

        WHEN stage = 'Closed Won'
            AND mapped_order_count > 0
            THEN 'Closed Won with a mapped WWI order'

        WHEN stage = 'Closed Lost'
            THEN 'Closed Lost'

        ELSE 'Open Opportunity'
    END AS opportunity_mapping_status,

    CASE
        WHEN mapped_order_count = 0
            THEN 'NO_MAPPED_ORDERS'

        WHEN invoiced_order_count = mapped_order_count
            THEN 'ALL_ORDERS_INVOICED'

        WHEN uninvoiced_order_count = mapped_order_count
            THEN 'ALL_ORDERS_UNINVOICED'

        ELSE 'MIXED_BILLING_STATUS'
    END AS crm_billing_status

FROM opportunity_metrics