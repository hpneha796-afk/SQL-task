create database hoteldb;
use hoteldb;
create table guests(
guest_id int,
guest_name varchar(50),
gender varchar(10),
age int,
phone varchar(15),
email varchar(100),
city varchar(50)
);
desc guests;