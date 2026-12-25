-- Task 1: postpaid users and sensitive columns (national ID, date of birth) are hidden.
USE telecom_db;

CREATE OR REPLACE VIEW vw_prepaid_subscribers AS
SELECT subscriber_id, full_name, mobile_no, city, balance, validity_expiry
  FROM subscribers
 WHERE connection_type = 'PREPAID';

CREATE OR REPLACE VIEW vw_recharge_summary AS
SELECT s.subscriber_id, s.full_name, s.balance,
       COUNT(r.recharge_id)       AS total_recharges,
       COALESCE(SUM(r.amount), 0) AS total_amount,
       MAX(r.recharged_at)        AS last_recharge
  FROM vw_prepaid_subscribers s
  LEFT JOIN recharge_history r ON r.subscriber_id = s.subscriber_id
 GROUP BY s.subscriber_id, s.full_name, s.balance;

SELECT * FROM vw_prepaid_subscribers ORDER BY subscriber_id LIMIT 10;
SELECT * FROM vw_recharge_summary ORDER BY subscriber_id LIMIT 10;
