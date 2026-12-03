select payment_id, invoice_id, cast(payment_date as date) as payment_date,
       cast(paid_amount as decimal(18,2)) as paid_amount, payment_method
from {{ source('raw', 'raw_payments') }}
