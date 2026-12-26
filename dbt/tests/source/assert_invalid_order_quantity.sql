select
    order_line_id,
    quantity
from {{ source('wwi', 'order_lines') }}
where quantity <= 0
   or quantity is null