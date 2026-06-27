/*
Question: What are the most in-demand skills for data engineers?
- Join job postings to inner join table similar to query 2
- Identify the top 10 in-demand skills for data engineers
- Focus on job postings in Hungary
*/

select 
    sd.skills,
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
order by
    demand_count desc
limit 10;



/*

┌────────────┬──────────────┐
│   skills   │ demand_count │
│  varchar   │    int64     │
├────────────┼──────────────┤
│ python     │           87 │
│ sql        │           84 │
│ azure      │           53 │
│ aws        │           40 │
│ kafka      │           30 │
│ spark      │           30 │
│ java       │           25 │
│ databricks │           23 │
│ docker     │           21 │
│ gcp        │           21 │
└────────────┴──────────────┘
  10 rows         2 columns

*/