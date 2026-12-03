-- Source-to-target reconciliation: deduplicated staging total must equal the fact table total.
with s as (select sum(invoice_amount) as t from {{ ref('stg_invoices') }}),
     f as (select sum(invoice_amount) as t from {{ ref('fct_invoices') }})
select s.t, f.t from s, f where abs(s.t - f.t) > 0.01
