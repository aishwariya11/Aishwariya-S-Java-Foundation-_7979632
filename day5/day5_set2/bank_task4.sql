USE bank_branch;

-- INSERT
INSERT INTO account (account_number, customer_id, rm_id, account_type, balance, opened_date)
VALUES ('ACC1011', 1, 2, 'Current', 5000, '2026-09-15');
SELECT * FROM account WHERE account_number = 'ACC1011';

-- UPDATE
UPDATE account SET balance = 8000 WHERE account_number = 'ACC1011';
SELECT * FROM account WHERE account_number = 'ACC1011';

-- DELETE
DELETE FROM account WHERE account_number = 'ACC1011';
SELECT * FROM account WHERE account_number = 'ACC1011';

-- Previous calendar quarter, worked out from today's date
SET @start = MAKEDATE(YEAR(CURDATE()),1) + INTERVAL QUARTER(CURDATE())-2 QUARTER;
SET @end   = @start + INTERVAL 1 QUARTER;
SELECT @start AS quarter_start, @end - INTERVAL 1 DAY AS quarter_end;

-- AND : opened last quarter with balance above 50000
SELECT * FROM account
WHERE opened_date >= @start AND opened_date < @end AND balance > 50000;

-- OR
SELECT * FROM account WHERE account_type = 'Fixed' OR balance > 200000;

-- IN
SELECT * FROM account WHERE account_type IN ('Savings','Current');

-- BETWEEN
SELECT * FROM account WHERE balance BETWEEN 50000 AND 150000;

-- LIKE : customer names starting with A
SELECT a.account_number, c.customer_name, a.balance
FROM account a JOIN customer c ON a.customer_id = c.customer_id
WHERE c.customer_name LIKE 'A%';
