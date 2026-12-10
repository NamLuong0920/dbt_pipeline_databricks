{% set extension_keywords = [
    "No degree mentioned",
    "Paid time off",
    "Dental insurance",
    "Health insurance"
]%}


WITH sources AS (
    SELECT * 
    FROM {{ source('jobs', 'raw_job_postings') }}
    WHERE error IS NOT TRUE
    AND job_id IS NOT NULL
),

parsed AS (
    SELECT 
        job_id,
        job_title,
        company_name,
        job_location,
        job_via,
        job_posted_at,
        job_salary,
        job_schedule_type,
        job_work_from_home,
        FROM_JSON(job_extensions_raw, 'array<string>') AS job_extensions,
        search_time,
        search_date,
        search_term,
        search_location
    FROM sources
),

cleaned AS (
    SELECT 
        job_id,
        job_title,
        TRIM(company_name) AS company_name,
        job_location,
        REGEXP_REPLACE(job_via, '^via', '') AS source_platform,
        job_posted_at,
        job_schedule_type,
        job_salary,
        {{ parse_salary('min') }} AS salary_min,
        {{ parse_salary('max') }} AS salary_max,
        ({{ parse_salary('min') }} + {{ parse_salary('max') }}) / 2 AS salary_avg,
        NULLIF(REGEXP_EXTRACT(job_salary, 'an? (year|month|week|day|hour|minute|second)$', 1), '') AS salary_frequency,
        COALESCE(NULLIF(TRIM(REGEXP_EXTRACT(job_salary, '(^[^0-9]+)', 1)), ''), 'USD') AS salary_currency,
        job_work_from_home,
        search_time AS searched_at,
        search_date,
        search_term,
        search_location,
        {% for keyword in extension_keywords -%}
        ARRAY_CONTAINS(job_extensions, "{{ keyword }}") AS has_{{ slugify(keyword) }}
        {{- "," if not loop.last else "" }}
        {% endfor %}
    FROM parsed
)

SELECT * 
FROM cleaned;
