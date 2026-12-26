select
    'ORDER_LINES' as source_table,
    order_line_id as record_id,
    unit_price
from {{ source('wwi', 'order_lines') }}
where unit_price < 0

union all

select
    'INVOICE_LINES' as source_table,
    il.invoice_line_id as record_id,
    il.unit_price
from {{ source('wwi', 'invoice_lines') }} as il
inner join {{ source('wwi', 'invoices') }} as i
    on il.invoice_id = i.invoice_id
where i.is_credit_note = false
    and il.unit_price < 0