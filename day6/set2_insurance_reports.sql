-- Insurance policy-administration reports (MySQL 8.0+)
DROP DATABASE IF EXISTS insurance_reports;
CREATE DATABASE insurance_reports;
USE insurance_reports;

-- Fixed report date so results are repeatable. Use CURDATE() for live reports.
SET @asof = DATE('2026-12-23');

CREATE TABLE products (
  product_id INT PRIMARY KEY,
  product_name VARCHAR(30) NOT NULL);
CREATE TABLE agents (
  agent_id INT PRIMARY KEY,
  agent_name VARCHAR(40) NOT NULL);
CREATE TABLE customers (
  customer_id INT PRIMARY KEY,
  customer_name VARCHAR(40) NOT NULL,
  dob DATE NOT NULL);
CREATE TABLE policies (
  policy_id INT PRIMARY KEY,
  policy_no VARCHAR(20) NOT NULL UNIQUE,
  customer_id INT NOT NULL,
  product_id INT NOT NULL,
  agent_id INT NOT NULL,
  start_date DATE NOT NULL,
  end_date DATE NOT NULL,
  status VARCHAR(10) NOT NULL,
  FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
  FOREIGN KEY (product_id) REFERENCES products(product_id),
  FOREIGN KEY (agent_id) REFERENCES agents(agent_id));
CREATE TABLE premiums (
  premium_id INT AUTO_INCREMENT PRIMARY KEY,
  policy_id INT NOT NULL,
  paid_date DATE NOT NULL,
  amount DECIMAL(12,2) NOT NULL,
  FOREIGN KEY (policy_id) REFERENCES policies(policy_id));
CREATE TABLE claims (
  claim_id INT AUTO_INCREMENT PRIMARY KEY,
  policy_id INT NOT NULL,
  claim_date DATE NOT NULL,
  claim_amount DECIMAL(12,2) NOT NULL,
  status VARCHAR(10) NOT NULL,
  FOREIGN KEY (policy_id) REFERENCES policies(policy_id));

INSERT INTO products VALUES (1,'Health'),(2,'Motor'),(3,'Life'),(4,'Home'),(5,'Travel');
INSERT INTO agents VALUES (1,'Anil Kumar'),(2,'Bhavna Shah'),(3,'Chetan Rao'),
 (4,'Divya Nair'),(5,'Eshan Gupta'),(6,'Farah Khan');
INSERT INTO customers VALUES
 (1,'Ravi Sharma','2002-05-10'),(2,'Priya Menon','1992-08-21'),
 (3,'Suresh Iyer','1981-02-14'),(4,'Neha Verma','1970-11-30'),
 (5,'Imran Ali','1960-03-05'),(6,'Kavya Reddy','1996-07-19'),
 (7,'Manoj Das','1986-09-09'),(8,'Sneha Patil','2000-12-01');
INSERT INTO policies VALUES
 (1,'POL-2026-000101',1,1,1,'2026-01-05','2027-01-04','ACTIVE'),
 (2,'POL-2026-000102',1,2,2,'2026-01-15','2027-01-14','ACTIVE'),
 (3,'POL-2026-000103',2,1,1,'2026-02-10','2027-02-09','ACTIVE'),
 (4,'POL-2026-000104',3,3,3,'2026-03-01','2036-02-29','ACTIVE'),
 (5,'POL-2026-000105',3,2,4,'2026-03-20','2027-03-19','ACTIVE'),
 (6,'POL-2026-000106',4,4,5,'2026-04-02','2027-04-01','ACTIVE'),
 (7,'POL-2026-000107',5,1,6,'2026-05-11','2027-05-10','ACTIVE'),
 (8,'POL-2026-000108',6,2,2,'2026-06-25','2027-06-24','ACTIVE'),
 (9,'POL-2025-000109',7,4,3,'2025-12-28','2026-12-27','ACTIVE'),
 (10,'POL-2026-000110',7,3,1,'2026-09-14','2036-09-13','ACTIVE'),
 (11,'POL-2025-000111',8,2,5,'2025-10-01','2026-09-30','EXPIRED'),
 (12,'POL-2026-000112',8,5,6,'2026-12-01','2026-12-31','ACTIVE');
