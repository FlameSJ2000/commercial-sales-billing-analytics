with raw_orders as (
    select
        sum(quantity) as ordered_quantity,
        sum(picked_quantity) as picked_quantity,
        sum(quantity * unit_price) as order_value
    from {{ source('wwi', 'order_lines') }}
),

staging_orders as (
    select
        sum(quantity) as ordered_quantity,
        sum(picked_quantity) as picked_quantity,
        sum(quantity * unit_price) as order_value
    from {{ ref('stg_wwi__order_lines') }}
),

raw_invoices as (
    select
        sum(quantity) as invoiced_quantity,
        sum(quantity * unit_price) as invoice_value,
        sum(tax_amount) as tax_amount,
        sum(extended_price) as extended_price,
        sum(line_profit) as line_profit
    from {{ source('wwi', 'invoice_lines') }}
),

staging_invoices as (
    select
        sum(quantity) as invoiced_quantity,
        sum(quantity * unit_price) as invoice_value,
        sum(tax_amount) as tax_amount,
        sum(extended_price) as extended_price,
        sum(line_profit) as line_profit
    from {{ ref('stg_wwi__invoice_lines') }}
),

reconciliation as (

    select
        'ordered_quantity' as metric_name,
        r.ordered_quantity as raw_value,
        s.ordered_quantity as staging_value,
        9310904.00 as expected_value
    from raw_orders r
    cross join staging_orders s

    union all

    select
        'picked_quantity',
        r.picked_quantity,
        s.picked_quantity,
        8950628.00
    from raw_orders r
    cross join staging_orders s

    union all

    select
        'order_value',
        r.order_value,
        s.order_value,
        177634276.40
    from raw_orders r
    cross join staging_orders s

    union all

    select
        'invoiced_quantity',
        r.invoiced_quantity,
        s.invoiced_quantity,
        8950628.00
    from raw_invoices r
    cross join staging_invoices s

    union all

    select
        'invoice_value',
        r.invoice_value,
        s.invoice_value,
        172261341.20
    from raw_invoices r
    cross join staging_invoices s

    union all

    select
        'tax_amount',
        r.tax_amount,
        s.tax_amount,
        25782098.25
    from raw_invoices r
    cross join staging_invoices s

    union all

    select
        'extended_price',
        r.extended_price,
        s.extended_price,
        198043439.45
    from raw_invoices r
    cross join staging_invoices s

    union all

    select
        'line_profit',
        r.line_profit,
        s.line_profit,
        85729180.90
    from raw_invoices r
    cross join staging_invoices s
)

select
    metric_name,
    raw_value,
    staging_value,
    expected_value,
    staging_value - raw_value as difference
from reconciliation
where raw_value is distinct from expected_value
   or staging_value is distinct from raw_value