-- Final CRM-linked order billing fact
-- Grain: One row per mapped WWI order

SELECT
    order_id,
    customer_id,

    opportunity_id,
    opportunity_name,
    account_id,
    account_name,
    stage,
    close_date,

    order_date_key,
    order_date,
    expected_delivery_date,
    first_invoice_date,
    last_invoice_date,

    order_value_excl_tax,
    invoice_count,
    regular_invoice_count,
    credit_note_count,
    invoice_value_excl_tax,
    tax_amount,
    invoice_value_incl_tax,

    billing_status,
    invoiced_order_flag,
    uninvoiced_order_flag,

    order_value_excl_tax
        - invoice_value_excl_tax
        AS order_invoice_value_difference

FROM {{ ref('int_crm__opportunity_order_detail') }}