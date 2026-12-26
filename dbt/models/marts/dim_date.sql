with calendar as (

    select
        dateadd(
            day,
            row_number() over (order by seq4()) - 1,
            '2013-01-01'::date
        ) as calendar_date

    from table(generator(rowcount => 1461))

)

select
    to_number(to_char(calendar_date, 'YYYYMMDD')) as date_key,
    calendar_date,
    year(calendar_date) as calendar_year,
    quarter(calendar_date) as calendar_quarter,
    month(calendar_date) as month_number,
    monthname(calendar_date) as month_name,
    day(calendar_date) as day_of_month,
    dayofweekiso(calendar_date) as day_of_week,
    dayname(calendar_date) as day_name,
    to_char(calendar_date, 'YYYY-MM') as year_month,
    to_number(to_char(calendar_date, 'YYYYMM')) as year_month_key

from calendar