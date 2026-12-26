select
    invoice_id,
    order_id,
    customer_id,
    bill_to_customer_id,
    invoice_date,
    is_credit_note
from {{ source('wwi', 'invoices') }}