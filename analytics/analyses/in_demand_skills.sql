WITH job_postings AS (
    SELECT * 
    FROM {{ ref('fct_job_postings') }}
    {% if var('job_title', none) %}
    WHERE search_term = '{{ var("job_title") }}'
    {% endif %}
),

skill AS (
    SELECT *
    FROM {{ ref('dim_skill') }}
),

bridge AS (
    SELECT *
    FROM {{ ref('bridge_job_skills') }}
)

SELECT
    display_name,
    category,
    COUNT(DISTINCT job_id) AS demand_count,
    ROUND(COUNT(DISTINCT job_id) / (SELECT COUNT(DISTINCT job_id) FROM job_postings) * 100.0, 1) AS demand_pct
FROM bridge 
INNER JOIN skill USING (skill_id)
INNER JOIN job_postings USING (job_id)
GROUP BY display_name, category
ORDER BY demand_count DESC
