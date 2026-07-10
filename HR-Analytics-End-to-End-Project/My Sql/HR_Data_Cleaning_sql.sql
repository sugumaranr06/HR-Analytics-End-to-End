CREATE DATABASE hr_analytics_db;
use hr_analytics_db;
SELECT DATABASE();
show tables;
drop table table_name;
show tables;
select * from employee_hr_data limit 10;

-- Aggregation Queries (1-5)
#1 Average Salary by Department
select department,round(avg(monthly_income),2)as Avg_Salary 
from employee_hr_data 
group by department
order by Avg_Salary desc;

#2 Average Experience by Department
select department,round(avg(total_working_years),2)as Avg_Experience
from employee_hr_data
group by department
order by Avg_Experience desc;

#3 Highest Salary in Each Department
select department,max(monthly_income)as Highest_Salary
from employee_hr_data
group by department;

#4 Lowest Salary in Each Department
select department,min(monthly_income)as Lowest_Salary
from employee_hr_data
group by department;

#5 Average Salary Hike by Department
select department,round(avg(percent_salary_hike),2)as Avg_Hike
from employee_hr_data
group by department;

-- CASE WHEN Queries (6-7)
#6 Salary Level Classification
select employee_number,
       monthly_income,
       case
       when monthly_income<5000 then 'Low'
       when monthly_income<10000 then 'Midium'
       else 'High'
       end as Salary_Level 
       from employee_hr_data;
       
#7 Experience Category
select employee_number,
       total_working_years,
       case
       when total_working_years<5 then 'Junior'
       when total_working_years<10 then 'Mid'
       else 'Senior'
       end as Experience_Level
       from employee_hr_data;
 
 -- HAVING Queries (8-9)
#8 Departments with Average Salary Above 7000
select department, avg(monthly_income)as Avg_Salary 
from employee_hr_data
group by department
having avg(monthly_income)>7000;

#9 Departments with More Than 100 Employees
select department,count(*)as Employees 
from employee_hr_data
group by department
having count(*)>100;

-- Window Functions (10-12)
#10 Salary Rank
select employee_number,
       department,
       monthly_income,
       rank() over(partition by department order by monthly_income desc)as Salary_Rank
       from employee_hr_data;
       
#11 Dense Rank
select employee_number,
       department,
       monthly_income,
       dense_rank() over(partition by department order by monthly_income desc)as Dence_Rank
       from employee_hr_data;

#12 Row Number
select employee_number,
       department,
       row_number() over(partition by department order by monthly_income desc)as Row_No
       from employee_hr_data;
       
-- CTE (13)     
#13 Employees Above Department Average Salary
with AvgSalary as
(select department, avg(monthly_income)as Avg_Salary
from employee_hr_data 
group by department)

select e.employee_number,
       e.department,
       e.monthly_income,
       a.Avg_Salary
from employee_hr_data e join
AvgSalary a on e.department = a.department
 where e.monthly_income>a.Avg_salary;
 
-- Sub Queries (14-21)
#14 Employees earning above company average salary

select employee_number,department,job_role,monthly_income
from employee_hr_data
where monthly_income>
(select avg(monthly_income)from employee_hr_data);

#15 Highest salary employee
select employee_number,department,monthly_income
from employee_hr_data
where monthly_income=
(select max(monthly_income)from employee_hr_data);

#16 Lowest salary employee
select * from employee_hr_data
where monthly_income=
(select min(monthly_income)from employee_hr_data);

#17 Employees having more experience than company average
select employee_number,department,total_working_years
from employee_hr_data
where total_working_years>
(select avg(total_working_years)from employee_hr_data);

#18 Department having highest average salary
SELECT Department,
ROUND(AVG(Monthly_Income),2) AS AvgSalary
FROM employee_hr_data
GROUP BY Department
HAVING ROUND(AVG(Monthly_Income),2) =
(SELECT MAX(AvgSalary)
    FROM
(SELECT ROUND(AVG(Monthly_Income),2) AS AvgSalary
        FROM employee_hr_data
        GROUP BY Department) x
);

#19 Employees with maximum experience in each department
SELECT
Employee_Number,
Department,
Total_Working_Years
FROM employee_hr_data e
WHERE Total_Working_Years=
(
SELECT MAX(Total_Working_Years)
FROM employee_hr_data
WHERE Department=e.Department
);

