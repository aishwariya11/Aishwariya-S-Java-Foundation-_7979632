-- =====================================================================
-- statement_cte.sql : Monthly statement using CTE, ROW_NUMBER and LAG
-- Run after transfer.sql
-- =====================================================================
USE bankdb;

SET @month_start = CAST(DATE_FORMAT(CURRENT_DATE, '%Y-%m-01') AS DATETIME);

WITH ledger AS (
    -- Running balance over the FULL history, so the first row of the
    -- month still knows the balance carried from the previous month
    SELECT account_no, txn_id, txn_date, description, txn_type, amount,
           SUM(CASE WHEN txn_type = 'CREDIT' THEN amount ELSE -amount END)
               OVER (PARTITION BY account_no
                     ORDER BY txn_date, txn_id
                     ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS balance_after
      FROM transactions
),
with_previous AS (
    SELECT ledger.*,
           LAG(balance_after, 1, 0)
               OVER (PARTITION BY account_no
                     ORDER BY txn_date, txn_id) AS previous_balance
      FROM ledger
),
monthly AS (
    SELECT *
      FROM with_previous
     WHERE txn_date >= @month_start
       AND txn_date <  @month_start + INTERVAL 1 MONTH
)
SELECT m.account_no,
       a.holder_name,
       ROW_NUMBER() OVER (PARTITION BY m.account_no
                          ORDER BY m.txn_date, m.txn_id) AS sl_no,
       m.txn_date,
       m.description,
       m.txn_type,
       m.amount,
       m.previous_balance,
       m.balance_after
  FROM monthly m
  JOIN accounts a ON a.account_no = m.account_no
 ORDER BY m.account_no, sl_no;

-- Reconciliation: the ledger total must equal the stored balance
SELECT a.account_no,
       a.balance AS account_balance,
       COALESCE(SUM(CASE WHEN t.txn_type = 'CREDIT' THEN t.amount
                         ELSE -t.amount END), 0) AS ledger_balance
  FROM accounts a
  LEFT JOIN transactions t ON t.account_no = a.account_no
 GROUP BY a.account_no, a.balance
 ORDER BY a.account_no;
