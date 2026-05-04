CREATE DATABASE ShopDB;
USE ShopDB;

CREATE TABLE Customer (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE,
    gender TINYINT,
    birth_date DATE
);

CREATE TABLE Category (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Product (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    category_id INT,
    FOREIGN KEY (category_id) REFERENCES Category(category_id)
);

CREATE TABLE Orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT,
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id)
);

CREATE TABLE Order_Detail (
    order_detail_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    FOREIGN KEY (product_id) REFERENCES Product(product_id)
);

INSERT INTO Customer (full_name, email, gender, birth_date) VALUES
('Nguyen Van A','a@gmail.com',1,'2000-01-01'),
('Tran Thi B','b@gmail.com',0,'2002-05-10'),
('Le Van C','c@gmail.com',1,'1998-03-15'),
('Pham Thi D','d@gmail.com',0,'2005-07-20'),
('Hoang Van E','e@gmail.com',1,'2003-11-11');

INSERT INTO Category (category_name) VALUES
('Điện tử'),
('Thời trang'),
('Gia dụng'),
('Sách'),
('Thể thao');

INSERT INTO Product (product_name, price, category_id) VALUES
('Laptop',1500,1),
('Điện thoại',800,1),
('Áo thun',20,2),
('Nồi cơm',100,3),
('Giày thể thao',120,5);

INSERT INTO Orders (customer_id) VALUES
(1),(2),(3),(1),(4);

INSERT INTO Order_Detail (order_id, product_id, quantity, price) VALUES
(1,1,1,1500),
(1,2,2,800),
(2,3,3,20),
(3,4,1,100),
(4,5,2,120);

UPDATE Product SET price = 900 WHERE product_id = 2;

UPDATE Customer SET email = 'newemail@gmail.com' WHERE customer_id = 1;

DELETE FROM Order_Detail WHERE order_detail_id = 5;

SELECT 
    full_name AS HoTen,
    email AS Email,
    CASE 
        WHEN gender = 1 THEN 'Nam'
        ELSE 'Nữ'
    END AS GioiTinh
FROM Customer;

SELECT 
    full_name,
    YEAR(NOW()) - YEAR(birth_date) AS age
FROM Customer
ORDER BY age ASC
LIMIT 3;

SELECT 
    o.order_id,
    c.full_name
FROM Orders o
INNER JOIN Customer c ON o.customer_id = c.customer_id;

SELECT 
    c.category_name,
    COUNT(p.product_id) AS total_products
FROM Category c
JOIN Product p ON c.category_id = p.category_id
GROUP BY c.category_id
HAVING COUNT(p.product_id) >= 2;

SELECT 
    product_name,
    price
FROM Product
WHERE price > (SELECT AVG(price) FROM Product);

SELECT 
    *
FROM Customer
WHERE customer_id NOT IN (SELECT customer_id FROM Orders);

SELECT 
    c.category_name,
    SUM(od.quantity * od.price) AS revenue
FROM Category c
JOIN Product p ON c.category_id = p.category_id
JOIN Order_Detail od ON p.product_id = od.product_id
GROUP BY c.category_id
HAVING revenue > (
    SELECT AVG(total_revenue) * 1.2
    FROM (
        SELECT SUM(od.quantity * od.price) AS total_revenue
        FROM Category c
        JOIN Product p ON c.category_id = p.category_id
        JOIN Order_Detail od ON p.product_id = od.product_id
        GROUP BY c.category_id
    ) t
);

SELECT 
    p.product_name,
    p.price,
    p.category_id
FROM Product p
WHERE p.price = (
    SELECT MAX(p2.price)
    FROM Product p2
    WHERE p2.category_id = p.category_id
);

SELECT DISTINCT full_name
FROM Customer
WHERE customer_id IN (
    SELECT customer_id FROM Orders WHERE order_id IN (
        SELECT order_id FROM Order_Detail WHERE product_id IN (
            SELECT product_id FROM Product WHERE category_id = (
                SELECT category_id FROM Category WHERE category_name = 'Điện tử'
            )
        )
    )
);