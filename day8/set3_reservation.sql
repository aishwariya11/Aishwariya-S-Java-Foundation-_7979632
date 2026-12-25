-- =====================================================================
-- reservation.sql : Stock reservation (MySQL 8.0)
-- Run the whole file first. It drops and recreates "retaildb".
-- =====================================================================
DROP DATABASE IF EXISTS retaildb;
CREATE DATABASE retaildb;
USE retaildb;

CREATE TABLE products (
    product_id    INT           PRIMARY KEY,
    product_name  VARCHAR(40)   NOT NULL,
    category      VARCHAR(30)   NOT NULL,
    price         DECIMAL(10,2) NOT NULL CHECK (price > 0),
    stock         INT           NOT NULL CHECK (stock >= 0)
) ENGINE=InnoDB;

CREATE TABLE orders (
    order_id     INT         AUTO_INCREMENT PRIMARY KEY,
    customer_id  INT         NOT NULL,
    order_date   DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status       ENUM('PENDING','PAID','CANCELLED') NOT NULL DEFAULT 'PENDING'
) ENGINE=InnoDB;

CREATE TABLE order_lines (
    order_id    INT           NOT NULL,
    product_id  INT           NOT NULL,
    quantity    INT           NOT NULL CHECK (quantity > 0),
    unit_price  DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (order_id, product_id),
    FOREIGN KEY (order_id)   REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
) ENGINE=InnoDB;

