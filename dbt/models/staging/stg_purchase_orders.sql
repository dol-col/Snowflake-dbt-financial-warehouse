select po_id, entity_id, vendor_id, cast(po_date as date) as po_date, cast(po_amount as decimal(18,2)) as po_amount
from {{ source('raw', 'raw_purchase_orders') }}
