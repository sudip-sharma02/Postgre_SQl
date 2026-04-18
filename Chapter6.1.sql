-- CTAS creating the ctas empty tabls using ctas orders take as a reference table

create table order_stg
as 
select * from orders where false;

-- testing
select * from order_stg



--  now we are creating the tabel daily_revenue and daily_product_revenue using ctas

CREATE TABLE daily_revenue
AS
SELECT o.order_date,
    round(sum(oi.order_item_subtotal)::numeric, 2) AS order_revenue
FROM orders AS o
    JOIN order_items AS oi
        ON o.order_id = oi.order_item_order_id
WHERE o.order_status IN ('COMPLETE', 'CLOSED')
GROUP BY 1;

SELECT * FROM daily_revenue
ORDER BY order_date;

CREATE TABLE daily_product_revenue
AS
SELECT o.order_date,
    oi.order_item_product_id,
    round(sum(oi.order_item_subtotal)::numeric, 2) AS order_revenue
FROM orders AS o
    JOIN order_items AS oi
        ON o.order_id = oi.order_item_order_id
WHERE o.order_status IN ('COMPLETE', 'CLOSED')
GROUP BY 1,2;

SELECT * FROM daily_product_revenue
ORDER BY 1, 3 DESC;



-- now we want to see the monthly revinue and the raw data(ie daily data as well)

SELECT to_char(dr.order_date::timestamp, 'yyyy-MM') AS order_month,
    dr.order_date,
    dr.order_revenue,
    sum(order_revenue) OVER (
        PARTITION BY to_char(dr.order_date::timestamp, 'yyyy-MM')
    ) AS monthly_order_revenue
FROM daily_revenue AS dr
ORDER BY 2;



-- use of sum function

SELECT dr.*,
    sum(order_revenue) OVER (PARTITION BY 1) AS total_order_revenue
FROM daily_revenue AS dr
ORDER BY 1;


-- Ranking rank() and dense_rank()

SELECT count(*) FROM daily_product_revenue;
SELECT * FROM daily_product_revenue
ORDER BY order_date, order_revenue DESC;

-- rank() OVER ()
-- dense_rank() OVER ()

-- Global Ranking
   -- rank() OVER (ORDER BY col1 DESC)
-- Ranking based on key or partition key
   -- rank() OVER (PARTITION BY col2 ORDER BY col1 DESC)



-- assign a rank based on the revinue this is the problem statement

-- To compute global ranks use ORDER BY only

SELECT order_date,
    order_item_product_id,
    order_revenue,
    rank() OVER (ORDER BY order_revenue DESC) AS rnk,
    dense_rank() OVER (ORDER BY order_revenue DESC) AS drnk
FROM daily_product_revenue
WHERE order_date = '2014-01-01 00:00:00.0'
ORDER BY order_revenue DESC;



-- Use both PARTITION BY as well as ORDER BY
-- PARTITION BY should have the key based on which data is supposed to be grouped
-- ORDER BY should have the keys based on which data is supposed to be sorted to compute ranks
-- We might have consider DESC under ORDER BY in most of the scenarios

SELECT order_date,
    order_item_product_id,
    order_revenue,
    rank() OVER (
        PARTITION BY order_date
        ORDER BY order_revenue DESC
    ) AS rnk,
    dense_rank() OVER (
        PARTITION BY order_date
        ORDER BY order_revenue DESC
    ) AS drnk
FROM daily_product_revenue
WHERE to_char(order_date::date, 'yyyy-MM') = '2014-01'
ORDER BY order_date, order_revenue DESC;



-- Filtering based on Global Ranks using Nested Queries and CTEs in SQL

-- Using Nested Query
SELECT * FROM (
    SELECT order_date,
        order_item_product_id,
        order_revenue,
        rank() OVER (ORDER BY order_revenue DESC) AS rnk,
        dense_rank() OVER (ORDER BY order_revenue DESC) AS drnk
    FROM daily_product_revenue
    WHERE order_date = '2014-01-01 00:00:00.0'
) AS q
WHERE drnk <= 5
ORDER BY order_revenue DESC;



-- Using Common Table Expressions or CTEs
WITH daily_product_revenue_ranks AS (
    SELECT order_date,
        order_item_product_id,
        order_revenue,
        rank() OVER (ORDER BY order_revenue DESC) AS rnk,
        dense_rank() OVER (ORDER BY order_revenue DESC) AS drnk
    FROM daily_product_revenue
    WHERE order_date = '2014-01-01 00:00:00.0'
) SELECT * FROM daily_product_revenue_ranks
WHERE drnk <= 5
ORDER BY order_revenue DESC;




-- Filtering based on Ranks with in each key using Nested Queries and CTEs in SQL

-- Using Common Table Expressions or CTEs
WITH daily_product_revenue_ranks AS (
    SELECT order_date,
        order_item_product_id,
        order_revenue,
        rank() OVER (
            PARTITION BY order_date
            ORDER BY order_revenue DESC
        ) AS rnk,
        dense_rank() OVER (
            PARTITION BY order_date
            ORDER BY order_revenue DESC
        ) AS drnk
    FROM daily_product_revenue
    WHERE to_char(order_date::date, 'yyyy-MM') = '2014-01'
) SELECT * FROM daily_product_revenue_ranks
WHERE drnk <= 5
ORDER BY order_date, order_revenue DESC;



--  for difference between rank() dense_rank()

CREATE TABLE student_scores (
    student_id INT PRIMARY KEY,
    student_score INT
);

INSERT INTO student_scores VALUES
(1, 980),
(2, 960),
(3, 960),
(4, 990),
(5, 920),
(6, 960),
(7, 980),
(8, 960),
(9, 940),
(10, 940);

SELECT * FROM student_scores
ORDER BY student_score DESC;

SELECT student_id,
    student_score,
    rank() OVER (ORDER BY student_score DESC) AS student_rank,
    dense_rank() OVER (ORDER BY student_score DESC) AS student_drank
FROM student_scores
ORDER BY student_score DESC;









