-- 1.Comparing estimated_delivery and actual_delivery, find the gap between the 2 columns
-- create a new column for storing the gap between estimated_delivery and actual_delivery
select *, case
	when actual_delivery > estimated_delivery then DATEDIFF(actual_delivery, estimated_delivery)
	when actual_delivery <=  estimated_delivery then 0
end as days_late
from logistics_staging

alter table logistics_staging 
add column days_late int

update logistics_staging
set days_late = case
	when actual_delivery > estimated_delivery then DATEDIFF(actual_delivery, estimated_delivery)
	when estimated_delivery <=  estimated_delivery then 0
end

-- 2. Comparing dispatch_date and order_date, find the gap between the 2 columns
-- create a new column for storing the gap between dispatch_date and order_date

select *, case
	when dispatch_date > order_date then DATEDIFF(dispatch_date, order_date)
	when dispatch_date =  order_date then 0
end as discpatch_days
from logistics_staging

-- discpatch_days is the time from order created to shipment actually leaves the warehouse
alter table logistics_staging 
add column discpatch_days int

update logistics_staging
set discpatch_days = case
	when dispatch_date > order_date then DATEDIFF(dispatch_date, order_date)
	when dispatch_date =  order_date then 0
end

-- 3. Comparing actual_delivery and dispatch_date, find the gap between the 2 columns
-- create a new column for storing the gap between dispatch_date and actual_delivery

select record_id, actual_delivery, dispatch_date, case
	when actual_delivery > dispatch_date then DATEDIFF(actual_delivery, dispatch_date) 
	when actual_delivery =  dispatch_date then 0
end as transit_days
from logistics_staging

-- transit_time is shipment actually reaches the customer
alter table logistics_staging 
add column transit_days int

update logistics_staging
set transit_days = case
	when actual_delivery > dispatch_date then DATEDIFF(actual_delivery, dispatch_date) 
	when actual_delivery =  dispatch_date then 0
end


-- 4. Create a new column to categorize delivery day
select distinct(days_late)
from logistics_staging
order by 1 asc
	
select days_late, case
	when days_late = 0 then 'On Time'
	when days_late > 0 and days_late <=7 then 'Late'
	else 'Very Late'
end as late_category
from logistics_staging 

alter table logistics_staging 
add column delivery_category varchar(50)

update logistics_staging
set delivery_category = case
	when days_late = 0 then 'On Time'
	when days_late > 0 and days_late <=7 then 'Late'
	else 'Very Late'
end



















