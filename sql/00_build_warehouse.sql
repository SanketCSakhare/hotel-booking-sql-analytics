DROP VIEW IF EXISTS vw_booking_performance;
DROP TABLE IF EXISTS fact_booking;
DROP TABLE IF EXISTS dim_channel;
DROP TABLE IF EXISTS dim_hotel;
DROP TABLE IF EXISTS dim_arrival_date;

CREATE TABLE dim_hotel (
    hotel_key INTEGER PRIMARY KEY,
    hotel_name TEXT NOT NULL UNIQUE
);

INSERT INTO dim_hotel (hotel_key, hotel_name)
SELECT ROW_NUMBER() OVER (ORDER BY hotel), hotel
FROM (SELECT DISTINCT hotel FROM stg_hotel_bookings);

CREATE TABLE dim_channel (
    channel_key INTEGER PRIMARY KEY,
    market_segment TEXT NOT NULL,
    distribution_channel TEXT NOT NULL,
    UNIQUE (market_segment, distribution_channel)
);

INSERT INTO dim_channel (channel_key, market_segment, distribution_channel)
SELECT ROW_NUMBER() OVER (ORDER BY market_segment, distribution_channel), market_segment, distribution_channel
FROM (SELECT DISTINCT market_segment, distribution_channel FROM stg_hotel_bookings);

CREATE TABLE dim_arrival_date (
    date_key INTEGER PRIMARY KEY,
    arrival_date TEXT NOT NULL UNIQUE,
    year INTEGER NOT NULL,
    month_number INTEGER NOT NULL,
    month_name TEXT NOT NULL,
    day_of_month INTEGER NOT NULL,
    year_month TEXT NOT NULL
);

INSERT INTO dim_arrival_date
SELECT
    CAST(strftime('%Y%m%d', arrival_date) AS INTEGER), arrival_date,
    CAST(strftime('%Y', arrival_date) AS INTEGER), CAST(strftime('%m', arrival_date) AS INTEGER),
    month_name, CAST(strftime('%d', arrival_date) AS INTEGER), strftime('%Y-%m', arrival_date)
FROM (
    SELECT DISTINCT
        printf('%04d-%02d-%02d', arrival_date_year,
            CASE arrival_date_month
                WHEN 'January' THEN 1 WHEN 'February' THEN 2 WHEN 'March' THEN 3 WHEN 'April' THEN 4
                WHEN 'May' THEN 5 WHEN 'June' THEN 6 WHEN 'July' THEN 7 WHEN 'August' THEN 8
                WHEN 'September' THEN 9 WHEN 'October' THEN 10 WHEN 'November' THEN 11 ELSE 12 END,
            arrival_date_day_of_month) AS arrival_date,
        arrival_date_month AS month_name
    FROM stg_hotel_bookings
);

CREATE TABLE fact_booking (
    booking_id INTEGER PRIMARY KEY,
    hotel_key INTEGER NOT NULL,
    channel_key INTEGER NOT NULL,
    date_key INTEGER NOT NULL,
    is_canceled INTEGER NOT NULL CHECK (is_canceled IN (0, 1)),
    lead_time INTEGER NOT NULL,
    total_nights INTEGER NOT NULL,
    guests INTEGER NOT NULL,
    country TEXT,
    is_repeated_guest INTEGER NOT NULL,
    previous_cancellations INTEGER NOT NULL,
    deposit_type TEXT NOT NULL,
    customer_type TEXT NOT NULL,
    adr REAL NOT NULL,
    special_requests INTEGER NOT NULL,
    reservation_status TEXT NOT NULL,
    gross_booking_value REAL NOT NULL,
    realized_revenue REAL NOT NULL,
    FOREIGN KEY (hotel_key) REFERENCES dim_hotel(hotel_key),
    FOREIGN KEY (channel_key) REFERENCES dim_channel(channel_key),
    FOREIGN KEY (date_key) REFERENCES dim_arrival_date(date_key)
);

INSERT INTO fact_booking
SELECT
    s.booking_id, h.hotel_key, c.channel_key,
    CAST(strftime('%Y%m%d', d.arrival_date) AS INTEGER), s.is_canceled, s.lead_time,
    s.stays_in_weekend_nights + s.stays_in_week_nights,
    CAST(s.adults + COALESCE(s.children, 0) + s.babies AS INTEGER), s.country,
    s.is_repeated_guest, s.previous_cancellations, s.deposit_type, s.customer_type,
    s.adr, s.total_of_special_requests, s.reservation_status,
    ROUND(s.adr * (s.stays_in_weekend_nights + s.stays_in_week_nights), 2),
    CASE WHEN s.is_canceled = 0 THEN ROUND(s.adr * (s.stays_in_weekend_nights + s.stays_in_week_nights), 2) ELSE 0 END
FROM stg_hotel_bookings s
JOIN dim_hotel h ON h.hotel_name = s.hotel
JOIN dim_channel c ON c.market_segment = s.market_segment AND c.distribution_channel = s.distribution_channel
JOIN dim_arrival_date d ON d.arrival_date = printf('%04d-%02d-%02d', s.arrival_date_year,
    CASE s.arrival_date_month
        WHEN 'January' THEN 1 WHEN 'February' THEN 2 WHEN 'March' THEN 3 WHEN 'April' THEN 4
        WHEN 'May' THEN 5 WHEN 'June' THEN 6 WHEN 'July' THEN 7 WHEN 'August' THEN 8
        WHEN 'September' THEN 9 WHEN 'October' THEN 10 WHEN 'November' THEN 11 ELSE 12 END,
    s.arrival_date_day_of_month);

CREATE INDEX idx_fact_booking_date ON fact_booking(date_key);
CREATE INDEX idx_fact_booking_hotel ON fact_booking(hotel_key);
CREATE INDEX idx_fact_booking_channel ON fact_booking(channel_key);
CREATE INDEX idx_fact_booking_cancel ON fact_booking(is_canceled);

CREATE VIEW vw_booking_performance AS
SELECT f.*, h.hotel_name, c.market_segment, c.distribution_channel, d.arrival_date, d.year_month
FROM fact_booking f
JOIN dim_hotel h ON h.hotel_key = f.hotel_key
JOIN dim_channel c ON c.channel_key = f.channel_key
JOIN dim_arrival_date d ON d.date_key = f.date_key;

