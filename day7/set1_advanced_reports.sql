-- Logistics advanced reports (MySQL 8.0.18+)
DROP DATABASE IF EXISTS logistics_db;
CREATE DATABASE logistics_db;
USE logistics_db;

CREATE TABLE hubs (hub_id INT PRIMARY KEY, hub_name VARCHAR(30) NOT NULL);
CREATE TABLE carriers (carrier_id INT PRIMARY KEY, carrier_name VARCHAR(30) NOT NULL);
CREATE TABLE customers (customer_id INT PRIMARY KEY, customer_name VARCHAR(40) NOT NULL);
CREATE TABLE employees (
  emp_id INT PRIMARY KEY, emp_name VARCHAR(30) NOT NULL,
  hub_id INT NOT NULL, supervisor_id INT NULL,
  FOREIGN KEY (hub_id) REFERENCES hubs(hub_id),
  FOREIGN KEY (supervisor_id) REFERENCES employees(emp_id));
CREATE TABLE shipments (
  shipment_id INT PRIMARY KEY, customer_id INT NOT NULL, carrier_id INT NOT NULL,
  origin_hub_id INT NOT NULL, dest_hub_id INT NOT NULL,
  ship_date DATE NOT NULL, promised_date DATE NOT NULL, cost DECIMAL(10,2) NOT NULL,
  FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
  FOREIGN KEY (carrier_id) REFERENCES carriers(carrier_id),
  FOREIGN KEY (origin_hub_id) REFERENCES hubs(hub_id),
  FOREIGN KEY (dest_hub_id) REFERENCES hubs(hub_id));
CREATE TABLE delivery_events (
  event_id INT AUTO_INCREMENT PRIMARY KEY, shipment_id INT NOT NULL,
  event_type VARCHAR(20) NOT NULL, event_date DATE NOT NULL,
  FOREIGN KEY (shipment_id) REFERENCES shipments(shipment_id));

INSERT INTO hubs VALUES (1,'Chennai'),(2,'Bengaluru'),(3,'Mumbai'),(4,'Delhi');
INSERT INTO carriers VALUES (1,'BlueDart'),(2,'Delhivery'),(3,'DTDC'),(4,'EcomExpress');
INSERT INTO customers VALUES (1,'Acme Traders'),(2,'Bright Stores'),(3,'City Mart'),
  (4,'Deccan Foods'),(5,'Evergreen Ltd');
INSERT INTO employees VALUES
  (1,'Meena',1,NULL),(2,'Ravi',1,1),(3,'Sanjay',2,1),(4,'Latha',2,3),(5,'Imran',3,1),(6,'Pooja',3,5);
INSERT INTO shipments VALUES
  (101,1,1,1,2,'2026-11-01','2026-11-04',500),
  (102,1,2,1,3,'2026-11-02','2026-11-06',900),
  (103,1,3,1,4,'2026-11-03','2026-11-08',1200),
  (104,1,1,2,1,'2026-11-05','2026-11-08',450),
  (105,2,2,2,3,'2026-11-07','2026-11-11',800),
  (106,2,3,2,4,'2026-11-09','2026-11-14',1100),
  (107,3,1,3,1,'2026-11-10','2026-11-14',950),
  (108,3,2,3,2,'2026-11-12','2026-11-16',700),
  (109,4,3,1,2,'2026-11-15','2026-11-18',550),
  (110,4,2,3,4,'2026-11-18','2026-11-22',1300),
  (111,2,1,1,3,'2026-12-20','2026-12-27',850);
-- Shipment 111 is still in transit: it has no DELIVERED event.
INSERT INTO delivery_events (shipment_id,event_type,event_date)
SELECT shipment_id,'PICKED_UP',ship_date FROM shipments;
INSERT INTO delivery_events (shipment_id,event_type,event_date) VALUES
  (101,'DELIVERED','2026-11-04'),(102,'DELIVERED','2026-11-11'),(103,'DELIVERED','2026-11-12'),
  (104,'DELIVERED','2026-11-08'),(105,'DELIVERED','2026-11-15'),(106,'DELIVERED','2026-11-15'),
  (107,'DELIVERED','2026-11-15'),(108,'DELIVERED','2026-11-16'),(109,'DELIVERED','2026-11-24'),
  (110,'DELIVERED','2026-11-24');

