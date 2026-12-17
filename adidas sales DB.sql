create database salesdata;
use salesdata;
create table sales(
retailer varchar(20),
retailer_id int,
invoice_date date,
region varchar(12),
state varchar(20),
city varchar(20),
product varchar(100),
price_per_unit int,
unit_sold int,
total_sales int,
operating_profit int,
sales_method varchar(20)
);
