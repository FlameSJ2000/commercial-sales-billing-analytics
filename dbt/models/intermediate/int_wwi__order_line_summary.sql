select
    order_id,
    count(*) as order_line_count,
    sum(quantity) as ordered_quantity,
    sum(picked_quantity) as picked_quantity,
    sum(quantity - picked_quantity) as unpicked_quantity,
    sum(quantity * unit_price) as order_value_excl_tax
from {{ ref('stg_wwi__order_lines') }}
group by order_id