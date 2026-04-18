--  count the order according to the date how many order are exist in those dates

select order_date, count(*) as order_count
from orders
where order_status in ('COMPLETE','CLOSED')
group by 1
order by 2 desc;


-- filter data based on the aggregated results using group BY and having

select order_date, count(*) as order_count
from orders
where order_status in ('COMPLETE','CLOSED')
group by 1
having count(*) >= 120
order by 2 desc;


--  filtering the data after applying the agreegated results

select order_item_order_id,
	round(sum(order_item_subtotal):: numeric, 2) as order_revinue
from order_items
group by 1
having round(sum(order_item_subtotal):: numeric, 2) >= 2000
order by 2 desc;


--  lts to some joins orders and order_items
-- inner joins

select o.order_date,
oi.order_item_product_id,
oi.order_item_subtotal
 from orders as o
 join order_items as oi
 on o.order_id = oi.order_item_order_id;


-- outer jons(left join and right join)
--  here in this query the order_itesm table is join to order tble if the data is not
-- found in order table than it will fill with the null value !!

select o.order_id,
o.order_date,
oi.order_item_id,
oi.order_item_product_id,
oi.order_item_subtotal
 from orders as o
left outer join order_items as oi
 on o.order_id = oi.order_item_order_id
order by 1;


-- compte daily product revinue

select o.order_date,
oi.order_item_product_id,
round(sum(oi.order_item_subtotal)::numeric, 2) as order_revienue
 from orders as o
 join order_items as oi
 on o.order_id = oi.order_item_order_id
where order_status in ('COMPLETE','CLOSED')
group by 1, 2
order by 1, 3 desc;


-- creating the views and reuse the view

create view other_details_v  -- create or relpace view can be use for second times
as
select o.*,
oi.order_item_product_id,
oi.order_item_subtotal
 from orders as o
 join order_items as oi
 on o.order_id = oi.order_item_order_id;

select * from other_details_v;



-- CTe (common table expression)

with order_details_cte as

(select o.*,
oi.order_item_product_id,
oi.order_item_subtotal
 from orders as o
 join order_items as oi
 on o.order_id = oi.order_item_order_id)

select * from order_details_cte
where order_id = 2;


-- now querying with the product data

select * from  products;

select * 
from products as p
 left outer join other_details_v as odv
 on odv.order_item_product_id = p.product_id
 where odv.order_item_product_id is null
 ;


--* Product which are not sold on the given date
--  * case one not working case(not returning anything) because it execute the from 
-- clause first and it comparing the one with null another which will be null agaist not null!

select *
from products  as p
left outer join other_details_v as odv
on p.product_id = odv.order_item_product_id
where to_char(odv.order_date::timestamp , 'yyyy-MM') = '2014-01'
and odv.order_item_product_id is null;


--  *the correct schemas are
--  *how this is worked is by the way of order of execution because first it will
-- execute the from clause and in this schema we have alerady added the condition in
-- from clause

select *
from products  as p
	left outer join other_details_v as odv
		on p.product_id = odv.order_item_product_id
			and  to_char(odv.order_date::timestamp , 'yyyy-MM') = '2014-01'
where odv.order_item_product_id is null;




























