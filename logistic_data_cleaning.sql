-- 1. Checking duplicate values
-- checking duplicate in raw table first, before moving it to the staging table
with dup_check as(
	select *,
		row_number() over (partition by record_id, order_id, shipment_id, tracking_number, customer_company, origin_city, origin_state_region, destination_country, mode, service_level, carrier_name, warehouse_type,
			order_date, dispatch_date, estimated_delivery, actual_delivery, shipment_status, exception_code, priority, special_handling, weight_kg, freight_cost_usd, route_miles, delay_minutes, proof_of_delivery,
			vehicle_temp_c, scan_source, notes) as row_num
	from logistics)
select * from dup_check 
where row_num >1
	
-- no duplicate, create staging table to safely clean and transform data without modifying the original raw dataset
CREATE TABLE logistics_staging (
  `record_id` varchar(50) DEFAULT NULL,
  `order_id` varchar(50) DEFAULT NULL,
  `shipment_id` varchar(50) DEFAULT NULL,
  `tracking_number` varchar(50) DEFAULT NULL,
  `customer_company` varchar(50) DEFAULT NULL,
  `origin_city` varchar(50) DEFAULT NULL,
  `origin_state_region` varchar(50) DEFAULT NULL,
  `destination_country` varchar(50) DEFAULT NULL,
  `mode` varchar(50) DEFAULT NULL,
  `service_level` varchar(50) DEFAULT NULL,
  `carrier_name` varchar(50) DEFAULT NULL,
  `warehouse_type` varchar(50) DEFAULT NULL,
  `order_date` varchar(50) DEFAULT NULL,
  `dispatch_date` varchar(50) DEFAULT NULL,
  `estimated_delivery` varchar(50) DEFAULT NULL,
  `actual_delivery` varchar(50) DEFAULT NULL,
  `shipment_status` varchar(50) DEFAULT NULL,
  `exception_code` varchar(50) DEFAULT NULL,
  `priority` varchar(50) DEFAULT NULL,
  `special_handling` varchar(50) DEFAULT NULL,
  `weight_kg` varchar(50) DEFAULT NULL,
  `freight_cost_usd` varchar(50) DEFAULT NULL,
  `route_miles` varchar(50) DEFAULT NULL,
  `delay_minutes` varchar(50) DEFAULT NULL,
  `proof_of_delivery` varchar(50) DEFAULT NULL,
  `vehicle_temp_c` varchar(50) DEFAULT NULL,
  `scan_source` varchar(50) DEFAULT NULL,
  `notes` varchar(50) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- insert value from raw table 
insert into logistics_staging select * from logistics 


-- 2. Standardize missing and inconsistent values, to ensure consistent handling of missing data
-- create a function for formatting the new_name values into Proper format
DELIMITER $$
CREATE FUNCTION PROPER_2(inputStr VARCHAR(255)) 
RETURNS VARCHAR(255)
DETERMINISTIC
BEGIN
    DECLARE result VARCHAR(255) DEFAULT '';
    DECLARE token VARCHAR(255);
    DECLARE subtoken VARCHAR(255);
    DECLARE rebuilt_token VARCHAR(255);
    DECLARE word_pos INT DEFAULT 0;
    DECLARE space_pos INT;
    DECLARE hyphen_pos INT;

    IF inputStr IS NULL OR TRIM(inputStr) = '' THEN
        RETURN NULL;
    END IF;

    SET inputStr = LOWER(TRIM(inputStr));

    WHILE LENGTH(inputStr) > 0 DO
        SET space_pos = LOCATE(' ', inputStr);

        IF space_pos = 0 THEN
            SET token = inputStr;
            SET inputStr = '';
        ELSE
            SET token = LEFT(inputStr, space_pos - 1);
            SET inputStr = LTRIM(SUBSTRING(inputStr, space_pos + 1));
        END IF;

        SET word_pos = word_pos + 1;

        IF word_pos > 1 AND token IN ('and', 'or', 'of', 'the', 'for', 'to', 'in', 'on', 'at') THEN
            SET rebuilt_token = token;
        ELSE
            SET rebuilt_token = '';

            WHILE LENGTH(token) > 0 DO
                SET hyphen_pos = LOCATE('-', token);

                IF hyphen_pos = 0 THEN
                    SET subtoken = token;
                    SET token = '';
                ELSE
                    SET subtoken = LEFT(token, hyphen_pos - 1);
                    SET token = SUBSTRING(token, hyphen_pos + 1);
                END IF;

                SET subtoken = CONCAT(
                    UPPER(LEFT(subtoken, 1)),
                    SUBSTRING(subtoken, 2)
                );

                IF rebuilt_token = '' THEN
                    SET rebuilt_token = subtoken;
                ELSE
                    SET rebuilt_token = CONCAT(rebuilt_token, '-', subtoken);
                END IF;
            END WHILE;
        END IF;

        IF result = '' THEN
            SET result = rebuilt_token;
        ELSE
            SET result = CONCAT(result, ' ', rebuilt_token);
        END IF;
    END WHILE;
    RETURN result;
end$$ 
DELIMITER ;

update logistics_staging
set record_id = case 
	when length(record_id) < 5 or record_id like '%unknown%' then null
	else UPPER(record_id)
end

update logistics_staging
set origin_city = case
	when length(origin_city) < 2 or origin_city like '%unknown%' then null
	else proper_2(trim(origin_city))
end	

update logistics_staging
set origin_state_region = case
	when length(origin_state_region) < 2 or origin_state_region like '%unknown%' then null
	else upper(trim(origin_state_region))
end		

update logistics_staging
set destination_country = case
	when length(destination_country) < 2 or destination_country like '%unknown%' then null
	else upper(trim(destination_country))
end	

update logistics_staging
set mode = case
	when length(mode) < 2 or mode like '%unknown%' then null
	when mode like '%ftl%' or mode like '%ltl%' then upper(trim(mode))
	else proper_2(trim(mode))
end

update logistics_staging
set service_level = case
	when length(service_level) < 2 or service_level like '%unknown%' then null
	else proper_2(trim(service_level))
end

update logistics_staging
set carrier_name = case
	when length(service_level) < 2 or service_level like '%unknown%' then null
	else proper_2(trim(service_level))
end	

update logistics_staging
set warehouse_type = case
	when length(warehouse_type) < 2 or warehouse_type like '%unknown%' then null
	when warehouse_type like '%3PL%' then '3PL Node'
	else proper_2(trim(warehouse_type))
end	

update logistics_staging
set shipment_status = case
	when length(shipment_status) < 2 or shipment_status like '%unknown%' then null
	else proper_2(trim(shipment_status))
end	

update logistics_staging
set exception_code = case
	when length(exception_code) < 2 or exception_code like '%unknown%' then null
	when exception_code like '%addr%issue%' then 'Address Issue'
	when exception_code like '%late%linehaul%' then 'Late Linehaul'
	else proper_2(trim(exception_code))
end

update logistics_staging
set priority = case
	when length(priority) < 2 or priority like '%unknown%' then null
	else proper_2(trim(priority))
end

update logistics_staging
set special_handling = case
	when length(special_handling) < 2 or special_handling like '%unknown%' then null
	else proper_2(trim(special_handling))
end

alter table logistics_staging 
add column new_weight_kg decimal (15,3)

update logistics_staging
set new_weight_kg = case
	when weight_kg in('', ' ','--','nan','null','?','-') then null
	when weight_kg like '%unknown%' or  weight_kg like '%error%' then null
	when weight_kg like '%one hundred%' then 100
	else NULLIF(TRIM(REGEXP_REPLACE(weight_kg, '[^0-9.-]', '')), '')
end

alter table logistics_staging 
add column new_freight_cost_usd decimal (15,3)

update logistics_staging
set new_freight_cost_usd = case
	when freight_cost_usd in('', ' ','--','nan','null','?','-') then null
	when freight_cost_usd like '%unknown%' or  freight_cost_usd like '%error%' then null
	when freight_cost_usd like '%one hundred%' then 100
	else NULLIF(TRIM(REGEXP_REPLACE(freight_cost_usd, '[^0-9.-]', '')), '')
end

alter table logistics_staging 
add column new_route_miles decimal (15,3)

update logistics_staging
set new_route_miles = case
	when route_miles in('', ' ','--','nan','null','?','-') then null
	when route_miles like '%unknown%' or  route_miles like '%error%' then null
	when route_miles like '%one hundred%' then 100
	else NULLIF(TRIM(REGEXP_REPLACE(route_miles, '[^0-9.-]', '')), '')
end

alter table logistics_staging 
add column new_delay_minutes decimal (15,3)

update logistics_staging
set new_delay_minutes = case
	when delay_minutes in('', ' ','--','nan','null','?','-') then null
	when delay_minutes like '%unknown%' or  delay_minutes like '%error%' then null
	when delay_minutes like '%one hundred%' then 100
	else NULLIF(TRIM(REGEXP_REPLACE(delay_minutes, '[^0-9.-]', '')), '')
end

update logistics_staging
set proof_of_delivery = case
	when trim(proof_of_delivery) in ('','-') or trim(proof_of_delivery) like '%unknown%' then null
	when trim(proof_of_delivery) in ('Y','1','TRUE','T','Yes') then 'Yes'
	else 'No'
end	

update logistics_staging
set vehicle_temp_c = case
	when vehicle_temp_c in('', ' ','--','nan','null','?','-') then null
	when vehicle_temp_c like '%unknown%' or  vehicle_temp_c like '%error%' then null
	when vehicle_temp_c like '%one hundred%' then 100
	else NULLIF(TRIM(REGEXP_REPLACE(vehicle_temp_c, '[^0-9.-]', '')), '')
end

update logistics_staging
set scan_source = case
	when trim(scan_source) in ('','-') or trim(proof_of_delivery) like '%unknown%' then null
	when trim(scan_source) like '%EDI%' then 'EDI'
	when trim(scan_source) like '%API%' then 'API Feed'
	when trim(scan_source) like '%RFID%' then 'RFID Gate'
	else trim(proper_2(scan_source))
end


-- 3. Fix invalid date formats, to enable accurate time-based analysis
update logistics_staging
set order_date = case 	
		when LENGTH(order_date)<5 then null
		-- 1. Format: '03-25-2019' (MM-DD-YYYY)
        WHEN trim(order_date) LIKE '__-__-____' 
            THEN STR_TO_DATE(trim(order_date), '%m-%d-%Y')
        -- 2. Format: '2020/02/20' (YYYY/MM/DD)
        WHEN trim(order_date) LIKE '____/%/%' 
            THEN STR_TO_DATE(trim(order_date), '%Y/%m/%d')
        -- 3. Format: '15/01/2020' (DD/MM/YYYY)
        WHEN trim(order_date) LIKE '__/%/%' 
            THEN STR_TO_DATE(trim(order_date), '%d/%m/%Y')            
        -- 4. Format: 'April 5 2018' (Month Name Day Year)
        WHEN trim(order_date) LIKE '% %' 
            THEN STR_TO_DATE(trim(order_date), '%M %e %Y')         
        ELSE trim(order_date) 
    END

update logistics_staging
set dispatch_date = case 	
		when LENGTH(dispatch_date)<5 then null
		-- 1. Format: '03-25-2019' (MM-DD-YYYY)
        WHEN trim(dispatch_date) LIKE '__-__-____' 
            THEN STR_TO_DATE(trim(dispatch_date), '%m-%d-%Y')
        -- 2. Format: '2020/02/20' (YYYY/MM/DD)
        WHEN trim(dispatch_date) LIKE '____/%/%' 
            THEN STR_TO_DATE(trim(dispatch_date), '%Y/%m/%d')
        -- 3. Format: '01/15/2020' (DD/MM/YYYY)
        WHEN trim(dispatch_date) LIKE '__/%/%' 
            THEN STR_TO_DATE(trim(dispatch_date), '%d/%m/%Y')            
        -- 4. Format: 'April 5 2018' (Month Name Day Year)
        WHEN trim(dispatch_date) LIKE '% %' 
            THEN STR_TO_DATE(trim(dispatch_date), '%M %e %Y')         
        ELSE trim(dispatch_date) 
    END	
	
update logistics_staging
set estimated_delivery = case 	
		when LENGTH(estimated_delivery)<5 then null
		-- 1. Format: '03-25-2019' (MM-DD-YYYY)
        WHEN trim(estimated_delivery) LIKE '__-__-____' 
            THEN STR_TO_DATE(trim(estimated_delivery), '%m-%d-%Y')
        -- 2. Format: '2020/02/20' (YYYY/MM/DD)
        WHEN trim(estimated_delivery) LIKE '____/%/%' 
            THEN STR_TO_DATE(trim(estimated_delivery), '%Y/%m/%d')
        -- 3. Format: '01/15/2020' (DD/MM/YYYY)
        WHEN trim(estimated_delivery) LIKE '__/%/%' 
            THEN STR_TO_DATE(trim(estimated_delivery), '%d/%m/%Y')            
        -- 4. Format: 'April 5 2018' (Month Name Day Year)
        WHEN trim(estimated_delivery) LIKE '% %' 
            THEN STR_TO_DATE(trim(estimated_delivery), '%M %e %Y')         
        ELSE trim(estimated_delivery) 
    END		
	
update logistics_staging
set actual_delivery = case 	
		when LENGTH(actual_delivery)<5 then null
		-- 1. Format: '03-25-2019' (MM-DD-YYYY)
        WHEN trim(actual_delivery) LIKE '__-__-____' 
            THEN STR_TO_DATE(trim(actual_delivery), '%m-%d-%Y')
        -- 2. Format: '2020/02/20' (YYYY/MM/DD)
        WHEN trim(actual_delivery) LIKE '____/%/%' 
            THEN STR_TO_DATE(trim(actual_delivery), '%Y/%m/%d')
        -- 3. Format: '01/15/2020' (DD/MM/YYYY)
        WHEN trim(actual_delivery) LIKE '__/%/%' 
            THEN STR_TO_DATE(trim(actual_delivery), '%d/%m/%Y')            
        -- 4. Format: 'April 5 2018' (Month Name Day Year)
        WHEN trim(actual_delivery) LIKE '% %' 
            THEN STR_TO_DATE(trim(actual_delivery), '%M %e %Y')         
        ELSE trim(actual_delivery) 
    END	
	



-- 4. Convert data types, to allow numerical calculations and validation
alter table logistics_staging 
modify column vehicle_temp_c decimal (15,3)

	


-- 5. Delete the raw column and renaming the cleaned column
alter table logistics_staging
drop column weight_kg,
drop column freight_cost_usd,
drop column route_miles,
drop column delay_minutes

alter table logistics_staging
rename column new_weight_kg to weight_kg,
rename column new_freight_cost_usd to freight_cost_usd,
rename column new_route_miles to route_miles,
rename column new_delay_minutes to delay_minutes


-- 6. Flag anomaly values
-- after analyzing the column, find out some suspicious row that have almost the same data across the column
-- flag those row into suspicious column
-- Thresholds based on typical logistics ranges (business assumption)
alter table logistics_staging 
add column outliers_weight int

update logistics_staging
set outliers_weight = case 
	when weight_kg < 0 or weight_kg > 600 then 1
	else 0
end

alter table logistics_staging 
add column outliers_freight int

update logistics_staging
set outliers_freight = case 
	when freight_cost_usd > 1000000 or freight_cost_usd < 0 then 1
	else 0
end

alter table logistics_staging 
add column outliers_route int

update logistics_staging
set outliers_route = case 
	when route_miles > 100000 or route_miles < 0 then 1
	else 0
end

alter table logistics_staging 
add column outliers_delay int

update logistics_staging
set outliers_delay = case 
	when delay_minutes > 1000000 or delay_minutes < 0 then 1
	else 0
end


-- 7. Validation, to ensure data quality after cleaning
select count(*) from logistics_staging where record_id is null;
select count(*) from logistics_staging where order_id is null;
select count(*) from logistics_staging where shipment_id is null;
select count(*) from logistics_staging where tracking_number is null;
select count(*) from logistics_staging where customer_company is null;
select count(*) from logistics_staging where origin_city is null;
select count(*) from logistics_staging where origin_state_region is null;
select count(*) from logistics_staging where destination_country is null;
select count(*) from logistics_staging where service_level is null;
select count(*) from logistics_staging where carrier_name is null;
select count(*) from logistics_staging where warehouse_type is null;
select * from logistics_staging where outliers_weight = 1;
select * from logistics_staging where outliers_freight = 1;
select * from logistics_staging where outliers_route = 1;
select * from logistics_staging where outliers_delay = 1;









