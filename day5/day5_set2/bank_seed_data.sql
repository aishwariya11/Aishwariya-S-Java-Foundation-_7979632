USE bank_branch;

INSERT INTO branch (branch_name, branch_city) VALUES
('RS Puram','Coimbatore'),
('Gandhipuram','Coimbatore'),
('Peelamedu','Coimbatore'),
('Anna Nagar','Chennai'),
('T Nagar','Chennai'),
('KK Nagar','Madurai'),
('Fairlands','Salem'),
('Thillai Nagar','Trichy'),
('Perundurai Road','Erode'),
('Avinashi Road','Tiruppur');

INSERT INTO relationship_manager (rm_name, rm_phone, branch_id) VALUES
('Priya','9000000001',1),
('Karthik','9000000002',2),
('Divya','9000000003',3),
('Suresh','9000000004',4),
('Meena','9000000005',5),
('Arjun','9000000006',6),
('Lakshmi','9000000007',7),
('Vignesh','9000000008',8),
('Anitha','9000000009',9),
('Ramesh','9000000010',10);

INSERT INTO customer (customer_name, phone, address) VALUES
('Aravind','9840000001','12 Cross Cut Road, Coimbatore'),
('Bhavana','9840000002','8 Race Course, Coimbatore'),
('Charan','9840000003','45 Avinashi Road, Coimbatore'),
('Deepa','9840000004','3 Lake View, Chennai'),
('Ezhil','9840000005','19 Mount Road, Chennai'),
('Fathima','9840000006','7 Temple Street, Madurai'),
('Gokul','9840000007','22 Hill Road, Salem'),
('Harini','9840000008','5 River Lane, Trichy'),
('Irfan','9840000009','31 Market Street, Erode'),
('Janani','9840000010','14 Mill Road, Tiruppur');

INSERT INTO account (account_number, customer_id, rm_id, account_type, balance, opened_date) VALUES
('ACC1001',1,1,'Savings',75000,'2026-07-05'),
('ACC1002',2,2,'Current',150000,'2026-08-12'),
('ACC1003',3,3,'Savings',22000,'2026-09-20'),
('ACC1004',4,4,'Fixed',500000,'2026-07-28'),
('ACC1005',5,5,'Savings',48000,'2026-03-15'),
('ACC1006',6,6,'Current',98000,'2026-09-02'),
('ACC1007',7,7,'Savings',130000,'2026-08-30'),
('ACC1008',8,8,'Fixed',250000,'2025-11-10'),
('ACC1009',9,9,'Savings',60000,'2026-10-18'),
('ACC1010',10,10,'Current',15000,'2026-11-25');

SELECT * FROM branch;
SELECT * FROM relationship_manager;
SELECT * FROM customer;
SELECT * FROM account;
