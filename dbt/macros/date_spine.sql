{# Adapter-aware date series so dim_date runs on both DuckDB (CI) and Snowflake (prod). #}
{% macro date_spine_sql(start_date, end_date) -%}
    {%- if target.type == 'snowflake' -%}
        select dateadd(day, seq4(), '{{ start_date }}'::date) as date_day
        from table(generator(rowcount => datediff(day, '{{ start_date }}'::date, '{{ end_date }}'::date) + 1))
    {%- else -%}
        select cast(range as date) as date_day
        from range(date '{{ start_date }}', date '{{ end_date }}', interval 1 day)
    {%- endif -%}
{%- endmacro %}

{# Adapter-aware 'YYYY-MM' formatting. #}
{% macro year_month(col) -%}
    {%- if target.type == 'snowflake' -%} to_char({{ col }}, 'YYYY-MM')
    {%- else -%} strftime({{ col }}, '%Y-%m')
    {%- endif -%}
{%- endmacro %}
