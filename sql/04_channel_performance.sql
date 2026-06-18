SELECT
    hotel_name, market_segment, distribution_channel,
    COUNT(*) AS bookings,
    SUM(is_canceled) AS cancellations,
    ROUND(100.0 * SUM(is_canceled) / NULLIF(COUNT(*), 0), 2) AS cancellation_rate_pct,
    ROUND(AVG(CASE WHEN is_canceled = 0 THEN adr END), 2) AS realized_adr,
    ROUND(SUM(realized_revenue), 2) AS realized_revenue,
    ROUND(100.0 * SUM(realized_revenue) /
        NULLIF(SUM(SUM(realized_revenue)) OVER (PARTITION BY hotel_name), 0), 2) AS hotel_revenue_share_pct
FROM vw_booking_performance
GROUP BY hotel_name, market_segment, distribution_channel
ORDER BY hotel_name, realized_revenue DESC;

