select vendor_id, vendor_name, vendor_category, payment_terms_days, is_active
from {{ source('raw', 'raw_vendors') }}
