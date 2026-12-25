-- Run first. Assumed tables and sample data.
DROP DATABASE IF EXISTS telecom_db;
CREATE DATABASE telecom_db;
USE telecom_db;

CREATE TABLE subscribers (
  subscriber_id   INT AUTO_INCREMENT PRIMARY KEY,
  full_name       VARCHAR(100) NOT NULL,
  mobile_no       VARCHAR(15) NOT NULL,
  city            VARCHAR(50),
  connection_type ENUM('PREPAID','POSTPAID') NOT NULL,
  balance         DECIMAL(10,2) NOT NULL DEFAULT 0,  -- units
  validity_expiry DATE,
  national_id     VARCHAR(20),  -- sensitive
  date_of_birth   DATE          -- sensitive
);

CREATE TABLE plans (
  plan_id       INT PRIMARY KEY,
  plan_name     VARCHAR(50) NOT NULL,
  price         DECIMAL(10,2) NOT NULL,
  units         DECIMAL(10,2) NOT NULL,
  validity_days INT NOT NULL,
  is_active     BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE recharge_history (
  recharge_id   INT AUTO_INCREMENT PRIMARY KEY,
  subscriber_id INT NOT NULL,
  plan_id       INT NOT NULL,
  amount        DECIMAL(10,2) NOT NULL,
  recharged_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (subscriber_id) REFERENCES subscribers(subscriber_id),
  FOREIGN KEY (plan_id) REFERENCES plans(plan_id)
);

CREATE TABLE notifications (
  notification_id INT AUTO_INCREMENT PRIMARY KEY,
  subscriber_id   INT NOT NULL,
  message         VARCHAR(200) NOT NULL,
  created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (subscriber_id) REFERENCES subscribers(subscriber_id)
);

INSERT INTO plans VALUES
 (1,'Mini',99,100,14,TRUE), (2,'Monthly',299,400,28,TRUE),
 (3,'Quarterly',799,1200,84,TRUE), (4,'Old Offer',49,50,7,FALSE);

INSERT INTO subscribers
 (full_name,mobile_no,city,connection_type,balance,validity_expiry,national_id,date_of_birth) VALUES
 ('Arun','9000000001','Trichy','PREPAID', 20,CURDATE()+INTERVAL 5 DAY,'ID001','1990-01-01'),
 ('Bala','9000000002','Madurai','PREPAID',150,CURDATE()+INTERVAL 20 DAY,'ID002','1988-02-02'),
 ('Charu','9000000003','Salem','PREPAID',  0,CURDATE()-INTERVAL 3 DAY,'ID003','1995-03-03'),
 ('Deepa','9000000004','Chennai','POSTPAID',10,NULL,'ID004','1992-04-04'),
 ('Ezhil','9000000005','Erode','PREPAID', 49,CURDATE()+INTERVAL 1 DAY,'ID005','1999-05-05');

-- 10,000 extra rows so the timing difference can be measured
CREATE TEMPORARY TABLE d (n INT);
INSERT INTO d VALUES (0),(1),(2),(3),(4),(5),(6),(7),(8),(9);
CREATE TEMPORARY TABLE d2 AS SELECT n FROM d;
CREATE TEMPORARY TABLE d3 AS SELECT n FROM d;
CREATE TEMPORARY TABLE d4 AS SELECT n FROM d;

INSERT INTO subscribers (full_name,mobile_no,city,connection_type,balance,validity_expiry)
SELECT CONCAT('User', x), CONCAT('8', LPAD(x,9,'0')), 'Trichy', 'PREPAID',
       x % 200, CURDATE() + INTERVAL (x % 60) DAY
FROM (SELECT d.n + d2.n*10 + d3.n*100 + d4.n*1000 AS x FROM d, d2, d3, d4) t;

DROP TEMPORARY TABLE d, d2, d3, d4;
