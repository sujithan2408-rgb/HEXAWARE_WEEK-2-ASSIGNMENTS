CREATE DATABASE retailer_inventory;
USE retailer_inventory;
SELECT DATABASE();
CREATE TABLE suppliers (
    supplier_id INT AUTO_INCREMENT PRIMARY KEY,
    supplier_name VARCHAR(100) NOT NULL UNIQUE,
    supplier_phone VARCHAR(15) NOT NULL
) ENGINE = InnoDB;
DESC suppliers;
CREATE TABLE categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE
) ENGINE = InnoDB;
CREATE TABLE warehouses (
    warehouse_id INT AUTO_INCREMENT PRIMARY KEY,
    warehouse_name VARCHAR(100) NOT NULL UNIQUE
) ENGINE = InnoDB;
CREATE TABLE products (
    sku VARCHAR(20) PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    category_id INT NOT NULL,
    supplier_id INT NOT NULL,
    reorder_level INT NOT NULL DEFAULT 10,

    CONSTRAINT fk_product_category
    FOREIGN KEY (category_id)
    REFERENCES categories(category_id)
    ON DELETE RESTRICT
    ON UPDATE CASCADE,

    CONSTRAINT fk_product_supplier
    FOREIGN KEY (supplier_id)
    REFERENCES suppliers(supplier_id)
    ON DELETE RESTRICT
    ON UPDATE CASCADE,

    CHECK (reorder_level >= 0)

) ENGINE = InnoDB;
CREATE TABLE suppliers (
    supplier_id INT PRIMARY KEY
) ENGINE = InnoDB;
CREATE TABLE stock (
    sku VARCHAR(20) NOT NULL,
    warehouse_id INT NOT NULL,
    quantity INT NOT NULL DEFAULT 0,

    PRIMARY KEY (sku, warehouse_id),

    CONSTRAINT fk_stock_product
    FOREIGN KEY (sku)
    REFERENCES products(sku)
    ON DELETE RESTRICT
    ON UPDATE CASCADE,

    CONSTRAINT fk_stock_warehouse
    FOREIGN KEY (warehouse_id)
    REFERENCES warehouses(warehouse_id)
    ON DELETE RESTRICT
    ON UPDATE CASCADE,

    CHECK (quantity >= 0)

) ENGINE = InnoDB;
SELECT
    TABLE_NAME,
    CONSTRAINT_NAME,
    CONSTRAINT_TYPE
FROM information_schema.TABLE_CONSTRAINTS
WHERE TABLE_SCHEMA = 'retailer_inventory'
ORDER BY TABLE_NAME;
SELECT
    TABLE_NAME,
    ENGINE
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'retailer_inventory';
INSERT INTO suppliers (supplier_name, supplier_phone)
VALUES
('ABC Traders', '9876543210'),
('XYZ Suppliers', '9876543211'),
('Global Electronics', '9876543212'),
('Tech World', '9876543213'),
('Prime Distributors', '9876543214'),
('Smart Supplies', '9876543215'),
('City Wholesale', '9876543216'),
('Digital Hub', '9876543217'),
('Mega Traders', '9876543218'),
('Future Enterprises', '9876543219');
INSERT INTO categories (category_name)
VALUES
('Electronics'),
('Accessories'),
('Furniture'),
('Stationery'),
('Appliances'),
('Clothing'),
('Footwear'),
('Sports'),
('Groceries'),
('Books');
INSERT INTO warehouses (warehouse_name)
VALUES
('Chennai'),
('Bangalore'),
('Hyderabad'),
('Mumbai'),
('Delhi'),
('Kolkata'),
('Pune'),
('Coimbatore'),
('Kochi'),
('Ahmedabad');
INSERT INTO products
(sku, product_name, category_id, supplier_id, reorder_level)
VALUES
('P101', 'Laptop', 1, 1, 5),
('P102', 'Mouse', 2, 2, 10),
('P103', 'Office Chair', 3, 3, 8),
('P104', 'Notebook', 4, 4, 20),
('P105', 'Refrigerator', 5, 5, 4),
('P106', 'T-Shirt', 6, 6, 15),
('P107', 'Sports Shoes', 7, 7, 10),
('P108', 'Football', 8, 8, 6),
('P109', 'Rice Bag', 9, 9, 12),
('P110', 'Java Book', 10, 10, 7);
INSERT INTO stock (sku, warehouse_id, quantity)
VALUES
('P101', 1, 20),
('P102', 2, 50),
('P103', 3, 15),
('P104', 4, 100),
('P105', 5, 12),
('P106', 6, 40),
('P107', 7, 25),
('P108', 8, 30),
('P109', 9, 60),
('P110', 10, 18);
SELECT 'suppliers' AS table_name, COUNT(*) AS total FROM suppliers
UNION ALL
SELECT 'categories', COUNT(*) FROM categories
UNION ALL
SELECT 'warehouses', COUNT(*) FROM warehouses
UNION ALL
SELECT 'products', COUNT(*) FROM products
UNION ALL
SELECT 'stock', COUNT(*) FROM stock;
-- duplicate entry ---
INSERT INTO products
(sku, product_name, category_id, supplier_id, reorder_level)
VALUES
('P101', 'Gaming Laptop', 1, 1, 5);
-- missing parent error --
INSERT INTO products
(sku, product_name, category_id, supplier_id, reorder_level)
VALUES
('P111', 'Tablet', 1, 999, 5);
-- negative quantity error --
INSERT INTO stock (sku, warehouse_id, quantity)
VALUES ('P101', 1, -10);
-- null in mandatory column errror --
INSERT INTO suppliers
(supplier_name, supplier_phone)
VALUES
(NULL, '9876543220');
-- correct  a supplier phone number --
UPDATE suppliers
SET supplier_phone = '9998887770'
WHERE supplier_id = 1;
-- Delete its stock record --
DELETE FROM stock
WHERE sku = 'P110';
-- Delete the product --
DELETE FROM products
WHERE sku = 'P110';
-- verify the deletion --
SELECT * FROM products
WHERE sku = 'P110';

SELECT * FROM stock
WHERE sku = 'P110';
show databases;
-- exploring all databases --
use information_schema;
SHOW TABLES;
USE mysql;
SHOW TABLES;
USE performance_schema;
SHOW TABLES;
-- Retrieve our schema's table names, engines and row counts --
SELECT
    TABLE_NAME,
    ENGINE,
    TABLE_ROWS
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'retailer_inventory';