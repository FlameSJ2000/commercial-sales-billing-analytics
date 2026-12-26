-- Standardize Salesforce opportunity records

SELECT
    CAST(opportunity_id AS VARCHAR(18)) AS opportunity_id,
    TRIM(opportunity_name) AS opportunity_name,
    CAST(account_id AS VARCHAR(18)) AS account_id,
    TRIM(account_name) AS account_name,
    TRIM(stage) AS stage,
    TO_DECIMAL(amount, 18, 2) AS opportunity_amount,
    TO_DATE(close_date, 'MM/DD/YYYY') AS close_date,
    description
FROM {{ source('salesforce', 'opportunities') }}