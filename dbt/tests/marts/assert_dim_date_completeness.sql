with date_validation as (

    select
        count(*) as total_dates,
        count(distinct calendar_date) as distinct_dates,
        min(calendar_date) as start_date,
        max(calendar_date) as end_date,

        sum(
            case
                when date_key is distinct from
                    to_number(to_char(calendar_date, 'YYYYMMDD'))
                then 1
                else 0
            end
        ) as invalid_date_keys

    from {{ ref('dim_date') }}
)

select
    total_dates,
    distinct_dates,
    start_date,
    end_date,
    invalid_date_keys
from date_validation
where total_dates <> 1461
   or distinct_dates <> total_dates
   or start_date <> '2013-01-01'::date
   or end_date <> '2016-12-31'::date
   or total_dates <> datediff(day, start_date, end_date) + 1
   or invalid_date_keys <> 0