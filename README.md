# Insurance Claims Analytics Pipeline

An ELT pipeline on Google Cloud that turns public motor insurance data into pricing-ready metrics.
Python loads raw data into BigQuery, and dbt transforms and tests it.

## Business question

Which customer segments have higher claim frequency, higher severity and a higher pure premium?
These are the core measures behind insurance pricing and finance analysis.

## Data

French motor third-party liability dataset (freMTPL2) from OpenML:
- 41214: about 678k policies with exposure, claim count and rating factors
- 41215: claim amounts per claim

## Architecture

```
OpenML -> Python (ingest/load_to_bigquery.py) -> BigQuery claims_raw
       -> dbt staging (typed, renamed)
       -> dbt intermediate (claims joined to policies)
       -> dbt marts (mart_pricing_segments)
```

## Data quality

- Ingestion checks for empty loads and null policy ids
- dbt tests: unique, not_null, accepted_values, relationships, plus a custom exposure test
- Source freshness checks on `_loaded_at`
- Every model and key column is documented in the `.yml` files

## CI

`.github/workflows/dbt-ci.yml` runs `dbt source freshness` and `dbt build` on every pull request,
into an isolated dataset named `dbt_ci_<pr number>`.

## Run it

```bash
python -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
gcloud auth application-default login
export GCP_PROJECT=your-project-id
export DBT_PROFILES_DIR=.

python ingest/load_to_bigquery.py
dbt build
dbt docs generate
```

### GitHub secrets for CI

- `GCP_PROJECT`: your project id
- `GCP_SA_KEY`: service account JSON with BigQuery Data Editor and Job User roles

## Decisions and next steps

- Views for staging and intermediate layers, a table for the mart, to keep storage small.
- Next: incremental models, dbt exposures, and a Looker Studio dashboard on the mart.

CI runs dbt build on every pull request.
