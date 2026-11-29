"""Load the French motor insurance (freMTPL2) frequency and severity datasets into BigQuery.

Source: OpenML datasets 41214 (policies and claim counts) and 41215 (claim amounts).

Usage:
    export GCP_PROJECT=your-project-id
    python ingest/load_to_bigquery.py
"""
import logging
import os
from datetime import datetime, timezone

import pandas as pd
from google.cloud import bigquery
from sklearn.datasets import fetch_openml

logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(message)s")
log = logging.getLogger(__name__)

PROJECT = os.environ["GCP_PROJECT"]
DATASET = os.environ.get("BQ_DATASET", "claims_raw")
LOCATION = os.environ.get("BQ_LOCATION", "US")

TABLES = {
    "raw_policies": 41214,  # freMTPL2freq
    "raw_claims": 41215,    # freMTPL2sev
}


def fetch(data_id: int) -> pd.DataFrame:
    df = fetch_openml(data_id=data_id, as_frame=True, parser="auto").frame
    df.columns = [c.lower() for c in df.columns]
    for col in df.select_dtypes(include=["category", "object"]).columns:
        df[col] = df[col].astype(str)
    df["_loaded_at"] = datetime.now(timezone.utc)
    return df


def validate(df: pd.DataFrame, name: str) -> None:
    if df.empty:
        raise ValueError(f"{name}: no rows returned")
    if df["idpol"].isna().any():
        raise ValueError(f"{name}: null policy ids found")
    log.info("%s: %d rows passed basic checks", name, len(df))


def main() -> None:
    client = bigquery.Client(project=PROJECT)
    dataset = bigquery.Dataset(f"{PROJECT}.{DATASET}")
    dataset.location = LOCATION
    client.create_dataset(dataset, exists_ok=True)

    for table, data_id in TABLES.items():
        df = fetch(data_id)
        validate(df, table)
        job = client.load_table_from_dataframe(
            df,
            f"{PROJECT}.{DATASET}.{table}",
            job_config=bigquery.LoadJobConfig(write_disposition="WRITE_TRUNCATE"),
        )
        job.result()
        log.info("Loaded %s.%s.%s", PROJECT, DATASET, table)


if __name__ == "__main__":
    main()
