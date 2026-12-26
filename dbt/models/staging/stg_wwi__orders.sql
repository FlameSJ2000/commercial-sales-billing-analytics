select
    order_id,
    customer_id,
    order_date,
    expected_delivery_date,
    backorder_order_id
from {{ source('wwi', 'orders') }}