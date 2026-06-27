/*
Question: What are the highest-paying skills for data engineers in Hungary?
- Calculate the median salary for each skill required in data engineer positions
- Include skill frequency to identify both salary and demand
- Why? Helps identify which skills command the highest compensation while also showing 
    how common those skills are, providing a more complete picture for skill development priorities
*/



select 
    sd.skills,
    round(median(jpf.salary_year_avg), 0) as median_salary,
    count(jpf.*) as demand_count
from job_postings_fact as jpf
inner join skills_job_dim as sjd
    using(job_id)
inner join skills_dim as sd
    using(skill_id)
where
    jpf.job_title_short = 'Data Engineer'
    and jpf.job_location = 'Hungary'
group by
    sd.skills
having 
    count(jpf.*) > 15
order by
    median_salary desc
limit 10;

/*

┌────────────┬───────────────┬──────────────┐
│   skills   │ median_salary │ demand_count │
│  varchar   │    double     │    int64     │
├────────────┼───────────────┼──────────────┤
│ java       │      147500.0 │           25 │
│ oracle     │      147500.0 │           18 │
│ sql        │       98283.0 │           84 │
│ python     │       98283.0 │           87 │
│ gitlab     │       97864.0 │           18 │
│ hadoop     │       97444.0 │           20 │
│ kafka      │       97444.0 │           30 │
│ aws        │          NULL │           40 │
│ docker     │          NULL │           21 │
│ databricks │          NULL │           23 │
└────────────┴───────────────┴──────────────┘
  10 rows                         3 columns


*/