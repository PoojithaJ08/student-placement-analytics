----------------------------------------------------------------------
-- STUDENT PLACEMENT: SENIOR ANALYST DEEP-DIVE
-- Table: LEARN_SF.PUBLIC."STUDENTSPLACEMENT "
-- Rows: 25,000 | Columns: 44
----------------------------------------------------------------------

----------------------------------------------------------------------
-- 1. PLACEMENT YIELD OPTIMIZATION
--    Minimum viable profile that maximizes placement probability
----------------------------------------------------------------------

WITH profile_buckets AS (
    SELECT
        CASE WHEN CGPA >= 7.5 THEN 'High' WHEN CGPA >= 6.0 THEN 'Mid' ELSE 'Low' END AS cgpa_band,
        CASE WHEN DSA_PROBLEMS_SOLVED >= 500 THEN 'Strong' WHEN DSA_PROBLEMS_SOLVED >= 200 THEN 'Moderate' ELSE 'Weak' END AS dsa_band,
        CASE WHEN INTERNSHIPS_COMPLETED >= 2 THEN '2+' WHEN INTERNSHIPS_COMPLETED = 1 THEN '1' ELSE '0' END AS internship_band,
        CASE WHEN DEVELOPMENT_PROJECTS_COUNT + AI_ML_PROJECTS >= 4 THEN 'High' WHEN DEVELOPMENT_PROJECTS_COUNT + AI_ML_PROJECTS >= 2 THEN 'Mid' ELSE 'Low' END AS project_band,
        PLACEMENT_STATUS
    FROM "LEARN_SF"."PUBLIC"."STUDENTSPLACEMENT "
)
SELECT
    cgpa_band,
    dsa_band,
    internship_band,
    project_band,
    COUNT(*) AS students,
    SUM(CASE WHEN PLACEMENT_STATUS = 'Placed' THEN 1 ELSE 0 END) AS placed,
    ROUND(100.0 * SUM(CASE WHEN PLACEMENT_STATUS = 'Placed' THEN 1 ELSE 0 END) / COUNT(*), 1) AS placement_rate_pct
FROM profile_buckets
GROUP BY 1, 2, 3, 4
HAVING COUNT(*) >= 30
ORDER BY placement_rate_pct DESC
LIMIT 20;


----------------------------------------------------------------------
-- 2. SALARY DECOMPOSITION
--    Marginal salary lift per lever (placed students only)
----------------------------------------------------------------------

SELECT
    'CGPA (per +1.0)' AS factor,
    ROUND(REGR_SLOPE(SALARY_LPA, CGPA), 2) AS marginal_lift_lpa
FROM "LEARN_SF"."PUBLIC"."STUDENTSPLACEMENT "
WHERE PLACEMENT_STATUS = 'Placed'

UNION ALL

SELECT
    'DSA Problems (per +100)',
    ROUND(REGR_SLOPE(SALARY_LPA, DSA_PROBLEMS_SOLVED) * 100, 2)
FROM "LEARN_SF"."PUBLIC"."STUDENTSPLACEMENT "
WHERE PLACEMENT_STATUS = 'Placed'

UNION ALL

SELECT
    'Internships (per +1)',
    ROUND(REGR_SLOPE(SALARY_LPA, INTERNSHIPS_COMPLETED), 2)
FROM "LEARN_SF"."PUBLIC"."STUDENTSPLACEMENT "
WHERE PLACEMENT_STATUS = 'Placed'

UNION ALL

SELECT
    'Dev Projects (per +1)',
    ROUND(REGR_SLOPE(SALARY_LPA, DEVELOPMENT_PROJECTS_COUNT), 2)
FROM "LEARN_SF"."PUBLIC"."STUDENTSPLACEMENT "
WHERE PLACEMENT_STATUS = 'Placed'

UNION ALL

SELECT
    'AI/ML Projects (per +1)',
    ROUND(REGR_SLOPE(SALARY_LPA, AI_ML_PROJECTS), 2)
FROM "LEARN_SF"."PUBLIC"."STUDENTSPLACEMENT "
WHERE PLACEMENT_STATUS = 'Placed'

UNION ALL

