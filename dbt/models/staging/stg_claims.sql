select claim_id, entity_id, cast(service_date as date) as service_date, claim_status,
       cast(billed_amount as decimal(18,2)) as billed_amount,
       cast(paid_amount as decimal(18,2)) as paid_amount,
       program_code, cast(updated_at as timestamp) as updated_at
from {{ source('raw', 'raw_claims') }}
