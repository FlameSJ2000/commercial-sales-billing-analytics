select
    i.order_id,

    count(*) as invoice_count,

    sum(case when i.is_credit_note = false
        then 1 else 0 end) as regular_invoice_count,

    sum(case when i.is_credit_note = true
        then 1 else 0 end) as credit_note_count,

    min(i.invoice_date) as first_invoice_date,
    max(i.invoice_date) as last_invoice_date,

    sum(il.invoice_line_count) as invoice_line_count,
    sum(il.invoiced_quantity) as invoiced_quantity,
    sum(il.invoice_value_excl_tax) as invoice_value_excl_tax,
    sum(il.tax_amount) as tax_amount,
    sum(il.invoice_value_incl_tax) as invoice_value_incl_tax,
    sum(il.line_profit) as line_profit

from {{ ref('stg_wwi__invoices') }} as i

left join {{ ref('int_wwi__invoice_line_summary') }} as il
    on i.invoice_id = il.invoice_id

where i.order_id is not null

group by i.order_id