-- Standardize Opportunity-to-Order mapping

SELECT
    CAST(opportunity_id AS VARCHAR(18)) AS opportunity_id,
    CAST(order_id AS NUMBER(10, 0)) AS order_id
FROM {{ source('crm_mapping', 'opportunity_order_map') }}