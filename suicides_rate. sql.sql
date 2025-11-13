 use india_suicides1;
 select count(*) from `suicides in india 2001-2012`;
 
 -- unique states 
 select  count(Distinct state ) from `suicides in india 2001-2012`;
 
 -- unique year 
 select count(Distinct year ) from `suicides in india 2001-2012`;
 
 -- total suicides 
 select sum(total) from `suicides in india 2001-2012`;
 
 -- suicide as per year 
 select sum(total), year  from  `suicides in india 2001-2012` group by year ;
 
 -- suicide as per gender 
 select sum(total) , gender from  `suicides in india 2001-2012` group by gender ;
 
 -- top 5 state according to suicides 
 with total_state as 
 (select sum(total)  as total_suicide ,state from `suicides in india 2001-2012` group by state )
 select total_suicide , state from total_state order by total_suicide desc  limit 5 ;
 
 -- bottom 5 state according to suicides 
 with total_state as 
 (select sum(total)  as total_suicide ,state from `suicides in india 2001-2012` group by state )
 select total_suicide , state from total_state order by total_suicide asc limit 5 ;
 
 --  state where total suicides are more than 100000
 with total_state as 
 (select sum(total)  as total_suicide ,state from `suicides in india 2001-2012` group by state )
 select state from total_state  where total_suicide >10000;
 
 -- average suicide per year 
select avg(total),year from `suicides in india 2001-2012` group by year ;

-- suicides for each group 
select sum(total) ,age_group from `suicides in india 2001-2012` group by age_group ;

-- year to year growth 
select sum(total)  as total_suicides ,lag(sum(total)) over(order by year) as prev_year ,
round(((sum(total)-lag(sum(total)) over (order by year) )/lag(sum(total)) over (order by year))*100,2) as  yoy_growth_percent
from `suicides in india 2001-2012` group by year  order by  year ;

-- for each state, each year maximum sucidie 
with state_suicides as (select state ,year,sum(total) as total_suicides ,rank() over (partition by state order by sum(total) desc) as rnk 
from `suicides in india 2001-2012` group by state ,year )
select state ,year , total_suicides from state_suicides where rnk=1 order by state ;

-- suicides increse for continuos 4
with cte as (
select state ,year , sum(total) as suicides from  `suicides in india 2001-2012`  group by state ,year ),
 cte2 as ( select state ,year ,suicides,
 lag(suicides ,1) over (partition by state order by year)  as prev1,
 lag (suicides ,2) over (partition by state order by year  ) as prev2
 from  cte )
 Select state from cte2 where suicides>prev1 and prev1>prev2;
 
 -- average year suicide per state 
with cte as (select state ,year , sum(total) as total_suicides from `suicides in india 2001-2012` group by state ,year )
select round(avg(total_suicides),2),state  from cte group by state ;

-- total suicides by gender in each year 
select gender , year ,sum(total) as total_suicides from `suicides in india 2001-2012` group by gender ,year ;

 -- states where male suicides higher than female 
with cte as (select gender ,year , state ,sum(total) as total_suicides from `suicides in india 2001-2012`  group by gender ,state , year ) ,
compare as (select  state ,year,
sum(case when gender = "male" then total_suicides else 0 end ) as male_suicides ,
sum(case when gender ="female" then total_suicides else 0 end )  as female_suicides from cte group by state,year  )
select state from compare group by state having min(case when male_suicides>female_suicides then 1 else 0 end )=1;

 -- year with maximum suicides 
 select sum(total) as total_sucides ,year from `suicides in india 2001-2012`  group by year order by total_sucides desc  limit 1 ; 
 
  -- percentage contributed by each state in 2012 
   
   with cte as (select  state ,year ,sum(total)  as total_suicides from `suicides in india 2001-2012`   where year=2012 group by state  )
   select  state , round((total_suicides*100) / (select sum(total) from `suicides in india 2001-2012`  where year=2012),2) as percentage from cte 
   order by percentage desc;
   
   -- average male vs female 
   with cte as 
   (select state , year ,gender, sum(total) as total_suicides from `suicides in india 2001-2012` group by state , year,gender)
   select state , 
   round(sum(case when gender='male' then total_suicides else 0 end ),2) as male_suicides ,
   round(sum(case when gender='female' then total_suicides else 0 end ),2) as female_suicides from cte group by state ;
   
   -- state where female suicides greater than male suicdes 
   with cte as 
   (select state, gender,sum(total) as total_suicides from `suicides in india 2001-2012` group by state , gender )
   select state ,
   sum(case when gender = 'male'then  total_suicides else 0 end ) as male_suicides ,
   sum(case when gender = 'female' then total_suicides else 0 end ) as female_suicides 
   from  cte  group by gender having female_suicides>male_suicides;
   
   -- age group maximum suicide 
select age_group ,sum(total) as total_suicides from `suicides in india 2001-2012` group by age_group order by total_suicides desc limit 1; 

-- genderwise effected age_group 
with cte as (select gender , age_group , sum(total) as total_suicides from `suicides in india 2001-2012` group by  gender , age_group ),
cte2 as( select gender , max(total_suicides) as maximum_suicides  from  cte group by gender )
select c.gender , c.age_group ,c. total_suicides from cte c join cte2  c2 on c.gender=c2. gender and c.total_suicides=c2.maximum_suicides;

-- gender contibution for each gender 
with gender_total as (select gender , sum(total) as total_suicides from  `suicides in india 2001-2012` group by gender ),
overall_total as ( select sum(total) as overall_total from `suicides in india 2001-2012`)
select g.gender ,g. total_suicides , round((g.total_suicides/o.overall_total*100),2) as percentage_contribution from gender_total g , overall_total o ;

--  profession   highest suicide 
select type , sum(total) as total_suicides from `suicides in india 2001-2012` group by type order by total_suicides desc limit 1 ;

-- male female ratio of suicide 
select 	state , 
sum(case when gender= 'male' then 1 else 0 end ) as male_suicide ,
sum(case when gender='female' then 1 else 0 end ) as female_suicide , 
round (sum(case when gender = 'female'then  1 else 0 end )/ sum(case when gender='female' then 1 else 0 end ),2) as male_female_scenario
 from `suicides in india 2001-2012` group by state  order by male_female_scenario ;
 
 -- state where maximum suicide  range 15-29
 select state ,age_group , sum(total) as total_suicides from `suicides in india 2001-2012`  
 where age_group ='15-29' group by state order by total_suicides desc limit 1;

-- most commom cause of suicides 
select  type, sum(total) as total_suicides from `suicides in india 2001-2012`  group by type order by   total_suicides  desc  limit 1 ;

-- male suicides top 5 cause 
select gender , type , sum(total) as total_suicides from `suicides in india 2001-2012` where gender ='male'  group by type 
order by total_suicides desc limit 5;

-- top 3 cause of suicide in maharasthra 
select type , state , sum(total) as total_suicides from `suicides in india 2001-2012` 
where state='Maharashtra' group by type , state order by total_suicides desc limit 3 ;

-- illness suicides are maximum 
select state , type , sum(total) as total_suicides from `suicides in india 2001-2012` where type='illness'  group by state order by total_suicides 
desc limit 1 ;



