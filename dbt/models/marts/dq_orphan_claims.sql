{# Data-quality report: claims whose entity does not exist in the entity dimension. #}
select c.* from {{ ref('stg_claims') }} c
left join {{ ref('stg_entities') }} e using (entity_id)
where e.entity_id is null
