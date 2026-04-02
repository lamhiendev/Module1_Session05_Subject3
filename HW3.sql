-- tạo bảng mẫu
create table customers(
	customer_id serial primary key,
	customer_name varchar(50) not null,
	city varchar(50) not null
);

create table orders(
	order_id serial primary key,
	customer_id serial references customers(customer_id),
	order_date date,
	total_price decimal(10,2)
);

create table order_items (
	item_id serial primary key,
	order_id serial references orders(order_id),
	product_id serial references products(product_id),
	quantity int,
	price decimal(10,2)
);

-- insert dữ liệu mẫu
insert into customers (customer_name, city) values
	('Nguyễn Văn A','Hà Nội'),
	('Trần Thị B','Đà Nẵng'),
	('Lê Văn C','Hồ Chí Minh'),
	('Phạm Thị D','Hà Nội');

insert into orders(order_id, customer_id, order_date, total_price) values
	(101,1,'2024-12-20',3000),
	(102,2,'2025-01-05',1500),
	(103,1,'2025-02-10',2500),
	(104,3,'2025-02-15',4000),
	(105,4,'2025-03-01',800);

insert into order_items(order_id, product_id, quantity, price) values
	(101,1,2,1500),
	(102,2,1,1500),
	(103,3,5,500),
	(104,2,4,1000);

-- Viết truy vấn hiển thị tổng doanh thu và tổng số đơn hàng của mỗi khách hàng:
-- Chỉ hiển thị khách hàng có tổng doanh thu > 2000
-- Dùng ALIAS: total_revenue và order_count
select c.customer_id,sum(total_price) as total_revenue,count(*) as order_count
from orders o join customers c on o.customer_id = c.customer_id
group by o.customer_id, c.customer_id
having sum(total_price) > 2000;


-- Viết truy vấn con (Subquery) để tìm doanh thu trung bình của tất cả khách hàng
-- Sau đó hiển thị những khách hàng có doanh thu lớn hơn mức trung bình đó
select c.customer_name,sum(o.total_price) as total_revenue from customers c join orders o on o.customer_id = c.customer_id
group by c.customer_id, c.customer_name
having sum(o.total_price) >(select avg(customer_total) from (select sum(total_price) as customer_total from orders group by customer_id) as sub);




-- Dùng HAVING + GROUP BY để lọc ra thành phố có tổng doanh thu cao nhất
select c.city,sum(o.total_price) as city_revenue from customers c join orders o on c.customer_id = o.customer_id
group by c.city
having sum(o.total_price) >= ALL(
	select sum(total_price)
	from customers c2
	join orders o2 on c2.customer_id = o2.customer_id
	group by c2.city
)
-- (Mở rộng) Hãy dùng INNER JOIN giữa customers, orders, order_items để hiển thị chi tiết:
-- Tên khách hàng, tên thành phố, tổng sản phẩm đã mua, tổng chi tiêu
select 
	c.customer_name, 
	c.city, 
	sum(oi.quantity) as total_items, 
	sum(oi.quantity * oi.price) as total_revenue
from
	orders o 
	join customers c on o.customer_id = c.customer_id
	join order_items oi on o.order_id = oi.order_id
group by c.customer_id,c.customer_name,c.city
	