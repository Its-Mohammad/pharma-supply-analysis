-- Q1

SELECT year, SUM(total_value) as total_supply_value, sum(quantity) AS total_quantity
from supply where year in (1401,1402)
group by year;

-- Q2

SELECT (SUM(case when  year= '1402' then total_value end) -
sum (case when year = '1401' then total_value END)) /
sum (case when year = '1401' then total_value END) * 100 AS growth_rate From supply;

-- Q3

SELECT (SUM(case when  year= '1402' then quantity end) -
sum (case when year = '1401' then quantity END)) /
sum (case when year = '1401' then quantity END) * 100 AS quantity_rate From supply;

-- Q4

WITH supplier_total AS(
SELECT suppliers.supplier_name,
COALESCE(sum(case when year = '1401' then total_value END),0) as sum_1401 ,
sum (case when year = '1402' then total_value END) as sum_1402
From supply
JOIN drugs ON supply.drug_id = drugs.drug_id
JOIN suppliers ON drugs.supplier_id = suppliers.supplier_id
where year IN (1401 , 1402)
Group BY suppliers.supplier_name
)
SELECT
    supplier_name,
    sum_1401,
    sum_1402,
    sum_1402 - sum_1401 AS difference
FROM supplier_total
WHERE sum_1402 IS NOT NULL
ORDER BY sum_1402 DESC
LIMIT 10;

-- Q5

WITH supplier_total AS (
SELECT suppliers.supplier_name,
COALESCE(sum(case when year = '1401' then total_value END),0) as sum_1401 ,
sum (case when year = '1402' then total_value END) as sum_1402,
COALESCE(sum(case when year = '1401' then quantity END),0) as sum_quantity_1401 ,
sum (case when year = '1402' then quantity END) as sum_quantity_1402
From supply
JOIN drugs ON supply.drug_id = drugs.drug_id
JOIN suppliers ON drugs.supplier_id = suppliers.supplier_id
where year IN (1401 , 1402)
Group BY suppliers.supplier_name
)
SELECT
    supplier_name,
	sum_quantity_1402,
	sum_quantity_1401,
    sum_quantity_1402 - sum_quantity_1401 AS quantity_difference
FROM supplier_total
WHERE sum_1402 IS NOT NULL
ORDER BY sum_1402 DESC
LIMIT 10;

-- Q6

-- Q7

-- Q8

-- Q9

-- Q10
