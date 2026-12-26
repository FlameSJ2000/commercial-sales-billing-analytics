-- Ensure all source opportunities are preserved
-- without altering their original attributes

SELECT
    s.opportunity_id AS source_opportunity_id,
    f.opportunity_id AS mart_opportunity_id

FROM {{ ref('stg_salesforce__opportunities') }} AS s

FULL OUTER JOIN {{ ref('fct_opportunity_billing') }} AS f
    ON s.opportunity_id = f.opportunity_id

WHERE s.opportunity_id IS NULL
   OR f.opportunity_id IS NULL
   OR s.account_id IS DISTINCT FROM f.account_id
   OR s.opportunity_name IS DISTINCT FROM f.opportunity_name
   OR s.stage IS DISTINCT FROM f.stage
   OR s.opportunity_amount IS DISTINCT FROM f.opportunity_amount
   OR s.close_date IS DISTINCT FROM f.close_date