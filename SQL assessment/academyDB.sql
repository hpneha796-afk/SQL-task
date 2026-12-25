drop database if exists academydb;
create database academydb;
use academydb;

create table students (
  student_ID int primary key auto_increment,
  student_name varchar(100) not null,
  email varchar(100) not null unique,
  age int
);

create table courses (
  course_ID int primary key,
  course_name varchar(100) not null,
  category varchar(50),
  courses_fee decimal(10,2)
);

create table enrollments (
  enrollment_ID int primary key,
  student_ID int,
  course_ID int,
  enrollment_date date,
  amount_paid decimal(10,2),
  marks int,
  foreign key (student_ID) references students(student_ID),
  foreign key (course_ID) references courses(course_ID)
);
-- DML

INSERT into students (student_name , email , age) values
('ammu' , 'ammua23@gamil.com' , 22),
('sonu' , 'sonu12@gmail.com' , 25);
insert into courses values
(1 , 'mysql' , ' programming' , 40000),
(2, 'power bi' , 'data analytics' , 50000);
insert into enrollments values
(1,1,1,'2025-01-14' , 40000,76),
(2,2,2,'2025-02-18' , 55000,80);

select * from students 
where student_ID>2;

select * from courses
where category = 'programming' or category = 'data analytics';
 select * from enrollments where amount_paid between 25000 and 50000;
 select * from students where student_name like 'A%';
 
 -- aggregation
 
 select sum(amount_paid_) from enrollments;
 select avg(amount_paid) from enrollments;
 select course_ID, sum(amount_paid) from enrollments group by course_ID;
 select course_ID , sum(amount_paid) from enrollments
 group by course_ID having sum(amount_paid)>100000;
 
 -- JOINS
 
 select s.student_name , c.course_name
 from students s
 inner join enrollments e on s.student_ID = e.student_ID
 inner join courses c on e.course_ID = c.course_ID;
 
 select s.student_name , e.course_ID
 from students s
 left join enrollments e on s.student_ID = e.student_ID;
 
 -- window function & built_in function
 
 select student_ID , course_ID , marks,
 row_number() over (partition by course_ID order by marks desc) as seq_no
 from enrollments;
 
 select upper(student_name) from students;
 
 select year (enrollment_date) from enrollments;
