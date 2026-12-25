-- =====================================================================
-- rank_report.sql : run after reservation.sql
-- =====================================================================
USE retaildb;

-- TASK 2 : Products with stock below the average of their category
SELECT p.category, p.product_name, p.stock,
       (SELECT ROUND(AVG(x.stock), 2) FROM products x
         WHERE x.category = p.category) AS category_avg_stock
  FROM products p
 WHERE p.stock < (SELECT AVG(x.stock) FROM products x
                   WHERE x.category = p.category)     -- correlated
 ORDER BY p.category, p.stock;

-- TASK 3 : Top three products by sales value in each category
WITH product_sales AS (
    SELECT p.category, p.product_id, p.product_name,
           COALESCE(SUM(CASE WHEN o.status = 'PAID'
                             THEN l.quantity * l.unit_price END), 0) AS total_sales
      FROM products p
      LEFT JOIN order_lines l ON l.product_id = p.product_id
      LEFT JOIN orders o      ON o.order_id = l.order_id
     GROUP BY p.category, p.product_id, p.product_name
),
ranked AS (
    SELECT product_sales.*,
           ROW_NUMBER() OVER (PARTITION BY category
                              ORDER BY total_sales DESC, product_id) AS sales_rank
      FROM product_sales
)
SELECT category, sales_rank, product_name, total_sales
  FROM ranked
 WHERE sales_rank <= 3
 ORDER BY category, sales_rank;

-- TASK 4 : Month-on-month change in sales for each product
WITH RECURSIVE months AS (
    SELECT CAST(DATE_FORMAT(MIN(order_date), '%Y-%m-01') AS DATE) AS month_start
      FROM orders WHERE status = 'PAID'
    UNION ALL
    SELECT month_start + INTERVAL 1 MONTH
      FROM months
     WHERE month_start + INTERVAL 1 MONTH <=
           (SELECT MAX(order_date) FROM orders WHERE status = 'PAID')
),
monthly_sales AS (
    -- every product for every month, so a month with no sales counts as 0
    SELECT p.product_id, p.product_name, m.month_start,
           COALESCE(SUM(l.quantity * l.unit_price), 0) AS sales
      FROM products p
     CROSS JOIN months m
      LEFT JOIN (order_lines l
                 JOIN orders o ON o.order_id = l.order_id AND o.status = 'PAID')
             ON l.product_id = p.product_id
            AND o.order_date >= m.month_start
            AND o.order_date <  m.month_start + INTERVAL 1 MONTH
     GROUP BY p.product_id, p.product_name, m.month_start
),
compared AS (
    SELECT monthly_sales.*,
           LAG(sales)  OVER (PARTITION BY product_id ORDER BY month_start) AS previous_month,
           LEAD(sales) OVER (PARTITION BY product_id ORDER BY month_start) AS next_month
      FROM monthly_sales
)
SELECT product_name,
       DATE_FORMAT(month_start, '%b %Y') AS sales_month,
       previous_month,
       sales,
       next_month,
       sales - previous_month      AS change_from_previous,
       ROUND(100 * (sales - previous_month) / NULLIF(previous_month, 0), 1) AS change_percent,
       next_month - sales          AS change_to_next
  FROM compared
 ORDER BY product_id, month_start;
