-- Fact table for NYPD complaints
-- Grain: one row per NYPD complaint.

WITH stg_nypd AS (
    SELECT * FROM {{ ref('stg_nypd_complaints') }}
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

dim_offense_law AS (
    SELECT * FROM {{ ref('dim_offense_law') }}
),

fact_nypd AS (
    SELECT
        s.complaint_id,
        COALESCE(d.date_key, '-1') AS incident_date_key,
        COALESCE(
            CAST(t.time_key AS STRING),
            '-1'
        ) AS time_key,
        COALESCE(l.location_key, '-1') AS location_key,
        COALESCE(o.offense_law_key, '-1') AS offense_law_key,
        s.incident_date,
        s.reported_date,
        1 AS complaint_count
    FROM stg_nypd AS s
    LEFT JOIN dim_date AS d
        ON s.incident_date = d.full_date
    LEFT JOIN dim_time AS t
        ON SAFE_CAST(SUBSTR(TRIM(CAST(s.incident_time AS STRING)), 1, 2) AS INT64) = t.hour_24
    LEFT JOIN dim_location AS l
        ON s.borough = l.borough
        AND l.zip IS NULL
    LEFT JOIN dim_offense_law AS o
        ON s.crime_type = o.crime_type
        AND s.severity = o.severity
)

SELECT * FROM fact_nypd