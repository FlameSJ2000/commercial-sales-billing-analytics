select
    order_id,
    order_date,
    expected_delivery_date
from {{ source('wwi', 'orders') }}
where expected_delivery_date < order_date