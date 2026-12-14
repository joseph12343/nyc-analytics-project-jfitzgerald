-- Fact table for NYC DOT 311 service requests
-- Grain: one row per 311 service request record.

WITH stg_311 AS (
    SELECT * FROM {{ ref('stg_nyc_311_dot') }}
),

dim_date AS (
    SELECT * FROM {{ ref('dim_date') }}
),

dim_time AS (
    SELECT * FROM {{ ref('dim_time') }}
),

dim_location AS (
    SELECT * FROM {{ ref('dim_location') }}
),

dim_complaint_type AS (
    SELECT * FROM {{ ref('dim_complaint_type') }}
),

fact_311 AS (
    SELECT
        ROW_NUMBER() OVER (
            ORDER BY s.created_date, s.borough, s.zip, s.complaint_type
        ) AS request_id,
        COALESCE(d.date_key, '-1') AS created_date_key,
        COALESCE(
            t.time_key,
            CAST(EXTRACT(HOUR FROM CAST(s.created_date AS DATETIME)) AS STRING),
            '-1'
        ) AS time_key,
        COALESCE(l.location_key, '-1') AS location_key,
        COALESCE(c.complaint_type_key, '-1') AS complaint_type_key,
        s.created_date,
        s.closed_date,
        s.status,
        1 AS request_count
    FROM stg_311 AS s
    LEFT JOIN dim_date AS d
        ON CAST(s.created_date AS DATE) = d.full_date
    LEFT JOIN dim_time AS t
        ON SAFE_CAST(EXTRACT(HOUR FROM CAST(s.created_date AS DATETIME)) AS INT64) = t.hour_24
    LEFT JOIN dim_location AS l
        ON s.borough = l.borough
        AND CAST(s.zip AS STRING) = CAST(l.zip AS STRING)
    LEFT JOIN dim_complaint_type AS c
        ON s.complaint_type = c.complaint_type
)

SELECT * FROM fact_311