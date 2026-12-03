.PHONY: data build
data:
	python scripts/generate_data.py
build: data
	cd dbt && DBT_PROFILES_DIR=. dbt seed && DBT_PROFILES_DIR=. dbt build --exclude resource_type:seed
