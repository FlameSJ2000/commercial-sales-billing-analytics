with actual as (

    select
        count(*) as total_orders,
        sum(invoiced_order_flag) as invoiced_orders,
        sum(uninvoiced_order_flag) as uninvoiced_orders,
        sum(invoice_count) as total_invoices,
        sum(credit_note_count) as credit_notes,
        sum(order_line_count) as order_lines,
        sum(invoice_line_count) as invoice_lines,
        sum(ordered_quantity) as ordered_quantity,
        sum(picked_quantity) as picked_quantity,
        sum(unpicked_quantity) as unpicked_quantity,
        sum(invoiced_quantity) as invoiced_quantity,
        sum(order_value_excl_tax) as order_value,
        sum(invoice_value_excl_tax) as invoice_value,
        sum(tax_amount) as tax_amount,
        sum(invoice_value_incl_tax) as extended_price,
        sum(line_profit) as line_profit

    from {{ ref('fct_order_billing') }}

)

select *
from actual
where total_orders is distinct from 73595
   or invoiced_orders is distinct from 70510
   or uninvoiced_orders is distinct from 3085
   or total_invoices is distinct from 70510
   or credit_notes is distinct from 0
   or order_lines is distinct from 231412
   or invoice_lines is distinct from 228265
   or ordered_quantity is distinct from 9310904
   or picked_quantity is distinct from 8950628
   or unpicked_quantity is distinct from 360276
   or invoiced_quantity is distinct from 8950628
   or order_value is distinct from 177634276.40
   or invoice_value is distinct from 172261341.20
   or tax_amount is distinct from 25782098.25
   or extended_price is distinct from 198043439.45
   or line_profit is distinct from 85729180.90