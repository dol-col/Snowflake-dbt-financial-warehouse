select receipt_id, po_id, cast(receipt_date as date) as receipt_date, cast(received_amount as decimal(18,2)) as received_amount
from {{ source('raw', 'raw_receipts') }}
