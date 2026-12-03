-- Singular test: payments should never exceed the invoiced amount.
select invoice_id from {{ ref('fct_invoices') }} where paid_amount > invoice_amount + 0.01
