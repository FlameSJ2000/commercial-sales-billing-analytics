-- Recalculate mapped billing metrics from order grain
-- and reconcile them with opportunity grain

WITH expected AS (
    SELECT
        opportunity_id,
        COUNT(*) AS order_count,
        SUM(invoiced_order_flag) AS invoiced_count,
        SUM(uninvoiced_order_flag) AS uninvoiced_count,
        SUM(invoice_count) AS invoice_count,
        SUM(order_value_excl_tax) AS order_value,
        SUM(invoice_value_excl_tax) AS invoice_value
    FROM {{ ref('int_crm__opportunity_order_detail') }}
    GROUP BY opportunity_id
)

SELECT
    e.opportunity_id AS expected_opportunity_id,
    s.opportunity_id AS actual_opportunity_id

FROM expected AS e

FULL OUTER JOIN
    {{ ref('int_crm__opportunity_order_summary') }} AS s
    ON e.opportunity_id = s.opportunity_id

WHERE e.opportunity_id IS NULL
   OR s.opportunity_id IS NULL
   OR e.order_count IS DISTINCT FROM s.mapped_order_count
   OR e.invoiced_count IS DISTINCT FROM s.invoiced_order_count
   OR e.uninvoiced_count IS DISTINCT FROM s.uninvoiced_order_count
   OR e.invoice_count IS DISTINCT FROM s.mapped_invoice_count
   OR e.order_value IS DISTINCT FROM s.mapped_order_value_excl_tax
   OR e.invoice_value IS DISTINCT FROM s.mapped_invoice_value_excl_tax
   OR s.mapped_order_count <>
       s.invoiced_order_count + s.uninvoiced_order_count