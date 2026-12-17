create database collageDB;
use collageDB;
create table students (
student_id int,
student_name varchar(40),
gender char(1),
DOB date,
CGPA float,
fees decimal (10,2),
Is_placed boolean,
Address text,
Adm_Time datetime
);
desc students;
alter table students
add column email varchar(100);
alter table students
modify name varchar(80);
alter table students
drop column email;
rename table students to student_details;
use collagedb;
insert into student_details
(student_id,student_name,gender,DOB,CGPA,fees,Is_placed,Address,Adm_Time)
values
(01, 'Ammu', 'F', '2001-09-04', 7.8, 60000.00,true, 'Calicut', '2026-08-30 08:00:00'),
(02, 'Nandu', 'F', '2000-07-11', 5.3, 70000.00,true, 'Palakkad', '2026-07-25 07:00:00'),
(03, 'Appu', 'M', '2003-06-03', 7.5, 40000.00, true, 'Ernakulam', '2026-05-09 12:04:00'),
(04, 'Anu', 'M', '1999-09-11', 8.4, 30000.00, true, 'Thrissur', '2026-02-06 05:00:00'),
(05, 'Anagha', 'F',' 2001-03-11', 6.7, 40000.00, true, 'Idukki', '2026-05-09 07:00:00');
select * from student_details;
truncate table student_details;

create table Courses (
Course_ID int primary key,
Course_name varchar (30)
);
insert into Courses
(Course_ID, Course_name)
values
(1, 'Data Analytics' ),
(2, 'Python Programming' ),
(3, 'Full Stack Development' ),
(4, 'Web Development' ),
(5, 'SQL Programming' );
select * from Courses;
select student_name , CGPA from student_details;
update student_details set CGPA = 8.5 where student_id = 1;
set sql_safe_updates = 0;
select * from  student_details;
select a.student_name,a.fees from student_details as a
where a.fees > 40000.00;
desc student_details;

select student_name,fees from student_details where fees > 20000.00;
select student_id, student_name, CGPA, is_placed
from student_details
where CGPA >= 8.0;

select student_id, student_name, gender, CGPA from student_details
where gender = 'F' and CGPA >= 8.0;

select student_name, gender, CGPA from student_details
where gender = 'M'
or CGPA > 7.0;

select student_id , student_name , gender , CGPA
from student_details
where not CGPA > 7.0;

select student_name , fees 
from student_details
order by fees asc;

select student_name , fees
from student_details
order by fees desc
limit 3;

select student_name , address
from student_details
order by student_name asc;

select student_name , CGPA
from student_details
order by CGPA desc
limit 1 , 3;

select count(*)  as  fees,
sum(fees) as total_fees,
avg(CGPA) as average_CGPA,
max(fees) as maximum_fees,
min(CGPA) as minimum_CGPA
from student_details;

select gender , count(*) as student_id
from student_details
group by gender;

select student_name , gender , CGPA ,
row_number () over (
partition by gender
order by CGPA desc)
as row_num from student_details;

select student_name , gender , CGPA,
lead ( CGPA , 1) over (
partition by gender
order by CGPA desc )
as next_CGPA
from student_details;

select student_name , gender , CGPA,
lag (CGPA , 1) over (
partition by gender
order by CGPA desc )
as previous_CGPA
from student_details;

create table payment_details (
payment_id int primary key,
student_id int,
payment_date date,
amount decimal (10,2),
payment_method varchar (30),
payment_status varchar (20)
);

insert into  payment_details
(payment_id, student_id, payment_date, amount, payment_method, payment_status)
VALUES
(1, 1, '2026-11-20', 5000.00, 'UPI', 'Paid'),
(2, 2, '2026-11-20', 6000.00, 'Cash', 'Paid'),
(3, 3, '2026-11-20', 4500.00, 'UPI', 'Pending'),
(4, 4, '2026-11-20', 7000.00, 'Card', 'Paid'),
(5, 5, '2026-11-20', 5500.00, 'UPI', 'Paid');
select * from payment_details;

-- inner join

select s.student_id , s.student_name , p.payment_date , p.amount
from student_details as s
inner join payment_details as p
on s.student_id = p.student_id;

-- left join

select s.student_id , s.student_name , p.payment_date , p.amount
 from student_details as s
 left join payment_details as p
 on s.student_id = p.student_id;
 
 desc student_details;
 
 delete from payment_details
 where payment_id = 1;
 select * from payment_details;
 
 -- right join
 
 select s.student_id , s.student_name , p.payment_date , p.amount
 from student_details as s
 right join payment_details as p
 on s.student_id = p.student_id;
 
 desc student_details;
 
 -- cross join
 
 select s.student_name , c.course_name
 from student_details as s
 cross join courses as c;
 
 -- self join
 
 select s.student_id , student_name , p.amount
 from student_details as s
 left join payment_details as p
 on s.student_id = p.student_id
 
 union
 
 select s.student_id , s.student_name , p.amount
 from student_details as s
 right join payment_details as p
 on s.student_id = p.student_id;
 
 -- Built in mathematical function
 
 select 
 abs(-25) as absolute_value,
 ceil(4.3) as ceiling_value,
 floor(4.5) as floor_value,
 round(10.567 , 3) as round_value,
 mod(11,3) as remainder,
 power(3,2) as power_value,
 sqrt(46) as square_root;
 
 -- string function
 
 select
 upper('Neha') as name_upper,
 lower('NEHA') as name_lower,
 length('Neha') as name_length,
 concat('Neha' , 'hp') as full_name,
 trim('Neha') as space_remove,
 substring('customer' , 1,4) as extract_part,
 replace('data analyst' , 'analyst' , 'science') as cleaned_name;
 
 select
 year(DOB) as year,
 month(DOB) as month,
 day(DOB) as day
 from student_details;
 
 