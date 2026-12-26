-- Aggregate mapped order and billing metrics by opportunity
-- Grain: One row per mapped opportunity

SELECT
    opportunity_id,

    COUNT(*) AS mapped_order_count,

    SUM(invoiced_order_flag)
        AS invoiced_order_count,

    SUM(uninvoiced_order_flag)
        AS uninvoiced_order_count,

    SUM(invoice_count)
        AS mapped_invoice_count,

    SUM(order_value_excl_tax)
        AS mapped_order_value_excl_tax,

    SUM(invoice_value_excl_tax)
        AS mapped_invoice_value_excl_tax,

    SUM(tax_amount)
        AS mapped_tax_amount,

    SUM(invoice_value_incl_tax)
        AS mapped_invoice_value_incl_tax,

    MIN(order_date)
        AS first_mapped_order_date,

    MAX(order_date)
        AS last_mapped_order_date,

    MIN(first_invoice_date)
        AS first_invoice_date,

    MAX(last_invoice_date)
        AS last_invoice_date

FROM {{ ref('int_crm__opportunity_order_detail') }}

GROUP BY opportunity_id