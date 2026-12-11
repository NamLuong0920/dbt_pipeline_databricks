{{ config(severity = 'warn') }}

SELECT
    job_id, 
    search_term,
    job_title,
    salary_min,
    salary_max,
    salary_frequency,
    salary_currency
FROM dev.staging.stg_job_postings
WHERE 
    salary_frequency = 'year' AND
    COALESCE (salary_max, salary_min) >= 1000000 AND
    salary_currency = 'USD'