INSERT INTO premiums (policy_id,paid_date,amount) VALUES
 (1,'2026-01-05',12000),(2,'2026-01-15',8000),(3,'2026-02-10',15000),
 (4,'2026-03-01',30000),(5,'2026-03-20',10000),(6,'2026-04-02',6000),
 (7,'2026-05-11',25000),(8,'2026-06-25',9000),(9,'2025-12-28',7000),
 (10,'2026-09-14',20000),(11,'2025-10-01',5000),(12,'2026-12-01',2000);
INSERT INTO claims (policy_id,claim_date,claim_amount,status) VALUES
 (1,'2026-06-10',20000,'APPROVED'),(3,'2026-07-15',18000,'APPROVED'),
 (2,'2026-08-01',15000,'APPROVED'),(5,'2026-09-05',9000,'APPROVED'),
 (8,'2026-10-12',4000,'REJECTED'),(6,'2026-11-20',2000,'APPROVED'),
 (4,'2026-12-02',10000,'PENDING');

-- Q1. Policies expiring in the next 30 days (today through today + 30)
-- INNER JOIN: every policy has a customer and a product; only matched rows matter.
SELECT CONCAT(SUBSTRING(p.policy_no,1,9),'****',SUBSTRING(p.policy_no,-2)) AS masked_policy_no,
       c.customer_name, pr.product_name, p.end_date,
       DATEDIFF(p.end_date,@asof) AS days_left
FROM policies p
INNER JOIN customers c ON c.customer_id = p.customer_id
INNER JOIN products pr ON pr.product_id = p.product_id
WHERE p.status = 'ACTIVE'
  AND p.end_date BETWEEN @asof AND DATE_ADD(@asof, INTERVAL 30 DAY)
ORDER BY p.end_date;

-- Q2. Premium collected per product, with share of the total
-- LEFT JOIN: keeps products with no policy or premium.
-- CROSS JOIN: attaches the one-row grand total to every product.
SELECT pr.product_name,
       COALESCE(SUM(pm.amount),0) AS total_premium,
       ROUND(COALESCE(SUM(pm.amount),0) * 100 / t.grand_total, 2) AS share_pct
FROM products pr
LEFT JOIN policies p ON p.product_id = pr.product_id
LEFT JOIN premiums pm ON pm.policy_id = p.policy_id
CROSS JOIN (SELECT SUM(amount) AS grand_total FROM premiums) t
GROUP BY pr.product_id, pr.product_name, t.grand_total
ORDER BY total_premium DESC;

-- Q3. Customers with more than one active policy
-- INNER JOIN: only customers who hold policies can qualify.
SELECT c.customer_id, c.customer_name, COUNT(*) AS active_policies
FROM customers c
INNER JOIN policies p ON p.customer_id = c.customer_id
WHERE p.status = 'ACTIVE' AND p.end_date >= @asof
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(*) > 1
ORDER BY c.customer_id;

-- Q4. Claim ratio per product = approved claims / premium collected * 100
-- LEFT JOIN: keeps products with no claims. Premiums and claims are summed
-- per policy first, so multiple rows cannot multiply each other.
SELECT pr.product_name,
       COALESCE(SUM(pm.premium),0) AS total_premium,
       COALESCE(SUM(cl.claimed),0) AS approved_claims,
       ROUND(COALESCE(SUM(cl.claimed),0) * 100 / NULLIF(SUM(pm.premium),0), 2) AS claim_ratio_pct
FROM products pr
LEFT JOIN policies p ON p.product_id = pr.product_id
LEFT JOIN (SELECT policy_id, SUM(amount) AS premium
           FROM premiums GROUP BY policy_id) pm ON pm.policy_id = p.policy_id
LEFT JOIN (SELECT policy_id, SUM(claim_amount) AS claimed
           FROM claims WHERE status = 'APPROVED' GROUP BY policy_id) cl ON cl.policy_id = p.policy_id
