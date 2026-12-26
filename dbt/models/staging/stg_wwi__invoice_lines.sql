select
    invoice_line_id,
    invoice_id,
    stock_item_id,
    description,
    quantity,
    unit_price,
    tax_rate,
    tax_amount,
    extended_price,
    line_profit
from {{ source('wwi', 'invoice_lines') }}