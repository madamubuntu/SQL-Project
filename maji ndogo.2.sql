-- Question 1 Deriving the concatenated version of the date, monthname and year from the visits table (NB:monthname() produces the full month name while month() only gives the month number
select 
concat(day(time_of_record)," ", monthname(time_of_record)," ", year(time_of_record))
from visits;
-- Question 2 (Finding the ARC for the basic rural water where we initially group by the country names then sort according the the years where lag() returns the previous value for the same column)
select 
name,
wat_bas_r - lag(wat_bas_r)
over (
partition by(name) order by(wat_bas_r - lag(wat_bas_r))
)
from global_water_access
order by name;
-- Question 3 (Finding the two employees with the lowest number of visits and their number of visits)
select assigned_employee_id, visit_count
from visits
order by visit_count asc
limit 10;
select assigned_employee_id,visit_count, (select employee_name from employee)
from visits
order by visit_count asc
limit 10;
select assigned_employee_id, employee_name
from employee
where assigned_employee_id in (12,46);

select employee_name, 
-- Question 4 (Finding the cummulative average queue time per location id where the visit count exceeds 1)
select location_id,
time_in_queue,
avg(time_in_queue)
over(partition by location_id order by visit_count)
as total_avg_queue_time
from visits
where visit_count > 1
order by location_id, time_of_record;
-- Question 5 (Finding the end result for the trimmed address for employee Farai Nia) But let's see what the untrimmed version looks like first
select employee_name, address 
from employee
where employee_name = "Farai Nia";
-- So now trimmming the address ( for some funny reason I couldn't copy the address from the result grid by we expect the result to the the same without the spaces in between the text)
select 
employee_name, address
from employee
trim('%Kidjo Avenue%')
where employee_name = 'Farai Nia';
-- Question 6 (Finding the number of employees who live at Dahabu)
select count(*) from employee
where town_name like '%Dahabu%';
-- Question 7 (Finding the number of employees who live at Harare Kilimani)
select employee_name, town_name, province_name
 from employee
where town_name like '%Harare%'
and province_name like '%Kilimani%';
-- Question 8 (Finding the average number of people who share a well and rounding it to zero) 
select avg(round(number_of_people_served,0))
from water_source
where type_of_water_source = 'well';
-- Question 9 (Finding the total population of people using some sort of tap)
select 
sum(number_of_people_served)as population_served
from water_source
where type_of_water_source like '%tap%'
order by population_served;
-- Question 10
select day_name, 
round(avg(case when hour = 9 then time_in_queue end)as Hour_09),
round(avg(case when hour = 12 then time_in_queue end)as Hour_12),
round(avg(case when hour = 18 then time_in_queue end)as Hour_18)
from (
select dayname(time_of_record) as day_name,
hour(time_of_record) as hour,
time_in_queue 
from visits)
as t
group by day_name
order by field(day_name, 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday');