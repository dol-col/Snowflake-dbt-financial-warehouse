{# Keep only the latest version of each invoice (the source system reissues records). #}
with ranked as (
    select
        invoice_id, po_id, entity_id, vendor_id,
        cast(invoice_date as date) as invoice_date,
        cast(invoice_amount as decimal(18,2)) as invoice_amount,
        cast(updated_at as timestamp) as updated_at,
        row_number() over (partition by invoice_id order by updated_at desc) as rn
    from {{ source('raw', 'raw_invoices') }}
)
select invoice_id, po_id, entity_id, vendor_id, invoice_date, invoice_amount, updated_at
from ranked where rn = 1