#20 Employees whose salary is above their department average
SELECT
Employee_Number,
Department,
Monthly_Income
FROM employee_hr_data e
WHERE Monthly_Income >
(
SELECT AVG(Monthly_Income)
FROM employee_hr_data
WHERE Department=e.Department
);

#21 Departments with attrition greater than overall average attrition
SELECT Department,
COUNT(*) Attrition_Count
FROM employee_hr_data
WHERE Attrition='Yes'
GROUP BY Department
HAVING COUNT(*)>
(SELECT AVG(cnt)
FROM
(SELECT COUNT(*) cnt
FROM employee_hr_data
WHERE Attrition='Yes'
GROUP BY Department
) x
);

-- Business Queries (22-30)
#22 Department-wise Attrition Report
select department,count(*)as Total_Employees, sum(case
  when attrition='Yes'then 1 
  else 0
  end)as Attrition_Count,
  Round(sum(case
  when attrition='Yes'then 1
  else 0
  end)
  *100.0/count(*),2)as Attrition_Rate
  from employee_hr_data
  group by department
  order by Attrition_Rate desc;
  
#23 Job Role Attrition Analysis
select job_role, department,count(*)as Employees,
round(avg(monthly_income),2)as Avg_Salary,
round(avg(total_working_years),2)as Avg_Experience,
sum(case
 when attrition='Yes'then 1 else 0 
 end)as Attrition_Count
 from employee_hr_data
 group by job_role,department
 order by Attrition_Count desc;
 
#24 High Risk Employees
select employee_number,
       department,
       job_role,
       monthly_income,
       job_satisfaction,
       work_life_balance,
       years_since_last_promotion,
       over_time
from employee_hr_data
where over_time='Yes'
and job_satisfaction<=2
and work_life_balance<=2
and years_since_last_promotion>=5;

#25 Department Salary Summary
select department,
count(*)as Employees,
round(avg(monthly_income),2)as Avg_Salary,
max(monthly_income)as High_Salary,
min(monthly_income)as Lowest_Salary,
round(avg(percent_salary_hike),2)as Avg_Salary_Hike
from employee_hr_data
group by department
order by Avg_Salary;

#26 Gender Pay Analysis
select gender,department,
count(*)as Employees,
round(avg(monthly_income),2)as Avg_Salary,
round(avg(job_level),2)as Avg_job_level,
round(avg(performance_rating),2)as Avg_Performance
from employee_hr_data
group by gender,department
order by department;

#27 Top 10 Highest Paid Employees
select employee_number,
       department,
       job_role,
       monthly_income,
       total_working_years,
       performance_rating 
from employee_hr_data
order by monthly_income desc limit 10;

#28 Performance vs Salary
select performance_rating,
count(*)as Employees,
round(avg(monthly_income),2)as Avg_Salary,
round(avg(total_working_years),2)as Avg_Experience,
round(avg(job_satisfaction),2)as Avg_Job_Satisfaction
from employee_hr_data
group by performance_rating
order by performance_rating desc;

#29 Promotion Analysis
select department,
round(avg(years_since_last_promotion),2)as Avg_Promotion_Wait,
round(avg(years_with_curr_manager),2)as Avg_Manager_Years,
round(avg(performance_rating),2)as Avg_Perfromer,
round(avg(job_satisfaction),2)as Avg_Job_Satisfaction
from employee_hr_data
group by department
order by Avg_Promotion_Wait desc;

#30 Executive HR Summary
select department,
count(*)as Employees,
round(avg(age),2)as Avg_age,
round(avg(total_working_years),2)as Ave_Experience,
round(avg(monthly_income),2)as Avg_Salary,
round(avg(job_satisfaction),2)as Avg_Job_satisfaction,
round(avg(work_life_balance),2)as Avg_Work_Life_Balance,
round(avg(environment_satisfaction),2)as Avg_Environment_Satisfaction,
round(avg(performance_rating),2)as Avg_Performer,
sum(case
when attrition='Yes'then 1 
else 0 
 end)as Attrition_Count
from employee_hr_data
group by department
order by Avg_Salary desc;

