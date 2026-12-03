{{ config(materialized='incremental', unique_key='claim_id') }}
select c.claim_id, e.entity_key, c.service_date, c.claim_status, c.program_code,
       c.billed_amount, c.paid_amount, c.updated_at
from {{ ref('stg_claims') }} c
join {{ ref('dim_entity') }} e on e.entity_id = c.entity_id   -- inner join drops orphan keys; see dq_orphan_claims
{% if is_incremental() %}
where c.updated_at > (select max(updated_at) from {{ this }})
{% endif %}
