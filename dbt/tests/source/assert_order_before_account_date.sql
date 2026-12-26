select
    o.order_id,
    o.customer_id,
    o.order_date,
    c.account_opened_date
from {{ source('wwi', 'orders') }} as o
inner join {{ source('wwi', 'customers') }} as c
    on o.customer_id = c.customer_id
where o.order_date < c.account_opened_date