-- Delay in days for delivered shipments (early or on time = 0)
CREATE VIEW shipment_delay AS
SELECT s.shipment_id, s.carrier_id, s.customer_id,
       GREATEST(DATEDIFF(e.event_date, s.promised_date), 0) AS delay_days
FROM shipments s
INNER JOIN delivery_events e ON e.shipment_id = s.shipment_id AND e.event_type = 'DELIVERED';

-- ================= TASK 1: TEN BUSINESS QUESTIONS =================
-- Q1. Shipments delayed by more than 2 days, with carrier names (INNER)
SELECT d.shipment_id, c.carrier_name, d.delay_days
FROM shipment_delay d
INNER JOIN carriers c ON c.carrier_id = d.carrier_id
WHERE d.delay_days > 2
ORDER BY d.delay_days DESC, d.shipment_id;

-- Q2. Hubs with no outbound shipments (LEFT)
SELECT h.hub_id, h.hub_name
FROM hubs h
LEFT JOIN shipments s ON s.origin_hub_id = h.hub_id
WHERE s.shipment_id IS NULL;

-- Q3. Employees with their supervisors (SELF + LEFT)
SELECT e.emp_name AS employee, COALESCE(m.emp_name,'No supervisor') AS supervisor
FROM employees e
LEFT JOIN employees m ON m.emp_id = e.supervisor_id
ORDER BY e.emp_id;

-- Q4. Shipment count for every carrier, including unused ones (RIGHT)
SELECT c.carrier_name, COUNT(s.shipment_id) AS shipments
FROM shipments s
RIGHT JOIN carriers c ON c.carrier_id = s.carrier_id
GROUP BY c.carrier_id, c.carrier_name
ORDER BY shipments DESC, c.carrier_id;

-- Q5. Customers who have never shipped (LEFT)
SELECT c.customer_id, c.customer_name
FROM customers c
LEFT JOIN shipments s ON s.customer_id = c.customer_id
WHERE s.shipment_id IS NULL;

-- Q6. Each shipment with origin and destination hub names (INNER, hubs joined twice)
SELECT s.shipment_id, o.hub_name AS origin, d.hub_name AS destination, s.cost
FROM shipments s
INNER JOIN hubs o ON o.hub_id = s.origin_hub_id
INNER JOIN hubs d ON d.hub_id = s.dest_hub_id
ORDER BY s.shipment_id;

-- Q7. Pairs of employees working at the same hub (SELF + INNER)
SELECT h.hub_name, a.emp_name AS employee_1, b.emp_name AS employee_2
FROM employees a
INNER JOIN employees b ON b.hub_id = a.hub_id AND b.emp_id > a.emp_id
INNER JOIN hubs h ON h.hub_id = a.hub_id
ORDER BY h.hub_id;

-- Q8. Shipments not yet delivered (LEFT)
SELECT s.shipment_id, s.ship_date, s.promised_date
FROM shipments s
LEFT JOIN delivery_events e ON e.shipment_id = s.shipment_id AND e.event_type = 'DELIVERED'
WHERE e.event_id IS NULL;

-- Q9. Inbound shipments for every hub (RIGHT)
SELECT h.hub_name, COUNT(s.shipment_id) AS inbound_shipments,
       COALESCE(SUM(s.cost),0) AS inbound_cost
FROM shipments s
RIGHT JOIN hubs h ON h.hub_id = s.dest_hub_id
GROUP BY h.hub_id, h.hub_name
ORDER BY h.hub_id;

-- Q10. Total spend per shipping customer (INNER)
SELECT c.customer_name, COUNT(*) AS shipments, SUM(s.cost) AS total_cost
FROM customers c
INNER JOIN shipments s ON s.customer_id = c.customer_id
GROUP BY c.customer_id, c.customer_name
ORDER BY total_cost DESC;

