-- Run ONE statement at a time
SHOW VARIABLES LIKE 'datadir';          -- folder that holds the database files

-- 1. Create a user-defined database
DROP DATABASE IF EXISTS hospital_demo;
CREATE DATABASE hospital_demo;
USE hospital_demo;
CREATE TABLE ward (ward_id INT PRIMARY KEY, ward_name VARCHAR(30)) ENGINE=InnoDB;
INSERT INTO ward VALUES (1, 'General');
SELECT NAME FROM information_schema.INNODB_TABLESPACES WHERE NAME LIKE 'hospital_demo/%';

-- 2. Rename the table (the .ibd file is renamed too)
RENAME TABLE ward TO hospital_ward;
SHOW TABLES;
SELECT NAME FROM information_schema.INNODB_TABLESPACES WHERE NAME LIKE 'hospital_demo/%';

-- 3. Drop the database (folder and files are removed)
DROP DATABASE hospital_demo;
SHOW DATABASES;
SELECT NAME FROM information_schema.INNODB_TABLESPACES WHERE NAME LIKE 'hospital_demo/%';

-- 4. Recreate it (empty: old tables and data do not return)
CREATE DATABASE hospital_demo;
SHOW TABLES FROM hospital_demo;
