# Hotel Booking SQL Analytics

Advanced SQL portfolio project using Kaggle's **Hotel Booking Demand** dataset structure to build a relational warehouse and answer commercial, customer and operational questions for city and resort hotels.

Dataset: [Hotel Booking Demand on Kaggle](https://www.kaggle.com/datasets/jessemostipak/hotel-booking-demand)

## Business Questions

- How much booked value is lost to cancellations?
- Which lead-time, deposit and channel combinations create the highest cancellation risk?
- How are revenue, ADR and cancellation rates changing month by month?
- Which channels, guest types and countries drive realised revenue?
- Where should operations investigate booking exceptions?

## SQL Skills Demonstrated

- Star-schema warehouse design with dimensions, fact table, keys and indexes
- CTEs, reusable views and conditional aggregation
- `LAG`, rolling windows, `RANK`, `DENSE_RANK` and `ROW_NUMBER`
- Safe division with `NULLIF` and business segmentation with `CASE`
- Revenue contribution, month-over-month analysis and risk ranking
- Automated referential-integrity and business-rule tests
- Executable SQLite pipeline with exported recruiter-friendly results

## Demonstration Results

| KPI | Result |
| --- | ---: |
| Bookings analysed | 60,000 |
| Cancellation rate | 30.67% |
| Realised revenue | GBP 24.63m |
| Cancelled booking value | GBP 10.88m |
| Realised ADR | GBP 112.91 |
| Average stay | 5.24 nights |

The highest-risk demo segment is **City Hotel, Non Refund, 180+ day lead time**, with a **73.11% cancellation rate**. City Hotel bookings through Online TA also cancel at **35.83%**, highlighting a channel-management opportunity.

> These figures use the included synthetic fallback to demonstrate the SQL workflow. Running with Kaggle's CSV replaces them with source-data results.

## Repository Structure

```text
sql/                         Warehouse DDL and eight business queries
results/                     Executed query outputs
src/                         Demo generator and SQL runner
tests/                       Warehouse and result tests
docs/                        ERD and Kaggle setup
data/warehouse/              Local SQLite database, excluded from Git
```

## Run Locally

```powershell
pip install -r requirements.txt
python src/generate_demo_data.py
python src/build_and_run.py
pytest -q
```

## Query Guide

| File | Analysis |
| --- | --- |
| `01_executive_kpis.sql` | Bookings, cancellation, ADR and revenue |
| `02_monthly_revenue_trend.sql` | LAG, MoM change and rolling revenue |
| `03_cancellation_risk.sql` | Lead-time and deposit risk ranking |
| `04_channel_performance.sql` | Channel revenue contribution |
| `05_guest_and_stay_analysis.sql` | Repeat guests and stay behaviour |
| `06_country_concentration.sql` | Country revenue shares and ranks |
| `07_operational_exceptions.sql` | Exception monitoring |
| `08_data_quality_checks.sql` | Automated data-contract checks |

## Suggested GitHub Topics

`sql`, `sqlite`, `data-analysis`, `business-intelligence`, `hotel-analytics`, `kaggle`, `window-functions`, `data-warehouse`, `data-quality`
