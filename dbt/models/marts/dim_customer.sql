select
    c.customer_id,
    c.customer_name,
    c.bill_to_customer_id,
    b.customer_name as bill_to_customer_name,
    c.account_opened_date

from {{ ref('stg_wwi__customers') }} as c

left join {{ ref('stg_wwi__customers') }} as b
    on c.bill_to_customer_id = b.customer_id