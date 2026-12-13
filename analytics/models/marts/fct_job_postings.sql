{{
    config(
        materialized='incremental',
        incremental_strategy='merge',
        unique_key='job_id'
    )
}}


WITH job_postings AS (
    SELECT * 
    FROM {{ ref("stg_job_postings") }}
)

SELECT
    job_id,
    job_title,
    company_name,
    job_location,
    source_platform,
    salary_min,
    salary_max,
    salary_avg,
    salary_frequency,
    salary_currency,
    job_schedule_type,
    job_work_from_home,
    search_date,
    search_term,
    has_no_degree_mentioned,
    has_paid_time_off,
    has_dental_insurance,
    has_health_insurance
FROM job_postings


{% if is_incremental() %}

  -- this filter will only be applied on an incremental run
  -- (uses >= to include records whose timestamp occurred since the last run of this model)
  -- (If event_time is NULL or the table is truncated, the condition will always be true and load all records)
WHERE search_date > (SELECT MAX(search_date) FROM {{ this }})

{% endif %}


QUALIFY ROW_NUMBER() OVER (
    PARTITION BY job_id
    ORDER BY searched_at DESC
) = 1


