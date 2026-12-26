select
    invoice_line_id,
    quantity,
    unit_price,
    tax_amount,
    extended_price,
    round(quantity * unit_price + tax_amount, 2)
        as calculated_extended_price
from {{ source('wwi', 'invoice_lines') }}
where extended_price is null
   or unit_price is null
   or tax_amount is null
   or extended_price <>
        round(quantity * unit_price + tax_amount, 2)