SELECT
    'Communication Skills (per +10)',
    ROUND(REGR_SLOPE(SALARY_LPA, COMMUNICATION_SKILLS) * 10, 2)
FROM "LEARN_SF"."PUBLIC"."STUDENTSPLACEMENT "
WHERE PLACEMENT_STATUS = 'Placed'

UNION ALL

SELECT
    'Mock Interview Score (per +10)',
    ROUND(REGR_SLOPE(SALARY_LPA, MOCK_INTERVIEW_SCORE) * 10, 2)
FROM "LEARN_SF"."PUBLIC"."STUDENTSPLACEMENT "
WHERE PLACEMENT_STATUS = 'Placed'

ORDER BY marginal_lift_lpa DESC;


----------------------------------------------------------------------
-- 3. SUPPLY-DEMAND MISMATCH
--    Branch × Company Type distribution — where's the gap?
----------------------------------------------------------------------

SELECT
    BRANCH,
    COMPANY_TYPE,
    COUNT(*) AS placed_count,
    ROUND(AVG(SALARY_LPA), 2) AS avg_salary_lpa,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (PARTITION BY BRANCH), 1) AS pct_within_branch
FROM "LEARN_SF"."PUBLIC"."STUDENTSPLACEMENT "
WHERE PLACEMENT_STATUS = 'Placed'
GROUP BY 1, 2
ORDER BY BRANCH, placed_count DESC;


----------------------------------------------------------------------
-- 4. RISK-ADJUSTED PLACEMENT QUALITY INDEX
--    Salary penalized by layoff risk and joining delay
----------------------------------------------------------------------

SELECT
    COMPANY_TYPE,
    WORK_MODE,
    COUNT(*) AS n,
    ROUND(AVG(SALARY_LPA), 2) AS avg_salary,
    ROUND(AVG(LAYOFFS_RISK_SCORE), 1) AS avg_layoff_risk,
    ROUND(AVG(JOINING_DELAY_MONTHS), 1) AS avg_join_delay_months,
    ROUND(AVG(SALARY_LPA) * (1 - AVG(LAYOFFS_RISK_SCORE)/100.0) * (1 - LEAST(AVG(JOINING_DELAY_MONTHS), 6)/12.0), 2) AS risk_adj_quality_index
FROM "LEARN_SF"."PUBLIC"."STUDENTSPLACEMENT "
WHERE PLACEMENT_STATUS = 'Placed'
GROUP BY 1, 2
ORDER BY risk_adj_quality_index DESC;


----------------------------------------------------------------------
-- 5. BEHAVIORAL SEGMENTATION (Lifestyle Clustering Proxy)
--    Quintile-based archetypes via lifestyle signals
----------------------------------------------------------------------

WITH lifestyle AS (
    SELECT
        STUDENT_ID,
        PLACEMENT_STATUS,
        SALARY_LPA,
        CASE
            WHEN STUDY_HOURS_DAILY >= 8 AND STRESS_LEVEL >= 60 THEN 'Grinder (High Study + High Stress)'
            WHEN STUDY_HOURS_DAILY >= 8 AND STRESS_LEVEL < 40 THEN 'Zen Achiever (High Study + Low Stress)'
            WHEN GAMING_HOURS >= 3 AND SCREEN_TIME >= 8 THEN 'Digital Native (High Screen + Gaming)'
            WHEN GYM_FREQUENCY >= 4 AND SLEEP_HOURS >= 7 THEN 'Balanced Athlete'
            WHEN BURNOUT_SCORE >= 70 THEN 'Burnout Risk'
            ELSE 'Average'
        END AS archetype
    FROM "LEARN_SF"."PUBLIC"."STUDENTSPLACEMENT "
)
SELECT
    archetype,
    COUNT(*) AS students,
    ROUND(100.0 * SUM(CASE WHEN PLACEMENT_STATUS = 'Placed' THEN 1 ELSE 0 END) / COUNT(*), 1) AS placement_rate_pct,
    ROUND(AVG(CASE WHEN PLACEMENT_STATUS = 'Placed' THEN SALARY_LPA END), 2) AS avg_salary_placed
FROM lifestyle
GROUP BY 1
ORDER BY placement_rate_pct DESC;


