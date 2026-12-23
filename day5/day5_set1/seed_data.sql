USE retail_inventory;

INSERT INTO category (category_id, category_name) VALUES
(1,'Electronics'),
(2,'Grocery'),
(3,'Stationery'),
(4,'Clothing'),
(5,'Furniture'),
(6,'Toys'),
(7,'Sports'),
(8,'Kitchenware'),
(9,'Footwear'),
(10,'Beauty');

INSERT INTO supplier (supplier_id, supplier_name, supplier_phone) VALUES
(1,'Arun Traders','9876500001'),
(2,'Bharat Supplies','9876500002'),
(3,'Chennai Wholesale','9876500003'),
(4,'Deccan Distributors','9876500004'),
(5,'Evergreen Agencies','9876500005'),
(6,'Falcon Enterprises','9876500006'),
(7,'Ganga Mart','9876500007'),
(8,'Harish and Co','9876500008'),
(9,'Indus Trading','9876500009'),
(10,'Jyothi Suppliers','9876500010');

INSERT INTO warehouse (warehouse_id, warehouse_name) VALUES
(1,'Coimbatore'),
(2,'Chennai'),
(3,'Madurai'),
(4,'Salem'),
(5,'Trichy'),
(6,'Erode'),
(7,'Tiruppur'),
(8,'Vellore'),
(9,'Tirunelveli'),
(10,'Bengaluru');

INSERT INTO product (sku, product_name, category_id, supplier_id, is_discontinued) VALUES
('SKU001','Wireless Mouse',1,1,FALSE),
('SKU002','Basmati Rice 5kg',2,2,FALSE),
('SKU003','A4 Notebook',3,3,FALSE),
('SKU004','Cotton T-Shirt',4,4,FALSE),
('SKU005','Office Chair',5,5,FALSE),
('SKU006','Building Blocks',6,6,FALSE),
('SKU007','Cricket Bat',7,7,FALSE),
('SKU008','Steel Pan',8,8,FALSE),
('SKU009','Running Shoes',9,9,TRUE),
('SKU010','Face Cream',10,10,TRUE),
('SKU011','USB Keyboard',1,1,FALSE),
('SKU012','Wheat Flour 1kg',2,2,FALSE);

INSERT INTO inventory (sku, warehouse_id, quantity, reorder_level) VALUES
('SKU001',1,50,10),
('SKU002',2,120,25),
('SKU003',3,300,50),
('SKU004',4,75,20),
('SKU005',5,20,5),
('SKU006',6,40,10),
('SKU007',7,15,5),
('SKU008',8,60,15),
('SKU009',9,8,10),
('SKU010',10,0,10),
('SKU011',1,25,10),
('SKU012',2,90,20);

SELECT * FROM category;
SELECT * FROM supplier;
SELECT * FROM warehouse;
SELECT * FROM product;
SELECT * FROM inventory;
