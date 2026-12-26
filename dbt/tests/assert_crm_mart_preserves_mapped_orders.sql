-- Ensure mapped order records and financial values
-- are preserved in the CRM order mart

SELECT
    d.order_id AS expected_order_id,
    f.order_id AS actual_order_id

FROM {{ ref('int_crm__opportunity_order_detail') }} AS d

FULL OUTER JOIN {{ ref('fct_crm_order_billing') }} AS f
    ON d.order_id = f.order_id

WHERE d.order_id IS NULL
   OR f.order_id IS NULL
   OR d.opportunity_id IS DISTINCT FROM f.opportunity_id
   OR d.customer_id IS DISTINCT FROM f.customer_id
   OR d.invoice_count IS DISTINCT FROM f.invoice_count
   OR d.order_value_excl_tax
       IS DISTINCT FROM f.order_value_excl_tax
   OR d.invoice_value_excl_tax
       IS DISTINCT FROM f.invoice_value_excl_tax
   OR d.billing_status IS DISTINCT FROM f.billing_status