----------------------------------------------------------------------
-- 6. AI READINESS vs. AI ANXIETY PARADOX
--    Are skilled students also the most anxious?
----------------------------------------------------------------------

SELECT
    CASE
        WHEN AI_TOOL_USAGE_FREQUENCY >= 70 AND AI_FEAR_SCORE >= 60 THEN 'Skilled + Anxious'
        WHEN AI_TOOL_USAGE_FREQUENCY >= 70 AND AI_FEAR_SCORE < 40 THEN 'Skilled + Confident'
        WHEN AI_TOOL_USAGE_FREQUENCY < 30 AND AI_FEAR_SCORE >= 60 THEN 'Low-Use + Anxious'
        WHEN AI_TOOL_USAGE_FREQUENCY < 30 AND AI_FEAR_SCORE < 40 THEN 'Low-Use + Confident'
        ELSE 'Middle Ground'
    END AS ai_segment,
    COUNT(*) AS n,
    ROUND(AVG(SALARY_LPA), 2) AS avg_salary,
    ROUND(AVG(ADAPTABILITY_SCORE), 1) AS avg_adaptability,
    ROUND(100.0 * SUM(CASE WHEN PLACEMENT_STATUS = 'Placed' THEN 1 ELSE 0 END) / COUNT(*), 1) AS placement_rate_pct,
    ROUND(AVG(PROMPT_ENGINEERING_SKILL), 1) AS avg_prompt_skill
FROM "LEARN_SF"."PUBLIC"."STUDENTSPLACEMENT "
GROUP BY 1
ORDER BY placement_rate_pct DESC;


----------------------------------------------------------------------
-- 7. INSTITUTIONAL ROI
--    Tier 2/3 colleges punching above their weight — what's different?
----------------------------------------------------------------------

WITH college_stats AS (
    SELECT
        COLLEGE_TIER,
        BRANCH,
        COUNT(*) AS total_students,
        ROUND(100.0 * SUM(CASE WHEN PLACEMENT_STATUS = 'Placed' THEN 1 ELSE 0 END) / COUNT(*), 1) AS placement_rate,
        ROUND(AVG(CASE WHEN PLACEMENT_STATUS = 'Placed' THEN SALARY_LPA END), 2) AS avg_salary,
        ROUND(AVG(ATTENDANCE_PERCENTAGE), 1) AS avg_attendance,
        ROUND(AVG(DEVELOPMENT_PROJECTS_COUNT + AI_ML_PROJECTS), 1) AS avg_total_projects,
        ROUND(AVG(INTERNSHIPS_COMPLETED), 1) AS avg_internships,
        ROUND(AVG(DSA_PROBLEMS_SOLVED), 0) AS avg_dsa,
        ROUND(AVG(HACKATHONS_PARTICIPATED), 1) AS avg_hackathons
    FROM "LEARN_SF"."PUBLIC"."STUDENTSPLACEMENT "
    GROUP BY 1, 2
)
SELECT *
FROM college_stats
WHERE total_students >= 50
ORDER BY COLLEGE_TIER, placement_rate DESC;


----------------------------------------------------------------------
-- 8. OFFER MULTIPLICITY & NEGOTIATION POWER
--    Does having multiple offers translate to better salary?
----------------------------------------------------------------------

SELECT
    OFFER_COUNT,
    COUNT(*) AS students,
    ROUND(AVG(SALARY_LPA), 2) AS avg_salary_lpa,
    ROUND(MEDIAN(SALARY_LPA), 2) AS median_salary_lpa,
    ROUND(AVG(SALARY_LPA) - LAG(AVG(SALARY_LPA)) OVER (ORDER BY OFFER_COUNT), 2) AS incremental_salary_lift,
    ROUND(AVG(INTERVIEW_ROUNDS_CLEARED), 1) AS avg_rounds_cleared,
    ROUND(AVG(COMMUNICATION_SKILLS), 1) AS avg_comm_skills,
    ROUND(AVG(MOCK_INTERVIEW_SCORE), 1) AS avg_mock_score
FROM "LEARN_SF"."PUBLIC"."STUDENTSPLACEMENT "
WHERE PLACEMENT_STATUS = 'Placed'
GROUP BY OFFER_COUNT
ORDER BY OFFER_COUNT;
