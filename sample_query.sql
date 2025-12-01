-- Sample SQL Query: E-commerce Database Example
-- This demonstrates common SQL operations including JOINs, aggregations, and filtering

-- Create sample tables (schema definition)
CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    email VARCHAR(100),
    registration_date DATE
);

CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_id INT,
    order_date DATE,
    total_amount DECIMAL(10, 2),
    status VARCHAR(20),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    category VARCHAR(50),
    price DECIMAL(10, 2),
    stock_quantity INT
);

CREATE TABLE order_items (
    order_item_id INT PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT,
    unit_price DECIMAL(10, 2),
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- Insert sample data
INSERT INTO customers (customer_id, first_name, last_name, email, registration_date) VALUES
(1, 'John', 'Doe', 'john.doe@email.com', '2024-01-15'),
(2, 'Jane', 'Smith', 'jane.smith@email.com', '2024-02-20'),
(3, 'Bob', 'Johnson', 'bob.johnson@email.com', '2024-03-10');

INSERT INTO products (product_id, product_name, category, price, stock_quantity) VALUES
(1, 'Laptop', 'Electronics', 999.99, 50),
(2, 'Mouse', 'Electronics', 29.99, 200),
(3, 'Desk Chair', 'Furniture', 199.99, 75);

INSERT INTO orders (order_id, customer_id, order_date, total_amount, status) VALUES
(101, 1, '2024-06-01', 1029.98, 'completed'),
(102, 2, '2024-06-05', 199.99, 'completed'),
(103, 1, '2024-06-10', 29.99, 'shipped');

INSERT INTO order_items (order_item_id, order_id, product_id, quantity, unit_price) VALUES
(1, 101, 1, 1, 999.99),
(2, 101, 2, 1, 29.99),
(3, 102, 3, 1, 199.99),
(4, 103, 2, 1, 29.99);

-- SAMPLE QUERY 1: Basic SELECT with WHERE clause
-- Get all customers who registered after February 1st, 2024
SELECT 
    customer_id,
    first_name,
    last_name,
    email,
    registration_date
FROM customers
WHERE registration_date > '2024-02-01'
ORDER BY registration_date DESC;

-- SAMPLE QUERY 2: JOIN with aggregate functions
-- Get customer order summary with total spent
SELECT 
    c.customer_id,
    c.first_name,
    c.last_name,
    COUNT(o.order_id) AS total_orders,
    SUM(o.total_amount) AS total_spent,
    AVG(o.total_amount) AS average_order_value
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
HAVING total_spent > 0
ORDER BY total_spent DESC;

-- SAMPLE QUERY 3: Multiple JOINs with detailed order information
-- Get detailed order information with customer and product details
SELECT 
    o.order_id,
    o.order_date,
    c.first_name || ' ' || c.last_name AS customer_name,
    c.email,
    p.product_name,
    p.category,
    oi.quantity,
    oi.unit_price,
    (oi.quantity * oi.unit_price) AS line_total,
    o.status
FROM orders o
INNER JOIN customers c ON o.customer_id = c.customer_id
INNER JOIN order_items oi ON o.order_id = oi.order_id
INNER JOIN products p ON oi.product_id = p.product_id
WHERE o.order_date >= '2024-06-01'
ORDER BY o.order_date DESC, o.order_id, p.product_name;

-- SAMPLE QUERY 4: Subquery example
-- Find customers who have spent more than the average
SELECT 
    c.customer_id,
    c.first_name,
    c.last_name,
    SUM(o.total_amount) AS total_spent
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
HAVING SUM(o.total_amount) > (
    SELECT AVG(customer_total)
    FROM (
        SELECT SUM(total_amount) AS customer_total
        FROM orders
        GROUP BY customer_id
    ) AS customer_totals
);

-- SAMPLE QUERY 5: Product sales analysis
-- Get best-selling products with revenue
SELECT 
    p.product_id,
    p.product_name,
    p.category,
    COUNT(oi.order_item_id) AS times_ordered,
    SUM(oi.quantity) AS total_quantity_sold,
    SUM(oi.quantity * oi.unit_price) AS total_revenue
FROM products p
LEFT JOIN order_items oi ON p.product_id = oi.product_id
GROUP BY p.product_id, p.product_name, p.category
ORDER BY total_revenue DESC NULLS LAST;

-- SAMPLE QUERY 6: Date-based analysis with CASE statement
-- Monthly sales report with status breakdown
SELECT 
    DATE_TRUNC('month', order_date) AS order_month,
    COUNT(*) AS total_orders,
    SUM(total_amount) AS total_revenue,
    SUM(CASE WHEN status = 'completed' THEN 1 ELSE 0 END) AS completed_orders,
    SUM(CASE WHEN status = 'shipped' THEN 1 ELSE 0 END) AS shipped_orders,
    ROUND(AVG(total_amount), 2) AS avg_order_value
FROM orders
GROUP BY DATE_TRUNC('month', order_date)
ORDER BY order_month DESC;
