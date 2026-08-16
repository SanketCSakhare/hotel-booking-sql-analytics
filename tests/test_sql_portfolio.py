import sqlite3
from pathlib import Path

import pandas as pd

ROOT = Path(__file__).resolve().parents[1]
DB = ROOT / "data" / "warehouse" / "hotel_analytics.db"


def test_warehouse_has_all_bookings():
    with sqlite3.connect(DB) as connection:
        staging_count = connection.execute(
            "SELECT COUNT(*) FROM stg_hotel_bookings"
        ).fetchone()[0]
        warehouse_count = connection.execute(
            "SELECT COUNT(*) FROM fact_booking"
        ).fetchone()[0]
    assert warehouse_count == staging_count


def test_quality_checks_pass():
    checks = pd.read_csv(ROOT / "results" / "08_data_quality_checks.csv")
    assert checks["failed_rows"].sum() == 0


def test_cancellation_rate_is_valid():
    kpis = pd.read_csv(ROOT / "results" / "01_executive_kpis.csv").iloc[0]
    assert 0 <= kpis["cancellation_rate_pct"] <= 100
    assert kpis["realized_revenue"] > 0


def test_all_analysis_queries_export_results():
    expected = {f"{i:02d}_" for i in range(1, 9)}
    actual = {path.name[:3] for path in (ROOT / "results").glob("*.csv")}
    assert expected <= actual
