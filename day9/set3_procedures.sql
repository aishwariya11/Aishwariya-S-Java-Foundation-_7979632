-- Tasks 2, 3 and 5
USE telecom_db;

DROP PROCEDURE IF EXISTS sp_recharge;
DROP PROCEDURE IF EXISTS sp_recharge_with_message;
DROP FUNCTION IF EXISTS fn_validity_days_left;

DELIMITER $$

-- Task 2
CREATE PROCEDURE sp_recharge(
  IN  p_subscriber_id INT,
  IN  p_plan_id       INT,
  IN  p_amount        DECIMAL(10,2),
  OUT p_new_balance   DECIMAL(10,2)
)
BEGIN
  DECLARE v_price, v_units DECIMAL(10,2);
  DECLARE v_days, v_found INT;

  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  START TRANSACTION;

  -- MAX() gives NULL instead of NOT FOUND when there is no matching row
  SELECT MAX(price), MAX(units), MAX(validity_days)
    INTO v_price, v_units, v_days
    FROM plans WHERE plan_id = p_plan_id AND is_active;

  IF v_price IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid or inactive plan';
  END IF;
  IF p_amount IS NULL OR p_amount <> v_price THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Amount does not match the plan price';
  END IF;

  SELECT COUNT(*) INTO v_found FROM subscribers
   WHERE subscriber_id = p_subscriber_id AND connection_type = 'PREPAID'
     FOR UPDATE;

  IF v_found = 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Prepaid subscriber not found';
  END IF;

  UPDATE subscribers
     SET balance = balance + v_units,
         validity_expiry = GREATEST(COALESCE(validity_expiry, CURDATE()), CURDATE())
                           + INTERVAL v_days DAY
   WHERE subscriber_id = p_subscriber_id;

  INSERT INTO recharge_history (subscriber_id, plan_id, amount)
  VALUES (p_subscriber_id, p_plan_id, p_amount);

  SELECT balance INTO p_new_balance FROM subscribers
   WHERE subscriber_id = p_subscriber_id;

  COMMIT;
END$$

-- Task 3: 0 if expired or never set, NULL if the subscriber does not exist
CREATE FUNCTION fn_validity_days_left(p_subscriber_id INT)
RETURNS INT
NOT DETERMINISTIC
READS SQL DATA
BEGIN
  RETURN (SELECT GREATEST(COALESCE(DATEDIFF(validity_expiry, CURDATE()), 0), 0)
            FROM subscribers WHERE subscriber_id = p_subscriber_id);
END$$

-- Task 5: catch the SIGNALled error and show it as a result
CREATE PROCEDURE sp_recharge_with_message(
  IN p_subscriber_id INT, IN p_plan_id INT, IN p_amount DECIMAL(10,2)
)
BEGIN
  DECLARE v_balance DECIMAL(10,2);
  DECLARE v_msg VARCHAR(200);

  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    GET DIAGNOSTICS CONDITION 1 v_msg = MESSAGE_TEXT;
    SELECT 'FAILED' AS result, v_msg AS details;
  END;

  CALL sp_recharge(p_subscriber_id, p_plan_id, p_amount, v_balance);
  SELECT 'SUCCESS' AS result, CONCAT('New balance: ', v_balance) AS details;
END$$

DELIMITER ;

-- Task 2 demo
CALL sp_recharge(1, 1, 99, @new_balance);
SELECT @new_balance AS new_balance;
SELECT * FROM recharge_history;

-- Task 3 query
SELECT subscriber_id, full_name, balance,
       fn_validity_days_left(subscriber_id) AS days_left
  FROM vw_prepaid_subscribers
 ORDER BY subscriber_id LIMIT 10;

-- Task 5 demo
CALL sp_recharge_with_message(1, 1, 50);   -- wrong amount
CALL sp_recharge_with_message(1, 4, 49);   -- inactive plan
CALL sp_recharge_with_message(4, 1, 99);   -- postpaid user
