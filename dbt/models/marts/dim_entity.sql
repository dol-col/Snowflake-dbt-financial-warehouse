select {{ surrogate_key('entity_id') }} as entity_key, * from {{ ref('stg_entities') }}
