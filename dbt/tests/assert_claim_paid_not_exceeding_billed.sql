select claim_id from {{ ref('fct_claims') }} where paid_amount > billed_amount + 0.01
