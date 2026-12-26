with reconciliation as (

    select
        'order_line_summary' as model_name,
        count(*) as actual_rows,
        73595 as expected_rows,
        sum(order_line_count) as actual_detail_count,
        231412 as expected_detail_count
    from {{ ref('int_wwi__order_line_summary') }}

    union all

    select
        'invoice_line_summary',
        count(*),
        70510,
        sum(invoice_line_count),
        228265
    from {{ ref('int_wwi__invoice_line_summary') }}

    union all

    select
        'invoices_by_order',
        count(*),
        70510,
        sum(invoice_count),
        70510
    from {{ ref('int_wwi__invoices_by_order') }}

    union all

    select
        'order_billing_status',
        count(*),
        73595,
        sum(invoice_count),
        70510
    from {{ ref('int_wwi__order_billing_status') }}

)

select
    model_name,
    actual_rows,
    expected_rows,
    actual_detail_count,
    expected_detail_count
from reconciliation
where actual_rows is distinct from expected_rows
   or actual_detail_count is distinct from expected_detail_count