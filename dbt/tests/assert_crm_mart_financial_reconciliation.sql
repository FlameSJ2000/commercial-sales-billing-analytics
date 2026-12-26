-- Reconcile opportunity-level metrics
-- against the mapped order-level mart

WITH expected AS (
    SELECT
        opportunity_id,
        COUNT(*) AS order_count,
        SUM(invoiced_order_flag) AS invoiced_count,
        SUM(uninvoiced_order_flag) AS uninvoiced_count,
        SUM(invoice_count) AS invoice_count,
        SUM(order_value_excl_tax) AS order_value,
        SUM(invoice_value_excl_tax) AS invoice_value

    FROM {{ ref('fct_crm_order_billing') }}

    GROUP BY opportunity_id
)

SELECT
    f.opportunity_id

FROM {{ ref('fct_opportunity_billing') }} AS f

FULL OUTER JOIN expected AS e
    ON f.opportunity_id = e.opportunity_id

WHERE f.opportunity_id IS NULL
   OR f.mapped_order_count
       IS DISTINCT FROM COALESCE(e.order_count, 0)
   OR f.invoiced_order_count
       IS DISTINCT FROM COALESCE(e.invoiced_count, 0)
   OR f.uninvoiced_order_count
       IS DISTINCT FROM COALESCE(e.uninvoiced_count, 0)
   OR f.mapped_invoice_count
       IS DISTINCT FROM COALESCE(e.invoice_count, 0)
   OR f.mapped_order_value_excl_tax
       IS DISTINCT FROM COALESCE(e.order_value, 0)
   OR f.mapped_invoice_value_excl_tax
       IS DISTINCT FROM COALESCE(e.invoice_value, 0)