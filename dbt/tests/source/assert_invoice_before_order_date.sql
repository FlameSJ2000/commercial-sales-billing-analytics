select
    i.invoice_id,
    i.order_id,
    i.invoice_date,
    o.order_date
from {{ source('wwi', 'invoices') }} as i
inner join {{ source('wwi', 'orders') }} as o
    on i.order_id = o.order_id
where i.invoice_date < o.order_date