USE retail_inventory;

-- Correct a supplier phone number
SELECT * FROM supplier WHERE supplier_id = 3;      -- before
UPDATE supplier SET supplier_phone = '9876511111' WHERE supplier_id = 3;
SELECT * FROM supplier WHERE supplier_id = 3;      -- after

-- Remove discontinued SKUs (SKU009 and SKU010)
SELECT * FROM product WHERE sku IN ('SKU009','SKU010');     -- before
SELECT * FROM inventory WHERE sku IN ('SKU009','SKU010');   -- before

-- Child rows first, because of ON DELETE RESTRICT
DELETE FROM inventory WHERE sku IN ('SKU009','SKU010');
DELETE FROM product   WHERE sku IN ('SKU009','SKU010');

SELECT * FROM product WHERE sku IN ('SKU009','SKU010');     -- after (empty)
SELECT * FROM inventory WHERE sku IN ('SKU009','SKU010');   -- after (empty)
