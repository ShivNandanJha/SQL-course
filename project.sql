-- 1. Create Customers Table
CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100),
    city VARCHAR(50),
    segment VARCHAR(50)
);

-- 2. Create Products Table
CREATE TABLE products (
    product_id VARCHAR(10) PRIMARY KEY,
    product_name VARCHAR(100),
    category VARCHAR(50),
    price DECIMAL(10, 2)
);

-- 3. Create Orders Table
CREATE TABLE orders (
    order_id VARCHAR(10) PRIMARY KEY,
    customer_id INT,
    product_id VARCHAR(10),
    order_date DATE,
    quantity INT,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

select * from customers;
select * from products;

select * from orders;


SELECT customer_name,
LENGTH(customer_name)
FROM customers

select *, CONCAT (customer_name, " from ", city) as customer_info
from customers;

SELECT
SUBSTRING(customer_name,4,8)
FROM customers;


select concat (UPPER(customer_name)," | " ,lower(city))
from customers


select 
   o.order_id,
   p.product_name,
   p.price,
   o.quantity,
   (p.price * o.quantity) as revenue,
   round(p.price * o.quantity) as rounded_revenue
from orders o
join products p on o.product_id = p.product_id;

WITH sales AS (
    SELECT
   o.order_id,
   p.product_name,
   p.price,
   o.quantity,
        p.price * o.quantity AS revenue
    FROM orders o
    JOIN products p
        ON o.product_id = p.product_id
)
SELECT *,
       ROUND(revenue) AS rounded_revenue
FROM sales;



SELECT 
    order_date,
    DAY(order_date) AS order_day
FROM orders;

SELECT CURRENT_DATE;


SELECT
    order_id,
    order_date,
    DATEDIFF(CURRENT_DATE, order_date) AS days_since_order
FROM orders;

SELECT
    MONTH(order_date) AS month_no,
    COUNT(*) AS total_orders
FROM orders
GROUP BY MONTH(order_date);



SELECT order_id,
    order_date,
    DAY(order_date) AS order_day,
    MONTH(order_date) AS order_month,
    YEAR(order_date) AS order_year
FROM orders 
WHERE MONTH(order_date) = 3 AND YEAR(order_date) = 2025;

SELECT
    o.order_id,
    p.product_name,
    p.price * o.quantity AS revenue,

    CASE
        WHEN p.price * o.quantity >= 50000 THEN 'High Value'
        WHEN p.price * o.quantity >= 10000 THEN 'Medium Value'
        ELSE 'Low Value'
    END 
    AS revenue_category

FROM orders o
JOIN products p
    ON o.product_id = p.product_id;

SELECT o.order_id, p.product_name, p.price * o.quantity AS revenue,
   case 
       when p.price * o.quantity >= 50000 then 'High order'
       when p.price * o.quantity >= 10000 then 'Medium order'
       else 'Small order'
    end as order_size
from orders o
join products p
on o.product_id = p.product_id;


SELECT 
    c.customer_name, o.order_id 
from customers c
inner join orders o
   on c.customer_id = o.customer_id


select o.order_id, c.customer_name, p.product_name,o.quantity, p.price*o.quantity as revenue
from orders o
join customers c on o.customer_id = c.customer_id
join products p on o.product_id = p.product_id;

select p.product_id,p.product_name,o.order_id
from products p
left join orders o on p.product_id=o.product_id
where o.order_id is null;


SELECT
    o.order_id,
    p.product_name
FROM orders o
RIGHT JOIN products p
    ON o.product_id = p.product_id;

select o.order_id, p.product_name 
from orders o
left join  products p on o.product_id = p.product_id 


select product_name, SUM(p.price * o.quantity) AS total_revenue
from products p
join orders o on p.product_id = o.product_id
group by product_name
having SUM(p.price * o.quantity) > 20000;

select product_name, SUM(p.price * o.quantity) AS total_revenue
from orders o
join products p on p.product_id = o.product_id
group by product_name
having SUM(p.price * o.quantity) > 20000;


select order_id, order_date ,
       RANK( ) OVER (
        order by DAY(order_date)
       ) as row_num
from orders;



with revenue AS (
    select order_id, p.price * o.quantity as revenue
from orders o
join products p on o.product_id = p.product_id
)
SELECT
    c.city,
    o.order_id,
    r.revenue,

        RANK() OVER(
        PARTITION BY c.city
        ORDER BY r.revenue DESC
        ) AS city_rank,


        DENSE_RANK() OVER(
        PARTITION BY c.city
        ORDER BY r.revenue DESC
        ) AS city_Dense_rank

FROM orders o
JOIN customers c
    ON o.customer_id = c.customer_id
JOIN products p
    ON o.product_id = p.product_id
JOIN revenue r ON o.order_id = r.order_id;


select order_id, order_date, p.price*o.quantity as revenue,
         sum (p.price * o.quantity) over ()
           as running_revenue
        from orders o join products p on o.product_id = p.product_id
         

select product_name, price from products
where price > (select avg(price) from products);

select customer_name , city from customers
where city in (select customer_name from customers where segment = 'Consumer');

select customer_name, city from customers where customer_id in (select customer_id from orders)


with sales as (
    select o.order_id, p.product_name, p.price*o.quantity as revenue 
    from orders o
    join products p on o.product_id = p.product_id
)

select * from sales 
where revenue > 20000;


with total_revenue as ( 
    select p.product_name, sum (p.price * o.quantity) as revenue
    from orders o
    join products p on o.product_id = p.product_id
    group by p.product_name),
ranked_revenue as (
    select *, dense_rank() over (order by revenue desc) as revenue_rank
    from total_revenue
)

select product_name, revenue, revenue_rank
from ranked_revenue 
where revenue_rank <= 3;


select order_id, order_date, p.price*o.quantity as revenue,
   lag(p.price*o.quantity) over (order by order_date) as previous_revenue,
   p.price * o.quantity -  lag (p.price*o.quantity) over (order by order_date) as revenue_change 
   from orders o  
   join products p on o.product_id = p.product_id


with lead_date as (
    select order_id, order_date, lead (order_date) over (order by order_date) as next_order_date
    from orders o
    join products p on o.product_id = p.product_id
)

select *,
next_order_date,
datediff(
    next_order_date, order_date
)   as days_until_next_order
from lead_date4


WITH city_orders AS
(
    SELECT
        c.customer_name,c.city,
        sum (p.price * o.quantity) AS revenue,

        ROW_NUMBER() OVER(
            PARTITION BY c.city
            ORDER BY sum (p.price * o.quantity) DESC
        ) AS rn

    FROM orders o
    JOIN customers c
        ON o.customer_id = c.customer_id
    JOIN products p
        ON o.product_id = p.product_id
    GROUP BY c.city, c.customer_name
)

SELECT
   *
FROM city_orders
WHERE rn = 1


select c.customer_name, o.order_id, , p.price*o.quantity as revenue 
ROW_NUMBER() over (partition by c.customer_name order by o.order_date )desc as order_date
join customers c on o.customer_id = c.customer_id
join products p on o.product_id = p.product_id
where order_rank = 1;


SELECT
        sum(CASE
            WHEN p.category ="electronics"
            THEN p.price * o.quantity
        
        END)
         AS electronics_revenue,
    
      SUM(  CASE
            WHEN p.category ="Furniture"
            THEN p.price * o.quantity
            
        END)
    AS furniture_revenue

FROM orders o
JOIN products p
    ON o.product_id = p.product_id;


select count(o.order_id) as total_orders ,
count (
    case 
       when p.price* o.quantity >= 50000 then 1
       END
) as high_value_orders,
sum (
    case 
    when p.price* o.quantity >= 50000 then p.price * o.quantity
    END
) as high_value_revenue
from orders o
join products p on o.product_id = p.product_id  

 
with customer_revenue as (
    select c.customer_name , c.city, sum(p.price*o.quantity) as total_revenue
    from orders o
    join products p on o.product_id = p.product_id
    join customers c on o.customer_id = c.customer_id
    group by c.customer_name, c.city
),
ranked_customer AS (
    select *, ROW_NUMBER() OVER (partition by city order by total_revenue desc )as revenue_rank
from customer_revenue ) 

 select customer_name, city, total_revenue
    from ranked_customer
    where revenue_rank <=2;


with product_revenue as (
    select c.city,p.product_name , sum(p.price*o.quantity) as total_revenue
    from orders o
    join products p on o.product_id = p.product_id
    join customers c on o.customer_id = c.customer_id
    group by c.city, p.product_name
),
ranked_product as (
    select *, row_number () over ( partition by city order by total_revenue desc) as revenue_rank
    from product_revenue
)

select city, product_name, total_revenue
from ranked_product
where revenue_rank <= 2;


SELECT
    CASE
        WHEN NULL = NULL THEN 'TRUE'
        ELSE 'FALSE'
    END;

    select count (102,NULL,102) nt


select c.customer_id, o.order_date, p.price * o.quantity AS revenue,
    FIRST_VALUE (
        p.price * o.quantity
        )OVER (
            PARTITION BY c.customer_id
        ORDER BY o.order_date 
    ) as first_revenue
from orders o
join customers c on o.customer_id = c.customer_id
join products p on o.product_id = p.product_id



select c.customer_name, o.order_date, p.price*o.quantity as revenue,
    LAST_VALUE (
        p.price*o.quantity
    ) over (
        partition by c.customer_name
        order by o.order_date
        ROWS BETWEEN
UNBOUNDED PRECEDING
AND UNBOUNDED FOLLOWING
    ) as last_revnue
from orders o
join customers c on o.customer_id = c.customer_id
join products p on o.product_id = p.product_id

select c.customer_name, sum (p.price * o.quantity) as total_revenue ,
    NTILE(3) over (
        order by sum(p.price*o.quantity) DESC
    ) as customer_segment 
from orders o 
join customers
    c on o.customer_id = c.customer_id
join products p on o.product_id = p.product_id
group by c.customer_name


with customer_revenue as (
    select c.customer_name, sum(p.price * o.quantity) as total_revenue
    from orders o
    join products p on o.product_id = p.product_id
    join customers c on o.customer_id = c.customer_id
    group by c.customer_name
)

select * , NTILE (3) over (order by total_revenue DESC) as customer_segment 
from customer_revenue