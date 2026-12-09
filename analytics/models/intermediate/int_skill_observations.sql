
WITH job_skill AS (
    SELECT * 
    FROM {{ ref ("stg_job_skills") }}
)

SELECT
    skill_id,
    COUNT(DISTINCT job_id) AS posting_with_skill
FROM job_skill
GROUP BY skill_id;