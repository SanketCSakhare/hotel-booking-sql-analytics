# Kaggle Dataset Setup

Dataset: [Hotel Booking Demand](https://www.kaggle.com/datasets/jessemostipak/hotel-booking-demand)

Kaggle's public API reported approximately 221,000 downloads, 2,731 votes, 1.44 million views and a 1.0 usability score in June 2026. The dataset is licensed under CC BY 4.0.

1. Download `hotel_bookings.csv` from Kaggle.
2. Place it in `data/raw/`.
3. Run `python src/build_and_run.py`.

The loader automatically prefers the non-demo CSV. The synthetic fallback follows the same analytical columns and lets the repository run immediately.

