WITH hours AS (
    SELECT hour_val
    FROM UNNEST(GENERATE_ARRAY(0, 23)) AS hour_val
),

unknown_row AS (
    SELECT
        -1 AS time_key,
        CAST(NULL AS INT64) AS hour_24,
        'Unknown' AS hour_12_label,
        'Unknown' AS day_part,
        CAST(NULL AS BOOL) AS is_business_hours
),

valid_hours AS (
    SELECT
        hour_val AS time_key,
        hour_val AS hour_24,
        FORMAT_TIME('%I %p', TIME(hour_val, 0, 0)) AS hour_12_label,
        CASE
            WHEN hour_val BETWEEN 6 AND 9 THEN 'Morning Rush'
            WHEN hour_val BETWEEN 10 AND 15 THEN 'Midday'
            WHEN hour_val BETWEEN 16 AND 19 THEN 'Evening Rush'
            WHEN hour_val BETWEEN 20 AND 23 THEN 'Night'
            ELSE 'Overnight'
        END AS day_part,
        (hour_val BETWEEN 9 AND 17) AS is_business_hours
    FROM hours
)

SELECT * FROM valid_hours
UNION ALL
SELECT * FROM unknown_row