-- データベースの作成
DROP DATABASE IF EXISTS step7;
CREATE DATABASE step7 CHARACTER SET utf8mb4;
USE step7;

-- テーブル作成
-- ユーザ
CREATE TABLE users (
    id INT PRIMARY KEY,
    name VARCHAR(50),
    age INT,
    gender VARCHAR(10),
    created_at DATE
) CHARACTER SET utf8mb4;

-- 商品
CREATE TABLE products (
    id INT PRIMARY KEY,
    product_name VARCHAR(100),
    price INT
);

-- 注文
CREATE TABLE orders (
    id INT PRIMARY KEY,
    user_id INT,
    order_date DATE,
    FOREIGN KEY (user_id) REFERENCES users(id)
);

-- 注文明細
CREATE TABLE order_items (
    id INT PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT,
    FOREIGN KEY (order_id) REFERENCES orders(id),
    FOREIGN KEY (product_id) REFERENCES products(id)
);

-- ダミーデータ入力
-- ユーザ
INSERT INTO users (id,name,age,gender,created_at) VALUES
(1,'山田太郎',28,'male','2024-01-10'),
(2,'佐藤花子',35,'female','2024-03-15'),
(3,'鈴木次郎',42,'male','2023-08-20'),
(4,'田中美咲',23,'female','2022-11-05'),
(5,'高橋健一',30,'male','2024-06-01');

-- 商品
INSERT INTO products (id,product_name,price) VALUES
(1,'テレビ',50000),
(2,'冷蔵庫',70000),
(3,'電子レンジ',15000),
(4,'掃除機',20000),
(5,'炊飯器',18000);

-- 注文
INSERT INTO orders (id,user_id,order_date) VALUES
(1,1,'2024-05-01'),
(2,1,'2024-05-15'),
(3,2,'2024-06-01'),
(4,3,'2024-05-20'),
(5,4,'2024-06-03'),
(6,5,'2024-06-05');

-- 注文明細
INSERT INTO order_items (id,order_id,product_id,quantity) VALUES
(1,1,1,1),
(2,1,3,2),
(3,2,2,1),
(4,3,5,1),
(5,4,4,1),
(6,4,3,1),
(7,5,2,1),
(8,6,1,1),
(9,6,5,2);

-- 設問1
SELECT * FROM users;

-- 設問2
SELECT *
FROM users
WHERE YEAR(created_at) = 2024;

-- 設問3
SELECT *
FROM users
WHERE age < 30
AND gender = 'female';

-- 設問4
SELECT product_name, price
FROM products;

-- 設問5
SELECT
 users.name,
 orders.order_date
FROM orders
JOIN users
ON orders.user_id = users.id;

-- 設問6
SELECT
 products.product_name,
 order_items.quantity,
 products.price AS unit_price,
 (products.price * order_items.quantity) AS amount
FROM order_items
JOIN products
ON order_items.product_id = products.id;

-- 設問7
SELECT
 user_id,
 COUNT(*) AS order_count
FROM orders
GROUP BY user_id;

-- 設問8
SELECT
 users.name,
 SUM(products.price * order_items.quantity) AS total_amount
FROM users
JOIN orders
ON users.id = orders.user_id
JOIN order_items
ON orders.id = order_items.order_id
JOIN products
ON order_items.product_id = product_id
GROUP BY users.id, users.name;

-- 設問9
SELECT
 users.name,
 SUM(products.price * order_items.quantity) AS total_amount
 FROM users
 JOIN orders
 ON users.id = orders.user_id
 JOIN order_items
 ON orders.id = order_items.order_id
 JOIN products
 ON order_items.product_id = products.id
 GROUP BY users.id, users.name
 ORDER BY total_amount DESC
 LIMIT 1;

 -- 設問10
SELECT
 products.product_name,
 SUM(order_items.quantity) AS total_quantity