GROUP BY pr.product_id, pr.product_name
ORDER BY claim_ratio_pct DESC;

-- Q4b. Task 3: products whose claim ratio is above 60 percent (GROUP BY + HAVING)
-- INNER JOIN: a product needs policies and premiums to exceed 60%.
-- LEFT JOIN to claims: claim-free policies still count in the premium total.
SELECT pr.product_name,
       ROUND(COALESCE(SUM(cl.claimed),0) * 100 / SUM(pm.premium), 2) AS claim_ratio_pct
FROM products pr
INNER JOIN policies p ON p.product_id = pr.product_id
INNER JOIN (SELECT policy_id, SUM(amount) AS premium
            FROM premiums GROUP BY policy_id) pm ON pm.policy_id = p.policy_id
LEFT JOIN (SELECT policy_id, SUM(claim_amount) AS claimed
           FROM claims WHERE status = 'APPROVED' GROUP BY policy_id) cl ON cl.policy_id = p.policy_id
GROUP BY pr.product_id, pr.product_name
HAVING COALESCE(SUM(cl.claimed),0) * 100 / SUM(pm.premium) > 60
ORDER BY claim_ratio_pct DESC;

-- Q5. Policies without claims (no claim of any status)
-- LEFT JOIN + IS NULL: anti-join. INNER JOIN to customers for the name.
SELECT CONCAT(SUBSTRING(p.policy_no,1,9),'****',SUBSTRING(p.policy_no,-2)) AS masked_policy_no,
       c.customer_name, p.status
FROM policies p
INNER JOIN customers c ON c.customer_id = p.customer_id
LEFT JOIN claims cl ON cl.policy_id = p.policy_id
WHERE cl.claim_id IS NULL
ORDER BY p.policy_id;

-- Q6. Average premium per payment by age band
-- CROSS JOIN: pairs the single report date with every premium row for the age calculation.
-- LEFT JOIN: keeps an age band even if it has no premiums.
SELECT b.age_band,
       COUNT(x.premium_id) AS premium_count,
       ROUND(AVG(x.amount),2) AS avg_premium
FROM (SELECT '18-30' AS age_band, 1 AS sort_no UNION ALL
      SELECT '31-45', 2 UNION ALL
      SELECT '46-60', 3 UNION ALL
      SELECT '61+', 4) b
LEFT JOIN (
    SELECT pm.premium_id, pm.amount,
           CASE
             WHEN FLOOR(DATEDIFF(r.report_date,c.dob)/365.25) <= 30 THEN '18-30'
             WHEN FLOOR(DATEDIFF(r.report_date,c.dob)/365.25) <= 45 THEN '31-45'
             WHEN FLOOR(DATEDIFF(r.report_date,c.dob)/365.25) <= 60 THEN '46-60'
             ELSE '61+'
           END AS age_band
    FROM premiums pm
    INNER JOIN policies p ON p.policy_id = pm.policy_id
    INNER JOIN customers c ON c.customer_id = p.customer_id
    CROSS JOIN (SELECT @asof AS report_date) r
) x ON x.age_band = b.age_band
GROUP BY b.age_band, b.sort_no
ORDER BY b.sort_no;

-- Q7. Monthly new policies (by start date)
-- No join: every value needed is in policies.
SELECT CONCAT(YEAR(start_date),'-',SUBSTRING(CAST(start_date AS CHAR),6,2)) AS policy_month,
       COUNT(*) AS new_policies
FROM policies
GROUP BY policy_month
ORDER BY policy_month;

-- Q8. Top 5 agents by premium collected
-- INNER JOIN: only agents with collected premium can rank.
SELECT a.agent_id, a.agent_name, SUM(pm.amount) AS total_premium
FROM agents a
INNER JOIN policies p ON p.agent_id = a.agent_id
INNER JOIN premiums pm ON pm.policy_id = p.policy_id
GROUP BY a.agent_id, a.agent_name
ORDER BY total_premium DESC, a.agent_id
LIMIT 5;
