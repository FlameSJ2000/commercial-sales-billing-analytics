select
    order_line_id,
    order_id,
    stock_item_id,
    description,
    quantity,
    unit_price,
    tax_rate,
    picked_quantity
from {{ source('wwi', 'order_lines') }}