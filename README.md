# Exploratory Data Analysis w/ SQL: Job Market Analytics

![project overview](./imgs/1_1_Project1_EDA.png)

A SQL project analyzing the data engineer job market using real world job posting data. It demonstrates my ability to **write production-quality analytical SQL, design efficient queries, and turn business questions into data-driven insights**.


##  Executive Summary (For Hiring Managers)

- ✅ **Project scope:** Built **3 analytical queries** that answer key questions about the data engineer job market
- ✅ **Data modeling:** Used **multi-table joins** across fact and dimension tables to extract insights
- ✅ **Analytics:** Applied **aggregations, filtering, and sorting** to find top skills by demand, salary, and overall value
- ✅ **Outcomes:** Delivered **actionable insights** on SQL/Python dominance, cloud trends, and salary patterns


## Project Structure
 
```
sql_data_engineering_projects/
├── projects/
│   └── 1_EDA/
│       ├── 01_top_demanded_skills.sql
│       ├── 02_top_paying_skills.sql
│       ├── 03_optimal_skills.sql
│       └── README.md
└── imgs/
    └── 1_1_Project1_EDA.png
```
 
---
 
## The 3 Analytical Questions
 
### 1. What are the most in-demand skills for data engineers?
 
**Focus:** Hungary job market  
**Approach:** Joined job postings with skills dimension tables, counted skill occurrences across all data engineer roles, ranked by demand.
 
```sql
SELECT 
    sd.skills,
    COUNT(jpf.*) AS demand_count
FROM job_postings_fact AS jpf
INNER JOIN skills_job_dim AS sjd USING(job_id)
INNER JOIN skills_dim AS sd USING(skill_id)
WHERE
    jpf.job_title_short = 'Data Engineer'
    AND jpf.job_location = 'Hungary'
GROUP BY sd.skills
ORDER BY demand_count DESC
LIMIT 10;
```
 
**Results:**
 
| Skill | Demand Count |
|-------|-------------|
| python | 87 |
| sql | 84 |
| azure | 53 |
| aws | 40 |
| kafka | 30 |
| spark | 30 |
| java | 25 |
| databricks | 23 |
| docker | 21 |
| gcp | 21 |
 
**Key insight:** Python and SQL are the clear foundation — appearing in nearly every job posting. Cloud platforms (Azure, AWS, GCP) dominate the next tier, confirming the industry's shift to cloud-native data infrastructure.
 
---
 
### 2. What are the highest-paying skills for data engineers in Hungary?
 
**Focus:** Median salary per skill (filtered to skills with >15 postings for statistical reliability)  
**Approach:** Used `MEDIAN()` aggregation to avoid outlier distortion, and added a `HAVING` clause to exclude rarely-listed skills.
 
```sql
SELECT 
    sd.skills,
    ROUND(MEDIAN(jpf.salary_year_avg), 0) AS median_salary,
    COUNT(jpf.*) AS demand_count
FROM job_postings_fact AS jpf
INNER JOIN skills_job_dim AS sjd USING(job_id)
INNER JOIN skills_dim AS sd USING(skill_id)
WHERE
    jpf.job_title_short = 'Data Engineer'
    AND jpf.job_location = 'Hungary'
GROUP BY sd.skills
HAVING COUNT(jpf.*) > 15
ORDER BY median_salary DESC
LIMIT 10;
```
 
**Results:**
 
| Skill | Median Salary | Demand Count |
|-------|--------------|-------------|
| java | $147,500 | 25 |
| oracle | $147,500 | 18 |
| sql | $98,283 | 84 |
| python | $98,283 | 87 |
| gitlab | $97,864 | 18 |
| hadoop | $97,444 | 20 |
| kafka | $97,444 | 30 |
| aws | NULL | 40 |
| docker | NULL | 21 |
| databricks | NULL | 23 |
 
**Key insight:** Java and Oracle command the highest salaries (~$147K), likely tied to enterprise and legacy system roles. SQL and Python offer strong salaries ($98K) at much higher volume. The NULL salary entries for AWS, Docker, and Databricks likely reflect salary-undisclosed postings.
 
---
 
### 3. What are the most optimal skills — balancing demand and salary?
 
**Focus:** Remote data engineer roles with disclosed salaries (global market)  
**Approach:** Combined median salary with a log-transformed demand count into a composite `optimal_score`, weighting high-demand and high-paying skills fairly without letting outliers dominate.
 
```sql
SELECT 
    sd.skills,
    ROUND(MEDIAN(jpf.salary_year_avg), 0) AS median_salary,
    ROUND(LN(COUNT(jpf.*)), 1) AS ln_demand_count,
    ROUND((MEDIAN(jpf.salary_year_avg) * LN(COUNT(jpf.*))) / 1_000_000, 2) AS optimal_score
FROM job_postings_fact AS jpf
INNER JOIN skills_job_dim AS sjd USING(job_id)
INNER JOIN skills_dim AS sd USING(skill_id)
WHERE
    jpf.job_title_short = 'Data Engineer'
    AND jpf.job_work_from_home = True
    AND jpf.salary_year_avg IS NOT NULL
GROUP BY sd.skills
HAVING COUNT(jpf.*) > 15
ORDER BY optimal_score DESC
LIMIT 10;
```
 
**Results:**
 
| Skill | Median Salary | ln(demand) | Optimal Score |
|-------|--------------|------------|--------------|
| terraform | $184,000 | 5.3 | 0.97 |
| python | $135,000 | 7.0 | 0.95 |
| aws | $137,320 | 6.7 | 0.91 |
| sql | $130,000 | 7.0 | 0.91 |
| airflow | $150,000 | 6.0 | 0.89 |
| spark | $140,000 | 6.2 | 0.87 |
| kafka | $145,000 | 5.7 | 0.82 |
| snowflake | $135,500 | 6.1 | 0.82 |
| azure | $128,000 | 6.2 | 0.79 |
| java | $135,000 | 5.7 | 0.77 |
 
**Key insight:** Terraform tops the ranking with the highest salary in the set ($184K), but Python and SQL offer a nearly equivalent optimal score with 7x the demand — making them the safest and highest-ROI skills to master first. Airflow, Spark, and Kafka are strong secondary targets for data pipeline roles.
 
---
 
## Technical Highlights
 
- **Multi-table joins:** All queries join across `job_postings_fact`, `skills_job_dim`, and `skills_dim` using `USING()` syntax for clean, readable joins
- **Aggregate functions:** Used `COUNT()` and `MEDIAN()` with `GROUP BY` and `HAVING` for demand and salary analysis
- **Log transformation:** Applied `LN()` to demand count in query 3 to create a balanced composite score that prevents high-frequency skills from completely drowning out high-salary ones
- **Filtering strategy:** Used `WHERE` for row-level filters and `HAVING` for post-aggregation filtering to ensure statistical reliability (minimum 15 job postings)
---
 
## Tools Used
 
- **SQL dialect:** DuckDB
- **Database:** Job postings dataset with fact/dimension schema
- **Editor:** VS Code with SQL extensions
---
 
## Key Takeaways
 
1. **Python + SQL are non-negotiable** — highest demand in Hungary and top optimal scores globally
2. **Cloud is the second layer** — Azure, AWS, and GCP together appear in ~114 Hungary postings
3. **Infrastructure skills command a premium** — Terraform ($184K) and Kafka ($145K) pay well and are increasingly expected in senior roles
4. **Orchestration tools matter** — Airflow's strong optimal score reflects the industry's need for pipeline scheduling beyond just data transformation