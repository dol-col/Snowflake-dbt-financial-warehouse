select {{ surrogate_key('vendor_id') }} as vendor_key, * from {{ ref('stg_vendors') }}
