-- Task 1: active policies due for renewal in the next 30 days.
-- Date of birth, national ID and bank account are deliberately left out.
USE insurance_db;

CREATE OR REPLACE VIEW vw_policy_due AS
SELECT p.policy_id, p.policy_no, p.renewal_date,
       DATEDIFF(p.renewal_date, CURDATE()) AS days_left,
       p.premium_amount,
       c.customer_id, c.full_name, c.email, c.phone, c.city
FROM policies p
JOIN customers c ON c.customer_id = p.customer_id
WHERE p.status = 'ACTIVE'
  AND p.renewal_date BETWEEN CURDATE() AND CURDATE() + INTERVAL 30 DAY;

SELECT * FROM vw_policy_due ORDER BY renewal_date;
