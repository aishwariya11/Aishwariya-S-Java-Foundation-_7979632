-- Bank credit reports (MySQL 8.0+)
DROP DATABASE IF EXISTS bank_credit_db;
CREATE DATABASE bank_credit_db;
USE bank_credit_db;

-- Fixed report date so results are repeatable. Use CURDATE() for live reports.
SET @asof = DATE('2026-12-24');

CREATE TABLE branches (branch_id INT PRIMARY KEY, branch_name VARCHAR(30) NOT NULL);
CREATE TABLE customers (customer_id INT PRIMARY KEY, customer_name VARCHAR(30) NOT NULL,
  city VARCHAR(30) NOT NULL);
CREATE TABLE loans (
  loan_id INT PRIMARY KEY, customer_id INT NOT NULL, branch_id INT NOT NULL,
  amount DECIMAL(12,2) NOT NULL, emi DECIMAL(10,2) NOT NULL,
  start_date DATE NOT NULL, tenure_months INT NOT NULL,
  FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
  FOREIGN KEY (branch_id) REFERENCES branches(branch_id));
CREATE TABLE repayments (
  repayment_id INT AUTO_INCREMENT PRIMARY KEY, loan_id INT NOT NULL,
  paid_date DATE NOT NULL, amount DECIMAL(10,2) NOT NULL,
  FOREIGN KEY (loan_id) REFERENCES loans(loan_id));
CREATE TABLE guarantors (
  loan_id INT NOT NULL, customer_id INT NOT NULL,
  PRIMARY KEY (loan_id, customer_id),
  FOREIGN KEY (loan_id) REFERENCES loans(loan_id),
  FOREIGN KEY (customer_id) REFERENCES customers(customer_id));

INSERT INTO branches VALUES (1,'Chennai Main'),(2,'Coimbatore'),(3,'Madurai'),(4,'Salem');
INSERT INTO customers VALUES
 (1,'Arun','Chennai'),(2,'Priya','Chennai'),(3,'Karthik','Madurai'),(4,'Divya','Coimbatore'),
 (5,'Rahul','Coimbatore'),(6,'Sneha','Madurai'),(7,'Vikram','Salem'),(8,'Meena','Salem');
INSERT INTO loans VALUES
 (101,1,1,500000,11000,'2026-01-05',60),
 (102,1,2,200000, 6500,'2026-03-10',36),
 (103,2,1,800000,17000,'2026-02-01',60),
 (104,3,1,150000, 5000,'2026-04-15',36),
 (105,4,2,900000,19000,'2026-01-20',60),
 (106,5,2,100000, 3500,'2026-05-05',36),
 (107,6,3,300000,10000,'2026-06-12',36),
 (108,3,3,250000, 8000,'2026-07-01',36);

-- One row per instalment paid: monthly from the month after the loan starts
INSERT INTO repayments (loan_id, paid_date, amount)
WITH RECURSIVE n AS (SELECT 1 AS k UNION ALL SELECT k+1 FROM n WHERE k < 12),
paid AS (
  SELECT 101 AS loan_id, 11 AS cnt UNION ALL SELECT 102,9 UNION ALL SELECT 103,5 UNION ALL
  SELECT 104,8 UNION ALL SELECT 105,6 UNION ALL SELECT 106,7 UNION ALL
  SELECT 107,2 UNION ALL SELECT 108,3)
SELECT l.loan_id, DATE_ADD(l.start_date, INTERVAL n.k MONTH), l.emi
FROM paid p
INNER JOIN loans l ON l.loan_id = p.loan_id
INNER JOIN n ON n.k <= p.cnt
ORDER BY l.loan_id, n.k;

INSERT INTO guarantors VALUES (101,7),(103,1),(105,3),(106,2),(107,8);

-- =============== TASK 1: TEN QUESTIONS ===============
-- Q1. Loans overdue by more than 3 instalments (LEFT JOIN)
SELECT l.loan_id, c.customer_name,
       LEAST(TIMESTAMPDIFF(MONTH, l.start_date, @asof), l.tenure_months) AS due_count,
       COUNT(r.repayment_id) AS paid_count,
       LEAST(TIMESTAMPDIFF(MONTH, l.start_date, @asof), l.tenure_months)
         - COUNT(r.repayment_id) AS overdue_count
FROM loans l
INNER JOIN customers c ON c.customer_id = l.customer_id
LEFT JOIN repayments r ON r.loan_id = l.loan_id AND r.paid_date <= @asof
GROUP BY l.loan_id, c.customer_name, l.start_date, l.tenure_months
HAVING overdue_count > 3
ORDER BY l.loan_id;

-- Q2. Customers with loans in more than one branch (INNER JOIN)
SELECT c.customer_name, COUNT(DISTINCT l.branch_id) AS branch_count
FROM customers c
INNER JOIN loans l ON l.customer_id = c.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(DISTINCT l.branch_id) > 1
ORDER BY c.customer_id;

-- Q3. Guarantors who are also borrowers (SELF JOIN on loans)
SELECT c.customer_name AS guarantor, guaranteed.loan_id AS guaranteed_loan,
       own.loan_id AS own_loan
