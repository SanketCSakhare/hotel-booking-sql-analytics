SELECT
    hotel_name,
    SUM(CASE WHEN total_nights = 0 THEN 1 ELSE 0 END) AS zero_night_bookings,
    SUM(CASE WHEN guests = 0 THEN 1 ELSE 0 END) AS zero_guest_bookings,
    SUM(CASE WHEN lead_time >= 365 THEN 1 ELSE 0 END) AS very_long_lead_bookings,
    SUM(CASE WHEN adr >= 250 THEN 1 ELSE 0 END) AS high_adr_bookings,
    SUM(CASE WHEN previous_cancellations > 0 THEN 1 ELSE 0 END) AS prior_cancellation_bookings
FROM vw_booking_performance
GROUP BY hotel_name;

