-- Clean and standardize NYPD Complaint Data (Year-To-Date)
-- One row per complaint

WITH source AS (
   SELECT * FROM {{ source('raw', 'source_nypd_complaint_data_ytd') }}
),

cleaned AS (
   SELECT
       -- Identifiers
       CAST(cmplnt_num AS STRING) AS complaint_id,

       -- Date/Time (handles both TIMESTAMP/DATE columns and ISO timestamp strings)
       DATE(SAFE_CAST(cmplnt_fr_dt AS TIMESTAMP)) AS incident_date,
       CAST(cmplnt_fr_tm AS STRING) AS incident_time,
       DATE(SAFE_CAST(rpt_dt AS TIMESTAMP)) AS reported_date,

       -- Crime details
       CAST(ofns_desc AS STRING) AS crime_type,
       UPPER(TRIM(CAST(law_cat_cd AS STRING))) AS severity,

       -- Location
       CASE
           WHEN UPPER(TRIM(boro_nm)) IN ('MANHATTAN', 'NEW YORK COUNTY') THEN 'Manhattan'
           WHEN UPPER(TRIM(boro_nm)) IN ('BRONX', 'THE BRONX') THEN 'Bronx'
           WHEN UPPER(TRIM(boro_nm)) IN ('BROOKLYN', 'KINGS COUNTY') THEN 'Brooklyn'
           WHEN UPPER(TRIM(boro_nm)) IN ('QUEENS', 'QUEEN', 'QUEENS COUNTY') THEN 'Queens'
           WHEN UPPER(TRIM(boro_nm)) IN ('STATEN ISLAND', 'RICHMOND COUNTY') THEN 'Staten Island'
           ELSE 'UNKNOWN or CITYWIDE'
       END AS borough,

       SAFE_CAST(latitude AS DECIMAL) AS latitude,
       SAFE_CAST(longitude AS DECIMAL) AS longitude,

       -- Metadata
       CURRENT_TIMESTAMP() AS _stg_loaded_at

   FROM source

   -- Filters
   WHERE cmplnt_num IS NOT NULL
     AND DATE(SAFE_CAST(cmplnt_fr_dt AS TIMESTAMP)) IS NOT NULL
     AND DATE(SAFE_CAST(cmplnt_fr_dt AS TIMESTAMP)) >= DATE_SUB(CURRENT_DATE(), INTERVAL 7 YEAR)
     AND boro_nm IS NOT NULL

   -- Deduplicate
   QUALIFY ROW_NUMBER() OVER (
       PARTITION BY cmplnt_num
       ORDER BY SAFE_CAST(rpt_dt AS TIMESTAMP) DESC
   ) = 1
)

SELECT * FROM cleaned