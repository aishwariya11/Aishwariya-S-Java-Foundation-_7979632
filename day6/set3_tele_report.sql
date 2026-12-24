-- Telecom usage and billing reports (MySQL 8.0+)
DROP DATABASE IF EXISTS telecom_reports;
CREATE DATABASE telecom_reports;
USE telecom_reports;

-- Fixed report date so results are repeatable. Use CURDATE() for live reports.
SET @asof = DATE('2026-12-23');

CREATE TABLE plans (
  plan_id INT PRIMARY KEY,
  plan_name VARCHAR(20) NOT NULL,
  monthly_fee DECIMAL(10,2) NOT NULL,
  data_limit_mb INT NOT NULL);
CREATE TABLE subscribers (
  subscriber_id INT PRIMARY KEY,
  subscriber_name VARCHAR(40) NOT NULL,
  circle VARCHAR(20) NOT NULL,
  plan_id INT NOT NULL,
  FOREIGN KEY (plan_id) REFERENCES plans(plan_id));
CREATE TABLE call_records (
  record_id INT AUTO_INCREMENT PRIMARY KEY,
  subscriber_id INT NOT NULL,
  usage_date DATE NOT NULL,
  duration_sec INT NOT NULL DEFAULT 0,
  data_mb INT NOT NULL DEFAULT 0,
  FOREIGN KEY (subscriber_id) REFERENCES subscribers(subscriber_id));
CREATE TABLE invoices (
  invoice_id INT PRIMARY KEY,
  subscriber_id INT NOT NULL,
  bill_month DATE NOT NULL,
  amount DECIMAL(10,2) NOT NULL,
  due_date DATE NOT NULL,
  paid_date DATE NULL,
  FOREIGN KEY (subscriber_id) REFERENCES subscribers(subscriber_id));

INSERT INTO plans VALUES
 (1,'Basic',299,2048),(2,'Standard',499,5120),(3,'Premium',799,10240),(4,'Ultra',999,20480);
INSERT INTO subscribers VALUES
 (1,'Aarav','Delhi',1),(2,'Diya','Delhi',2),(3,'Vivaan','Delhi',3),(4,'Anaya','Delhi',1),
 (5,'Aditya','Mumbai',2),(6,'Ishita','Mumbai',3),(7,'Arjun','Mumbai',1),(8,'Meera','Mumbai',2),
 (9,'Kabir','Karnataka',3),(10,'Saanvi','Karnataka',2),(11,'Rohan','Karnataka',1),
 (12,'Nisha','Karnataka',2),(13,'Tara','Delhi',1),(14,'Dev','Mumbai',2);
-- Subscribers 13 and 14 deliberately have no usage rows.
INSERT INTO call_records (subscriber_id,usage_date,duration_sec,data_mb) VALUES
 (1,'2026-11-05',600,1500),(1,'2026-12-04',900,2500),
 (2,'2026-11-08',1200,3000),(2,'2026-12-09',300,4000),
 (3,'2026-11-10',1800,8000),(3,'2026-12-11',2400,11000),
 (4,'2026-12-02',450,800),
 (5,'2026-11-15',750,6000),(5,'2026-12-12',660,4500),
 (6,'2026-12-03',3000,9000),
 (7,'2026-11-20',120,500),(7,'2026-12-14',240,2200),
 (8,'2026-12-16',1500,5000),
 (9,'2026-12-05',2100,12000),
 (10,'2026-11-25',960,2000),
 (11,'2026-12-18',540,1000),
 (12,'2026-12-20',1320,700);
-- One invoice per subscriber per month: the plan fee.
INSERT INTO invoices
SELECT s.subscriber_id, s.subscriber_id, '2026-10-01', p.monthly_fee, '2026-11-15', '2026-11-10'
FROM subscribers s JOIN plans p USING (plan_id);
INSERT INTO invoices
SELECT 100 + s.subscriber_id, s.subscriber_id, '2026-11-01', p.monthly_fee, '2026-12-15', NULL
FROM subscribers s JOIN plans p USING (plan_id);
UPDATE invoices SET paid_date='2026-12-10' WHERE invoice_id IN (101,102,103,105,106,109);
UPDATE invoices SET paid_date='2026-12-20' WHERE invoice_id = 110;
UPDATE invoices SET paid_date=NULL WHERE invoice_id IN (4,7,13);
UPDATE invoices SET due_date='2026-12-23' WHERE invoice_id = 112;
UPDATE invoices SET due_date='2026-12-30' WHERE invoice_id = 114;

