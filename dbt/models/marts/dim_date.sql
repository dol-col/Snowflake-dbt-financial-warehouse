with d as ({{ date_spine_sql('2025-01-01', '2026-12-31') }})
select date_day, extract(year from date_day) as year, extract(month from date_day) as month,
       {{ year_month('date_day') }} as year_month, extract(quarter from date_day) as quarter
from d
