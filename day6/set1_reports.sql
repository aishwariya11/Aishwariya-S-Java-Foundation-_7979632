-- =========================================================
-- Retail Sales Reports (MySQL 8.0)
-- Revenue = quantity * unit_price, all orders (paid or unpaid)
-- =========================================================
DROP DATABASE IF EXISTS retail_db;
CREATE DATABASE retail_db;
USE retail_db;

-- ---------- TABLES ----------
CREATE TABLE customers (
  customer_id INT PRIMARY KEY, customer_name VARCHAR(50),
  city VARCHAR(30), signup_date DATE, loyalty_points INT);
CREATE TABLE products (
  product_id INT PRIMARY KEY, product_name VARCHAR(50),
  category VARCHAR(30), price DECIMAL(10,2));
CREATE TABLE orders (
  order_id INT PRIMARY KEY, customer_id INT, order_date DATE,
  FOREIGN KEY (customer_id) REFERENCES customers(customer_id));
CREATE TABLE order_items (
  item_id INT PRIMARY KEY, order_id INT, product_id INT,
  quantity INT, unit_price DECIMAL(10,2),
  FOREIGN KEY (order_id) REFERENCES orders(order_id),
  FOREIGN KEY (product_id) REFERENCES products(product_id));
-- Needed to find orders without payment
CREATE TABLE payments (
  payment_id INT PRIMARY KEY, order_id INT, payment_date DATE, amount DECIMAL(10,2),
  FOREIGN KEY (order_id) REFERENCES orders(order_id));

-- ---------- SAMPLE DATA ----------
INSERT INTO customers VALUES
(1,'Arun Kumar','Coimbatore','2025-11-10',120),
(2,'Priya Sharma','Chennai','2025-12-05',80),
(3,'Karthik Raj','Coimbatore','2026-01-02',NULL),
(4,'Divya Nair','Kochi','2026-01-15',200),
(5,'Rahul Verma','Bengaluru','2026-02-01',NULL),
(6,'Sneha Iyer','Chennai','2026-02-20',50),
(7,'Vikram Singh','Bengaluru','2026-03-01',NULL);

INSERT INTO products VALUES
(101,'Laptop','Electronics',45000),
(102,'Headphones','Electronics',2000),
(103,'Office Chair','Furniture',6500),
(104,'Study Table','Furniture',8000),
(105,'Notebook Pack','Stationery',250),
(106,'Water Bottle','Home',400),
(107,'Mixer Grinder','Home',3500);

INSERT INTO orders VALUES
(1001,1,'2026-01-05'),(1002,2,'2026-01-12'),(1003,1,'2026-01-25'),
(1004,3,'2026-02-03'),(1005,1,'2026-02-14'),(1006,4,'2026-02-14'),
(1007,2,'2026-02-22'),(1008,1,'2026-03-08'),(1009,2,'2026-03-15'),
(1010,5,'2026-03-15'),(1011,2,'2026-03-28'),(1012,3,'2026-03-30');

INSERT INTO order_items VALUES
(1,1001,101,1,45000),(2,1001,102,2,2000),
(3,1002,103,2,6500),
(4,1003,105,10,250),(5,1003,106,3,400),
(6,1004,104,1,8000),(7,1004,103,1,6500),
(8,1005,107,1,3500),
(9,1006,101,1,45000),(10,1006,105,4,250),
(11,1007,102,3,2000),
(12,1008,106,5,400),
(13,1009,104,2,8000),
(14,1010,101,2,45000),(15,1010,102,1,2000),
(16,1011,107,2,3500),
(17,1012,105,8,250);

INSERT INTO payments VALUES
(1,1001,'2026-01-05',49000),(2,1002,'2026-01-13',13000),(3,1003,'2026-01-25',3700),
(4,1004,'2026-02-04',14500),(5,1005,'2026-02-14',3500),(6,1006,'2026-02-15',46000),
(7,1008,'2026-03-08',2000),(8,1010,'2026-03-16',92000),(9,1011,'2026-03-28',7000);

