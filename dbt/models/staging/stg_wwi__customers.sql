select
    customer_id,
    customer_name,
    bill_to_customer_id,
    account_opened_date
from {{ source('wwi', 'customers') }}