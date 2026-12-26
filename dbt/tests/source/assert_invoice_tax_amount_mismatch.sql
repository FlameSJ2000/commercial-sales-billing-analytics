select
    invoice_line_id,
    quantity,
    unit_price,
    tax_rate,
    tax_amount,
    round(quantity * unit_price * tax_rate / 100, 2)
        as calculated_tax_amount
from {{ source('wwi', 'invoice_lines') }}
where tax_amount is null
   or unit_price is null
   or tax_amount <>
        round(quantity * unit_price * tax_rate / 100, 2)