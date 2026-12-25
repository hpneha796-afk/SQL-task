create database libraryDB;
use libraryDB;
create table books (
book_id int primary key,
book_name varchar (100),
author varchar (50),
category varchar (30),
availability varchar (20)
);

create table members (
member_id int primary key,
member_name varchar (50),
gender char (1),
phone varchar (15),
city varchar (30)
); 

create table borrowing (
borrow_id int primary key,
book_id int,
member_id int,
borrow_date date,
return_date date
);
show tables;

insert into books values
(1, 'wings of fire' , 'apj abdul kalam' , 'biography' , 'available'),
(2, 'the alchemist' , 'paulo coelho' , 'fiction' , 'borrowed'),
(3, 'atomic habits' , 'james clear' , 'self help' , 'available'),
(4, 'rich dad poor dad' , 'robert kiyosaki' , 'finance' , 'borrowed'),
(5, 'ikigai' , 'hector garcia' , 'self help' , 'available');

insert into members values
(01, 'anu' , 'f' ,  '9898545678' , 'kozhikode'),
(02, 'rahul' , 'm' , '7890456310' , 'kochi'),
(03, 'meera' , 'f' , '9845342126' , 'kannur'),
(04, 'arun' , 'm' , '9876543212' , 'palakkad'),
(05, 'diya' , 'f' , '9878543214' , 'thrissur'); 

insert into borrowing values
(1, 2 , 01 , '2026-11-10' , '2026-11-15'),
(2, 4 , 02 , '2026-11-11' , '2026-11-15'),
(3, 1 , 03 , '2026-11-08' , '2026-11-12'),
(4, 3 , 04 , '2026-11-09' , '2026-11-13'),
(5, 5 , 05 , '2026-11-10' , '2026-11-14');

select * from books;

select * from members;

select * from borrowing;

update members
set city = 'bangalore'
where member_id = 01;

select * from members; 
  
-- inner join

select
m.member_id , m. member_name , b.book_name , br.borrow_date , br.return_date
from members as m
inner join borrowing as br
on m.member_id = br.member_id
inner join books as b
on br.book_id = b.book_id;

-- left join 

select
m.member_id , m.member_name , br.borrow_date , br.return_date
from members as m
left join borrowing as br
on m.member_id = br.member_id;

-- right join

select m.member_id , m.member_name , br.borrow_date , br.return_date
from members as m
right join borrowing as br
on m.member_id = br.member_id;

-- cross join

select 
m.member_name , b.book_name
from members as m
cross join books as b;

-- mathematical function

select
abs(book_id -1),
ceil(book_id  + 2.1),
floor(book_id + 2.8),
round(book_id +2.567 , 3),
mod(book_id , 4),
power(book_id, 2),
sqrt(book_id)
from books;

-- string functoion

select
upper(book_name) as upper_name,
lower(book_name) as lower_name,
concat(book_name , ' ' , author) as full_name,
trim(book_name) as trim_name,
substring(book_name , 1 ,3) as substring_name,
replace(book_name , 'a' , 'A') as replace_name
from books;

-- date and time function

 select
 year(borrow_date) as borrow_year,
 month(borrow_date) as borrow_month,
 day(borrow_date) as borrow_day
 from borrowing;
 
 -- union
 
  select book_id , book_name
 from books
 union
 select book_id , book_name
 from books;
 
 -- union all
 
 select book_id , book_name
 from books
 union all
 select book_id , book_name
 from books;
 
 -- self join
 
 select
 b1.book_name as book,
 b2.book_name as book_name2
 from books as b1
 left join books as b2
 on b1.author = b2.author;