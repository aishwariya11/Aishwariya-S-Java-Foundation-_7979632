-- views.sql  (run this file FIRST)
DROP DATABASE IF EXISTS fulfildb;
CREATE DATABASE fulfildb;
USE fulfildb;

CREATE TABLE suppliers (
  supplier_id INT PRIMARY KEY,
  supplier_name VARCHAR(50) NOT NULL
);
CREATE TABLE products (
  product_id INT PRIMARY KEY,
  name VARCHAR(50) NOT NULL,
  price DECIMAL(10,2) NOT NULL,
  cost_price DECIMAL(10,2) NOT NULL,
  supplier_id INT NOT NULL,
  stock INT NOT NULL CHECK (stock >= 0),
  reorder_level INT NOT NULL,
  FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id)
);
CREATE TABLE customers (
  customer_id INT PRIMARY KEY,
  customer_name VARCHAR(50) NOT NULL
);
CREATE TABLE orders (
  order_no INT AUTO_INCREMENT PRIMARY KEY,
  customer_id INT NOT NULL,
  order_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  status VARCHAR(10) NOT NULL DEFAULT 'PENDING',
  FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
) AUTO_INCREMENT = 1001;
CREATE TABLE order_lines (
  order_no INT NOT NULL,
  product_id INT NOT NULL,
  quantity INT NOT NULL CHECK (quantity > 0),
  unit_price DECIMAL(10,2) NOT NULL,
  PRIMARY KEY (order_no, product_id),
  FOREIGN KEY (order_no) REFERENCES orders(order_no),
  FOREIGN KEY (product_id) REFERENCES products(product_id)
);
CREATE TABLE order_followups (
  followup_id INT AUTO_INCREMENT PRIMARY KEY,
  order_no INT NOT NULL UNIQUE,
  note VARCHAR(100) NOT NULL,
  created_by VARCHAR(10) NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (order_no) REFERENCES orders(order_no)
);

INSERT INTO suppliers VALUES (1,'TechSource'), (2,'GadgetHub');
INSERT INTO products VALUES
 (1,'Laptop',    50000,40000,1,10,5),
 (2,'Headphones', 2000, 1200,2, 3,10),
 (3,'Keyboard',   1000,  600,1,25,10),
 (4,'Monitor',   12000, 8000,1, 2,5),
 (5,'Mouse',       500,  250,2,40,15);
INSERT INTO customers VALUES (1,'Asha'), (2,'Ravi'), (3,'Meena');
INSERT INTO orders (order_no, customer_id, order_date, status) VALUES
 (1001,1,NOW() - INTERVAL 6 DAY,'PAID'),
 (1002,2,NOW() - INTERVAL 5 DAY,'PENDING'),
 (1003,3,NOW() - INTERVAL 4 DAY,'PENDING'),
 (1004,1,NOW() - INTERVAL 1 DAY,'PENDING');
INSERT INTO order_lines VALUES
 (1001,1,1,50000), (1002,3,2,1000), (1003,5,4,500), (1004,2,1,2000);

-- View 1: order summary (no cost_price, no supplier columns)
CREATE VIEW vw_order_summary AS
SELECT o.order_no, c.customer_name, o.order_date, o.status,
       SUM(l.quantity) AS total_items,
       SUM(l.quantity * l.unit_price) AS order_total
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
JOIN order_lines l ON l.order_no = o.order_no
GROUP BY o.order_no, c.customer_name, o.order_date, o.status;

-- View 2: low stock (updatable, protected by WITH CHECK OPTION)
CREATE VIEW vw_low_stock AS
SELECT product_id, name, price, stock, reorder_level
FROM products
WHERE stock < reorder_level
WITH CHECK OPTION;

SELECT * FROM vw_order_summary ORDER BY order_no;
SELECT * FROM vw_low_stock ORDER BY product_id;

-- Allowed update: the row still satisfies stock < reorder_level
UPDATE vw_low_stock SET stock = 4 WHERE product_id = 2;
SELECT * FROM vw_low_stock ORDER BY product_id;

-- Rejected update: 50 is not low stock (EXPECTED ERROR 1369)
UPDATE vw_low_stock SET stock = 50 WHERE product_id = 2;