-- ---------- Q1. Top 5 products by revenue ----------
SELECT UPPER(p.product_name) AS product,
       SUM(oi.quantity) AS units_sold,
       ROUND(SUM(oi.quantity * oi.unit_price), 2) AS revenue_rs
FROM order_items oi
JOIN products p ON p.product_id = oi.product_id
GROUP BY p.product_id, p.product_name
ORDER BY revenue_rs DESC
LIMIT 5;

-- ---------- Q2. Month-wise sales ----------
SELECT DATE_FORMAT(o.order_date, '%b %Y') AS sales_month,
       COUNT(DISTINCT o.order_id) AS total_orders,
       ROUND(SUM(oi.quantity * oi.unit_price), 2) AS sales_rs
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY DATE_FORMAT(o.order_date, '%Y-%m'), DATE_FORMAT(o.order_date, '%b %Y')
ORDER BY MIN(o.order_date);

-- ---------- Q3. Customers with more than 3 orders ----------
-- WHERE filters rows BEFORE grouping; HAVING filters groups AFTER grouping.
SELECT CONCAT(UPPER(c.customer_name), ' (', c.city, ')') AS customer,
       COUNT(o.order_id) AS order_count,
       DATEDIFF(MAX(o.order_date), MIN(o.order_date)) AS days_first_to_last
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
WHERE o.order_date >= '2026-01-01'
GROUP BY c.customer_id, c.customer_name, c.city
HAVING COUNT(o.order_id) > 3
ORDER BY c.customer_id;

-- ---------- Q4. Average basket value per city ----------
SELECT UPPER(c.city) AS city,
       COUNT(*) AS total_orders,
       ROUND(AVG(b.basket_value), 2) AS avg_basket_rs
FROM (SELECT order_id, SUM(quantity * unit_price) AS basket_value
      FROM order_items GROUP BY order_id) b
JOIN orders o ON o.order_id = b.order_id
JOIN customers c ON c.customer_id = o.customer_id
GROUP BY c.city
ORDER BY avg_basket_rs DESC;

-- ---------- Q5. Orders without payment (LEFT JOIN) ----------
SELECT o.order_id,
       c.customer_name,
       DATE_FORMAT(o.order_date, '%d-%b-%Y') AS ordered_on,
       DATEDIFF('2026-12-23', o.order_date) AS days_pending
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
LEFT JOIN payments p ON p.order_id = o.order_id
WHERE p.payment_id IS NULL
ORDER BY o.order_id;

-- ---------- Q6. Customers with no orders ----------
SELECT c.customer_id,
       CONCAT(c.customer_name, ' - ', c.city) AS customer,
       DATE_FORMAT(c.signup_date, '%d-%b-%Y') AS joined_on
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
WHERE o.order_id IS NULL
ORDER BY c.customer_id;

-- ---------- Q7. Product category revenue share ----------
SELECT p.category,
       ROUND(SUM(oi.quantity * oi.unit_price), 2) AS revenue_rs,
       ROUND(100 * SUM(oi.quantity * oi.unit_price)
             / (SELECT SUM(quantity * unit_price) FROM order_items), 2) AS share_percent
FROM order_items oi
JOIN products p ON p.product_id = oi.product_id
GROUP BY p.category
ORDER BY revenue_rs DESC;

-- ---------- Q8. Day with the highest sales ----------
SELECT DATE_FORMAT(o.order_date, '%d-%b-%Y') AS best_day,
       COUNT(DISTINCT o.order_id) AS total_orders,
       ROUND(SUM(oi.quantity * oi.unit_price), 2) AS sales_rs
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY o.order_date
ORDER BY SUM(oi.quantity * oi.unit_price) DESC
LIMIT 1;

-- ---------- NULL behaviour demo ----------
-- loyalty_points is NULL for 3 of the 7 customers
SELECT COUNT(*) AS count_all,
       COUNT(loyalty_points) AS count_points,
       SUM(loyalty_points) AS sum_points,
       ROUND(AVG(loyalty_points), 2) AS avg_points,
       ROUND(AVG(COALESCE(loyalty_points, 0)), 2) AS avg_null_as_zero
FROM customers;
