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
QUALIFY ROW_NUMBER() OVER (
    PARTITION BY job_id
    ORDER BY searched_at DESC
) = 1