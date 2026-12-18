"""Load the Synthea CSVs in data/raw/ into the raw schema of synthea.duckdb.

data/raw/general/              ~1,000 living Massachusetts patients (general population)
data/raw/diabetes_enrichment/  ~300 extra adults with type 2 diabetes (Synthea keep module)

Each raw table gets a SOURCE_BATCH column saying which batch a row came from.
Run from the repo folder:  python load_raw.py
"""
import glob, os
import duckdb

HERE = os.path.dirname(os.path.abspath(__file__))
RAW = os.path.join(HERE, "data", "raw")
con = duckdb.connect(os.path.join(HERE, "synthea.duckdb"))
con.execute("CREATE SCHEMA IF NOT EXISTS raw")

tables = sorted(os.path.basename(f)[:-4] for f in glob.glob(os.path.join(RAW, "general", "*.csv")))
for t in tables:
    parts = []
    for batch in ("general", "diabetes_enrichment"):
        path = os.path.join(RAW, batch, t + ".csv")
        if os.path.exists(path):
            parts.append(
                f"SELECT *, '{batch}' AS SOURCE_BATCH "
                f"FROM read_csv_auto('{path}', header=true, sample_size=-1)"
            )
    sql = " UNION ALL BY NAME ".join(parts)
    if t in ("organizations", "providers", "payers"):
        # reference tables repeat in every batch: keep one row per Id
        sql = f'SELECT * FROM ({sql}) QUALIFY row_number() OVER (PARTITION BY "Id" ORDER BY SOURCE_BATCH) = 1'
    con.execute(f"CREATE OR REPLACE TABLE raw.{t} AS {sql}")
    print(f"{t:22s} {con.execute(f'SELECT COUNT(*) FROM raw.{t}').fetchone()[0]:>10,}")
con.close()
