SELECT 'duplicate_booking_id' AS check_name, COUNT(*) - COUNT(DISTINCT booking_id) AS failed_rows FROM fact_booking
UNION ALL
SELECT 'invalid_cancel_flag', COUNT(*) FROM fact_booking WHERE is_canceled NOT IN (0, 1)
UNION ALL
SELECT 'negative_lead_time', COUNT(*) FROM fact_booking WHERE lead_time < 0
UNION ALL
SELECT 'negative_adr', COUNT(*) FROM fact_booking WHERE adr < 0
UNION ALL
SELECT 'orphan_hotel_key', COUNT(*) FROM fact_booking f LEFT JOIN dim_hotel h ON h.hotel_key = f.hotel_key WHERE h.hotel_key IS NULL
UNION ALL
SELECT 'orphan_channel_key', COUNT(*) FROM fact_booking f LEFT JOIN dim_channel c ON c.channel_key = f.channel_key WHERE c.channel_key IS NULL
UNION ALL
SELECT 'orphan_date_key', COUNT(*) FROM fact_booking f LEFT JOIN dim_arrival_date d ON d.date_key = f.date_key WHERE d.date_key IS NULL;

