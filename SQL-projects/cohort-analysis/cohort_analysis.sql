--запит для коригування дати з таблиці cohort_users_raw 
WITH cohort_users AS
	(SELECT user_id,
			signup_datetime,
            promo_signup_flag,
	CASE
    	WHEN split_part(REPLACE(REPLACE(trim(signup_datetime),'.','-'), '/','-'),' ',1 ) ~ '^\d{2}\-\d{2}\-\d{4}$'
    	--порівняння з регулярним виразом
        THEN to_date(split_part(REPLACE(REPLACE(trim(signup_datetime),'.','-'), '/','-'),' ',1 ),'DD-MM-YYYY')::timestamp
        --перетворення в дату
        WHEN split_part(REPLACE(REPLACE(trim(signup_datetime),'.','-'), '/','-'),' ',1 )  ~ '^\d{1,2}\-\d{1,2}\-\d{2}$'
        --порівняння з регулярним виразом,коли рік має лише два числа, а день і місяць по одному
        THEN to_date(CONCAT(								
        split_part(split_part(REPLACE(REPLACE(trim(signup_datetime),'.','-'), '/','-'),' ',1 ), '-', 1), '-',
        split_part(split_part(REPLACE(REPLACE(trim(signup_datetime),'.','-'), '/','-'),' ',1 ), '-', 2), '-20',
        split_part(split_part(REPLACE(REPLACE(trim(signup_datetime),'.','-'), '/','-'),' ',1 ), '-', 3)),'DD-MM-YYYY')::timestamp
        --беремо окремо день, беремо окремо місяць і після нього додаємо 20,об'єднуємо усі частини,а потім перетворюємо в дату
    ELSE to_date(split_part(REPLACE(REPLACE(trim(signup_datetime),'.','-'), '/','-'),' ',1 ),'DD-MM-YYYY')::timestamp
    --перетворення в дату
	END as datetime_clean 
	FROM cohort_users_raw 
)
SELECT * 
FROM cohort_users
LIMIT 10; 

--запит для коригування дати з таблиці cohort_events_raw 
WITH cohort_events AS
	(SELECT user_id,
			event_datetime,
            event_type,
	CASE
    	WHEN split_part(REPLACE(REPLACE(trim(event_datetime),'.','-'), '/','-'),' ',1 ) ~ '^\d{2}\-\d{2}\-\d{4}$'
    	--порівняння з регулярним виразом
        THEN to_date(split_part(REPLACE(REPLACE(trim(event_datetime),'.','-'), '/','-'),' ',1 ),'DD-MM-YYYY')::timestamp
         --перетворення в дату
        WHEN split_part(REPLACE(REPLACE(trim(event_datetime),'.','-'), '/','-'),' ',1 )  ~ '^\d{1,2}\-\d{1,2}\-\d{2}$'
        --порівняння з регулярним виразом,коли рік має лише два числа, а день і місяць по одному
        THEN to_date(CONCAT(
        split_part(split_part(REPLACE(REPLACE(trim(event_datetime),'.','-'), '/','-'),' ',1 ), '-', 1), '-',
        split_part(split_part(REPLACE(REPLACE(trim(event_datetime),'.','-'), '/','-'),' ',1 ), '-', 2), '-20',
        split_part(split_part(REPLACE(REPLACE(trim(event_datetime),'.','-'), '/','-'),' ',1 ), '-', 3)),'DD-MM-YYYY')::timestamp
        --беремо окремо день, беремо окремо місяць і після нього додаємо 20,об'єднуємо усі частини,а потім перетворюємо в дату
    ELSE to_date(split_part(REPLACE(REPLACE(trim(event_datetime),'.','-'), '/','-'),' ',1 ),'DD-MM-YYYY')::timestamp
    --перетворення в дату
	END AS  event_datetime_clean 
	FROM cohort_events_raw 
)
SELECT * 
FROM cohort_events
LIMIT 10;

