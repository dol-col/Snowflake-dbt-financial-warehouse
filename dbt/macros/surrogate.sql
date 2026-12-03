{# Dependency-free surrogate key (md5 of the natural key); works on Snowflake and DuckDB. #}
{% macro surrogate_key(col) -%} md5(cast({{ col }} as varchar)) {%- endmacro %}
