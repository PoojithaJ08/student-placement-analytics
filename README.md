# Student Placement Analytics

> Strategic analysis of 25,000 student placement records — uncovering what drives placement, salary, and career quality.

![Snowflake](https://img.shields.io/badge/Snowflake-29B5E8?style=flat&logo=snowflake&logoColor=white)
![Power BI](https://img.shields.io/badge/Power%20BI-F2C811?style=flat&logo=powerbi&logoColor=black)
![Python](https://img.shields.io/badge/Python-3776AB?style=flat&logo=python&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-4479A1?style=flat&logo=postgresql&logoColor=white)

---

## Table of Contents

- [Overview](#overview)
- [Key Findings](#key-findings)
- [Project Structure](#project-structure)
- [Analyses](#analyses)
- [Tech Stack](#tech-stack)
- [Setup](#setup)
- [Dataset Schema](#dataset-schema)
- [SQL Techniques](#sql-techniques)
- [Power BI Dashboard](#power-bi-dashboard)
- [License](#license)

---

## Overview

This project performs 8 strategic analyses on a student placement dataset (25,000 records, 44 features) covering demographics, academics, skills, lifestyle, AI readiness, and placement outcomes.

The goal: move beyond basic "who got placed?" reporting into **actionable insights** — minimum viable profiles, salary decomposition, risk-adjusted quality scoring, and behavioral segmentation.

---

## Key Findings

| Finding | Insight |
|---------|---------|
| Minimum Viable Profile | CGPA ≥ 7.5 + DSA ≥ 500 + 2+ internships + 4+ projects → ~100% placement |
| Biggest Salary Lever | CGPA (+2.15 LPA per point), followed by DSA practice (+0.74 per 100 problems) |
| Risk-Adjusted Quality | Not all high-salary roles are equal — layoff risk and joining delays erode value |
| Lifestyle Archetypes | "Grinders" and "Zen Achievers" outperform; "Burnout Risk" underperforms |
| AI Paradox | High AI tool users show similar placement rates regardless of AI fear level |
| Negotiation Power | Multiple offers provide modest salary lift; communication skills are the differentiator |

---

## Project Structure

```
├── student_placement_career_success_dataset.csv  # Dataset: 25,000 records, 44 features
├── student_placement_analysis.sql       # 8 standalone SQL analyses (Snowflake)
├── student_placement_analysis.ipynb     # Snowflake notebook (SQL + Python cells)
├── Student_Placement_Dashboard.pbix     # Power BI dashboard (3 pages)
├── POWERBI_SETUP_GUIDE.md               # Power BI dashboard setup instructions
├── requirements.txt                     # Python dependency for local chart work
├── README.md                            # This file
└── .gitignore                           # Git ignore rules
```

### Snowflake Views (created in `LEARN_SF.POWERBI_VIEWS`)

| View | Purpose |
|------|---------|
| `VW_OVERVIEW_KPIS` | Top-line KPI cards |
| `VW_PLACEMENT_BY_DEMOGRAPHICS` | Sliceable demographic breakdowns |
| `VW_SALARY_DRIVERS` | Regression slopes per factor |
| `VW_COMPANY_ANALYSIS` | Company × Work Mode + quality index |
| `VW_STUDENT_DETAIL` | Full fact table with pre-computed segments |

---

## Analyses

| # | Analysis | Question | Technique |
|---|----------|----------|-----------|
| 1 | Placement Yield Optimization | What's the minimum profile for near-100% placement? | CASE bucketing + HAVING |
| 2 | Salary Decomposition | Which lever gives the most salary lift per unit? | REGR_SLOPE |
| 3 | Supply-Demand Mismatch | Which branches are over/under-represented? | Window functions |
| 4 | Risk-Adjusted Quality Index | Which placements are best after risk penalties? | Composite scoring |
| 5 | Behavioral Segmentation | Do lifestyle archetypes predict outcomes? | Rule-based segmentation |
| 6 | AI Readiness vs. Anxiety | Are skilled students also anxious about AI? | 2×2 matrix |
| 7 | Institutional ROI | What makes Tier 2/3 colleges outperform? | Cross-tab analysis |
| 8 | Offer Multiplicity | Do multiple offers = higher salary? | LAG() incremental lift |

---

## Tech Stack

| Layer | Tool |
|-------|------|
| Data Warehouse | Snowflake (Enterprise Edition) |
| SQL Engine | Snowflake SQL (CTEs, window functions, REGR_SLOPE) |
| Notebook | Snowflake Notebooks (Python + SQL cells) |
| Visualization | matplotlib (notebook), Power BI (dashboard) |
| Data Source | 25,000 student records, 44 features |

---

## Setup

### Prerequisites

- Snowflake account with access to `LEARN_SF` database
- Power BI Desktop (for dashboard)
- Python 3.8+ with matplotlib (for notebook)

### Run SQL Analyses

1. Open `student_placement_analysis.sql` in Snowsight or any SQL client
2. Connect to warehouse `COMPUTE_WH`
3. Select any analysis section and execute

### Run Notebook

1. Open `student_placement_analysis.ipynb` in Snowflake Notebooks
2. Connect to a compute service
3. Run All — SQL cells output DataFrames, Python cells generate charts

### Power BI Dashboard

1. Connect Power BI to Snowflake:
   - Server: `<your-account>.snowflakecomputing.com`
   - Database: `LEARN_SF`
2. Import `VW_STUDENT_DETAIL` from schema `POWERBI_VIEWS`
3. Follow `POWERBI_SETUP_GUIDE.md` for DAX measures, layout, and formatting

---

## Dataset Schema

| Category | Columns |
|----------|---------|
| **Demographics** | STUDENT_ID, AGE, GENDER, STATE, CITY_TIER, FAMILY_INCOME_LPA |
| **Academic** | COLLEGE_TIER, BRANCH, DEGREE, CGPA, BACKLOG_HISTORY, ATTENDANCE_PERCENTAGE |
| **Technical Skills** | PRIMARY_LANGUAGE, DSA_PROBLEMS_SOLVED, GITHUB_REPOS, HACKATHONS_PARTICIPATED, DEVELOPMENT_PROJECTS_COUNT, AI_ML_PROJECTS, INTERNSHIPS_COMPLETED |
| **Soft Skills** | RESUME_SCORE, COMMUNICATION_SKILLS, APTITUDE_SCORE, MOCK_INTERVIEW_SCORE |
| **Lifestyle** | SLEEP_HOURS, SCREEN_TIME, GAMING_HOURS, STUDY_HOURS_DAILY, STRESS_LEVEL, BURNOUT_SCORE, GYM_FREQUENCY, SELF_LEARNING_HOURS, MOTIVATION_LEVEL |
| **AI Readiness** | AI_TOOL_USAGE_FREQUENCY, PROMPT_ENGINEERING_SKILL, AI_FEAR_SCORE, ADAPTABILITY_SCORE |
| **Outcomes** | PLACEMENT_STATUS, COMPANY_TYPE, WORK_MODE, SALARY_LPA, INTERVIEW_ROUNDS_CLEARED, OFFER_COUNT, JOINING_DELAY_MONTHS, LAYOFFS_RISK_SCORE |

---

## SQL Techniques

| Technique | Use Case |
|-----------|----------|
| `WITH` (CTEs) | Readable intermediate datasets |
| `CASE WHEN` | Continuous-to-categorical bucketing |
| `REGR_SLOPE()` | SQL-native simple linear regression |
| `SUM() OVER (PARTITION BY)` | Window functions for within-group percentages |
| `LAG()` | Row-over-row comparison (incremental lift) |
| `HAVING` | Post-aggregation sample size filtering |
| Conditional aggregation | `AVG(CASE WHEN ... THEN x END)` |
| Composite index | Multi-factor scoring with penalty functions |

---

## Power BI Dashboard

Three-page interactive dashboard:

- **Page 1 — Executive Overview:** KPIs, placement by branch, salary drivers, company split
- **Page 2 — Segments & Profiles:** Lifestyle archetypes, AI segments, scatter plots
- **Page 3 — Risk Deep-Dive:** Quality index matrix, salary decomposition waterfall

See [`POWERBI_SETUP_GUIDE.md`](./POWERBI_SETUP_GUIDE.md) for full setup instructions including DAX measures, slicer config, and conditional formatting.

---

## License

MIT License — feel free to use, modify, and distribute.

---

## Author

Built by **Poojitha Krishna Jonnalagadda** — Senior SAP Consultant & Data Engineer
[LinkedIn](https://linkedin.com/in/poojithaj11) · [GitHub](https://github.com/PoojithaJ08)
