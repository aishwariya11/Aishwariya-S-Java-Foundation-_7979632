-- advanced_reports.sql : Retail returns and refunds (MySQL 8 / MariaDB 10.6+)
-- Creates its own database with sample data, then runs every report.
DROP DATABASE IF EXISTS retail_returns;
CREATE DATABASE retail_returns;
USE retail_returns;

CREATE TABLE stores (store_id INT PRIMARY KEY, store_name VARCHAR(40) NOT NULL, region VARCHAR(20) NOT NULL);
CREATE TABLE employees (emp_id INT PRIMARY KEY, emp_name VARCHAR(40) NOT NULL, job_title VARCHAR(30) NOT NULL,
  store_id INT, manager_id INT,
  FOREIGN KEY (store_id) REFERENCES stores(store_id), FOREIGN KEY (manager_id) REFERENCES employees(emp_id));
CREATE TABLE customers (customer_id INT PRIMARY KEY, customer_name VARCHAR(40) NOT NULL);
CREATE TABLE products (product_id INT PRIMARY KEY, product_name VARCHAR(40) NOT NULL, category VARCHAR(20) NOT NULL, price DECIMAL(10,2) NOT NULL);
CREATE TABLE sales (sale_id INT PRIMARY KEY, sale_date DATE NOT NULL, store_id INT NOT NULL, customer_id INT NOT NULL,
  product_id INT NOT NULL, quantity INT NOT NULL,
  FOREIGN KEY (store_id) REFERENCES stores(store_id), FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
  FOREIGN KEY (product_id) REFERENCES products(product_id));
CREATE TABLE returns (return_id INT PRIMARY KEY, sale_id INT NOT NULL, return_date DATE NOT NULL, quantity INT NOT NULL,
  reason VARCHAR(30) NOT NULL, FOREIGN KEY (sale_id) REFERENCES sales(sale_id));
-- return_id is NULLable: a goodwill refund has no return
CREATE TABLE refunds (refund_id INT PRIMARY KEY, return_id INT NULL, refund_date DATE NOT NULL, amount DECIMAL(10,2) NOT NULL,
  FOREIGN KEY (return_id) REFERENCES returns(return_id));

INSERT INTO stores VALUES (1,'Chennai Central','South'),(2,'Coimbatore Mall','South'),(3,'Kochi Marine','South'),
 (4,'Delhi Saket','North'),(5,'Jaipur City','North'),(6,'Pune Camp','West');
INSERT INTO employees VALUES (1,'Anita Rao','Retail Director',NULL,NULL),
 (2,'Vikram Iyer','Store Manager',1,1),(3,'Meena Das','Store Manager',2,1),(4,'Joseph Paul','Store Manager',3,1),
 (5,'Harpreet Singh','Store Manager',4,1),(6,'Neha Sharma','Store Manager',5,1),(7,'Rohan Kulkarni','Store Manager',6,1),
 (8,'Priya Nair','Sales Associate',1,2),(9,'Arun Kumar','Sales Associate',2,3),(10,'Sana Ali','Sales Associate',4,5);
INSERT INTO customers VALUES (1,'Asha'),(2,'Bala'),(3,'Charan'),(4,'Divya'),(5,'Esha'),(6,'Farhan'),(7,'Gita'),(8,'Hari'),(9,'Isha'),(10,'John');
INSERT INTO products VALUES (1,'Wireless Earbuds','Electronics',2000),(2,'Smart Watch','Electronics',5000),
 (3,'Running Shoes','Footwear',3000),(4,'Denim Jacket','Apparel',2500),(5,'Mixer Grinder','Home',4000),(6,'Water Bottle','Home',500),(7,'Yoga Mat','Fitness',900);
INSERT INTO sales VALUES
 (1,'2026-09-02',1,1,1,10),(2,'2026-09-03',1,2,2,4),(3,'2026-09-05',2,3,3,8),(4,'2026-09-08',2,4,4,10),
 (5,'2026-09-10',3,5,5,5),(6,'2026-09-12',3,6,6,20),(7,'2026-09-15',4,7,1,10),(8,'2026-09-18',4,8,2,6),
 (9,'2026-10-01',5,9,3,12),(10,'2026-10-04',5,1,4,6),(11,'2026-10-07',6,2,5,5),(12,'2026-10-09',6,10,6,30),
 (13,'2026-10-15',1,3,3,10),(14,'2026-10-20',4,4,4,8),(15,'2026-11-02',2,5,1,15),(16,'2026-11-05',3,6,2,5),(17,'2026-11-08',6,4,7,3);
