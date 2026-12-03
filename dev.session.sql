SELECT COUNT(*) FROM dev.default_staging.stg_job_skills;
SELECT COUNT(*) FROM dev.default_staging.stg_job_postings;

SELECT * FROM dev.default_staging.stg_job_postings LIMIT 10;
SELECT * FROM dev.default_staging.stg_job_skills LIMIT 10;


SELECT column_name, comment
FROM dev.information_schema.columns
where table_schema = 'default_staging' and table_name = 'stg_job_postings';