--фінальний запит, який включає об`єднання двох таблиць
WiTH cohort_users AS
	(SELECT user_id,
			signup_datetime,
            promo_signup_flag,
			CASE
    	WHEN split_part(REPLACE(REPLACE(trim(signup_datetime),'.','-'), '/','-'),' ',1 ) ~ '^\d{2}\-\d{2}\-\d{4}$'--порівняння з регулярним виразом
        THEN to_date(split_part(REPLACE(REPLACE(trim(signup_datetime),'.','-'), '/','-'),' ',1 ),'DD-MM-YYYY')::timestamp--перетворення в дату
        WHEN split_part(REPLACE(REPLACE(trim(signup_datetime),'.','-'), '/','-'),' ',1 )  ~ '^\d{1,2}\-\d{1,2}\-\d{2}$'--порівняння з регулярним виразом, 
        --коли рік має лише два числа, а день і місяць по одному
        THEN to_date(CONCAT(--об'єднуємо усі частини
    split_part(split_part(REPLACE(REPLACE(trim(signup_datetime),'.','-'), '/','-'),' ',1 ), '-', 1), '-',--берему день
    split_part(split_part(REPLACE(REPLACE(trim(signup_datetime),'.','-'), '/','-'),' ',1 ), '-', 2), '-20',--беремо місяць і після нього додаємо 20
    split_part(split_part(REPLACE(REPLACE(trim(signup_datetime),'.','-'), '/','-'),' ',1 ), '-', 3)),'DD-MM-YYYY')::timestamp--беремо місяць
    ELSE to_date(split_part(REPLACE(REPLACE(trim(signup_datetime),'.','-'), '/','-'),' ',1 ),'DD-MM-YYYY')::timestamp--перетворення в дату
	END as datetime_clean 
	FROM cohort_users_raw 
),
 cohort_events AS
	(SELECT user_id,
			event_datetime,
            event_type,
            CASE
    	WHEN split_part(REPLACE(REPLACE(trim(event_datetime),'.','-'), '/','-'),' ',1 ) ~ '^\d{2}\-\d{2}\-\d{4}$'
        THEN to_date(split_part(REPLACE(REPLACE(trim(event_datetime),'.','-'), '/','-'),' ',1 ),'DD-MM-YYYY')::timestamp
        WHEN split_part(REPLACE(REPLACE(trim(event_datetime),'.','-'), '/','-'),' ',1 )  ~ '^\d{1,2}\-\d{1,2}\-\d{2}$'
        THEN to_date(CONCAT(
    split_part(split_part(REPLACE(REPLACE(trim(event_datetime),'.','-'), '/','-'),' ',1 ), '-', 1), '-',
    split_part(split_part(REPLACE(REPLACE(trim(event_datetime),'.','-'), '/','-'),' ',1 ), '-', 2), '-20',
    split_part(split_part(REPLACE(REPLACE(trim(event_datetime),'.','-'), '/','-'),' ',1 ), '-', 3)),'DD-MM-YYYY')::timestamp
    ELSE to_date(split_part(REPLACE(REPLACE(trim(event_datetime),'.','-'), '/','-'),' ',1 ),'DD-MM-YYYY')::timestamp
	END AS  event_datetime_clean 
	FROM cohort_events_raw 
),
data_join AS --об`єднання попередніх таблиць
(SELECT cu.user_id,
	   to_date(CONCAT(EXTRACT ('month' from cu.datetime_clean),'-',EXTRACT ('year' from cu.datetime_clean)),
	   'MM-YYYY')AS cohort_month,--визначення формату рік-місяць місяця залучення клієнта
	   to_date(CONCAT(EXTRACT ('month' from ce.event_datetime_clean ),'-',EXTRACT ('year' from ce.event_datetime_clean )),
	   'MM-YYYY')AS activity_month, --визначення місяця активності
	   EXTRACT(MONTH from age(to_date(CONCAT(EXTRACT ('month' from ce.event_datetime_clean ),'-',EXTRACT ('year' from ce.event_datetime_clean )),
	   'MM-YYYY'),to_date(CONCAT(EXTRACT ('month' from cu.datetime_clean),'-',EXTRACT ('year' from cu.datetime_clean)),
	   'MM-YYYY'))) AS month_offset,--стаж клієнта в компанії
	   cu.promo_signup_flag,
	   ce.event_type
FROM cohort_users AS cu
JOIN cohort_events AS ce ON cu.user_id=ce.user_id
WHERE cu.datetime_clean IS NOT NULL 
	  AND ce.event_datetime_clean IS NOT NULL 
	  AND event_type IS NOT NULL
	  AND event_type <> 'test_event')
	  
SELECT promo_signup_flag,
	   cohort_month,
	   month_offset,
	   count(DISTINCT user_id) AS users_total
FROM data_join
WHERE activity_month BETWEEN '2025-01-01' AND '2025-06-01'
GROUP BY 1,2,3
ORDER BY 1,2,3;
