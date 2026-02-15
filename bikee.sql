create database bike;
show tables;
select * from  brands;
select * from categories;
select * from customers;
select * from order_items;
select * from orders;
select * from products;
select * from staffs;
select * from stocks;
select * from stores;

-- Q1 Retrieve all customers.
select concat(first_name,' ',last_name) as Customer_Name from customers;

-- Q2 Show products with list_price > 5000.
select product_name,list_price from products where list_price>5000;

-- Q3 List all brands alphabetically.
select * from brands
order by brand_name asc;

-- Q4  Display all orders placed after 2017-01-01.
select * from orders where order_date>'2017-01-01';

-- Q5 Get the top 10 most expensive products
select * from products 
order by list_price desc limit 10;

-- Q6  Count total number of customers.
select count(*) as total_number_customers from customers;

-- Q7 List all staff members from store_id = 2.
select * from stores where store_id=2;

-- Q8  Display product_name and list_price only.
select product_name,list_price from products;

-- Q9  Count how many orders exist in the dataset.
select count(order_id)  from orders;

-- Q10 Show each product along with its brand and category name
select p.product_name,b.brand_name,c.category_name from 
products p join categories c 
on p.product_id= c.category_id
join brands b 
on p.product_id=b.brand_id;

-- Q11 Show orders along with customer full name and the staff who handled the order
select o.order_id,concat(c.first_name,' ',c.last_name) as customer_name,concat(s.first_name,' ',s.last_name) as staff_name  from orders o 
join customers c on o.order_id=c.customer_id 
join staffs s on o.order_id=s.staff_id;

-- Q12  Calculate total sales (quantity × list_price) for each product
select (quantity*list_price) as total_sales ,order_id,item_id from order_items;

-- Q13 List the number of orders handled by each staff member.
select count(o.order_id),concat(s.first_name,' ',s.last_name) as staff_name from staffs s  
left join orders o on o.order_id=s.staff_id
group by staff_name;

-- Q14 Find the total number of customers in each state
select count(customer_id) as total_no_of_customers ,state from customers
group by state;

-- Q15  Show all products that have never been ordered 
select p.product_id,p.product_name ,oi.order_id from products p left join 
order_items oi on p.product_id=oi.product_id 
where oi.order_id is null;

-- Q16  Calculate average product price in each category.
select avg(p.list_price) as average_price,c.category_name from products p 
join categories c on p.product_id=c.category_id
group by c.category_name;

-- Q17 Find total quantity sold per brand.
select sum(oi.quantity) as total_qty_sold,b.brand_name from order_items oi 
join products p on oi.product_id=p.product_id 
join brands b 
on p.brand_id=b.brand_id
group by b.brand_name;

-- Q18  Display customers who have made more than 5 orders.
select c.customer_id, concat(c.first_name,' ',c.last_name) as full_name, count(o.order_id)  from customers c 
join orders o 
on o.order_id=c.customer_id 
group by c.customer_id , full_name 
having count(o.order_id)>5;

-- Q19 Show details of the highest priced order item in the dataset
SELECT oi.*, o.order_date, p.product_name FROM order_items oi JOIN orders o ON
oi.order_id = o.order_id JOIN products p ON oi.product_id = p.product_id ORDER BY
oi.list_price DESC LIMIT 1;

-- Q20 Rank products within each category by price (highest first).
select product_name,category_id,list_price ,RANK() OVER(partition by category_id order by list_price desc) as rank_ from products 
group by product_name,category_id,list_price
order by rank_ desc limit 1;


-- Q21 Find the top 3 most sold products in each category.
select product_id,product_name,category_id,qty from  (select p.product_id,p.product_name,p.category_id,sum(oi.quantity) as qty, row_number() OVER(partition by p.category_id order by sum(oi.quantity) desc) as rn 
from products  p join order_items oi 
on p.product_id=oi.product_id 
group by p.product_id,p.product_name,p.category_id ) temp where rn<=3 order by category_id,qty desc;

-- Q22  Show orders where total order amount is above the average order amount
select order_id, sum(quantity*list_price) as total_order_amount from order_items 
group by order_id;

WITH order_totals AS ( SELECT o.order_id, SUM(oi.quantity * oi.list_price) AS
order_total FROM orders o JOIN order_items oi ON o.order_id = oi.order_id GROUP BY
o.order_id ) SELECT ot.* FROM order_totals ot WHERE ot.order_total > (SELECT
AVG(order_total) FROM order_totals);

-- Q23 Find customers whose spending is above the 90th percentile.
with customer_spend as ( select distinct c.customer_id,concat(c.first_name,' ',c.last_name) as full_name , sum(oi.quantity*oi.list_price) as total_spend from 
customers c join orders o 
on c.customer_id=o.order_id join order_items oi 
on o.order_id=oi.order_id 
group by c.customer_id, full_name) ,
percent_val as (select ntile(90) over(order by total_spend) as p90 from customer_spend)
select cs .* from customer_spend as cs join percent_val as p on cs.total_spend>=p.p90;

-- Q24  List products where stock quantity is below the average stock of that store. 
with avg_store as (SELECT s.store_id, st.store_name, s.product_id, p.product_name, s.quantity,
AVG(s.quantity) OVER (PARTITION BY s.store_id) AS avg_store_stock FROM stocks s JOIN
products p ON s.product_id = p.product_id JOIN stores st ON s.store_id = st.store_id)
select * from avg_store where quantity<avg_store_stock;

-- Q25  Find the order with the maximum revenue for each customer.
SELECT customer_id, order_id, order_total FROM ( SELECT o.customer_id, o.order_id,
SUM(oi.quantity*oi.list_price) AS order_total, ROW_NUMBER() OVER (PARTITION BY
o.customer_id ORDER BY SUM(oi.quantity*oi.list_price) DESC) AS rn FROM orders o JOIN
order_items oi ON o.order_id = oi.order_id GROUP BY o.customer_id, o.order_id ) sub
WHERE rn = 1;

-- Q26  Calculate % contribution of each brand to total revenue.
with brand_revenue as (Select b.brand_name,b.brand_id,sum(oi.quantity*oi.list_price) as revenue
from order_items oi join products p 
on oi.item_id=p.product_id 
join brands b 
on p.product_id=b.brand_id
group by b.brand_name,b.brand_id) select br.brand_name,br.brand_id,br.revenue*100/sum(br.revenue) over() total_pct from brand_revenue br order by total_pct desc;

-- Q27 Find the day with the maximum number of orders.
SELECT order_date AS order_day, COUNT(*) AS orders_count FROM orders GROUP BY
order_day ORDER BY orders_count DESC LIMIT 1;

-- Q28 	 Which products should be restocked? (low stock across stores)
select p.product_id,p.product_name,s.store_id,sum(s.quantity) as total 
from products p join stocks s
on p.product_id=s.store_id
group by p.product_id,p.product_name,s.store_id
having  total>10;

-- Q29 	Which category contributes the highest revenue?
select c.category_name,sum(oi.quantity*oi.list_price) as revenue from 
categories c join products p 
on c.category_id=p.product_id
join order_items oi on 
p.product_id=oi.product_id 
group by c.category_name
order by revenue desc limit 1;

sELECT c.category_id, c.category_name, SUM(oi.quantity*oi.list_price) AS revenue
FROM order_items oi JOIN products p ON oi.product_id = p.product_id JOIN categories
c ON p.category_id = c.category_id GROUP BY c.category_id, c.category_name ORDER BY
revenue DESC LIMIT 1;