-- Q1. Total call minutes per plan
-- Purpose: voice load on each plan. LEFT JOINs keep plans with no calls.
SELECT p.plan_name, ROUND(COALESCE(SUM(c.duration_sec),0)/60,2) AS total_minutes
FROM plans p
LEFT JOIN subscribers s ON s.plan_id = p.plan_id
LEFT JOIN call_records c ON c.subscriber_id = s.subscriber_id
GROUP BY p.plan_id, p.plan_name
ORDER BY total_minutes DESC, p.plan_id;

-- Q2. Subscribers exceeding their monthly data limit
-- Purpose: find upgrade or overage candidates, checked month by month.
SELECT DATE_FORMAT(c.usage_date,'%Y-%m') AS usage_month, s.subscriber_name, p.plan_name,
       SUM(c.data_mb) AS used_mb, p.data_limit_mb, SUM(c.data_mb)-p.data_limit_mb AS excess_mb
FROM subscribers s
INNER JOIN plans p ON p.plan_id = s.plan_id
INNER JOIN call_records c ON c.subscriber_id = s.subscriber_id
GROUP BY usage_month, s.subscriber_id, s.subscriber_name, p.plan_name, p.data_limit_mb
HAVING SUM(c.data_mb) > p.data_limit_mb
ORDER BY usage_month, excess_mb DESC;

-- Q3. Month-wise revenue
-- Purpose: billed, collected and outstanding amount for each billing month.
SELECT DATE_FORMAT(bill_month,'%Y-%m') AS billing_month,
       SUM(amount) AS billed,
       SUM(CASE WHEN paid_date IS NOT NULL THEN amount ELSE 0 END) AS collected,
       SUM(CASE WHEN paid_date IS NULL THEN amount ELSE 0 END) AS outstanding
FROM invoices
GROUP BY billing_month
ORDER BY billing_month;

-- Q4. Invoices overdue by more than 15 days
-- Purpose: collection follow-up list (unpaid and more than 15 days past due).
SELECT CONCAT('INV-',DATE_FORMAT(i.bill_month,'%Y%m'),'-',LPAD(i.invoice_id,5,'0')) AS invoice_no,
       s.subscriber_name, i.amount, i.due_date, DATEDIFF(@asof,i.due_date) AS days_overdue
FROM invoices i
INNER JOIN subscribers s ON s.subscriber_id = i.subscriber_id
WHERE i.paid_date IS NULL AND DATEDIFF(@asof,i.due_date) > 15
ORDER BY days_overdue DESC, i.invoice_id;

-- Q5. Subscribers with no usage
-- Purpose: find inactive connections (LEFT JOIN + IS NULL).
SELECT s.subscriber_id, s.subscriber_name, s.circle
FROM subscribers s
LEFT JOIN call_records c ON c.subscriber_id = s.subscriber_id
WHERE c.record_id IS NULL
ORDER BY s.subscriber_id;

-- Q6. ARPU by circle per billing month
-- Purpose: average billed revenue per subscriber in each circle.
SELECT DATE_FORMAT(i.bill_month,'%Y-%m') AS billing_month, s.circle,
       COUNT(DISTINCT s.subscriber_id) AS subscribers,
       ROUND(SUM(i.amount)/COUNT(DISTINCT s.subscriber_id),2) AS arpu
FROM subscribers s
INNER JOIN invoices i ON i.subscriber_id = s.subscriber_id
GROUP BY billing_month, s.circle
ORDER BY billing_month, arpu DESC;

