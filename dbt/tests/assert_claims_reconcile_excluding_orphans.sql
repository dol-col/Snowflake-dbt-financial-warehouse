-- Every staged claim is either in the fact table or in the orphan report.
select staged, accounted from (
  select (select count(*) from {{ ref('stg_claims') }}) as staged,
         (select count(*) from {{ ref('fct_claims') }}) + (select count(*) from {{ ref('dq_orphan_claims') }}) as accounted
) t where staged <> accounted
