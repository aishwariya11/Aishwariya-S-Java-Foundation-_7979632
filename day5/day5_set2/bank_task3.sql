-- Run ONE statement at a time (Ctrl+Enter)
USE bank_branch;

-- A. DELETE with rollback
DROP TABLE IF EXISTS test_table;
CREATE TABLE test_table (id INT AUTO_INCREMENT PRIMARY KEY, name VARCHAR(20));
INSERT INTO test_table (name) VALUES ('A'),('B'),('C');
START TRANSACTION;
DELETE FROM test_table WHERE id > 0;
ROLLBACK;
SELECT * FROM test_table;          -- 3 rows come back

-- B. DELETE and AUTO_INCREMENT
DELETE FROM test_table WHERE id > 0;
INSERT INTO test_table (name) VALUES ('D');
SELECT * FROM test_table;          -- id is 4

-- C. TRUNCATE
START TRANSACTION;
TRUNCATE TABLE test_table;
ROLLBACK;
SELECT * FROM test_table;          -- still empty
INSERT INTO test_table (name) VALUES ('E');
SELECT * FROM test_table;          -- id restarts at 1

-- D. DROP
START TRANSACTION;
DROP TABLE test_table;
ROLLBACK;
SELECT * FROM test_table;          -- error 1146 is expected
