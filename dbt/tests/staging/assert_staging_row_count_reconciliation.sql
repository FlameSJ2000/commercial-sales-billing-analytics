with reconciliation as (

    select
        'customers' as table_name,
        (select count(*) from {{ source('wwi', 'customers') }}) as raw_rows,
        (select count(*) from {{ ref('stg_wwi__customers') }}) as staging_rows,
        663 as expected_rows

    union all

    select
        'orders',
        (select count(*) from {{ source('wwi', 'orders') }}),
        (select count(*) from {{ ref('stg_wwi__orders') }}),
        73595

    union all

    select
        'order_lines',
        (select count(*) from {{ source('wwi', 'order_lines') }}),
        (select count(*) from {{ ref('stg_wwi__order_lines') }}),
        231412

    union all

    select
        'invoices',
        (select count(*) from {{ source('wwi', 'invoices') }}),
        (select count(*) from {{ ref('stg_wwi__invoices') }}),
        70510

    union all

    select
        'invoice_lines',
        (select count(*) from {{ source('wwi', 'invoice_lines') }}),
        (select count(*) from {{ ref('stg_wwi__invoice_lines') }}),
        228265

)

select
    table_name,
    expected_rows,
    raw_rows,
    staging_rows,
    staging_rows - raw_rows as row_difference
from reconciliation
where raw_rows <> expected_rows
   or staging_rows <> raw_rows