-- Ensure no mapped orders are lost or assigned
-- to a different opportunity during integration

SELECT
    m.order_id AS expected_order_id,
    d.order_id AS actual_order_id,
    m.opportunity_id AS expected_opportunity_id,
    d.opportunity_id AS actual_opportunity_id

FROM {{ ref('stg_crm__opportunity_order_map') }} AS m

FULL OUTER JOIN
    {{ ref('int_crm__opportunity_order_detail') }} AS d
    ON m.order_id = d.order_id

WHERE m.order_id IS NULL
   OR d.order_id IS NULL
   OR m.opportunity_id IS DISTINCT FROM d.opportunity_id