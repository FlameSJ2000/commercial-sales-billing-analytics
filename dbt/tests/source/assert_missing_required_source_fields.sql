select
    'CUSTOMERS' as source_table,
    customer_id as record_id
from {{ source('wwi', 'customers') }}
where customer_name is null
   or bill_to_customer_id is null
   or account_opened_date is null

union all

select
    'ORDERS' as source_table,
    order_id as record_id
from {{ source('wwi', 'orders') }}
where customer_id is null
   or order_date is null
   or expected_delivery_date is null

union all

select
    'ORDER_LINES' as source_table,
    order_line_id as record_id
from {{ source('wwi', 'order_lines') }}
where order_id is null
   or stock_item_id is null
   or description is null
   or quantity is null
   or tax_rate is null
   or picked_quantity is null

union all

select
    'INVOICES' as source_table,
    invoice_id as record_id
from {{ source('wwi', 'invoices') }}
where customer_id is null
   or bill_to_customer_id is null
   or invoice_date is null
   or is_credit_note is null

union all

select
    'INVOICE_LINES' as source_table,
    invoice_line_id as record_id
from {{ source('wwi', 'invoice_lines') }}
where invoice_id is null
   or stock_item_id is null
   or description is null
   or quantity is null
   or tax_rate is null
   or tax_amount is null
   or extended_price is null
   or line_profit is null