INSERT INTO returns VALUES
 (1,1,'2026-09-09',2,'Defective'),(2,2,'2026-09-10',1,'Defective'),(3,3,'2026-09-15',1,'Wrong size'),
 (4,4,'2026-09-20',2,'Wrong size'),(5,5,'2026-09-19',1,'Damaged'),(6,7,'2026-09-25',1,'Defective'),
 (7,8,'2026-09-30',2,'Not as described'),(8,9,'2026-10-12',3,'Wrong size'),(9,10,'2026-10-14',1,'Changed mind'),
 (10,12,'2026-10-18',1,'Damaged'),(11,13,'2026-10-25',1,'Wrong size'),(12,15,'2026-11-10',1,'Changed mind');
INSERT INTO refunds VALUES
 (1,1,'2026-09-11',4000),(2,2,'2026-09-13',5000),(3,3,'2026-09-18',3000),(4,4,'2026-09-22',2500),
 (5,4,'2026-09-29',2500),(6,6,'2026-09-28',2000),(7,7,'2026-10-04',10000),(8,8,'2026-10-15',9000),
 (9,10,'2026-10-20',500),(10,12,'2026-11-13',2000),(11,NULL,'2026-11-15',300);

CREATE INDEX ix_sales_product ON sales(product_id, quantity);
CREATE INDEX ix_returns_sale ON returns(sale_id, quantity);
CREATE INDEX ix_refunds_return ON refunds(return_id, amount);

-- ===== TASK 1: ten questions =====

SELECT 'Q1 Products with return rate above 10 percent' AS report;
WITH sold AS (SELECT product_id, SUM(quantity) AS units_sold FROM sales GROUP BY product_id),
ret AS (SELECT s.product_id, SUM(r.quantity) AS units_returned
        FROM returns r JOIN sales s ON s.sale_id = r.sale_id GROUP BY s.product_id)
SELECT p.product_name, sold.units_sold, ret.units_returned,
       ROUND(100 * ret.units_returned / sold.units_sold, 2) AS return_pct
FROM products p JOIN sold ON sold.product_id = p.product_id JOIN ret ON ret.product_id = p.product_id
WHERE ret.units_returned > 0.10 * sold.units_sold
ORDER BY return_pct DESC, p.product_name;

SELECT 'Q2 Customers with a return that has no refund' AS report;
SELECT c.customer_name, r.return_id, r.return_date, r.reason
FROM customers c
JOIN sales s ON s.customer_id = c.customer_id
JOIN returns r ON r.sale_id = s.sale_id
WHERE NOT EXISTS (SELECT 1 FROM refunds f WHERE f.return_id = r.return_id)
ORDER BY r.return_id;

SELECT 'Q3 Stores ranked by refund value' AS report;
SELECT st.store_name, st.region, SUM(f.amount) AS refund_value,
       RANK() OVER (ORDER BY SUM(f.amount) DESC) AS rnk
FROM refunds f
JOIN returns r ON r.return_id = f.return_id
JOIN sales s ON s.sale_id = r.sale_id
JOIN stores st ON st.store_id = s.store_id
GROUP BY st.store_id, st.store_name, st.region
ORDER BY rnk, st.store_name;

SELECT 'Q4 Employees and their managers' AS report;
SELECT e.emp_name AS employee, e.job_title, COALESCE(m.emp_name, '(none)') AS manager
FROM employees e LEFT JOIN employees m ON m.emp_id = e.manager_id
ORDER BY e.emp_id;

SELECT 'Q5 Return reasons' AS report;
WITH paid AS (SELECT return_id, SUM(amount) AS amt FROM refunds WHERE return_id IS NOT NULL GROUP BY return_id)
SELECT r.reason, COUNT(*) AS return_count, SUM(r.quantity) AS units, COALESCE(SUM(p.amt), 0) AS refunded
FROM returns r LEFT JOIN paid p ON p.return_id = r.return_id
GROUP BY r.reason
ORDER BY return_count DESC, refunded DESC;

SELECT 'Q6 Products never returned' AS report;
SELECT p.product_name, p.category
FROM products p
WHERE NOT EXISTS (SELECT 1 FROM sales s JOIN returns r ON r.sale_id = s.sale_id WHERE s.product_id = p.product_id)
ORDER BY p.product_name;

SELECT 'Q7 Monthly refunds with running total' AS report;
SELECT DATE_FORMAT(refund_date, '%Y-%m') AS month, SUM(amount) AS refunded,
       SUM(SUM(amount)) OVER (ORDER BY DATE_FORMAT(refund_date, '%Y-%m')) AS running_total
FROM refunds
GROUP BY DATE_FORMAT(refund_date, '%Y-%m')
ORDER BY month;

