import os
import pandas as pd
from sqlalchemy import create_engine, text

# Update credentials if your local PostgreSQL setup differs
DB_USER = os.getenv("PGUSER", "postgres")
DB_PASS = os.getenv("PGPASSWORD", "postgres")
DB_HOST = os.getenv("PGHOST", "localhost")
DB_PORT = os.getenv("PGPORT", "5432")
DB_NAME = os.getenv("PGDATABASE", "blinkit_dw")

CSV_PATH = "data/raw/blinkit_data.csv"
DDL_PATH = "sql/01_schema_ddl.sql"


def clean_data(df: pd.DataFrame) -> pd.DataFrame:
    df = df.copy()

    # Standardize column names to snake_case
    df.columns = [c.strip().lower().replace(" ", "_") for c in df.columns]

    # Standardize Item Fat Content inconsistencies
    fat_map = {
        "LF": "Low Fat",
        "low fat": "Low Fat",
        "Low Fat": "Low Fat",
        "reg": "Regular",
        "Regular": "Regular",
    }
    df["item_fat_content"] = (
        df["item_fat_content"].astype(str).str.strip().map(fat_map).fillna("Regular")
    )

    # Impute missing Item Weight with item-level median, then global median
    df["item_weight"] = df.groupby("item_identifier")["item_weight"].transform(
        lambda s: s.fillna(s.median())
    )
    df["item_weight"] = df["item_weight"].fillna(df["item_weight"].median())

    return df


def run_etl():
    print(f"Reading raw CSV from {CSV_PATH}...")
    raw_df = pd.read_csv(CSV_PATH)
    df = clean_data(raw_df)
    print(f"Cleaned {len(df)} rows successfully.")

    engine = create_engine(
        f"postgresql+psycopg2://{DB_USER}:{DB_PASS}@{DB_HOST}:{DB_PORT}/{DB_NAME}"
    )

    # 1. Execute Star Schema DDL
    with open(DDL_PATH, "r", encoding="utf-8") as f:
        ddl_sql = f.read()

    with engine.begin() as conn:
        conn.execute(text(ddl_sql))
    print("Star Schema DDL executed successfully.")

    # 2. Prepare Dimension & Fact DataFrames
    dim_outlet = (
        df[
            [
                "outlet_identifier",
                "outlet_establishment_year",
                "outlet_location_type",
                "outlet_size",
                "outlet_type",
            ]
        ]
        .drop_duplicates(subset=["outlet_identifier"])
        .reset_index(drop=True)
    )

    dim_item = (
        df[["item_identifier", "item_type", "item_fat_content", "item_weight"]]
        .drop_duplicates(subset=["item_identifier"])
        .reset_index(drop=True)
    )

    fact_sales = df[
        ["item_identifier", "outlet_identifier", "item_visibility", "sales", "rating"]
    ].reset_index(drop=True)

    # 3. Load into PostgreSQL
    dim_outlet.to_sql(
        "dim_outlet", engine, schema="blinkit_dw", if_exists="append", index=False
    )
    dim_item.to_sql(
        "dim_item", engine, schema="blinkit_dw", if_exists="append", index=False
    )
    fact_sales.to_sql(
        "fact_sales", engine, schema="blinkit_dw", if_exists="append", index=False
    )

    print(
        f"Load complete! "
        f"dim_outlet: {len(dim_outlet)} rows | "
        f"dim_item: {len(dim_item)} rows | "
        f"fact_sales: {len(fact_sales)} rows."
    )


if __name__ == "__main__":
    run_etl()