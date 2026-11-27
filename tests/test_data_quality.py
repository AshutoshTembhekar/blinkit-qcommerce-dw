import pandas as pd
import pytest
from pathlib import Path

RAW_DATA_PATH = Path("data/raw/blinkit_data.csv")


@pytest.fixture(scope="module")
def raw_df():
    assert RAW_DATA_PATH.exists(), f"Missing dataset at {RAW_DATA_PATH}"
    df = pd.read_csv(RAW_DATA_PATH)
    df.columns = [c.strip().lower().replace(" ", "_") for c in df.columns]
    return df


def test_row_and_sku_counts(raw_df):
    """Verify expected dataset volume and unique SKU cardinality."""
    assert len(raw_df) == 8523, f"Expected 8,523 rows, got {len(raw_df)}"
    assert raw_df["item_identifier"].nunique() == 1559
    assert raw_df["outlet_identifier"].nunique() == 10


def test_fat_content_standardization(raw_df):
    """Ensure inconsistent fat content labels map cleanly to Low Fat or Regular."""
    fat_map = {
        "low fat": "Low Fat",
        "lf": "Low Fat",
        "reg": "Regular",
        "regular": "Regular",
    }
    cleaned = raw_df["item_fat_content"].astype(str).str.strip().str.lower().map(fat_map)
    assert cleaned.isna().sum() == 0, "Unmapped fat content values detected"
    assert set(cleaned.unique()) == {"Low Fat", "Regular"}


def test_critical_columns_no_nulls(raw_df):
    """Ensure primary keys and core analytical metrics contain zero nulls."""
    critical_cols = [
        "item_identifier",
        "outlet_identifier",
        "item_type",
        "outlet_type",
        "outlet_location_type",
        "sales",
        "rating",
    ]
    for col in critical_cols:
        assert raw_df[col].isna().sum() == 0, f"Null values found in {col}"


def test_metric_ranges_and_totals(raw_df):
    """Audit core KPI totals and valid domain bounds."""
    total_sales = round(raw_df["sales"].sum(), 2)
    avg_sales = round(raw_df["sales"].mean(), 2)
    avg_rating = round(raw_df["rating"].mean(), 2)

    assert total_sales == 1201681.48
    assert avg_sales == 140.99
    assert avg_rating == 3.97
    assert (raw_df["sales"] > 0).all()
    assert raw_df["rating"].between(1.0, 5.0).all()