SELECT 'Q8 Top three customers by refund value' AS report;
WITH t AS (
  SELECT c.customer_id, c.customer_name, SUM(f.amount) AS refunded
  FROM customers c JOIN sales s ON s.customer_id = c.customer_id
  JOIN returns r ON r.sale_id = s.sale_id JOIN refunds f ON f.return_id = r.return_id
  GROUP BY c.customer_id, c.customer_name),
k AS (SELECT t.*, DENSE_RANK() OVER (ORDER BY refunded DESC) AS rnk FROM t)
SELECT customer_name, refunded, rnk FROM k WHERE rnk <= 3 ORDER BY rnk, customer_name;

SELECT 'Q9 Average days from sale to return, by category' AS report;
SELECT p.category, COUNT(*) AS return_count, ROUND(AVG(DATEDIFF(r.return_date, s.sale_date)), 1) AS avg_days
FROM returns r JOIN sales s ON s.sale_id = r.sale_id JOIN products p ON p.product_id = s.product_id
GROUP BY p.category
ORDER BY avg_days DESC;

SELECT 'Q10 Most returned product in each store' AS report;
WITH x AS (
  SELECT s.store_id, s.product_id, SUM(r.quantity) AS units
  FROM returns r JOIN sales s ON s.sale_id = r.sale_id GROUP BY s.store_id, s.product_id),
k AS (SELECT x.*, RANK() OVER (PARTITION BY store_id ORDER BY units DESC) AS rnk FROM x)
SELECT st.store_name, p.product_name, k.units
FROM k JOIN stores st ON st.store_id = k.store_id JOIN products p ON p.product_id = k.product_id
WHERE k.rnk = 1
ORDER BY st.store_id, p.product_name;

-- ===== TASK 2: NULL pitfall =====
SELECT 'T2a WRONG: NOT IN with a NULL in the list (returns no rows)' AS report;
SELECT COUNT(*) AS unrefunded_returns FROM returns
WHERE return_id NOT IN (SELECT return_id FROM refunds);

SELECT 'T2b CORRECT: NOT EXISTS' AS report;
SELECT r.return_id, r.reason FROM returns r
WHERE NOT EXISTS (SELECT 1 FROM refunds f WHERE f.return_id = r.return_id)
ORDER BY r.return_id;

-- ===== TASK 3: ANY and ALL, store refunds within a region =====
SELECT 'T3 Store refund compared with the other stores in its region' AS report;
WITH sr AS (
  SELECT st.store_id, st.store_name, st.region, COALESCE(SUM(f.amount), 0) AS refund_value
  FROM stores st
  LEFT JOIN sales s ON s.store_id = st.store_id
  LEFT JOIN returns r ON r.sale_id = s.sale_id
  LEFT JOIN refunds f ON f.return_id = r.return_id
  GROUP BY st.store_id, st.store_name, st.region)
SELECT a.region, a.store_name, a.refund_value,
  (SELECT COUNT(*) FROM sr n WHERE n.region = a.region AND n.store_id <> a.store_id) AS peers,
  CASE WHEN a.refund_value > ANY (SELECT b.refund_value FROM sr b WHERE b.region = a.region AND b.store_id <> a.store_id)
       THEN 'Yes' ELSE 'No' END AS gt_any,
  CASE WHEN a.refund_value > ALL (SELECT c.refund_value FROM sr c WHERE c.region = a.region AND c.store_id <> a.store_id)
       THEN 'Yes' ELSE 'No' END AS gt_all
FROM sr a
ORDER BY a.region, a.refund_value DESC;

-- ===== TASK 4: nested subqueries =====
SELECT 'N1 Customers who returned an Electronics product' AS report;
SELECT customer_name FROM customers
WHERE customer_id IN (
  SELECT customer_id FROM sales
  WHERE sale_id IN (SELECT sale_id FROM returns)
    AND product_id IN (SELECT product_id FROM products WHERE category = 'Electronics'))
ORDER BY customer_name;

SELECT 'N2 Stores whose refund total exceeds the average store total' AS report;
SELECT st.store_name, t.total
FROM stores st
JOIN (SELECT s.store_id, SUM(f.amount) AS total
      FROM sales s JOIN returns r ON r.sale_id = s.sale_id JOIN refunds f ON f.return_id = r.return_id
      GROUP BY s.store_id) t ON t.store_id = st.store_id
WHERE t.total > (
  SELECT AVG(x.total) FROM (
    SELECT SUM(f2.amount) AS total
    FROM sales s2 JOIN returns r2 ON r2.sale_id = s2.sale_id JOIN refunds f2 ON f2.return_id = r2.return_id
    GROUP BY s2.store_id) x)
ORDER BY t.total DESC;
