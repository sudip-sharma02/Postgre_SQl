-- Simple query from orders and order_items table

select count(*) from orders;

select count(*) from order_items;

select count(distinct order_status) from orders;

select count(distinct order_date) from orders;



select * from order_items;

-- perform aggration on given order_id
select sum(order_item_subtotal)
from order_items
where order_item_order_id = 2;


-- count the order based on the order_status
select order_status, count(*) as order_count
from orders
group by order_status
order by 2 desc
;


-- count the order based on date
select order_date, count(*) as order_count
from orders
group by 1
order by 2 desc
;


-- count of order based on month
select to_char(order_date, 'yyyy-MM') as order_month, count(*) as order_count
from orders
group by 1
order by 2 desc
;



select * from order_items;


-- get the revinue of each orer_id
select order_item_order_id, 
round(sum(order_item_subtotal):: numeric, 2) as order_revinue  -- type cast and 2 decimal value!
from order_items
group by 1
order by 1
;



