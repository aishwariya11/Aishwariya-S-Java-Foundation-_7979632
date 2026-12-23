USE bank_branch;

-- A. Add a column
ALTER TABLE account ADD COLUMN kyc_status VARCHAR(10) NOT NULL DEFAULT 'Pending';
SELECT * FROM account;

-- B. Rename a table
ALTER TABLE relationship_manager RENAME TO manager;
SHOW TABLES;

-- C. Drop a constraint
SHOW CREATE TABLE account;
ALTER TABLE account DROP CHECK chk_account_type;
SHOW CREATE TABLE account;

-- Proof: an invalid type is now accepted
INSERT INTO account (account_number, customer_id, rm_id, account_type, balance, opened_date)
VALUES ('ACC1099', 1, 1, 'Gold', 100, '2026-12-01');
SELECT * FROM account WHERE account_number = 'ACC1099';
DELETE FROM account WHERE account_number = 'ACC1099';
