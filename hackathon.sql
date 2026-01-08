-- HN-K24-CNTT3-ViTrungQUy-002; 
create database hackathon;
use hackathon;
-- bang khach hang
create table Customers (
customer_id varchar(10) primary key,
full_name varchar(255) not null,
phone varchar(15) not null unique,
address varchar(255) not null
);

-- bang nhan vien bao hiem
create table InsuranceAgents (
agent_id varchar(10) primary key,
full_name varchar(100) not null,
region varchar(50) not null,
years_of_experience int check (years_of_experience >=0),
commission_rate decimal(5,2) check (commission_rate >=0)
);
-- Bang hop dong bao hiem
create table Policies(
policy_id int primary key auto_increment,
customer_id varchar(10),
foreign key(customer_id) references Customers(customer_id),
agent_id varchar(10),
foreign key (agent_id) references InsuranceAgents(agent_id),
start_date timestamp not null,
end_date timestamp not null,
status enum('Active','Expired','Cancelled')
);
-- Bang chi tra boi thuong
create table ClaimPayments(
payment_id int primary key auto_increment,
policy_id int,
foreign key (policy_id) references Policies(policy_id),
payment_method varchar(50) not null,
payment_date timestamp default current_timestamp,
amount decimal(15,2) check(amount>0)
);

-- Them du lieu cho bang Customers
insert into Customers(customer_id,full_name,phone,address)
values ('C001','Nguyen Van An','0912345678','HaNoi,VietNam'),
       ('C002','Tran Thi Binh','0923456789','Ho Chi Minh,Vietnam'),
	   ('C003','Le Minh Chau','0934567890','Da Nang,Vietnam'),
       ('C004','Pham Hoang Duc','0945678901','Can Tho, Vietnam'),
       ('C005','Vu Thi Hoa','0956789012','Hai Phong,Vietnam');

-- Them du lieu cho bang InsuranceAgents
insert into InsuranceAgents(agent_id,full_name,region,years_of_experience,commission_rate)
values ('A001','Nguyen Van Minh','Mien Bac',10,5.50),
	   ('A002','Tran Thi Lan','Mien Nam',15,7.00),
	   ('A003','Le Hoang Lan','Mien Trung',8,4.50),
	   ('A004','Pham Quang Huy','Mien Tay',20,8.00),
       ('A005','Vu Thi Mai','Mien Bac',5,3.50);

-- Them du lieu cho bang Policies
insert into Policies(customer_id,agent_id,start_date,end_date,status)
values ('C001','A001','2024-01-01 08:00:00','2025-01-01 08:00:00','Active'),
       ('C002','A002','2024-02-01 09:30:00','2025-02-01 09:30:00','Active'),
       ('C003','A003','2023-03-02 10:00:00','2024-03-02 10:00:00','Cancelled'),
	   ('C004','A004','2024-05-02 14:00:00','2025-05-02 14:00:00','Expired'),
	   ('C005','A005','2024-06-03 15:30:00','2025-06-03 15:30:00','Active');	

-- Them du lieu cho bang ClaimPayments
insert into ClaimPayments(policy_id,payment_method,payment_date,amount)
values (1,'Bank Transfer','2024-05-01 08:45:00',5000000.00),
       (2,'Bank Transfer','2024-06-01 10:00:00',7500000.00),
       (4,'Cash','2024-08-02 15:00:00',2000000.00),
       (1,'Bank Transfer','2024-08-02 15:00:00',3000000.00),
       (3,'Credit Card','2023-10-05 14:00:000',1500000.00);

-- Thay doi dia chi cua khach hang id=C002
update customers
set address = 'District 1, Ho Chi Minh City'
where customer_id = 'C002';

-- Thay doi trang thai cua nhan vien co ma A001
update insuranceagents
set years_of_experience = years_of_experience + 2,
    commission_rate = commission_rate + 1.5
where agent_id = 'A001';

-- Xoa tat ca cac hop dong trong bang Polices co trang thai Cancelled va bat dau truoc ngay "2024-06-15".
delete from policies
where status = 'Cancelled'
and start_date < '2024-06-15';

-- Danh sach nhan vien co so nam kinh nghiem tren 8
select agent_id, full_name, region
from insuranceagents
where years_of_experience > 8;

-- Lay thong tin cua nhung khach hang co ten chua tu khoa Nguyen
select customer_id, full_name, phone
from customers
where full_name like '%nguyen%';

-- Hien thi danh sach tat ca cac hop dong sap xep theo ngay start giam dan
select policy_id, start_date, status
from policies
order by start_date desc;

-- Lay thong tin 3 ban ghi dau tien co phuong thuc thanh toan la Bank Tranfer
select *
from claimpayments
where payment_method = 'Bank Transfer'
limit 3;

-- Hien thi thong tin ten va ma nhan vien bo qua 2 ban gi dau tien va lay 3 ban ghi tiep theo
select agent_id, full_name
from insuranceagents
limit 3 offset 2;

-- Hien thi danh sach hop dong co trang thai la Active
select p.policy_id,
       c.full_name as customer_name,
       a.full_name as agent_name,
       p.status
from policies p
join customers c on p.customer_id = c.customer_id
join insuranceagents a on p.agent_id = a.agent_id
where p.status = 'Active';

-- Liet ke tat ca nhan vien trong he thong
select a.agent_id, a.full_name, p.policy_id
from insuranceagents a
left join policies p on a.agent_id = p.agent_id;

-- Tinh tong tien boi thuong theo tung phuong thuc thanh toan 
select payment_method,
       sum(amount) as total_payout
from claimpayments
group by payment_method;

-- Thong ke so luong hop dong ma nhan vien da ky chi hien thi nhung nhan vien da co tu 1 hop dong tro len
select a.agent_id,
       a.full_name,
       count(p.policy_id) as total_policies
from insuranceagents a
join policies p on a.agent_id = p.agent_id
group by a.agent_id, a.full_name
having count(p.policy_id) >= 1;

-- Lay thong tin chi tiet cac nhan vien co muc hoa hong cao hon muc trung binh
select agent_id, full_name, commission_rate
from insuranceagents
where commission_rate >
      (select avg(commission_rate) from insuranceagents);

-- Hien thi thong tin cua khach hang da tung co yeu cau boi thuong voi so tien lon hon 5.000.000
select distinct c.customer_id, c.full_name
from customers c
join policies p on c.customer_id = p.customer_id
join claimpayments cp on p.policy_id = cp.policy_id
where cp.amount > 5000000;

-- Hien thi thong tin tong hop cua tat ca cac dot chi tra boi thuong 
select p.policy_id,
       c.full_name as customer_name,
       a.full_name as agent_name,
       cp.payment_method,
       cp.amount
from claimpayments cp
join policies p on cp.policy_id = p.policy_id
join customers c on p.customer_id = c.customer_id
join insuranceagents a on p.agent_id = a.agent_id;


