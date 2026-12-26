select
    i.invoice_id,
    i.order_id,
    i.customer_id,
    i.bill_to_customer_id,

    to_number(to_char(i.invoice_date, 'YYYYMMDD'))
        as invoice_date_key,

    i.invoice_date,
    i.is_credit_note,

    il.invoice_line_count,
    il.invoiced_quantity,
    il.invoice_value_excl_tax,
    il.tax_amount,
    il.invoice_value_incl_tax,
    il.line_profit

from {{ ref('stg_wwi__invoices') }} as i

left join {{ ref('int_wwi__invoice_line_summary') }} as il
    on i.invoice_id = il.invoice_id