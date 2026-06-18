# Relational Data Model

```mermaid
erDiagram
    DIM_HOTEL ||--o{ FACT_BOOKING : hotel_key
    DIM_CHANNEL ||--o{ FACT_BOOKING : channel_key
    DIM_ARRIVAL_DATE ||--o{ FACT_BOOKING : date_key
    DIM_HOTEL {
        int hotel_key PK
        text hotel_name
    }
    DIM_CHANNEL {
        int channel_key PK
        text market_segment
        text distribution_channel
    }
    DIM_ARRIVAL_DATE {
        int date_key PK
        text arrival_date
        int year
        int month_number
        text year_month
    }
    FACT_BOOKING {
        int booking_id PK
        int hotel_key FK
        int channel_key FK
        int date_key FK
        int is_canceled
        int lead_time
        int total_nights
        real adr
        real gross_booking_value
        real realized_revenue
    }
```

The warehouse uses a star schema at booking grain. Foreign keys support hotel, channel and time analysis. Indexes cover the principal join and cancellation-filter paths.

