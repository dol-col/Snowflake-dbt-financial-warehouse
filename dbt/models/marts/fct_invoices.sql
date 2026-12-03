{{ config(materialized='incremental', unique_key='invoice_id') }}
{# Incremental on source updated_at; late-arriving reissues overwrite via unique_key. #}
select i.invoice_id, i.po_id, e.entity_key, v.vendor_key, i.invoice_date, i.invoice_amount,
       m.match_status, coalesce(sum(p.paid_amount), 0) as paid_amount,
       i.invoice_amount - coalesce(sum(p.paid_amount), 0) as outstanding_amount,
       i.updated_at
from {{ ref('stg_invoices') }} i
join {{ ref('int_three_way_match') }} m using (invoice_id)
left join {{ ref('dim_entity') }} e on e.entity_id = i.entity_id
left join {{ ref('dim_vendor') }} v on v.vendor_id = i.vendor_id
left join {{ ref('stg_payments') }} p on p.invoice_id = i.invoice_id
{% if is_incremental() %}
where i.updated_at > (select max(updated_at) from {{ this }})
{% endif %}
group by i.invoice_id, i.po_id, e.entity_key, v.vendor_key, i.invoice_date, i.invoice_amount, m.match_status, i.updated_at
