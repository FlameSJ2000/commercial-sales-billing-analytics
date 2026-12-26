-- Standardize Account-to-Customer mapping

SELECT
    CAST(account_id AS VARCHAR(18)) AS account_id,
    CAST(customer_id AS NUMBER(10, 0)) AS customer_id
FROM {{ source('crm_mapping', 'account_customer_map') }}