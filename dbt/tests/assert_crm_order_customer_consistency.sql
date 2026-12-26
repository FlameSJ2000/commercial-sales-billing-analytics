-- Ensure mapped orders belong to the correct customer
-- and mapped opportunities are closed won

SELECT
    opportunity_id,
    order_id,
    mapped_customer_id,
    customer_id,
    stage

FROM {{ ref('int_crm__opportunity_order_detail') }}

WHERE mapped_customer_id IS DISTINCT FROM customer_id
   OR stage IS DISTINCT FROM 'Closed Won'