FROM order_items
JOIN products
ON order_items.product_id = products.id
GROUP BY products.id, products.product_name;

-- 設問11
SELECT
 users.*
FROM users
LEFT JOIN orders
ON users.id = orders.user_id
WHERE orders.user_id IS NULL;

-- 設問12
SELECT
 order_id
FROM order_items
GROUP BY order_id
HAVING COUNT(*) >= 2;

-- 設問13
SELECT DISTINCT
 users.name
FROM users
JOIN orders
ON users.id = orders.user_id
JOIN order_items
ON orders.id = order_items.order_id
JOIN products
ON order_items.product_id = products.id
WHERE products.product_name = 'テレビ';

-- 設問14
SELECT
 orders.order_date,
 users.name AS user_name,
 products.product_name,
 order_items.quantity,
 (products.price * order_items.quantity) AS amount
FROM order_items
JOIN orders
ON order_items.order_id = orders.id
JOIN users
ON orders.user_id = users.id
JOIN products
ON order_items.product_id = products.id
ORDER BY orders.order_date, order_items.id;

-- 設問15
SELECT
 products.product_name,
 SUM(order_items.quantity) AS total_quantity
FROM order_items
JOIN products
ON order_items.product_id = products.id
GROUP BY products.id, product_id = products.id
ORDER BY total_quantity DESC
LIMIT 1;

-- 設問16
SELECT
 YEAR(order_date) AS order_year,
 MONTH(order_date) AS order_month,
 COUNT(*) AS order_count
FROM orders
GROUP BY YEAR(order_date), MONTH(order_date)
ORDER BY YEAR(order_date), MONTH(order_date);

-- 設問17
SELECT
 products.*
FROM products
LEFT JOIN order_items
ON products.id = order_items.product_id
WHERE order_items.product_id IS NULL;

-- 設問18
CREATE INDEX idx_order_items_product_id
ON order_items(product_id);

-- 設問19
SELECT
 u.name,
 AVG(order_total) AS avg_order_amount
FROM (
    SELECT
     o.id AS order_id,
     o.user_id,
     SUM(p.price * oi.quantity) AS order_total
    FROM orders o
    JOIN order_items oi ON o.id = oi.order_id
    JOIN products p ON oi.product_id = p.id
    GROUP BY o.id, o.user_id
) AS order_summary
JOIN users u ON order_summary.user_id = u.id
GROUP BY u.id, u.name;

-- 設問20
SELECT
 u.name,
 t.latest_order_date
FROM users u
JOIN (
    SELECT
     user_id,
     MAX(order_date) AS latest_order_date
     FROM orders
     GROUP BY user_id
) AS t
ON u.id = t.user_id
ORDER BY t.latest_order_date DESC;

-- 設問21
INSERT INTO users (id, name, age, gender, created_at)
VALUES (6, '中村愛', 25, 'female', '2025-06-01');

-- 設問22
INSERT INTO products (id, product_name, price)
VALUES (6, 'エアコン', 60000);

-- 設問23
INSERT INTO orders (id, user_id, order_date)
VALUES (10, 1, '2025-06-10');

-- 設問24
INSERT INTO order_items (id, order_id, product_id, quantity)
VALUES (10, 10, 6, 1);

-- 設問25
UPDATE users
SET age = 24
WHERE id = 4;

-- 設問26
UPDATE products
SET price = price * 1.1;

-- 設問27
UPDATE orders
SET order_date = '2024-05-01'
WHERE order_date < '2024-05-01';

-- 設問28
SET FOREIGN_KEY_CHECKS = 0;
DELETE FROM users
WHERE name = '高橋健一';
SET FOREIGN_KEY_CHECKS = 1;

-- 設問29
DELETE FROM order_items
WHERE order_id = 5;

-- 設問30
DELETE p
FROM products p
LEFT JOIN order_items oi
ON p.id = oi.product_id
WHERE oi.product_id IS NULL;


