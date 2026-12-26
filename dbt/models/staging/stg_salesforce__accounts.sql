-- Standardize Salesforce account records

SELECT
    CAST(account_id AS VARCHAR(18)) AS account_id,
    TRIM(account_name) AS account_name,
    description
FROM {{ source('salesforce', 'accounts') }}