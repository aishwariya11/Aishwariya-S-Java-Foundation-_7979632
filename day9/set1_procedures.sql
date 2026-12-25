-- procedures.sql  (run AFTER views.sql)
USE fulfildb;
DROP PROCEDURE IF EXISTS sp_place_order;
DROP PROCEDURE IF EXISTS sp_caller_demo;
DROP FUNCTION IF EXISTS fn_order_total_with_tax;

DELIMITER $$

CREATE PROCEDURE sp_place_order(
  IN  p_customer_id INT,
  IN  p_items JSON,
  OUT p_order_no INT)
BEGIN
  DECLARE v_msg VARCHAR(128);

  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  SET p_order_no = NULL;

  DROP TEMPORARY TABLE IF EXISTS tmp_items;
  CREATE TEMPORARY TABLE tmp_items (
    product_id INT PRIMARY KEY,
    qty INT NOT NULL,
    min_qty INT NOT NULL
  );
  INSERT INTO tmp_items
  SELECT j.product_id, SUM(j.qty), MIN(j.qty)
  FROM JSON_TABLE(p_items, '$[*]' COLUMNS (
         product_id INT PATH '$.product_id',
         qty INT PATH '$.qty')) AS j
  GROUP BY j.product_id;

  START TRANSACTION;

  IF (SELECT COUNT(*) FROM tmp_items) = 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Order has no items';
  END IF;
  IF (SELECT MIN(min_qty) FROM tmp_items) <= 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Quantity must be greater than zero';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM customers WHERE customer_id = p_customer_id) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Customer not found';
  END IF;
  IF EXISTS (SELECT 1 FROM tmp_items t
             LEFT JOIN products p ON p.product_id = t.product_id
             WHERE p.product_id IS NULL) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Product not found';
  END IF;

  -- lock the product rows, then validate stock
  SET v_msg = (SELECT CONCAT('Insufficient stock for ', p.name,
                             ': available ', p.stock, ', requested ', t.qty)
               FROM products p
               JOIN tmp_items t ON t.product_id = p.product_id
               WHERE p.stock < t.qty
               ORDER BY p.product_id
               LIMIT 1
               FOR UPDATE);
  IF v_msg IS NOT NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
  END IF;

  INSERT INTO orders (customer_id) VALUES (p_customer_id);
  SET p_order_no = LAST_INSERT_ID();

  INSERT INTO order_lines (order_no, product_id, quantity, unit_price)
  SELECT p_order_no, p.product_id, t.qty, p.price
  FROM tmp_items t
  JOIN products p ON p.product_id = t.product_id;

  UPDATE products p
  JOIN tmp_items t ON t.product_id = p.product_id
  SET p.stock = p.stock - t.qty
  WHERE p.product_id > 0;

  COMMIT;
  DROP TEMPORARY TABLE tmp_items;
END$$

CREATE FUNCTION fn_order_total_with_tax(p_order_no INT)
RETURNS DECIMAL(12,2)
READS SQL DATA
BEGIN
  DECLARE v_total DECIMAL(12,2);
  SELECT SUM(quantity * unit_price) INTO v_total
  FROM order_lines
  WHERE order_no = p_order_no;
  RETURN ROUND(v_total * 1.18, 2);   -- 18% tax
END$$

-- A caller that catches the business error
CREATE PROCEDURE sp_caller_demo()
BEGIN
  DECLARE v_state CHAR(5);
  DECLARE v_errno INT;
  DECLARE v_text VARCHAR(128);

  DECLARE EXIT HANDLER FOR SQLSTATE '45000'
  BEGIN
    GET DIAGNOSTICS CONDITION 1
      v_state = RETURNED_SQLSTATE,
      v_errno = MYSQL_ERRNO,
      v_text  = MESSAGE_TEXT;
    SELECT v_state AS caught_sqlstate, v_errno AS error_no, v_text AS message;
  END;

  CALL sp_place_order(2, '[{"product_id":4,"qty":5}]', @x);
END$$

DELIMITER ;

-- Successful order: 2 Laptops + 5 Keyboards
SELECT product_id, name, stock FROM products ORDER BY product_id;
CALL sp_place_order(2, '[{"product_id":1,"qty":2},{"product_id":3,"qty":5}]', @order_no);
SELECT @order_no AS new_order_number;
SELECT * FROM order_lines WHERE order_no = @order_no;
SELECT product_id, name, stock FROM products ORDER BY product_id;

-- Function used inside a SELECT
SELECT order_no, customer_name, order_total,
       fn_order_total_with_tax(order_no) AS total_with_tax
FROM vw_order_summary
ORDER BY order_no;

-- Caller catches the SIGNAL
CALL sp_caller_demo();

-- Proof of rollback: no new order, stock unchanged
SELECT COUNT(*) AS order_count FROM orders;
SELECT product_id, name, stock FROM products ORDER BY product_id;

-- Direct call shows the raw error (EXPECTED ERROR 1644)
CALL sp_place_order(2, '[{"product_id":5,"qty":1},{"product_id":4,"qty":5}]', @bad_no);
