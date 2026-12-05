use cleaning;
go

select * from sales;

---------------------------------------------------------
--Step 1 :- To check for duplicates
--Step 2 :- Check For Null Values
--Step 3 :- Treating Null values
--Step 4 :- Handling Negative values
--Step 5 :- Fixing Inconsistent Date Formats & Invalid Dates
--Step 6 :- Fixing Invalid Email Addresses
--Step 7 :- Checking the datatype
--------------------------------------------------------------------------------------------

--Step 1 :- To check for duplicates

select 
transaction_id,
count(*) 
from sales
group by transaction_id 
having count(*) > 1

;with cte as 
(
select *,
row_number() over(partition by transaction_id order by transaction_id) row_num 
from sales 
) 
delete from cte 
where row_num > 1

select * from sales 
where transaction_id = 1001

------------------------------------------------------------
--Step 2 :- Check For Null Values

DECLARE @SQL NVARCHAR(MAX) = '';

SELECT @SQL = STRING_AGG(
    'SELECT ''' + COLUMN_NAME + ''' AS ColumnName, 
    COUNT(*) AS NullCount 
    FROM ' + QUOTENAME(TABLE_SCHEMA) + '.sales 
    WHERE ' + QUOTENAME(COLUMN_NAME) + ' IS NULL', 
    ' UNION ALL '
)
WITHIN GROUP (ORDER BY COLUMN_NAME)
FROM INFORMATION_SCHEMA.COLUMNS 
WHERE TABLE_NAME = 'sales';

-- Execute the dynamic SQL
EXEC sp_executesql @SQL;

--------------------------------------------------------------------------------------------

--Step 3 :- Treating Null values

select distinct category from sales 

-----------------category
update sales 
set category = 'unknown'
where category is null;

-----------------customer_address
update sales 
set customer_address = 'n/a'
where customer_address is null;

-----------------payment_method
select distinct payment_method
from sales 

update sales 
set payment_method = 'Credit Card'
where payment_method in ('credit','CC','creditcard');

update sales 
set payment_method = 'Cash'
where payment_method is null;

-----------------delivery_status
select distinct delivery_status 
from sales;

update sales 
set delivery_status = 'Not Deliverd'
where delivery_status is null;

-----------------price
----MEAN 2510.76

select avg(price) mean 
from sales 

----MODE

select price,
count(*) mode 
from sales 
group by price 
order by mode desc

----Median 2530.75

select distinct category,
percentile_cont(0.5) within group (order by price asc) over() as  median 
from sales;

------------------------------------------
-- category wise avg count

--Unknown	         2511.41
--Books	             2574.45
--Home & Kitchen	 2507.05
--Toys	             2235.47
--Electronics	     2663.92
--Clothing	         2539.27


select category,
avg(price) avg_price 
from sales 
group by category;

------------------------------------------
-- category wise percentile_cone (median)

--Unknown	         2359.47
--Books	             2692.64
--Home & Kitchen	 2485.48
--Toys	             2073.66
--Electronics	     2590.65
--Clothing	         2545.91

select distinct category,
percentile_cont(0.5) within group (order by price asc) over(partition by category) as  median 
from sales;

--Unknown
update sales 
set price = 2359.47
where price is null and category = 'unknown'

--Books
update sales 
set price = 2692.64
where price is null and category = 'Books';

--Home & Kitchen
update sales 
set price = 2485.48
where price is null and category = 'Home & Kitchen';

--Toys
update sales 
set price = 2073.66
where price is null and category = 'Toys';

--Electronics
update sales 
set price = 2590.65
where price is null and category = 'Electronics';

--Clothing
update sales 
set price = 2545.91
where price is null and category = 'Clothing';

-----------------customer_name
update sales 
set customer_name = 'User'
where customer_name is null;

select * from sales;

--------------------------------------------------------------------------------------------
--Step 4 :- Handling Negative values

-----------------quantity
select distinct 
quantity from sales 
where quantity <= 0;

update sales
set quantity = abs(quantity) 
where quantity < 0;

select price 
from sales 
where price < 0

-----------------total_amount
update sales 
set total_amount = price * quantity 
where total_amount is null or total_amount <> price * quantity;

--------------------------------------------------------------------------------------------

--Step 5 :- Fixing Inconsistent Date Formats & Invalid Dates

select * from sales
WHERE purchase_date ='2024-02-30'

update sales 
set purchase_date = 
    case 
        when TRY_CONVERT(date,purchase_date,103) is not null 
            then TRY_CONVERT(date,purchase_date,103)
        else null
    end;

update sales 
set purchase_date = TRY_CONVERT(date,purchase_date,103)
-- is it also valid and i think better
   
    --------------------------------------------------------------------------------------------
--Step 6 :- Fixing Invalid Email Addresses

update sales 
set email = 'n/a'
where email not like '%@%';

--------------------------------------------------------------------------------------------
--Step 7 :- Checking the datatype

select COLUMN_NAME , DATA_TYPE 
from INFORMATION_SCHEMA.COLUMNS
where TABLE_NAME = 'sales';

alter table sales 
alter column purchase_date date;

alter table sales
alter column price decimal(10,2);

alter table sales
alter column  total_amount decimal(10,2);

alter table sales 
alter column customer_address varchar(100);

select * from sales 

