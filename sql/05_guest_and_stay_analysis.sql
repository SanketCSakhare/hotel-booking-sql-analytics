WITH guest_segments AS (
    SELECT
        hotel_name,
        CASE WHEN is_repeated_guest = 1 THEN 'Repeat guest' ELSE 'First-time guest' END AS guest_type,
        customer_type,
        COUNT(*) AS bookings,
        SUM(is_canceled) AS cancellations,
        AVG(total_nights) AS avg_nights,
        AVG(special_requests) AS avg_special_requests,
        SUM(realized_revenue) AS revenue
    FROM vw_booking_performance
    GROUP BY hotel_name, guest_type, customer_type
)
SELECT
    hotel_name, guest_type, customer_type, bookings,
    ROUND(100.0 * cancellations / NULLIF(bookings, 0), 2) AS cancellation_rate_pct,
    ROUND(avg_nights, 2) AS avg_nights,
    ROUND(avg_special_requests, 2) AS avg_special_requests,
    ROUND(revenue, 2) AS revenue,
    DENSE_RANK() OVER (PARTITION BY hotel_name ORDER BY revenue DESC) AS revenue_rank
FROM guest_segments
ORDER BY hotel_name, revenue_rank;

