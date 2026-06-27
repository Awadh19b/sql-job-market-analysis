/*
Question: What are the most optimal skills for data engineers—balancing both demand and salary?
- Create a ranking column that combines demand count and median salary to identify the most valuable skills.
- Focus only on remote Data Engineer positions with specified annual salaries.
- Why?
    - This approach highlights skills that balance market demand and financial reward. It weights core skills appropriately instead of letting rare, outlier skills distort the results.
    - The natural log transformation ensures that both high-salary and widely in-demand skills surface as the most practical and valuable to learn for data engineering careers.
*/


select 
    sd.skills,
    round(median(jpf.salary_year_avg), 0) as median_salary,
    round(ln(count(jpf.*)), 1) as ln_demand_count,
    round((median(jpf.salary_year_avg) * ln(count(jpf.*)))/1_000_000, 2) as optimal_score
from job_postings_fact as jpf
inner join skills_job_dim as sjd
    using(job_id)
inner join skills_dim as sd
    using(skill_id)
where
    jpf.job_title_short = 'Data Engineer'
    and jpf.job_work_from_home = True
    and jpf.salary_year_avg is not null
group by
    sd.skills
having 
    count(jpf.*) > 15
order by
    optimal_score desc
limit 10;


/*

┌───────────┬───────────────┬─────────────────┬───────────────┐
│  skills   │ median_salary │ ln_demand_count │ optimal_score │
│  varchar  │    double     │     double      │    double     │
├───────────┼───────────────┼─────────────────┼───────────────┤
│ terraform │      184000.0 │             5.3 │          0.97 │
│ python    │      135000.0 │             7.0 │          0.95 │
│ aws       │      137320.0 │             6.7 │          0.91 │
│ sql       │      130000.0 │             7.0 │          0.91 │
│ airflow   │      150000.0 │             6.0 │          0.89 │
│ spark     │      140000.0 │             6.2 │          0.87 │
│ kafka     │      145000.0 │             5.7 │          0.82 │
│ snowflake │      135500.0 │             6.1 │          0.82 │
│ azure     │      128000.0 │             6.2 │          0.79 │
│ java      │      135000.0 │             5.7 │          0.77 │
└───────────┴───────────────┴─────────────────┴───────────────┘
  10 rows                                           4 columns

*/