-- ================= TASK 2: IN, EXISTS, ANY, ALL =================
-- T2a. Customers who shipped to every hub (NOT EXISTS twice)
SELECT c.customer_name
FROM customers c
WHERE NOT EXISTS (
  SELECT 1 FROM hubs h
  WHERE NOT EXISTS (
    SELECT 1 FROM shipments s
    WHERE s.customer_id = c.customer_id AND s.dest_hub_id = h.hub_id));

-- T2b. Carriers whose average delay is above the overall average (subquery in HAVING)
SELECT c.carrier_name, ROUND(AVG(d.delay_days),2) AS avg_delay
FROM carriers c
INNER JOIN shipment_delay d ON d.carrier_id = c.carrier_id
GROUP BY c.carrier_id, c.carrier_name
HAVING AVG(d.delay_days) > (SELECT AVG(delay_days) FROM shipment_delay)
ORDER BY c.carrier_id;

-- T2c. IN: customers having a shipment delayed by more than 2 days
SELECT customer_name FROM customers
WHERE customer_id IN (SELECT customer_id FROM shipment_delay WHERE delay_days > 2)
ORDER BY customer_id;

-- T2d. ANY: shipments costlier than at least one DTDC shipment
SELECT shipment_id, cost FROM shipments
WHERE cost > ANY (SELECT cost FROM shipments WHERE carrier_id = 3)
  AND carrier_id <> 3
ORDER BY shipment_id;

-- T2e. ALL: carrier(s) with the highest average delay
SELECT carrier_id, ROUND(AVG(delay_days),2) AS avg_delay
FROM shipment_delay
GROUP BY carrier_id
HAVING AVG(delay_days) >= ALL (SELECT AVG(delay_days) FROM shipment_delay GROUP BY carrier_id);

-- ================= TASK 3: SUBQUERY vs JOIN =================
-- A (subquery): customers with a shipment delayed by more than 2 days
SELECT customer_name FROM customers
WHERE customer_id IN (SELECT customer_id FROM shipment_delay WHERE delay_days > 2)
ORDER BY customer_id;
-- A (join)
SELECT DISTINCT c.customer_id, c.customer_name
FROM customers c
INNER JOIN shipment_delay d ON d.customer_id = c.customer_id
WHERE d.delay_days > 2
ORDER BY c.customer_id;

-- B (subquery): hubs with no outbound shipments
SELECT hub_name FROM hubs h
WHERE NOT EXISTS (SELECT 1 FROM shipments s WHERE s.origin_hub_id = h.hub_id);
-- B (join)
SELECT h.hub_name FROM hubs h
LEFT JOIN shipments s ON s.origin_hub_id = h.hub_id
WHERE s.shipment_id IS NULL;

-- Compare the actual execution time and plan of each form
EXPLAIN ANALYZE SELECT customer_name FROM customers
WHERE customer_id IN (SELECT customer_id FROM shipment_delay WHERE delay_days > 2);
EXPLAIN ANALYZE SELECT DISTINCT c.customer_id, c.customer_name FROM customers c
INNER JOIN shipment_delay d ON d.customer_id = c.customer_id WHERE d.delay_days > 2;
EXPLAIN ANALYZE SELECT hub_name FROM hubs h
WHERE NOT EXISTS (SELECT 1 FROM shipments s WHERE s.origin_hub_id = h.hub_id);
EXPLAIN ANALYZE SELECT h.hub_name FROM hubs h
LEFT JOIN shipments s ON s.origin_hub_id = h.hub_id WHERE s.shipment_id IS NULL;

-- ================= TASK 4: SECOND-HIGHEST COST PER HUB =================
-- NULL means the hub has fewer than two different shipping costs.
SELECT h.hub_name,
       (SELECT MAX(s.cost) FROM shipments s
         WHERE s.origin_hub_id = h.hub_id
           AND s.cost < (SELECT MAX(s2.cost) FROM shipments s2
                          WHERE s2.origin_hub_id = h.hub_id)) AS second_highest_cost
FROM hubs h
ORDER BY h.hub_id;
