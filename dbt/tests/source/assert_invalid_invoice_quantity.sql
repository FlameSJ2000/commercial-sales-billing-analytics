select
    il.invoice_line_id,
    il.invoice_id,
    il.quantity
from {{ source('wwi', 'invoice_lines') }} as il
inner join {{ source('wwi', 'invoices') }} as i
    on il.invoice_id = i.invoice_id
where i.is_credit_note = false
    and (il.quantity <= 0 or il.quantity is null)