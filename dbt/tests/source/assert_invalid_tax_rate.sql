select
    'ORDER_LINES' as source_table,
    order_line_id as record_id,
    tax_rate
from {{ source('wwi', 'order_lines') }}
where tax_rate < 0
   or tax_rate > 100
   or tax_rate is null

union all

select
    'INVOICE_LINES' as source_table,
    invoice_line_id as record_id,
    tax_rate
from {{ source('wwi', 'invoice_lines') }}
where tax_rate < 0
   or tax_rate > 100
   or tax_rate is null