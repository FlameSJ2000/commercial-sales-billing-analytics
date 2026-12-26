select
    o.order_id,
    o.customer_id,
    o.order_date,
    o.expected_delivery_date,
    o.backorder_order_id,

    ol.order_line_count,
    ol.ordered_quantity,
    ol.picked_quantity,
    ol.unpicked_quantity,
    ol.order_value_excl_tax,

    coalesce(i.invoice_count, 0) as invoice_count,
    coalesce(i.regular_invoice_count, 0) as regular_invoice_count,
    coalesce(i.credit_note_count, 0) as credit_note_count,

    i.first_invoice_date,
    i.last_invoice_date,

    case when i.order_id is null then 0
        else i.invoice_line_count
    end as invoice_line_count,

    case when i.order_id is null then 0
        else i.invoiced_quantity
    end as invoiced_quantity,

    case when i.order_id is null then 0
        else i.invoice_value_excl_tax
    end as invoice_value_excl_tax,

    case when i.order_id is null then 0
        else i.tax_amount
    end as tax_amount,

    case when i.order_id is null then 0
        else i.invoice_value_incl_tax
    end as invoice_value_incl_tax,

    case when i.order_id is null then 0
        else i.line_profit
    end as line_profit,

    case
        when i.order_id is null then 'UNINVOICED'
        when i.regular_invoice_count > 0 then 'INVOICED'
        else 'CREDIT_NOTE_ONLY'
    end as billing_status,

    ol.ordered_quantity -
        case when i.order_id is null then 0
            else i.invoiced_quantity
        end as order_invoice_quantity_difference,

    ol.order_value_excl_tax -
        case when i.order_id is null then 0
            else i.invoice_value_excl_tax
        end as order_invoice_value_difference

from {{ ref('stg_wwi__orders') }} as o

left join {{ ref('int_wwi__order_line_summary') }} as ol
    on o.order_id = ol.order_id

left join {{ ref('int_wwi__invoices_by_order') }} as i
    on o.order_id = i.order_id