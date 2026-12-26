select
    i.invoice_id
from {{ source('wwi', 'invoices') }} as i
where not exists (
    select 1
    from {{ source('wwi', 'invoice_lines') }} as il
    where il.invoice_id = i.invoice_id
)