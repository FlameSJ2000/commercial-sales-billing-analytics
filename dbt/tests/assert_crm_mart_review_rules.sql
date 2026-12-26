-- Validate sales and billing review flags
-- and the historical date range

SELECT
    opportunity_id,
    stage,
    close_date,
    mapped_order_count,
    uninvoiced_order_count,
    sales_review_flag,
    billing_review_flag

FROM {{ ref('fct_opportunity_billing') }}

WHERE sales_review_flag IS DISTINCT FROM
    CASE
        WHEN stage = 'Closed Won'
            AND mapped_order_count = 0 THEN 1
        ELSE 0
    END

OR billing_review_flag IS DISTINCT FROM
    CASE
        WHEN uninvoiced_order_count > 0 THEN 1
        ELSE 0
    END

OR has_mapped_order_flag IS DISTINCT FROM
    CASE
        WHEN mapped_order_count > 0 THEN 1
        ELSE 0
    END

OR mapped_order_count <>
    invoiced_order_count + uninvoiced_order_count

OR close_date NOT BETWEEN
    '2013-01-01'::DATE AND '2016-12-31'::DATE

OR opportunity_amount < 0