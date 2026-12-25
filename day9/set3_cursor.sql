-- Task 4: notify prepaid subscribers with fewer than 50 units.
USE telecom_db;

DROP PROCEDURE IF EXISTS sp_notify_cursor;
DROP PROCEDURE IF EXISTS sp_notify_set;

DELIMITER $$

CREATE PROCEDURE sp_notify_cursor()
BEGIN
  DECLARE v_done BOOLEAN DEFAULT FALSE;
  DECLARE v_id INT;
  DECLARE v_balance DECIMAL(10,2);

  DECLARE cur CURSOR FOR
    SELECT subscriber_id, balance FROM vw_prepaid_subscribers WHERE balance < 50;
  DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = TRUE;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  START TRANSACTION;
  OPEN cur;
  notify_loop: LOOP
    FETCH cur INTO v_id, v_balance;
    IF v_done THEN
      LEAVE notify_loop;
    END IF;
    INSERT INTO notifications (subscriber_id, message)
    VALUES (v_id, CONCAT('Low balance: ', v_balance, ' units. Please recharge.'));
  END LOOP;
  CLOSE cur;
  COMMIT;
END$$

CREATE PROCEDURE sp_notify_set()
BEGIN
  INSERT INTO notifications (subscriber_id, message)
  SELECT subscriber_id, CONCAT('Low balance: ', balance, ' units. Please recharge.')
    FROM vw_prepaid_subscribers
   WHERE balance < 50;
END$$

DELIMITER ;

-- Timing comparison (TRUNCATE clears notifications between the two runs)
TRUNCATE TABLE notifications;
SET @t1 = NOW(6);
CALL sp_notify_cursor();
SET @cursor_ms = TIMESTAMPDIFF(MICROSECOND, @t1, NOW(6)) / 1000;
SET @cursor_ms = ROUND(@cursor_ms, 2);
SELECT COUNT(*) INTO @cursor_rows FROM notifications;

TRUNCATE TABLE notifications;
SET @t2 = NOW(6);
CALL sp_notify_set();
SET @set_ms = TIMESTAMPDIFF(MICROSECOND, @t2, NOW(6)) / 1000;
SET @set_ms = ROUND(@set_ms, 2);
SELECT COUNT(*) INTO @set_rows FROM notifications;

SELECT 'Cursor' AS method, @cursor_rows AS rows_inserted, @cursor_ms AS time_ms
UNION ALL
SELECT 'INSERT ... SELECT', @set_rows, @set_ms;
