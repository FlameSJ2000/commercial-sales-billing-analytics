select
    order_id,
    invoice_count,
    regular_invoice_count,
    credit_note_count,
    billing_status,
    invoiced_order_flag,
    uninvoiced_order_flag

from {{ ref('fct_order_billing') }}

where invoice_count is null
   or regular_invoice_count is null
   or credit_note_count is null

   or invoice_count < 0
   or regular_invoice_count < 0
   or credit_note_count < 0

   or invoice_count <> regular_invoice_count + credit_note_count

   or billing_status is distinct from
       case
           when invoice_count = 0 then 'UNINVOICED'
           when regular_invoice_count > 0 then 'INVOICED'
           else 'CREDIT_NOTE_ONLY'
       end

   or invoiced_order_flag is distinct from
       case when billing_status = 'INVOICED'
           then 1 else 0 end

   or uninvoiced_order_flag is distinct from
       case when billing_status = 'UNINVOICED'
           then 1 else 0 end