CREATE TABLE cart_items (
    cart_id     INT NOT NULL,
    product_id  INT NOT NULL,
    quantity    INT NOT NULL CHECK (quantity > 0),
    PRIMARY KEY (cart_id, product_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
) ENGINE=InnoDB;

INSERT INTO products VALUES
    (101,'Laptop',     'Electronics', 55000, 10),
    (102,'Phone',      'Electronics', 20000, 25),
    (103,'Headphones', 'Electronics',  2000,  5),
    (104,'Monitor',    'Electronics', 12000,  8),
    (105,'Keyboard',   'Electronics',  1500, 40),
    (201,'Mixer',      'Home',         3000, 15),
    (202,'Kettle',     'Home',         1200, 30),
    (203,'Iron',       'Home',         1500,  4),
    (204,'Fan',        'Home',         2500, 20),
    (205,'Lamp',       'Home',          800,  6);

-- Sales history (stock above is the figure after these sales)
INSERT INTO orders (order_id, customer_id, order_date, status) VALUES
    (1, 1, '2026-09-10', 'PAID'),
    (2, 2, '2026-10-12', 'PAID'),
    (3, 3, '2026-11-15', 'PAID');

INSERT INTO order_lines VALUES
    (1,101,1,55000), (1,102,2,20000), (1,103,4,2000), (1,104,1,12000), (1,105,2,1500),
    (1,201,2,3000),  (1,202,3,1200),  (1,204,1,2500),
    (2,101,2,55000), (2,102,1,20000), (2,103,2,2000), (2,104,3,12000),
    (2,201,1,3000),  (2,203,2,1500),  (2,204,4,2500), (2,205,1,800),
    (3,101,1,55000), (3,102,4,20000), (3,103,3,2000), (3,105,5,1500),
    (3,201,4,3000),  (3,202,2,1200),  (3,203,1,1500), (3,204,2,2500);

INSERT INTO cart_items VALUES
    (1,101,2), (1,103,1),      -- enough stock
    (2,105,2), (2,103,50),     -- Headphones: not enough stock
    (3,102,3);                 -- payment will fail

-- =====================================================================
-- TASK 1 : Place an order (reserve stock) in one transaction
-- =====================================================================
DELIMITER $$
CREATE PROCEDURE place_order(IN p_customer INT, IN p_cart INT)
BEGIN
    DECLARE v_lines   INT;
    DECLARE v_updated INT;
    DECLARE v_order   INT;
    DECLARE v_msg     VARCHAR(255);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_msg = MESSAGE_TEXT;
        ROLLBACK;
        SELECT 'ROLLED BACK' AS result, v_msg AS reason;
    END;

    START TRANSACTION;

    SELECT COUNT(*) INTO v_lines FROM cart_items WHERE cart_id = p_cart;
    IF v_lines = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cart is empty';
    END IF;

    INSERT INTO orders (customer_id) VALUES (p_customer);
    SET v_order = LAST_INSERT_ID();

    -- Decrement only where enough stock exists (rows are locked)
    UPDATE products p
      JOIN cart_items c ON c.product_id = p.product_id
       SET p.stock = p.stock - c.quantity
     WHERE c.cart_id = p_cart AND p.stock >= c.quantity;
    SET v_updated = ROW_COUNT();

    IF v_updated <> v_lines THEN
        SELECT 'Inside transaction, before rollback' AS stage,
               p.product_name, p.stock, c.quantity AS requested
          FROM cart_items c JOIN products p ON p.product_id = c.product_id
         WHERE c.cart_id = p_cart;
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Insufficient stock';
    END IF;

    INSERT INTO order_lines (order_id, product_id, quantity, unit_price)
    SELECT v_order, c.product_id, c.quantity, p.price
      FROM cart_items c JOIN products p ON p.product_id = c.product_id
     WHERE c.cart_id = p_cart;

    COMMIT;
    SELECT 'COMMITTED' AS result, CONCAT('Order ', v_order, ' placed') AS reason;
END$$

-- Payment result: success keeps the stock, failure releases it
CREATE PROCEDURE settle_payment(IN p_order INT, IN p_success BOOLEAN)
BEGIN
    DECLARE v_status VARCHAR(10) DEFAULT NULL;
    DECLARE v_msg    VARCHAR(255);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_msg = MESSAGE_TEXT;
        ROLLBACK;
        SELECT 'ROLLED BACK' AS result, v_msg AS reason;
    END;

    START TRANSACTION;

    SELECT status INTO v_status FROM orders WHERE order_id = p_order FOR UPDATE;

    IF v_status IS NULL OR v_status <> 'PENDING' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Order is not pending';
    END IF;

    IF p_success THEN
        UPDATE orders SET status = 'PAID' WHERE order_id = p_order;
    ELSE
        UPDATE products p
          JOIN order_lines l ON l.product_id = p.product_id
           SET p.stock = p.stock + l.quantity
         WHERE l.order_id = p_order;
        UPDATE orders SET status = 'CANCELLED' WHERE order_id = p_order;
    END IF;

    COMMIT;
    SELECT 'COMMITTED' AS result,
           CONCAT('Order ', p_order, IF(p_success, ' PAID', ' CANCELLED, stock released')) AS reason;
END$$
DELIMITER ;

-- ---------- Successful order ----------
SELECT product_id, product_name, stock FROM products WHERE product_id IN (101, 103);
CALL place_order(10, 1);
SET @order_ok = (SELECT MAX(order_id) FROM orders);
CALL settle_payment(@order_ok, TRUE);
SELECT product_id, product_name, stock FROM products WHERE product_id IN (101, 103);

-- ---------- Insufficient stock: prove the rollback ----------
SELECT 'BEFORE' AS stage, product_name, stock,
       (SELECT COUNT(*) FROM orders) AS orders_count,
       (SELECT COUNT(*) FROM order_lines) AS lines_count
  FROM products WHERE product_id IN (103, 105);
CALL place_order(11, 2);
SELECT 'AFTER' AS stage, product_name, stock,
       (SELECT COUNT(*) FROM orders) AS orders_count,
       (SELECT COUNT(*) FROM order_lines) AS lines_count
  FROM products WHERE product_id IN (103, 105);

-- ---------- Payment failure: release the reserved stock ----------
CALL place_order(12, 3);
SET @order_fail = (SELECT MAX(order_id) FROM orders);
SELECT 'Reserved' AS stage, product_name, stock FROM products WHERE product_id = 102;
CALL settle_payment(@order_fail, FALSE);
SELECT 'Released' AS stage, product_name, stock FROM products WHERE product_id = 102;
SELECT * FROM orders ORDER BY order_id;

-- =====================================================================
-- TASK 5 (demo) : A non-transactional table (MyISAM) breaks Atomicity
-- =====================================================================
DROP TABLE IF EXISTS stock_myisam;
CREATE TABLE stock_myisam (
    product_id  INT PRIMARY KEY,
    stock       INT NOT NULL
) ENGINE=MyISAM;
INSERT INTO stock_myisam VALUES (105, 40);

START TRANSACTION;
UPDATE stock_myisam SET stock = stock - 2 WHERE product_id = 105;
ROLLBACK;                       -- has no effect on MyISAM
SHOW WARNINGS;
SELECT * FROM stock_myisam;     -- stays 38: two units are lost
