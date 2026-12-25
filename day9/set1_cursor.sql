-- cursor.sql  (run AFTER views.sql and procedures.sql)
USE fulfildb;
DROP PROCEDURE IF EXISTS sp_followup_cursor;

DELIMITER $$

CREATE PROCEDURE sp_followup_cursor()
BEGIN
  DECLARE v_done INT DEFAULT 0;
  DECLARE v_order_no INT;

  DECLARE cur CURSOR FOR
    SELECT o.order_no
    FROM orders o
    WHERE o.status = 'PENDING'
      AND o.order_date < NOW() - INTERVAL 3 DAY
      AND NOT EXISTS (SELECT 1 FROM order_followups f
                      WHERE f.order_no = o.order_no);

  DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

  OPEN cur;
  read_loop: LOOP
    FETCH cur INTO v_order_no;
    IF v_done = 1 THEN
      LEAVE read_loop;
    END IF;
    INSERT INTO order_followups (order_no, note, created_by)
    VALUES (v_order_no, 'Pending more than 3 days', 'CURSOR');
  END LOOP;
  CLOSE cur;
END$$

DELIMITER ;

SELECT order_no, status, order_date, DATEDIFF(NOW(), order_date) AS days_old
FROM orders ORDER BY order_no;

-- Cursor version
TRUNCATE TABLE order_followups;
CALL sp_followup_cursor();
SELECT order_no, note, created_by FROM order_followups ORDER BY order_no;

-- Set-based version (one statement, same result)
TRUNCATE TABLE order_followups;
INSERT INTO order_followups (order_no, note, created_by)
SELECT o.order_no, 'Pending more than 3 days', 'SET'
FROM orders o
WHERE o.status = 'PENDING'
  AND o.order_date < NOW() - INTERVAL 3 DAY
  AND NOT EXISTS (SELECT 1 FROM order_followups f
                  WHERE f.order_no = o.order_no);
SELECT order_no, note, created_by FROM order_followups ORDER BY order_no;
