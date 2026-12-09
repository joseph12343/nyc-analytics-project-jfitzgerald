-- Offense and law dimension for NYPD complaints
-- Grain: one row per distinct crime_type and severity.

WITH stg_nypd AS (
    SELECT * FROM {{ ref('stg_nypd_complaints') }}
),

all_offenses AS (
    SELECT DISTINCT
        crime_type,
        severity
    FROM stg_nypd
    WHERE crime_type IS NOT NULL
       OR severity IS NOT NULL
),

offense_dimension AS (
    SELECT
        {{ dbt_utils.generate_surrogate_key([
            'crime_type', 'severity'
        ]) }} AS offense_law_key,
        crime_type,
        severity
    FROM all_offenses
),

null_placeholder AS (
    SELECT
        '-1' AS offense_law_key,
        CAST(NULL AS STRING) AS crime_type,
        CAST(NULL AS STRING) AS severity
)

SELECT * FROM offense_dimension
UNION ALL
SELECT * FROM null_placeholder