-- Tasks 4 and 5: lapse ACTIVE policies whose premium is unpaid
-- more than 30 days (grace period) after the due date.
USE insurance_db;

DROP PROCEDURE IF EXISTS sp_lapse_policies_cursor;
DROP PROCEDURE IF EXISTS sp_lapse_policies_set;

DELIMITER $$

-- Version A: cursor, one row at a time
CREATE PROCEDURE sp_lapse_policies_cursor(INOUT p_processed INT)
BEGIN
  DECLARE v_done BOOLEAN DEFAULT FALSE;
  DECLARE v_id INT;
  DECLARE v_premium DECIMAL(10,2);
  DECLARE v_count INT DEFAULT 0;

  DECLARE cur CURSOR FOR
    SELECT policy_id, premium_amount FROM policies
     WHERE status = 'ACTIVE' AND premium_paid_on IS NULL
       AND premium_due_date < CURDATE() - INTERVAL 30 DAY
       FOR UPDATE;

  DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = TRUE;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  START TRANSACTION;
  OPEN cur;

  lapse_loop: LOOP
    FETCH cur INTO v_id, v_premium;
    IF v_done THEN
      LEAVE lapse_loop;
    END IF;

    UPDATE policies SET status = 'LAPSED' WHERE policy_id = v_id;

    INSERT INTO policy_audit
      (policy_id, action, old_premium, new_premium, old_status, new_status, changed_by)
    VALUES (v_id, 'LAPSE', v_premium, v_premium, 'ACTIVE', 'LAPSED', USER());

    SET v_count = v_count + 1;
  END LOOP;

  CLOSE cur;
  COMMIT;
  SET p_processed = COALESCE(p_processed, 0) + v_count;
END$$

-- Version B: the same work, set-based
CREATE PROCEDURE sp_lapse_policies_set(INOUT p_processed INT)
BEGIN
  DECLARE v_cutoff DATE DEFAULT CURDATE() - INTERVAL 30 DAY;
  DECLARE v_count INT DEFAULT 0;

  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  START TRANSACTION;

  -- Log first, while the rows still match ACTIVE
  INSERT INTO policy_audit
    (policy_id, action, old_premium, new_premium, old_status, new_status, changed_by)
  SELECT policy_id, 'LAPSE', premium_amount, premium_amount, status, 'LAPSED', USER()
    FROM policies
   WHERE status = 'ACTIVE' AND premium_paid_on IS NULL
     AND premium_due_date < v_cutoff
     FOR UPDATE;

  UPDATE policies SET status = 'LAPSED'
   WHERE status = 'ACTIVE' AND premium_paid_on IS NULL
     AND premium_due_date < v_cutoff;

  SET v_count = ROW_COUNT();
  COMMIT;
  SET p_processed = COALESCE(p_processed, 0) + v_count;
END$$

DELIMITER ;

-- Demo (run ONE of these; the second would find nothing left to lapse):
-- SET @count = 0;
-- CALL sp_lapse_policies_cursor(@count);
-- CALL sp_lapse_policies_set(@count);
-- SELECT @count;
-- SELECT * FROM policy_audit;
