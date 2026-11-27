# Power BI Setup Guide — Student Placement Dashboard

How to connect Power BI Desktop to the Snowflake views behind this project
and rebuild the 3-page dashboard (`Student_Placement_Dashboard.pbix`).

---

## 1. Prerequisites

- Power BI Desktop
- A Snowflake account where `student_placement_analysis.sql` has been run,
  creating database `LEARN_SF`, schema `POWERBI_VIEWS`
- Python 3.8+ with matplotlib (only needed for the notebook charts)

## 2. Create the Snowflake views

Run `student_placement_analysis.sql`, then create the reporting views in
schema `LEARN_SF.POWERBI_VIEWS`:

| View | Purpose |
|------|---------|
| `VW_OVERVIEW_KPIS` | Top-line KPI cards |
| `VW_PLACEMENT_BY_DEMOGRAPHICS` | Sliceable demographic breakdowns |
| `VW_SALARY_DRIVERS` | Regression slopes per factor |
| `VW_COMPANY_ANALYSIS` | Company × Work Mode + quality index |
| `VW_STUDENT_DETAIL` | Full fact table with pre-computed segments |

## 3. Connect Power BI to Snowflake

1. **Get Data → Snowflake**
2. Server: `<your-account>.snowflakecomputing.com`
3. Warehouse: `COMPUTE_WH`
4. Database: `LEARN_SF`
5. Import `VW_STUDENT_DETAIL` (Import mode). Add the other views as needed
   for the KPI and driver pages.

## 4. Core DAX measures

Create these measures on the `VW_STUDENT_DETAIL` table:

```dax
Placed Students =
CALCULATE ( COUNTROWS ( VW_STUDENT_DETAIL ), VW_STUDENT_DETAIL[PLACEMENT_STATUS] = "Placed" )

Placement Rate % =
DIVIDE ( [Placed Students], COUNTROWS ( VW_STUDENT_DETAIL ) ) * 100

Avg Salary (Placed) =
CALCULATE ( AVERAGE ( VW_STUDENT_DETAIL[SALARY_LPA] ), VW_STUDENT_DETAIL[PLACEMENT_STATUS] = "Placed" )

Median Salary (Placed) =
CALCULATE ( MEDIAN ( VW_STUDENT_DETAIL[SALARY_LPA] ), VW_STUDENT_DETAIL[PLACEMENT_STATUS] = "Placed" )

Avg Offers =
AVERAGE ( VW_STUDENT_DETAIL[OFFER_COUNT] )
```

Format: Placement Rate % to 1 decimal; salaries in LPA to 2 decimals.

## 5. Page layouts

### Page 1 — Executive Overview
- KPI cards: Total Students, Placed Students, Placement Rate %, Avg Salary (Placed)
- Bar chart: placement rate by `BRANCH`
- Column chart: salary drivers from `VW_SALARY_DRIVERS`
- Donut: placements by `COMPANY_TYPE`

### Page 2 — Segments & Profiles
- Matrix: lifestyle archetype (from the notebook/SQL segmentation) × placement rate
- Scatter: `CGPA` vs `SALARY_LPA`, sized by `OFFER_COUNT`
- Bar: AI readiness segment × placement rate

### Page 3 — Risk Deep-Dive
- Matrix: quality index by company × work mode (from `VW_COMPANY_ANALYSIS`)
- Waterfall: salary decomposition (base → CGPA effect → DSA effect → offers effect)
- Table: highest-risk segments (high layoff-risk score, long joining delay)

## 6. Slicers (add to every page, synced)

`COLLEGE_TIER` · `BRANCH` · `GENDER` · `CITY_TIER` · `WORK_MODE` · `COMPANY_TYPE`

## 7. Conditional formatting

- Placement Rate %: red < 50%, amber 50–75%, green > 75%
- Quality index matrix: background gradient from low (light) to high (dark)
- Salary bars: data bars on the salary decomposition table

## 8. Refresh

The dataset is static (25,000 records). After re-running the SQL or
recreating the views, use **Refresh** in Power BI Desktop and re-publish.
