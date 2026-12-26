select
    order_id,
    customer_id,

    to_number(to_char(order_date, 'YYYYMMDD')) as order_date_key,
    to_number(to_char(expected_delivery_date, 'YYYYMMDD'))
        as expected_delivery_date_key,

    order_date,
    expected_delivery_date,
    backorder_order_id,

    first_invoice_date,
    last_invoice_date,

    order_line_count,
    ordered_quantity,
    picked_quantity,
    unpicked_quantity,

    order_value_excl_tax,

    invoice_count,
    regular_invoice_count,
    credit_note_count,
    invoice_line_count,
    invoiced_quantity,

    invoice_value_excl_tax,
    tax_amount,
    invoice_value_incl_tax,
    line_profit,

    billing_status,

    case when billing_status = 'INVOICED'
        then 1 else 0
    end as invoiced_order_flag,

    case when billing_status = 'UNINVOICED'
        then 1 else 0
    end as uninvoiced_order_flag,

    order_invoice_quantity_difference,
    order_invoice_value_difference

from {{ ref('int_wwi__order_billing_status') }}