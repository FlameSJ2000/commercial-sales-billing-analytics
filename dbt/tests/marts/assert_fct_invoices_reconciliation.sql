with actual as (

    select
        count(*) as total_invoices,

        sum(case when is_credit_note = true
            then 1 else 0 end) as credit_notes,

        sum(case when order_id is null
            then 1 else 0 end) as unmatched_invoices,

        sum(invoice_line_count) as invoice_lines,
        sum(invoiced_quantity) as invoiced_quantity,
        sum(invoice_value_excl_tax) as invoice_value,
        sum(tax_amount) as tax_amount,
        sum(invoice_value_incl_tax) as extended_price,
        sum(line_profit) as line_profit

    from {{ ref('fct_invoices') }}

)

select *
from actual
where total_invoices is distinct from 70510
   or credit_notes is distinct from 0
   or unmatched_invoices is distinct from 0
   or invoice_lines is distinct from 228265
   or invoiced_quantity is distinct from 8950628
   or invoice_value is distinct from 172261341.20
   or tax_amount is distinct from 25782098.25
   or extended_price is distinct from 198043439.45
   or line_profit is distinct from 85729180.90