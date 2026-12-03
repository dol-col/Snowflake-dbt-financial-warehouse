{# Three-way match: PO vs goods receipt vs invoice, with configurable tolerances. #}
select
    i.invoice_id, i.po_id, i.entity_id, i.vendor_id, i.invoice_date,
    p.po_amount, r.received_amount, i.invoice_amount,
    r.receipt_id is not null as has_receipt,
    case when r.receipt_id is null then 'MISSING_RECEIPT'
         when i.invoice_amount > p.po_amount * (1 + {{ var('price_variance_tolerance_pct') }}) then 'PRICE_VARIANCE'
         when i.invoice_amount > r.received_amount * (1 + {{ var('quantity_variance_tolerance_pct') }}) then 'OVER_INVOICED_VS_RECEIPT'
         else 'MATCHED' end as match_status
from {{ ref('stg_invoices') }} i
join {{ ref('stg_purchase_orders') }} p on p.po_id = i.po_id
left join {{ ref('stg_receipts') }} r on r.po_id = i.po_id
