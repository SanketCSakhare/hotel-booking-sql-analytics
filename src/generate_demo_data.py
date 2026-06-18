"""Generate Hotel Booking Demand-compatible data for reproducible SQL execution."""

from pathlib import Path

import numpy as np
import pandas as pd

ROOT = Path(__file__).resolve().parents[1]
OUTPUT = ROOT / "data" / "raw" / "hotel_bookings_demo.csv"


def main(rows: int = 60_000, seed: int = 2026) -> None:
    rng = np.random.default_rng(seed)
    arrival = pd.Timestamp("2015-07-01") + pd.to_timedelta(rng.integers(0, 793, rows), unit="D")
    hotel = rng.choice(["City Hotel", "Resort Hotel"], rows, p=[0.66, 0.34])
    segment = rng.choice(
        ["Online TA", "Offline TA/TO", "Groups", "Direct", "Corporate", "Complementary"],
        rows, p=[0.48, 0.19, 0.14, 0.11, 0.07, 0.01]
    )
    channel = np.where(np.isin(segment, ["Online TA", "Offline TA/TO"]), "TA/TO",
                       np.where(segment == "Direct", "Direct", "Corporate"))
    lead_time = np.clip(rng.gamma(2.0, 48, rows).astype(int), 0, 600)
    repeated = rng.binomial(1, 0.035, rows)
    deposit = np.where(rng.random(rows) < 0.11, "Non Refund", "No Deposit")
    deposit = np.where(rng.random(rows) < 0.002, "Refundable", deposit)
    adults = rng.choice([1, 2, 3, 4], rows, p=[0.18, 0.72, 0.08, 0.02])
    children = rng.choice([0, 1, 2, 3], rows, p=[0.88, 0.07, 0.045, 0.005])
    babies = rng.choice([0, 1], rows, p=[0.992, 0.008])
    weekend = rng.choice([0, 1, 2, 3], rows, p=[0.27, 0.31, 0.38, 0.04])
    week = rng.choice(np.arange(1, 11), rows, p=[0.08, 0.15, 0.22, 0.20, 0.14, 0.09, 0.05, 0.03, 0.025, 0.015])
    base_adr = np.where(hotel == "City Hotel", 105, 118)
    seasonal = 20 * np.sin((arrival.dayofyear.to_numpy() - 120) / 365 * 2 * np.pi)
    adr = np.clip(base_adr + seasonal + children * 12 + rng.normal(0, 22, rows), 25, 350).round(2)
    previous_cancellations = np.where(repeated == 1, rng.poisson(0.25, rows), 0)
    cancellation_logit = (
        -1.65 + 0.0045 * lead_time + 1.4 * (deposit == "Non Refund")
        + 0.48 * (segment == "Online TA") + 0.55 * (previous_cancellations > 0)
        - 0.6 * repeated - 0.22 * (segment == "Direct")
    )
    cancel_probability = 1 / (1 + np.exp(-np.clip(cancellation_logit, -8, 8)))
    canceled = (rng.random(rows) < cancel_probability).astype(int)
    booking_changes = rng.poisson(np.where(canceled == 1, 0.15, 0.28), rows)
    special_requests = np.clip(rng.poisson(np.where(segment == "Direct", 0.9, 0.55), rows), 0, 5)
    status = np.where(canceled == 1, "Canceled", np.where(rng.random(rows) < 0.04, "No-Show", "Check-Out"))
    status_date = np.where(canceled == 1, arrival - pd.to_timedelta(rng.integers(1, 45, rows), unit="D"), arrival + pd.to_timedelta(week + weekend, unit="D"))

    data = pd.DataFrame({
        "hotel": hotel, "is_canceled": canceled, "lead_time": lead_time,
        "arrival_date_year": arrival.year, "arrival_date_month": arrival.month_name(),
        "arrival_date_week_number": arrival.isocalendar().week.astype(int), "arrival_date_day_of_month": arrival.day,
        "stays_in_weekend_nights": weekend, "stays_in_week_nights": week,
        "adults": adults, "children": children, "babies": babies,
        "meal": rng.choice(["BB", "HB", "SC", "FB"], rows, p=[0.77, 0.12, 0.10, 0.01]),
        "country": rng.choice(["PRT", "GBR", "FRA", "ESP", "DEU", "IRL", "ITA", "BEL"], rows, p=[0.42, 0.16, 0.12, 0.10, 0.08, 0.05, 0.04, 0.03]),
        "market_segment": segment, "distribution_channel": channel,
        "is_repeated_guest": repeated, "previous_cancellations": previous_cancellations,
        "previous_bookings_not_canceled": np.where(repeated == 1, rng.integers(1, 8, rows), 0),
        "reserved_room_type": rng.choice(list("ABCDEFG"), rows, p=[0.67, 0.04, 0.16, 0.05, 0.04, 0.025, 0.015]),
        "assigned_room_type": rng.choice(list("ABCDEFG"), rows, p=[0.62, 0.05, 0.18, 0.06, 0.045, 0.03, 0.015]),
        "booking_changes": booking_changes, "deposit_type": deposit,
        "agent": rng.choice([0, 1, 7, 9, 14, 28, 240], rows), "company": 0,
        "days_in_waiting_list": np.where(rng.random(rows) < 0.04, rng.integers(1, 75, rows), 0),
        "customer_type": rng.choice(["Transient", "Transient-Party", "Contract", "Group"], rows, p=[0.75, 0.21, 0.03, 0.01]),
        "adr": adr, "required_car_parking_spaces": rng.choice([0, 1, 2], rows, p=[0.92, 0.078, 0.002]),
        "total_of_special_requests": special_requests, "reservation_status": status,
        "reservation_status_date": pd.to_datetime(status_date),
    })
    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    data.to_csv(OUTPUT, index=False)
    print(f"Created {OUTPUT.relative_to(ROOT)} with {len(data):,} bookings.")


if __name__ == "__main__":
    main()
