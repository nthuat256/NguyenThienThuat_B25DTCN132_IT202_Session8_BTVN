create database miniproject_ss8;
use miniproject_ss8;
create table categories (
    category_id int primary key auto_increment,
    category_name varchar(100) not null,
    description varchar(100)
);

create table customer (
    customer_id int primary key auto_increment,
    customer_name varchar(100) not null,
    email varchar(100) not null unique,
    phone varchar(20) not null unique,
    address varchar(255) not null
);

create table products (
    product_id int primary key auto_increment,
    product_name varchar(100) not null,
    price decimal(10,2) not null check(price > 0),
    product_description varchar(250) not null,
    category_id int not null,
    foreign key (category_id) references categories(category_id)
);

create table orders (
    order_id int primary key auto_increment,
    order_date datetime default current_timestamp,
    status varchar(50) not null,
    total_amount decimal(12,2) not null check (total_amount >= 0),
    customer_id int,
    foreign key (customer_id) references customer(customer_id)
);

create table order_detail (
    order_detail_id int primary key auto_increment,
    quantity int not null check (quantity > 0),
    unit_price decimal(10,2) not null check(unit_price >=0),
    subtotal decimal(10,2) not null check (subtotal >=0),
    order_id int not null,
    product_id int not null,
    unique(order_id, product_id),
    foreign key (order_id) references orders(order_id),
    foreign key (product_id) references products(product_id)
);

insert into categories (category_name, description) values
('Áo', 'Các loại áo thời trang'),
('Quần', 'Các loại quần thời trang'),
('Giày', 'Giày dép các loại'),
('Phụ kiện', 'Phụ kiện thời trang'),
('Túi xách', 'Các loại túi xách');

insert into customer (customer_name, email, phone, address) values
('Nguyễn Văn A', 'a@gmail.com', '0900000001', 'Hà Nội'),
('Trần Thị B', 'b@gmail.com', '0900000002', 'Hồ Chí Minh'),
('Lê Văn C', 'c@gmail.com', '0900000003', 'Đà Nẵng'),
('Phạm Thị D', 'd@gmail.com', '0900000004', 'Hải Phòng'),
('Hoàng Văn E', 'e@gmail.com', '0900000005', 'Cần Thơ');

insert into products (product_name, price, product_description, category_id) values
('Áo thun basic', 150000, 'Áo thun cotton', 1),
('Quần jean xanh', 400000, 'Quần jean nam', 2),
('Giày sneaker', 800000, 'Giày thể thao', 3),
('Thắt lưng da', 200000, 'Phụ kiện nam', 4),
('Túi xách nữ', 600000, 'Túi thời trang', 5);

insert into orders (status, total_amount, customer_id) values
('pending', 550000, 1),
('completed', 800000, 2),
('pending', 150000, 3),
('completed', 1000000, 4),
('pending', 600000, 5);

insert into order_detail (quantity, unit_price, subtotal, order_id, product_id) values
(1, 150000, 150000, 1, 1),
(1, 400000, 400000, 1, 2),
(1, 800000, 800000, 2, 3),
(1, 150000, 150000, 3, 1),
(1, 600000, 600000, 5, 5);

update customer
set email = 'j@gmail.com'
where customer_id = 3;

update products
set price = 30000
where product_id = 1;

set sql_safe_updates = 0;

delete from order_detail
where order_id in (
    select order_id from orders where customer_id = 3
);

delete from orders
where customer_id = 3;

delete from customer
where customer_id = 3;

alter table customer
add column gender enum('Nam', 'Nữ') not null default 'Nam',
add column birth_date date;

update customer set gender = 'Nam', birth_date = '1990-05-10' where customer_id = 1;
update customer set gender = 'Nữ', birth_date = '2000-03-22' where customer_id = 2;
update customer set gender = 'Nam', birth_date = '1995-07-15' where customer_id = 3;
update customer set gender = 'Nữ', birth_date = '1988-09-05' where customer_id = 4;
update customer set gender = 'Nữ', birth_date = '2002-11-30' where customer_id = 5;

select 
    customer_name as 'họ tên',
    email as 'email',
    case 
        when gender = 'Nam' then 'Nam'
        when gender = 'Nữ' then 'Nữ'
        else 'Không xác định'
    end as 'giới tính'
from customer;

select 
    customer_name as 'họ tên',
    birth_date as 'ngày sinh',
    year(now()) - year(birth_date) as 'tuổi'
from customer
order by birth_date desc
limit 3;

select 
    o.order_id as 'mã đơn',
    c.customer_name as 'tên khách hàng',
    o.order_date as 'ngày đặt',
    o.status as 'trạng thái',
    o.total_amount as 'tổng tiền'
from orders o
inner join customer c on o.customer_id = c.customer_id;

select 
    c.category_name as 'danh mục',
    count(p.product_id) as 'số sản phẩm'
from categories c
inner join products p on c.category_id = p.category_id
group by c.category_id, c.category_name
having count(p.product_id) >= 2;

select 
    product_name as 'tên sản phẩm',
    price as 'giá'
from products
where price > (
    select avg(price) from products
);

select 
    c.category_name as 'danh mục',
    sum(od.subtotal) as 'tổng doanh thu'
from categories c
inner join products p on c.category_id = p.category_id
inner join order_detail od on p.product_id = od.product_id
group by c.category_id, c.category_name
having sum(od.subtotal) > (
    select avg(category_revenue) 
    from (
        select sum(od2.subtotal) as category_revenue
        from categories c2
        inner join products p2 on c2.category_id = p2.category_id
        inner join order_detail od2 on p2.product_id = od2.product_id
        group by c2.category_id
    ) as avg_table
) * 1.2;

select 
    customer_name as 'tên khách hàng',
    email as 'email',
    phone as 'số điện thoại'
from customer
where customer_id not in (
    select distinct customer_id from orders
    where customer_id is not null
);

select 
    p.product_name as 'tên sản phẩm',
    p.price as 'giá',
    c.category_name as 'danh mục'
from products p
inner join categories c on p.category_id = c.category_id
where p.price = (
    select max(p2.price)
    from products p2
    where p2.category_id = p.category_id
);

insert into categories (category_name, description) 
values ('Điện tử', 'Thiết bị điện tử');

insert into products (product_name, price, product_description, category_id) 
values ('Tai nghe', 500000, 'Tai nghe bluetooth', 6);

insert into order_detail (quantity, unit_price, subtotal, order_id, product_id) 
values (1, 500000, 500000, 2, 6);

select customer_name as 'khách hàng vip'
from customer
where customer_id in (
    select customer_id from orders
    where order_id in (
        select order_id from order_detail
        where product_id in (
            select product_id from products
            where category_id in (
                select category_id from categories
                where category_name = 'Điện tử'
            )
        )
    )
);