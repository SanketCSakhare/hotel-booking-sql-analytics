WITH segments AS (
    SELECT
        hotel_name, deposit_type,
        CASE
            WHEN lead_time < 30 THEN '0-29 days'
            WHEN lead_time < 90 THEN '30-89 days'
            WHEN lead_time < 180 THEN '90-179 days'
            ELSE '180+ days'
        END AS lead_time_band,
        COUNT(*) AS bookings,
        SUM(is_canceled) AS cancellations,
        SUM(gross_booking_value) - SUM(realized_revenue) AS value_lost
    FROM vw_booking_performance
    GROUP BY hotel_name, deposit_type, lead_time_band
)
SELECT
    hotel_name, deposit_type, lead_time_band, bookings, cancellations,
    ROUND(value_lost, 2) AS value_lost,
    ROUND(100.0 * cancellations / NULLIF(bookings, 0), 2) AS cancellation_rate_pct,
    RANK() OVER (PARTITION BY hotel_name ORDER BY 1.0 * cancellations / NULLIF(bookings, 0) DESC) AS risk_rank
FROM segments
WHERE bookings >= 50
ORDER BY hotel_name, risk_rank;
