select entity_id, entity_name, region, funding_source
from {{ source('raw', 'raw_entities') }}
