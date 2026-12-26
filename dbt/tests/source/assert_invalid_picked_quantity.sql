select
    order_line_id,
    quantity,
    picked_quantity
from {{ source('wwi', 'order_lines') }}
where picked_quantity < 0
   or picked_quantity > quantity
   or picked_quantity is null