FROM loans guaranteed
INNER JOIN guarantors g ON g.loan_id = guaranteed.loan_id
INNER JOIN loans own ON own.customer_id = g.customer_id AND own.loan_id <> guaranteed.loan_id
INNER JOIN customers c ON c.customer_id = g.customer_id
ORDER BY guaranteed.loan_id, own.loan_id;

-- Q4. Branches with no loans (LEFT JOIN)
SELECT b.branch_id, b.branch_name
FROM branches b
LEFT JOIN loans l ON l.branch_id = b.branch_id
WHERE l.loan_id IS NULL;

-- Q5. Loans without a guarantor (LEFT JOIN)
SELECT l.loan_id, l.amount
FROM loans l
LEFT JOIN guarantors g ON g.loan_id = l.loan_id
WHERE g.loan_id IS NULL
ORDER BY l.loan_id;

-- Q6. Customers with no loans (LEFT JOIN)
SELECT c.customer_id, c.customer_name
FROM customers c
LEFT JOIN loans l ON l.customer_id = c.customer_id
WHERE l.loan_id IS NULL
ORDER BY c.customer_id;

-- Q7. Loan book of every branch (RIGHT JOIN)
SELECT b.branch_name, COUNT(l.loan_id) AS loan_count, COALESCE(SUM(l.amount),0) AS total_amount
FROM loans l
RIGHT JOIN branches b ON b.branch_id = l.branch_id
GROUP BY b.branch_id, b.branch_name
ORDER BY b.branch_id;

-- Q8. Pairs of customers from the same city (SELF JOIN)
SELECT a.city, a.customer_name AS customer_1, b.customer_name AS customer_2
FROM customers a
INNER JOIN customers b ON b.city = a.city AND b.customer_id > a.customer_id
ORDER BY a.customer_id;

-- Q9. Loan details with customer and branch names (INNER JOIN)
SELECT l.loan_id, c.customer_name, b.branch_name, l.amount
FROM loans l
INNER JOIN customers c ON c.customer_id = l.customer_id
INNER JOIN branches b ON b.branch_id = l.branch_id
ORDER BY l.loan_id;

-- Q10. Amount repaid and last payment date per loan (LEFT JOIN)
SELECT l.loan_id, COALESCE(SUM(r.amount),0) AS total_repaid, MAX(r.paid_date) AS last_paid
FROM loans l
LEFT JOIN repayments r ON r.loan_id = l.loan_id
GROUP BY l.loan_id
ORDER BY l.loan_id;

-- =============== TASK 2: EXPOSURE ABOVE BRANCH AVERAGE ===============
-- Exposure = a customer's total loan amount in a branch
-- T2a. Correlated subquery: average is recalculated for each outer row's branch
WITH exposure AS (
  SELECT customer_id, branch_id, SUM(amount) AS total FROM loans GROUP BY customer_id, branch_id)
SELECT c.customer_name, b.branch_name, e.total
FROM exposure e
INNER JOIN customers c ON c.customer_id = e.customer_id
INNER JOIN branches b ON b.branch_id = e.branch_id
WHERE e.total > (SELECT AVG(x.total) FROM exposure x WHERE x.branch_id = e.branch_id)
ORDER BY b.branch_id, c.customer_id;

-- T2b. Uncorrelated subquery: all branch averages are calculated once
WITH exposure AS (
  SELECT customer_id, branch_id, SUM(amount) AS total FROM loans GROUP BY customer_id, branch_id)
SELECT c.customer_name, b.branch_name, e.total, ROUND(a.avg_total,2) AS branch_average
FROM exposure e
INNER JOIN (SELECT branch_id, AVG(total) AS avg_total FROM exposure GROUP BY branch_id) a
        ON a.branch_id = e.branch_id
INNER JOIN customers c ON c.customer_id = e.customer_id
INNER JOIN branches b ON b.branch_id = e.branch_id
WHERE e.total > a.avg_total
ORDER BY b.branch_id, c.customer_id;

-- =============== TASK 3: EXISTS / NOT EXISTS ===============
-- Customers with a loan but no repayment on any loan in the last 60 days
SELECT c.customer_id, c.customer_name
FROM customers c
WHERE EXISTS (SELECT 1 FROM loans l WHERE l.customer_id = c.customer_id)
  AND NOT EXISTS (
      SELECT 1 FROM loans l
      INNER JOIN repayments r ON r.loan_id = l.loan_id
      WHERE l.customer_id = c.customer_id
        AND r.paid_date BETWEEN DATE_SUB(@asof, INTERVAL 60 DAY) AND @asof)
ORDER BY c.customer_id;

-- =============== TASK 4: NESTED SUBQUERY ===============
-- Branches whose highest loan is above the average of all branch maximums
SELECT b.branch_name, MAX(l.amount) AS highest_loan
FROM branches b
INNER JOIN loans l ON l.branch_id = b.branch_id
GROUP BY b.branch_id, b.branch_name
HAVING MAX(l.amount) > (
    SELECT AVG(m.max_amount)
    FROM (SELECT MAX(amount) AS max_amount FROM loans GROUP BY branch_id) m)
ORDER BY b.branch_id;
