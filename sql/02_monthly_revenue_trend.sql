WITH monthly AS (
    SELECT
        year_month,
        COUNT(*) AS bookings,
        SUM(is_canceled) AS cancellations,
        SUM(realized_revenue) AS revenue
    FROM vw_booking_performance
    GROUP BY year_month
)
SELECT
    year_month, bookings, cancellations,
    ROUND(100.0 * cancellations / NULLIF(bookings, 0), 2) AS cancellation_rate_pct,
    ROUND(revenue, 2) AS revenue,
    ROUND(LAG(revenue) OVER (ORDER BY year_month), 2) AS prior_month_revenue,
    ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY year_month)) /
        NULLIF(LAG(revenue) OVER (ORDER BY year_month), 0), 2) AS month_over_month_pct,
    ROUND(AVG(revenue) OVER (ORDER BY year_month ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 2) AS rolling_3m_revenue
FROM monthly
ORDER BY year_month;

