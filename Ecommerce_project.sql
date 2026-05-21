
CREATE TABLE customers (
    customer_id INTEGER PRIMARY KEY AUTOINCREMENT,
    customer_name VARCHAR(100),
    email VARCHAR(100),
    city VARCHAR(50),
    signup_date DATE
);

CREATE TABLE products (
    product_id INTEGER PRIMARY KEY AUTOINCREMENT,
    product_name VARCHAR(100),
    category VARCHAR(50),
    price DECIMAL(10,2),
    stock INT
);


CREATE TABLE orders (
    order_id INTEGER PRIMARY KEY AUTOINCREMENT,
    customer_id INT,
    order_date DATE,
    order_status VARCHAR(30),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);


CREATE TABLE order_items (
    order_item_id INTEGER PRIMARY KEY AUTOINCREMENT,
    order_id INT,
    product_id INT,
    quantity INT,
    total_price DECIMAL(10,2),
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

CREATE TABLE payments (
    payment_id INTEGER PRIMARY KEY AUTOINCREMENT,
    order_id INT,
    payment_method VARCHAR(50),
    payment_status VARCHAR(30),
    amount DECIMAL(10,2),
    payment_date DATE,
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

INSERT INTO customers(customer_name,email,city,signup_date)
VALUES
('Rahul Sharma','rahul@gmail.com','Bangalore','2025-01-10'),
('Priya Reddy','priya@gmail.com','Hyderabad','2025-01-15'),
('Arjun Kumar','arjun@gmail.com','Chennai','2025-02-01'),
('Sneha Patel','sneha@gmail.com','Mumbai','2025-02-05'),
('Vikram Singh','vikram@gmail.com','Delhi','2025-02-20');

INSERT INTO products(product_name,category,price,stock)
VALUES
('iPhone 15','Mobiles',80000,20),
('Samsung TV','Electronics',45000,15),
('Nike Shoes','Fashion',5000,50),
('Laptop HP','Computers',65000,10),
('Boat Headphones','Accessories',2000,100);


INSERT INTO orders(customer_id,order_date,order_status)
VALUES
(1,'2025-03-01','Delivered'),
(2,'2025-03-03','Delivered'),
(3,'2025-03-05','Pending'),
(1,'2025-03-10','Delivered'),
(4,'2025-03-12','Cancelled'),
(5,'2025-03-15','Delivered');


INSERT INTO order_items(order_id,product_id,quantity,total_price)
VALUES
(1,1,1,80000),
(1,5,2,4000),
(2,2,1,45000),
(3,3,2,10000),
(4,4,1,65000),
(5,5,1,2000),
(6,3,3,15000);


INSERT INTO payments(order_id,payment_method,payment_status,amount,payment_date)
VALUES
(1,'UPI','Paid',84000,'2025-03-01'),
(2,'Credit Card','Paid',45000,'2025-03-03'),
(3,'Cash On Delivery','Pending',10000,'2025-03-05'),
(4,'UPI','Paid',65000,'2025-03-10'),
(5,'Debit Card','Failed',2000,'2025-03-12'),
(6,'Credit Card','Paid',15000,'2025-03-15');




SELECT * FROM customers;

SELECT * FROM products;

SELECT SUM(amount) AS total_revenue
FROM payments
WHERE payment_status='Paid';


SELECT 
    strftime('%m',payment_date) AS month,
    SUM(amount) AS monthly_revenue
FROM payments
WHERE payment_status='Paid'
GROUP BY strftime('%m',payment_date);


SELECT 
    p.product_name,
    SUM(oi.quantity) AS total_quantity_sold
FROM order_items oi
JOIN products p
ON oi.product_id = p.product_id
GROUP BY p.product_name
ORDER BY total_quantity_sold DESC;


SELECT 
    c.customer_name,
    SUM(pay.amount) AS lifetime_value
FROM customers c
JOIN orders o
ON c.customer_id = o.customer_id
JOIN payments pay
ON o.order_id = pay.order_id
WHERE pay.payment_status='Paid'
GROUP BY c.customer_name
ORDER BY lifetime_value DESC;


SELECT 
    o.order_id,
    c.customer_name,
    o.order_date,
    o.order_status
FROM orders o
JOIN customers c
ON o.customer_id = c.customer_id;


SELECT product_name
FROM products
WHERE product_id NOT IN (
    SELECT product_id FROM order_items
);


SELECT 
    c.customer_name,
    SUM(pay.amount) AS total_spent,
    RANK() OVER(ORDER BY SUM(pay.amount) DESC) AS customer_rank
FROM customers c
JOIN orders o
ON c.customer_id = o.customer_id
JOIN payments pay
ON o.order_id = pay.order_id
WHERE pay.payment_status='Paid'
GROUP BY c.customer_name;


SELECT 
    product_name,
    category,
    price,
    ROW_NUMBER() OVER(
        PARTITION BY category
        ORDER BY price DESC
    ) AS row_num
FROM products;

SELECT 
    product_name,
    price,
    CASE
        WHEN price > 50000 THEN 'Premium Product'
        WHEN price BETWEEN 10000 AND 50000 THEN 'Mid Range'
        ELSE 'Budget Product'
    END AS product_category
FROM products;


SELECT 
    payment_date,
    SUM(amount) AS daily_sales
FROM payments
WHERE payment_status='Paid'
GROUP BY payment_date
ORDER BY payment_date;


SELECT 
    c.customer_name,
    SUM(pay.amount) AS total_spent
FROM customers c
JOIN orders o
ON c.customer_id = o.customer_id
JOIN payments pay
ON o.order_id = pay.order_id
WHERE pay.payment_status='Paid'
GROUP BY c.customer_name
ORDER BY total_spent DESC
LIMIT 1;


SELECT 
    product_name,
    stock
FROM products
WHERE stock < 20;


SELECT 
    payment_method,
    COUNT(*) AS total_transactions,
    SUM(amount) AS total_amount
FROM payments
WHERE payment_status='Paid'
GROUP BY payment_method;



    SELECT 
        o.order_id,
        o.order_date,
        p.amount
    FROM orders o
    JOIN payments p
    ON o.order_id = p.order_id
    WHERE o.customer_id = 1;


CREATE TRIGGER reduce_stock
AFTER INSERT ON order_items
FOR EACH ROW
BEGIN
    UPDATE products
    SET stock = stock - NEW.quantity
    WHERE product_id = NEW.product_id;
END;


CREATE INDEX idx_customer
ON orders(customer_id);

CREATE INDEX idx_payment_status
ON payments(payment_status);