-- Q7. Plan popularity
-- Purpose: rank plans by subscriber count, including plans nobody uses.
SELECT p.plan_name, COUNT(s.subscriber_id) AS subscribers,
       ROUND(COUNT(s.subscriber_id)*100/(SELECT COUNT(*) FROM subscribers),2) AS share_pct
FROM plans p
LEFT JOIN subscribers s ON s.plan_id = p.plan_id
GROUP BY p.plan_id, p.plan_name
ORDER BY subscribers DESC, p.plan_id;

-- Q8. Top 10 data consumers
-- Purpose: heaviest data users across all months.
SELECT s.subscriber_id, s.subscriber_name, SUM(c.data_mb) AS total_mb,
       ROUND(SUM(c.data_mb)/1024,2) AS total_gb
FROM subscribers s
INNER JOIN call_records c ON c.subscriber_id = s.subscriber_id
GROUP BY s.subscriber_id, s.subscriber_name
ORDER BY total_mb DESC, s.subscriber_id
LIMIT 10;

-- Q9. Formatted invoice numbers and due-date status (Task 2)
-- Purpose: show each November invoice with its payment state.
SELECT CONCAT('INV-',DATE_FORMAT(bill_month,'%Y%m'),'-',LPAD(invoice_id,5,'0')) AS invoice_no,
       DATE_FORMAT(due_date,'%d-%b-%Y') AS due_on,
       CASE
         WHEN paid_date <= due_date THEN 'PAID ON TIME'
         WHEN paid_date > due_date THEN 'PAID LATE'
         WHEN due_date > @asof THEN 'NOT YET DUE'
         WHEN due_date = @asof THEN 'DUE TODAY'
         WHEN DATEDIFF(@asof,due_date) > 15 THEN 'OVERDUE > 15 DAYS'
         ELSE CONCAT('OVERDUE ',DATEDIFF(@asof,due_date),' DAYS')
       END AS due_status
FROM invoices
WHERE bill_month = '2026-11-01'
ORDER BY invoice_id;

-- Q10. NULL effect on SUM and AVG, and the fix (Task 3)
-- Purpose: subscribers without usage rows get NULL after a LEFT JOIN.
-- AVG skips NULLs, so the unfixed average divides by 12 users instead of 14.
SELECT COUNT(*) AS all_subscribers,
       COUNT(u.total_mb) AS with_usage,
       SUM(u.total_mb) AS sum_raw,
       SUM(IFNULL(u.total_mb,0)) AS sum_fixed,
       ROUND(AVG(u.total_mb),2) AS avg_wrong,
       ROUND(AVG(COALESCE(u.total_mb,0)),2) AS avg_fixed
FROM subscribers s
LEFT JOIN (SELECT subscriber_id, SUM(data_mb) AS total_mb
           FROM call_records GROUP BY subscriber_id) u ON u.subscriber_id = s.subscriber_id;

-- Q10b. When every value is NULL, SUM and AVG return NULL, not 0
-- Purpose: show why reports need IFNULL / COALESCE.
SELECT s.subscriber_name,
       SUM(c.data_mb) AS sum_raw, AVG(c.data_mb) AS avg_raw,
       IFNULL(SUM(c.data_mb),0) AS sum_fixed, COALESCE(AVG(c.data_mb),0) AS avg_fixed
FROM subscribers s
LEFT JOIN call_records c ON c.subscriber_id = s.subscriber_id
WHERE s.subscriber_id IN (13,14)
GROUP BY s.subscriber_id, s.subscriber_name
ORDER BY s.subscriber_id;

-- Q11. Revenue per plan and circle (Task 4: join + GROUP BY + aggregate)
-- Purpose: see which plan and circle combinations earn the most.
SELECT p.plan_name, s.circle, COUNT(i.invoice_id) AS invoices, SUM(i.amount) AS revenue
FROM plans p
INNER JOIN subscribers s ON s.plan_id = p.plan_id
INNER JOIN invoices i ON i.subscriber_id = s.subscriber_id
GROUP BY p.plan_id, p.plan_name, s.circle
ORDER BY p.plan_id, s.circle;
