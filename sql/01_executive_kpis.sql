SELECT
    COUNT(*) AS total_bookings,
    SUM(is_canceled) AS canceled_bookings,
    ROUND(100.0 * SUM(is_canceled) / NULLIF(COUNT(*), 0), 2) AS cancellation_rate_pct,
    ROUND(SUM(realized_revenue), 2) AS realized_revenue,
    ROUND(AVG(CASE WHEN is_canceled = 0 THEN adr END), 2) AS realized_adr,
    ROUND(AVG(CASE WHEN is_canceled = 0 THEN total_nights END), 2) AS avg_length_of_stay,
    ROUND(SUM(gross_booking_value) - SUM(realized_revenue), 2) AS canceled_booking_value
FROM fact_booking;

