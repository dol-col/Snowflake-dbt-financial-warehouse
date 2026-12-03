select e.entity_name, e.funding_source, {{ year_month('c.service_date') }} as year_month,
       count(*) as claim_count, sum(c.billed_amount) as billed_amount, sum(c.paid_amount) as paid_amount,
       sum(case when c.claim_status = 'DENIED' then 1 else 0 end) * 1.0 / count(*) as denial_rate
from {{ ref('fct_claims') }} c
join {{ ref('dim_entity') }} e using (entity_key)
group by 1, 2, 3
