select
    i.invoice_id,
    i.order_id,
    i.customer_id as invoice_customer_id,
    o.customer_id as order_customer_id
from {{ source('wwi', 'invoices') }} as i
inner join {{ source('wwi', 'orders') }} as o
    on i.order_id = o.order_id
where i.customer_id is distinct from o.customer_id