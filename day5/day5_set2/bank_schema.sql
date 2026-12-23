-- Warning: this deletes any existing database named bank_branch
DROP DATABASE IF EXISTS bank_branch;
CREATE DATABASE bank_branch;
USE bank_branch;

CREATE TABLE branch (
  branch_id   INT AUTO_INCREMENT PRIMARY KEY,
  branch_name VARCHAR(50) NOT NULL UNIQUE,
  branch_city VARCHAR(50) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE relationship_manager (
  rm_id     INT AUTO_INCREMENT PRIMARY KEY,
  rm_name   VARCHAR(80) NOT NULL,
  rm_phone  VARCHAR(15) NOT NULL UNIQUE,
  branch_id INT NOT NULL,
  FOREIGN KEY (branch_id) REFERENCES branch(branch_id)
) ENGINE=InnoDB;

CREATE TABLE customer (
  customer_id   INT AUTO_INCREMENT PRIMARY KEY,
  customer_name VARCHAR(80) NOT NULL,
  phone         VARCHAR(15) NOT NULL UNIQUE,
  address       VARCHAR(150) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE account (
  account_id     INT AUTO_INCREMENT PRIMARY KEY,
  account_number VARCHAR(20) NOT NULL UNIQUE,
  customer_id    INT NOT NULL,
  rm_id          INT NOT NULL,
  account_type   VARCHAR(10) NOT NULL,
  balance        DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  opened_date    DATE NOT NULL,
  CONSTRAINT chk_balance CHECK (balance >= 0),
  CONSTRAINT chk_account_type CHECK (account_type IN ('Savings','Current','Fixed')),
  FOREIGN KEY (customer_id) REFERENCES customer(customer_id),
  FOREIGN KEY (rm_id) REFERENCES relationship_manager(rm_id)
) ENGINE=InnoDB;

SHOW TABLES;
