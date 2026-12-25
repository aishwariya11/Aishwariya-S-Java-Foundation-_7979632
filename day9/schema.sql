-- Run first. Assumed tables and sample data (MySQL 8).
DROP DATABASE IF EXISTS insurance_db;
CREATE DATABASE insurance_db;
USE insurance_db;

CREATE TABLE customers (
  customer_id   INT AUTO_INCREMENT PRIMARY KEY,
  full_name     VARCHAR(100) NOT NULL,
  email         VARCHAR(100),
  phone         VARCHAR(15),
  city          VARCHAR(50),
  date_of_birth DATE,          -- sensitive
  national_id   VARCHAR(20),   -- sensitive
  bank_account  VARCHAR(30)    -- sensitive
);

CREATE TABLE policies (
  policy_id        INT AUTO_INCREMENT PRIMARY KEY,
  policy_no        VARCHAR(20) NOT NULL UNIQUE,
  customer_id      INT NOT NULL,
  base_premium     DECIMAL(10,2) NOT NULL,  -- before discount
  premium_amount   DECIMAL(10,2) NOT NULL,  -- currently charged
  start_date       DATE NOT NULL,
  renewal_date     DATE NOT NULL,
  premium_due_date DATE NOT NULL,
  premium_paid_on  DATE NULL,               -- NULL = unpaid
  status           ENUM('ACTIVE','LAPSED','CANCELLED') NOT NULL DEFAULT 'ACTIVE',
  FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE claims (
  claim_id     INT AUTO_INCREMENT PRIMARY KEY,
  policy_id    INT NOT NULL,
  claim_date   DATE NOT NULL,
  claim_amount DECIMAL(10,2) NOT NULL,
  status       ENUM('PENDING','APPROVED','REJECTED') NOT NULL,
  FOREIGN KEY (policy_id) REFERENCES policies(policy_id)
);

CREATE TABLE policy_audit (
  audit_id    INT AUTO_INCREMENT PRIMARY KEY,
  policy_id   INT NOT NULL,
  action      VARCHAR(20) NOT NULL,
  old_premium DECIMAL(10,2),
  new_premium DECIMAL(10,2),
  old_status  VARCHAR(10),
  new_status  VARCHAR(10),
  changed_by  VARCHAR(100) NOT NULL,
  changed_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO customers (full_name,email,phone,city,date_of_birth,national_id,bank_account) VALUES
 ('Asha Kumar','asha@example.com','9000000001','Chennai','1990-04-12','ID001','AC001'),
 ('Ravi Shankar','ravi@example.com','9000000002','Madurai','1985-09-30','ID002','AC002'),
 ('Meena Iyer','meena@example.com','9000000003','Salem','1978-01-22','ID003','AC003'),
 ('John Paul','john@example.com','9000000004','Coimbatore','1995-07-05','ID004','AC004');

INSERT INTO policies (policy_no,customer_id,base_premium,premium_amount,start_date,renewal_date,premium_due_date,premium_paid_on) VALUES
 ('POL001',1,10000,10000,CURDATE()-INTERVAL 3 YEAR,CURDATE()+INTERVAL 10 DAY,CURDATE()-INTERVAL 200 DAY,CURDATE()-INTERVAL 201 DAY),
 ('POL002',2,12000,12000,CURDATE()-INTERVAL 2 YEAR,CURDATE()+INTERVAL 20 DAY,CURDATE()-INTERVAL 200 DAY,CURDATE()-INTERVAL 201 DAY),
 ('POL003',3, 8000, 8000,CURDATE()-INTERVAL 1 YEAR,CURDATE()+INTERVAL 90 DAY,CURDATE()-INTERVAL 45 DAY,NULL),
 ('POL004',4, 9000, 9000,CURDATE()-INTERVAL 4 YEAR,CURDATE()+INTERVAL 120 DAY,CURDATE()-INTERVAL 60 DAY,NULL);

INSERT INTO claims (policy_id,claim_date,claim_amount,status) VALUES
 (2,CURDATE()-INTERVAL 15 DAY,5000,'PENDING');
