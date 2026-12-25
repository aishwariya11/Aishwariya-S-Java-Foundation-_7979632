-- Tasks 2, 3 and 5
USE insurance_db;

DROP FUNCTION IF EXISTS fn_premium_with_no_claim_discount;
DROP PROCEDURE IF EXISTS sp_renew_policy;

DELIMITER $$

-- Task 3: discount by claim-free years, counted from the last approved claim
-- (or the policy start) up to the renewal date. Applied to base_premium,
-- so discounts do not compound from one renewal to the next.
CREATE FUNCTION fn_premium_with_no_claim_discount(p_policy_id INT)
RETURNS DECIMAL(10,2)
NOT DETERMINISTIC
READS SQL DATA
BEGIN
  DECLARE v_base DECIMAL(10,2);
  DECLARE v_from, v_renewal, v_last_claim DATE;
  DECLARE v_years INT;
  DECLARE v_discount DECIMAL(4,2);

  SELECT base_premium, start_date, renewal_date
    INTO v_base, v_from, v_renewal
    FROM policies WHERE policy_id = p_policy_id;

  SELECT MAX(claim_date) INTO v_last_claim
    FROM claims WHERE policy_id = p_policy_id AND status = 'APPROVED';

  SET v_years = TIMESTAMPDIFF(YEAR, COALESCE(v_last_claim, v_from), v_renewal);
  SET v_discount = CASE
        WHEN v_years >= 5 THEN 0.50
        WHEN v_years = 4  THEN 0.45
        WHEN v_years = 3  THEN 0.35
        WHEN v_years = 2  THEN 0.25
        WHEN v_years = 1  THEN 0.20
        ELSE 0.00
      END;

  RETURN ROUND(v_base * (1 - v_discount), 2);  -- NULL if policy not found
END$$

-- Tasks 2 and 5: renew one policy. p_processed is a running count (INOUT).
CREATE PROCEDURE sp_renew_policy(
  IN    p_policy_id   INT,
  OUT   p_new_premium DECIMAL(10,2),
  INOUT p_processed   INT
)
BEGIN
  DECLARE v_status VARCHAR(10);
  DECLARE v_old_premium DECIMAL(10,2);
  DECLARE v_renewal, v_paid_on DATE;
  DECLARE v_pending INT;

  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;  -- pass the error to the caller
  END;

  START TRANSACTION;

  -- Lock the row. MAX() returns one row of NULLs if the id does not exist.
  SELECT MAX(status), MAX(premium_amount), MAX(renewal_date), MAX(premium_paid_on)
    INTO v_status, v_old_premium, v_renewal, v_paid_on
    FROM policies WHERE policy_id = p_policy_id
     FOR UPDATE;

  IF v_status IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Policy not found';
  END IF;
  IF v_status <> 'ACTIVE' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Policy is not active';
  END IF;

  SELECT COUNT(*) INTO v_pending
    FROM claims WHERE policy_id = p_policy_id AND status = 'PENDING';

  IF v_pending > 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Policy has a pending claim';
  END IF;
  IF v_renewal > CURDATE() + INTERVAL 30 DAY THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Policy is not yet due for renewal';
  END IF;
  IF v_paid_on IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Current premium is unpaid';
  END IF;

  SET p_new_premium = fn_premium_with_no_claim_discount(p_policy_id);

  UPDATE policies
     SET premium_amount   = p_new_premium,
         premium_due_date = v_renewal,
         premium_paid_on  = NULL,
         renewal_date     = v_renewal + INTERVAL 1 YEAR
   WHERE policy_id = p_policy_id;

  INSERT INTO policy_audit
    (policy_id, action, old_premium, new_premium, old_status, new_status, changed_by)
  VALUES
    (p_policy_id, 'RENEWAL', v_old_premium, p_new_premium, v_status, v_status, USER());

  COMMIT;
  SET p_processed = COALESCE(p_processed, 0) + 1;  -- only successful renewals
END$$

DELIMITER ;

-- Task 3 report
SELECT p.policy_no, c.full_name, p.renewal_date,
       p.premium_amount AS current_premium,
       fn_premium_with_no_claim_discount(p.policy_id) AS renewal_premium,
       p.premium_amount - fn_premium_with_no_claim_discount(p.policy_id) AS saving
FROM policies p
JOIN customers c ON c.customer_id = p.customer_id
WHERE p.status = 'ACTIVE'
ORDER BY p.renewal_date;

-- Demo (run by hand):
-- SET @count = 0;
-- CALL sp_renew_policy(1, @premium, @count);  -- succeeds
-- SELECT @premium, @count;
-- CALL sp_renew_policy(2, @premium, @count);  -- fails: pending claim
-- SELECT @count;                              -- still 1
