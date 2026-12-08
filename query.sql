/* If you don't wan't to write update and delete 
command to your table you can use this techinque 
it simply just extract the clean data 
from your unclean table and 
then you put that to another table  

These steps are done perticulaly for this data 
for your data steps may differ */

with cte as 
(
select *,
percentile_cont(0.5) within group (order by price) over(partition by category) as pc 
from sales3 
)
insert into sales4 
SELECT 
transaction_id,
customer_id,
coalesce(customer_name,'user') as customer_name,
case 
	when email not like '%@%' then 'n/a' 
	else email
end as email,
TRY_CONVERT(date,purchase_date,103) as purchase_date,
product_id,
coalesce(category,'unknown') as category,
coalesce(price,pc) as price,
abs(quantity) as quantity,
case 
	when total_amount is null or total_amount <> coalesce(price,pc) * abs(quantity) 
		then coalesce(price,pc) * abs(quantity) 
	else total_amount 
end as total_amount,
case 
	when payment_method in ('CC','credit','creditcard') then 'Credit Card'
	when payment_method is null then 'Cash'
	else payment_method
end as payment_method,
case 
	when delivery_status is null then 'Not Deliverd'
	else delivery_status
end as delivery_status,
case 
	when customer_address is null then 'n/a'
	else customer_address
end as customer_address
FROM (
SELECT *,
ROW_NUMBER() OVER(PARTITION BY TRANSACTION_ID ORDER BY TRANSACTION_ID) RN 
FROM cte
WHERE TRANSACTION_ID IS NOT NULL)T
WHERE RN = 1 
