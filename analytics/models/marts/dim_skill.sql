WITH skill_categories AS (
    SELECT * 
    FROM {{ ref("skill_categories") }}
),

observation AS (
    SELECT * 
    FROM {{ ref("int_skill_observations") }}
)

SELECT 
    sc.skill_id,
    display_name,
    category,
    subcategory,
    COALESCE(posting_with_skill, 0) AS postings_with_skill
FROM skill_categories sc
LEFT JOIN observation o
    ON sc.skill_id = o.skill_id