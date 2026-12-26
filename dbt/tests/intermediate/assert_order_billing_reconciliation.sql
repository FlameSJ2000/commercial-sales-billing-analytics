with actual as (

    select
        count(*) as total_orders,

        sum(case when billing_status = 'INVOICED'
            then 1 else 0 end) as invoiced_orders,

        sum(case when billing_status = 'UNINVOICED'
            then 1 else 0 end) as uninvoiced_orders,

        sum(case when invoice_count > 1
            then 1 else 0 end) as multiple_invoice_orders,

        sum(invoice_count) as total_invoices,
        sum(credit_note_count) as credit_notes,

        sum(order_line_count) as total_order_lines,
        sum(invoice_line_count) as total_invoice_lines,

        sum(ordered_quantity) as ordered_quantity,
        sum(picked_quantity) as picked_quantity,
        sum(invoiced_quantity) as invoiced_quantity,

        sum(order_value_excl_tax) as order_value,
        sum(invoice_value_excl_tax) as invoice_value,
        sum(tax_amount) as tax_amount,
        sum(invoice_value_incl_tax) as extended_price,
        sum(line_profit) as line_profit

    from {{ ref('int_wwi__order_billing_status') }}
)

select
    *
from actual
where total_orders is distinct from 73595
   or invoiced_orders is distinct from 70510
   or uninvoiced_orders is distinct from 3085
   or multiple_invoice_orders is distinct from 0
   or total_invoices is distinct from 70510
   or credit_notes is distinct from 0
   or total_order_lines is distinct from 231412
   or total_invoice_lines is distinct from 228265
   or ordered_quantity is distinct from 9310904
   or picked_quantity is distinct from 8950628
   or invoiced_quantity is distinct from 8950628
   or order_value is distinct from 177634276.40
   or invoice_value is distinct from 172261341.20
   or tax_amount is distinct from 25782098.25
   or extended_price is distinct from 198043439.45
   or line_profit is distinct from 85729180.90