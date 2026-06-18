WITH country_revenue AS (
    SELECT
        country, COUNT(*) AS bookings, SUM(is_canceled) AS cancellations,
        SUM(realized_revenue) AS revenue
    FROM fact_booking
    GROUP BY country
), ranked AS (
    SELECT
        *, SUM(revenue) OVER () AS total_revenue,
        ROW_NUMBER() OVER (ORDER BY revenue DESC) AS revenue_rank
    FROM country_revenue
)
SELECT
    country, bookings,
    ROUND(100.0 * cancellations / NULLIF(bookings, 0), 2) AS cancellation_rate_pct,
    ROUND(revenue, 2) AS revenue,
    ROUND(100.0 * revenue / NULLIF(total_revenue, 0), 2) AS revenue_share_pct,
    revenue_rank
FROM ranked
ORDER BY revenue_rank;

