select * from {{ ref('int_three_way_match') }} where match_status <> 'MATCHED'
