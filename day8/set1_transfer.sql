-- =====================================================================
-- transfer.sql : Bank funds transfer (MySQL 8.0, InnoDB)
-- Run the whole file first, then run statement_cte.sql.
-- WARNING: it drops and recreates the database "bankdb".
-- =====================================================================
DROP DATABASE IF EXISTS bankdb;
CREATE DATABASE bankdb;
USE bankdb;

-- ---------- SCHEMA ----------
CREATE TABLE accounts (
    account_no   INT            PRIMARY KEY,
    holder_name  VARCHAR(50)    NOT NULL,
    balance      DECIMAL(12,2)  NOT NULL,
    status       ENUM('ACTIVE','FROZEN','CLOSED') NOT NULL DEFAULT 'ACTIVE',
    CONSTRAINT chk_balance CHECK (balance >= 0)
) ENGINE=InnoDB;

CREATE TABLE transactions (
    txn_id       INT            AUTO_INCREMENT PRIMARY KEY,
    account_no   INT            NOT NULL,
    txn_type     ENUM('DEBIT','CREDIT') NOT NULL,
    amount       DECIMAL(12,2)  NOT NULL,
    txn_date     DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    description  VARCHAR(100)   NOT NULL,
    FOREIGN KEY (account_no) REFERENCES accounts(account_no),
    CONSTRAINT chk_amount CHECK (amount > 0)
) ENGINE=InnoDB;

-- ---------- SAMPLE DATA ----------
INSERT INTO accounts VALUES
    (1001, 'Asha',            10000.00, 'ACTIVE'),
    (1002, 'Ravi',             5000.00, 'ACTIVE'),
    (1003, 'Meena',            8000.00, 'FROZEN'),
    (9999, 'Bank Fee Income',     0.00, 'ACTIVE');

-- Opening deposits are dated in the previous month
SET @month_start = CAST(DATE_FORMAT(CURRENT_DATE, '%Y-%m-01') AS DATETIME);
INSERT INTO transactions (account_no, txn_type, amount, txn_date, description) VALUES
    (1001, 'CREDIT', 10000.00, @month_start - INTERVAL 10 DAY, 'Opening deposit'),
    (1002, 'CREDIT',  5000.00, @month_start - INTERVAL  9 DAY, 'Opening deposit'),
    (1003, 'CREDIT',  8000.00, @month_start - INTERVAL  8 DAY, 'Opening deposit');

-- =====================================================================
-- TASK 1 : Transfer with validation, COMMIT and ROLLBACK
-- p_fail_after_debit = 1 forces a failure after the debit (used in Task 2)
-- =====================================================================
DROP PROCEDURE IF EXISTS transfer_funds;

DELIMITER $$
CREATE PROCEDURE transfer_funds(
    IN p_from INT,
    IN p_to INT,
    IN p_amount DECIMAL(12,2),
    IN p_fail_after_debit BOOLEAN
)
BEGIN
    DECLARE v_locked      INT;
    DECLARE v_balance     DECIMAL(12,2);
    DECLARE v_from_status VARCHAR(10);
    DECLARE v_to_status   VARCHAR(10);
    DECLARE v_msg         VARCHAR(255);

    -- Any error: undo everything and report the reason
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_msg = MESSAGE_TEXT;
        ROLLBACK;
        SELECT 'ROLLED BACK' AS result, v_msg AS reason;
    END;

    IF p_amount IS NULL OR p_amount <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Amount must be greater than zero';
    END IF;
    IF p_from = p_to THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Source and destination must differ';
    END IF;

    START TRANSACTION;

    -- Lock both rows in primary-key order (reduces deadlocks)
    SELECT COUNT(*) INTO v_locked
      FROM accounts WHERE account_no IN (p_from, p_to) FOR UPDATE;

    IF v_locked <> 2 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Account not found';
    END IF;

    SELECT balance, status INTO v_balance, v_from_status
      FROM accounts WHERE account_no = p_from FOR UPDATE;
    SELECT status INTO v_to_status
      FROM accounts WHERE account_no = p_to FOR UPDATE;

    -- Validate status and balance BEFORE debiting
    IF v_from_status <> 'ACTIVE' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Source account is not ACTIVE';
    END IF;
    IF v_to_status <> 'ACTIVE' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Destination account is not ACTIVE';
    END IF;
    IF v_balance < p_amount THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Insufficient balance';
    END IF;

    -- Debit
    UPDATE accounts SET balance = balance - p_amount WHERE account_no = p_from;
    INSERT INTO transactions (account_no, txn_type, amount, description)
    VALUES (p_from, 'DEBIT', p_amount, CONCAT('Transfer to ', p_to));

    IF p_fail_after_debit THEN
        SELECT 'Inside transaction, after debit' AS stage, account_no, balance
          FROM accounts WHERE account_no IN (p_from, p_to);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Deliberate failure after debit';
    END IF;

    -- Credit
    UPDATE accounts SET balance = balance + p_amount WHERE account_no = p_to;
    INSERT INTO transactions (account_no, txn_type, amount, description)
    VALUES (p_to, 'CREDIT', p_amount, CONCAT('Transfer from ', p_from));

    COMMIT;
    SELECT 'COMMITTED' AS result,
           CONCAT(p_amount, ' moved from ', p_from, ' to ', p_to) AS reason;
