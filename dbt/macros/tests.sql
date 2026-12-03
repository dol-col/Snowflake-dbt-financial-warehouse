{# Generic test: date column must not be in the future. #}
{% test not_in_future(model, column_name) %}
select * from {{ model }} where {{ column_name }} > current_date
{% endtest %}

{# Generic test: numeric column must be >= 0. #}
{% test non_negative(model, column_name) %}
select * from {{ model }} where {{ column_name }} < 0
{% endtest %}
