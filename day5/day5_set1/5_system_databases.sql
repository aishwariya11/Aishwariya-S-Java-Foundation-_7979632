SHOW DATABASES;
SHOW TABLES FROM information_schema;
SHOW TABLES FROM mysql;
SHOW TABLES FROM performance_schema;
SHOW TABLES FROM sys;

USE retail_inventory;
-- Refresh statistics so row counts are current
SET SESSION information_schema_stats_expiry = 0;
ANALYZE TABLE category, supplier, warehouse, product, inventory;

SELECT TABLE_NAME, ENGINE, TABLE_ROWS
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'retail_inventory'
ORDER BY TABLE_NAME;

-- Exact counts (TABLE_ROWS is only an estimate for InnoDB)
SELECT 'category' AS table_name, COUNT(*) AS exact_rows FROM category
UNION ALL SELECT 'supplier', COUNT(*) FROM supplier
UNION ALL SELECT 'warehouse', COUNT(*) FROM warehouse
UNION ALL SELECT 'product', COUNT(*) FROM product
UNION ALL SELECT 'inventory', COUNT(*) FROM inventory;
