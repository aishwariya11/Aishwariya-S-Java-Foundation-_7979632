-- Warning: this deletes any existing database named retail_inventory
DROP DATABASE IF EXISTS retail_inventory;
CREATE DATABASE retail_inventory;
USE retail_inventory;

CREATE TABLE category (
  category_id   INT AUTO_INCREMENT PRIMARY KEY,
  category_name VARCHAR(50) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE supplier (
  supplier_id    INT AUTO_INCREMENT PRIMARY KEY,
  supplier_name  VARCHAR(80) NOT NULL UNIQUE,
  supplier_phone VARCHAR(15) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE warehouse (
  warehouse_id   INT AUTO_INCREMENT PRIMARY KEY,
  warehouse_name VARCHAR(50) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE product (
  sku             VARCHAR(10) PRIMARY KEY,
  product_name    VARCHAR(80) NOT NULL,
  category_id     INT NOT NULL,
  supplier_id     INT NOT NULL,
  is_discontinued BOOLEAN NOT NULL DEFAULT FALSE,
  FOREIGN KEY (category_id) REFERENCES category(category_id)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  FOREIGN KEY (supplier_id) REFERENCES supplier(supplier_id)
    ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE inventory (
  sku           VARCHAR(10) NOT NULL,
  warehouse_id  INT NOT NULL,
  quantity      INT NOT NULL DEFAULT 0,
  reorder_level INT NOT NULL DEFAULT 10,
  PRIMARY KEY (sku, warehouse_id),
  CONSTRAINT chk_quantity CHECK (quantity >= 0),
  CONSTRAINT chk_reorder CHECK (reorder_level >= 0),
  FOREIGN KEY (sku) REFERENCES product(sku)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  FOREIGN KEY (warehouse_id) REFERENCES warehouse(warehouse_id)
    ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

SHOW TABLES;
