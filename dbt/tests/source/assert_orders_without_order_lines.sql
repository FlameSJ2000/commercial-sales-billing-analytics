select
    o.order_id
from {{ source('wwi', 'orders') }} as o
where not exists (
    select 1
    from {{ source('wwi', 'order_lines') }} as ol
    where ol.order_id = o.order_id
)