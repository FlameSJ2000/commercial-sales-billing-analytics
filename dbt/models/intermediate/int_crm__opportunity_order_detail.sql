-- Integrate CRM opportunities with mapped WWI orders
-- Grain: One row per mapped order

SELECT
    o.opportunity_id,
    o.opportunity_name,
    o.account_id,
    o.account_name,
    o.stage,
    o.close_date,

    am.customer_id AS mapped_customer_id,
    f.customer_id,

    f.order_id,
    f.order_date_key,
    f.order_date,
    f.expected_delivery_date,
    f.first_invoice_date,
    f.last_invoice_date,

    f.order_value_excl_tax,
    f.invoice_count,
    f.regular_invoice_count,
    f.credit_note_count,
    f.invoice_value_excl_tax,
    f.tax_amount,
    f.invoice_value_incl_tax,

    f.billing_status,
    f.invoiced_order_flag,
    f.uninvoiced_order_flag

FROM {{ ref('stg_crm__opportunity_order_map') }} AS m

INNER JOIN {{ ref('stg_salesforce__opportunities') }} AS o
    ON m.opportunity_id = o.opportunity_id

INNER JOIN {{ ref('stg_crm__account_customer_map') }} AS am
    ON o.account_id = am.account_id

INNER JOIN {{ ref('fct_order_billing') }} AS f
    ON m.order_id = f.order_id