END$$
DELIMITER ;

SELECT 'TASK 1: before transfer' AS step;
SELECT * FROM accounts;

CALL transfer_funds(1001, 1002, 2000.00, FALSE);    -- succeeds
CALL transfer_funds(1001, 1002, 50000.00, FALSE);   -- insufficient balance
CALL transfer_funds(1003, 1002, 100.00, FALSE);     -- frozen source
CALL transfer_funds(1001, 7777, 100.00, FALSE);     -- unknown account

SELECT 'TASK 1: after transfers' AS step;
SELECT * FROM accounts;

-- =====================================================================
-- TASK 2 : Deliberate failure after the debit -> balances unchanged
-- =====================================================================
SELECT 'TASK 2: BEFORE failed transfer' AS step;
SELECT account_no, balance FROM accounts WHERE account_no IN (1001, 1002);
SELECT COUNT(*) AS txn_rows_before FROM transactions;

CALL transfer_funds(1001, 1002, 1000.00, TRUE);

SELECT 'TASK 2: AFTER rollback' AS step;
SELECT account_no, balance FROM accounts WHERE account_no IN (1001, 1002);
SELECT COUNT(*) AS txn_rows_after FROM transactions;

-- =====================================================================
-- TASK 3 : SAVEPOINT - undo only the fee, keep the transfer
-- =====================================================================
SELECT 'TASK 3: transfer of 1500 with fee of 25' AS step;

START TRANSACTION;

-- Validate and lock before debiting
SELECT account_no, balance, status
  FROM accounts WHERE account_no IN (1001, 1002, 9999) FOR UPDATE;

SET @ok = (SELECT COUNT(*) FROM accounts
            WHERE (account_no = 1001 AND status = 'ACTIVE' AND balance >= 1525)
               OR (account_no = 1002 AND status = 'ACTIVE'));

-- Transfer (runs only when both checks passed)
UPDATE accounts SET balance = balance - 1500 WHERE account_no = 1001 AND @ok = 2;
UPDATE accounts SET balance = balance + 1500 WHERE account_no = 1002 AND @ok = 2;
INSERT INTO transactions (account_no, txn_type, amount, description)
SELECT 1001, 'DEBIT', 1500, 'Transfer to 1002' FROM DUAL WHERE @ok = 2
UNION ALL
SELECT 1002, 'CREDIT', 1500, 'Transfer from 1001' FROM DUAL WHERE @ok = 2;

SAVEPOINT before_fee;

-- Fee posting
UPDATE accounts SET balance = balance - 25 WHERE account_no = 1001 AND @ok = 2;
UPDATE accounts SET balance = balance + 25 WHERE account_no = 9999 AND @ok = 2;
INSERT INTO transactions (account_no, txn_type, amount, description)
SELECT 1001, 'DEBIT', 25, 'Transfer fee' FROM DUAL WHERE @ok = 2
UNION ALL
SELECT 9999, 'CREDIT', 25, 'Fee from 1001' FROM DUAL WHERE @ok = 2;

SELECT 'After fee posting' AS stage, account_no, balance
  FROM accounts WHERE account_no IN (1001, 1002, 9999);

ROLLBACK TO SAVEPOINT before_fee;

SELECT 'After ROLLBACK TO SAVEPOINT' AS stage, account_no, balance
  FROM accounts WHERE account_no IN (1001, 1002, 9999);

COMMIT;

SELECT 'After COMMIT' AS stage, account_no, balance
  FROM accounts WHERE account_no IN (1001, 1002, 9999);
SELECT * FROM transactions ORDER BY txn_id;

-- =====================================================================
-- TASK 5 (part 1) : Effect of autocommit
-- =====================================================================
SELECT 'TASK 5: autocommit = 1 (ROLLBACK cannot undo)' AS step;
SET autocommit = 1;
UPDATE accounts SET balance = balance + 100 WHERE account_no = 1002;
ROLLBACK;
SELECT account_no, balance FROM accounts WHERE account_no = 1002;  -- 8600
UPDATE accounts SET balance = balance - 100 WHERE account_no = 1002;  -- restore

SELECT 'TASK 5: autocommit = 0 (ROLLBACK undoes)' AS step;
SET autocommit = 0;
UPDATE accounts SET balance = balance + 100 WHERE account_no = 1002;
SELECT account_no, balance FROM accounts WHERE account_no = 1002;  -- 8600
ROLLBACK;
SELECT account_no, balance FROM accounts WHERE account_no = 1002;  -- 8500
SET autocommit = 1;

-- =====================================================================
-- ROLLBACK EVIDENCE (output from a test run on MySQL 8.0.46)
--
-- Task 2                       1001       1002     rows in transactions
--   Before                  8000.00    7000.00              5
--   Inside, after debit     7000.00    7000.00          (uncommitted)
--   After ROLLBACK          8000.00    7000.00              5
--
-- Task 3                       1001       1002       9999
--   After fee posting       6475.00    8500.00      25.00
--   After ROLLBACK TO SP    6500.00    8500.00       0.00
--   After COMMIT            6500.00    8500.00       0.00
-- =====================================================================
