select
    invoice_id,
    count(*) as invoice_line_count,
    sum(quantity) as invoiced_quantity,
    sum(quantity * unit_price) as invoice_value_excl_tax,
    sum(tax_amount) as tax_amount,
    sum(extended_price) as invoice_value_incl_tax,
    sum(line_profit) as line_profit
from {{ ref('stg_wwi__invoice_lines') }}
group by invoice_id