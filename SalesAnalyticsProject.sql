
/*
===============================================================================
Project: Sales Analytics & Query Optimization
Database: SQL Server (T-SQL)
Description: This script contains the full implementation of the project requirements,
             including Views, Nested Queries, and Optimized Reports.
===============================================================================
*/



-------DDL------------------- 
--1: CREATE DATABASE
CREATE DATABASE SalesAnalytics;
GO

USE SalesAnalytics;
GO


-- 2: CREATE TABLES (DDL)
CREATE TABLE customers (
    customer_id INT           IDENTITY(1,1) PRIMARY KEY,
    name        NVARCHAR(100) NOT NULL,
    email       NVARCHAR(150) NOT NULL UNIQUE,
    created_at  DATE          NOT NULL DEFAULT CAST(GETDATE() AS DATE),
    region      NVARCHAR(50)  NOT NULL
);

CREATE TABLE products (
    product_id INT            IDENTITY(1,1) PRIMARY KEY,
    name       NVARCHAR(100)  NOT NULL,
    category   NVARCHAR(50)   NOT NULL,
    price      DECIMAL(10,2)  NOT NULL
);

CREATE TABLE orders (
    order_id    INT           IDENTITY(1,1) PRIMARY KEY,
    customer_id INT           NOT NULL REFERENCES customers(customer_id),
    order_date  DATE          NOT NULL,
    status      NVARCHAR(20)  NOT NULL   -- 'shipped','delivered','cancelled'
);

CREATE TABLE order_items (
    order_item_id INT           IDENTITY(1,1) PRIMARY KEY,
    order_id      INT           NOT NULL REFERENCES orders(order_id),
    product_id    INT           NOT NULL REFERENCES products(product_id),
    quantity      INT           NOT NULL DEFAULT 1,
    unit_price    DECIMAL(10,2) NOT NULL,
    discount_rate DECIMAL(4,3)  NOT NULL DEFAULT 0.0  -- e.g. 0.10 = 10%
);
GO
 
--   3: INDEXES
CREATE INDEX idx_orders_customer   ON orders(customer_id);
CREATE INDEX idx_orders_date       ON orders(order_date);
CREATE INDEX idx_orders_status     ON orders(status);
CREATE INDEX idx_order_items_order ON order_items(order_id);
CREATE INDEX idx_order_items_prod  ON order_items(product_id);
GO
 
--   4: SEED DATA
--   10 customers, 12 products, 32 orders across 14 months
--   Seasonal spikes in Nov/Dec, discounts, one cancelled order
--   Revenue = quantity * unit_price * (1 - discount_rate)
--   Completed = status IN ('shipped','delivered')
 

INSERT INTO customers (name, email, created_at, region) VALUES
  ('Alice Martin',  'alice@example.com',  '2023-01-10', 'North'),
  ('Bob Hassan',    'bob@example.com',    '2023-02-15', 'South'),
  ('Carol Nour',    'carol@example.com',  '2023-03-20', 'East'),
  ('David Kim',     'david@example.com',  '2023-04-05', 'West'),
  ('Eva Petrov',    'eva@example.com',    '2023-05-18', 'North'),
  ('Frank Diaz',    'frank@example.com',  '2023-06-22', 'South'),
  ('Grace Liu',     'grace@example.com',  '2023-07-30', 'East'),
  ('Hana Yilmaz',   'hana@example.com',   '2023-08-14', 'West'),
  ('Ivan Osei',     'ivan@example.com',   '2023-09-09', 'North'),
  ('Julia Brown',   'julia@example.com',  '2023-10-01', 'South');

INSERT INTO products (name, category, price) VALUES
  ('Laptop Pro 15',      'Electronics',  1200.00),
  ('Wireless Mouse',     'Electronics',    25.00),
  ('USB-C Hub',          'Electronics',    45.00),
  ('Office Chair',       'Furniture',     320.00),
  ('Standing Desk',      'Furniture',     550.00),
  ('Notebook A5',        'Stationery',      5.00),
  ('Ballpoint Pens x10', 'Stationery',      8.00),
  ('Python Book',        'Books',          40.00),
  ('SQL Mastery',        'Books',          35.00),
  ('Headphones BT',      'Electronics',   150.00),
  ('Monitor 27"',        'Electronics',   400.00),
  ('Ergonomic Keyboard', 'Electronics',    90.00);

INSERT INTO orders (customer_id, order_date, status) VALUES
  (1,  '2024-01-05', 'delivered'),   -- 1
  (2,  '2024-01-18', 'shipped'),     -- 2
  (3,  '2024-02-02', 'delivered'),   -- 3
  (4,  '2024-02-20', 'delivered'),   -- 4
  (5,  '2024-03-08', 'shipped'),     -- 5
  (6,  '2024-03-25', 'cancelled'),   -- 6  cancelled order
  (7,  '2024-04-10', 'delivered'),   -- 7
  (8,  '2024-04-28', 'delivered'),   -- 8
  (1,  '2024-05-03', 'shipped'),     -- 9
  (9,  '2024-05-19', 'delivered'),   -- 10
  (2,  '2024-06-07', 'delivered'),   -- 11
  (10, '2024-06-22', 'shipped'),     -- 12
  (3,  '2024-07-14', 'delivered'),   -- 13
  (4,  '2024-07-29', 'shipped'),     -- 14
  (5,  '2024-08-05', 'delivered'),   -- 15
  (6,  '2024-08-20', 'delivered'),   -- 16
  (7,  '2024-09-11', 'shipped'),     -- 17
  (8,  '2024-09-30', 'delivered'),   -- 18
  (9,  '2024-10-06', 'delivered'),   -- 19
  (10, '2024-10-21', 'shipped'),     -- 20
  (1,  '2024-11-01', 'delivered'),   -- 21  (November spike)
  (2,  '2024-11-05', 'delivered'),   -- 22
  (3,  '2024-11-10', 'shipped'),     -- 23
  (4,  '2024-11-15', 'delivered'),   -- 24
  (5,  '2024-11-22', 'delivered'),   -- 25
  (6,  '2024-12-01', 'delivered'),   -- 26  (December spike)
  (7,  '2024-12-05', 'shipped'),     -- 27
  (8,  '2024-12-10', 'delivered'),   -- 28
  (9,  '2024-12-18', 'delivered'),   -- 29
  (10, '2024-12-26', 'shipped'),     -- 30
  (1,  '2025-01-08', 'delivered'),   -- 31  (14th month)
  (2,  '2025-01-20', 'shipped');     -- 32

INSERT INTO order_items (order_id, product_id, quantity, unit_price, discount_rate) VALUES
  (1,  1, 1, 1200.00, 0.000),
  (1,  2, 1,   25.00, 0.000),
  (2,  3, 2,   45.00, 0.050),
  (3,  4, 1,  320.00, 0.100),
  (4,  5, 1,  550.00, 0.000),
  (5,  6, 5,    5.00, 0.000),
  (5,  7, 2,    8.00, 0.000),
  (6,  8, 1,   40.00, 0.000),
  (7,  9, 1,   35.00, 0.000),
  (7, 10, 1,  150.00, 0.000),
  (8, 11, 1,  400.00, 0.050),
  (9, 12, 1,   90.00, 0.000),
  (10, 1, 1, 1200.00, 0.150),
  (11, 2, 3,   25.00, 0.000),
  (11, 3, 1,   45.00, 0.000),
  (12, 4, 1,  320.00, 0.000),
  (13, 5, 1,  550.00, 0.100),
  (14, 6,10,    5.00, 0.000),
  (14, 7, 5,    8.00, 0.000),
  (15, 8, 2,   40.00, 0.050),
  (16, 9, 1,   35.00, 0.000),
  (16,10, 1,  150.00, 0.100),
  (17,11, 2,  400.00, 0.000),
  (18,12, 1,   90.00, 0.050),
  (19, 1, 1, 1200.00, 0.200),
  (20, 2, 4,   25.00, 0.000),
  (21, 1, 1, 1200.00, 0.100),
  (21,11, 1,  400.00, 0.100),
  (22, 5, 1,  550.00, 0.000),
  (22,12, 2,   90.00, 0.050),
  (23,10, 2,  150.00, 0.000),
  (23, 4, 1,  320.00, 0.050),
  (24, 9, 2,   35.00, 0.000),
  (24, 8, 3,   40.00, 0.050),
  (25, 1, 1, 1200.00, 0.000),
  (25, 3, 3,   45.00, 0.000),
  (26, 1, 2, 1200.00, 0.150),
  (26,10, 1,  150.00, 0.000),
  (27, 5, 1,  550.00, 0.050),
  (27,11, 1,  400.00, 0.100),
  (28, 4, 2,  320.00, 0.000),
  (28,12, 1,   90.00, 0.000),
  (29, 1, 1, 1200.00, 0.100),
  (29, 2, 5,   25.00, 0.000),
  (30, 9, 3,   35.00, 0.000),
  (30, 8, 4,   40.00, 0.050),
  (31, 1, 1, 1200.00, 0.050),
  (32, 3, 2,   45.00, 0.000);
GO



-- 1. CREATE VIEWS (Reusable Logic)
-------------------------------------------------------------------------------

-- A: Monthly Revenue View

CREATE VIEW vw_monthly_revenue AS
SELECT 
    FORMAT(o.order_date, 'yyyy-MM') AS month,
    SUM(oi.quantity * oi.unit_price * (1 - oi.discount_rate)) AS revenue
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.status IN ('shipped', 'delivered')
GROUP BY FORMAT(o.order_date, 'yyyy-MM');
GO

-- B: Active Customers (Last 90 Days)

CREATE VIEW vw_active_customers_90d AS
SELECT DISTINCT c.customer_id, c.name, c.email, c.region
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_date >= DATEADD(day, -90, '2025-01-20'); -- Using the latest date in the dataset
GO

-- C: Top Selling Products View

CREATE VIEW vw_top_selling_products AS
SELECT TOP 10
    p.name AS product_name,
    SUM(oi.quantity) AS total_quantity_sold,
    SUM(oi.quantity * oi.unit_price * (1 - oi.discount_rate)) AS total_revenue
FROM products p
JOIN order_items oi ON p.product_id = oi.product_id
JOIN orders o ON oi.order_id = o.order_id
WHERE o.status IN ('shipped', 'delivered')
GROUP BY p.name
ORDER BY total_revenue DESC;
GO




-- 2. NESTED QUERY FOR HIGH-VALUE CUSTOMERS
-------------------------------------------------------------------------------
-- Find customers who spent more than the average customer spending
SELECT 
    c.name,
    CAST(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_rate)) AS DECIMAL(10,2)) AS total_spent
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.status IN ('shipped', 'delivered')
GROUP BY c.name
HAVING SUM(oi.quantity * oi.unit_price * (1 - oi.discount_rate)) > (
    SELECT AVG(customer_total) FROM (
        SELECT SUM(oi2.quantity * oi2.unit_price * (1 - oi2.discount_rate)) AS customer_total
        FROM orders o2
        JOIN order_items oi2 ON o2.order_id = oi2.order_id
        WHERE o2.status IN ('shipped', 'delivered')
        GROUP BY o2.customer_id
    ) AS avg_subquery
);





-- 3. OPTIMIZED REPORTS
-------------------------------------------------------------------------------

-- Report 1: Monthly Revenue with Growth
-- Columns: month, revenue, prev_month_revenue, mom_growth_pct
WITH MonthlyRev AS (
    SELECT 
        month,
        revenue,
        LAG(revenue) OVER (ORDER BY month) AS prev_month_revenue
    FROM vw_monthly_revenue
)
SELECT 
    month,
    CAST(revenue AS DECIMAL(10,2)) AS revenue,
    CAST(prev_month_revenue AS DECIMAL(10,2)) AS prev_month_revenue,
    CAST(((revenue - prev_month_revenue) / NULLIF(prev_month_revenue, 0)) * 100 AS DECIMAL(10,2)) AS mom_growth_pct
FROM MonthlyRev;


-- Report 2: Category Performance (Last 12 Months)
-- Columns: category, orders, items, revenue, avg_order_value
SELECT 
    p.category,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(oi.quantity) AS total_items,
    CAST(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_rate)) AS DECIMAL(10,2)) AS total_revenue,
    CAST(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_rate)) / NULLIF(COUNT(DISTINCT o.order_id), 0) AS DECIMAL(10,2)) AS avg_order_value
FROM products p
JOIN order_items oi ON p.product_id = oi.product_id
JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_date >= DATEADD(month, -12, '2025-01-20')
  AND o.status IN ('shipped', 'delivered')
GROUP BY p.category;


-- Report 3: Regional Leaderboard
-- Columns: region, customers, revenue, top_product_by_revenue
WITH RegionalStats AS (
    SELECT 
        c.region,
        COUNT(DISTINCT c.customer_id) AS total_customers,
        SUM(oi.quantity * oi.unit_price * (1 - oi.discount_rate)) AS total_revenue
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.status IN ('shipped', 'delivered')
    GROUP BY c.region
),
TopProductPerRegion AS (
    SELECT 
        c.region,
        p.name AS product_name,
        SUM(oi.quantity * oi.unit_price * (1 - oi.discount_rate)) AS product_revenue,
        RANK() OVER (PARTITION BY c.region ORDER BY SUM(oi.quantity * oi.unit_price * (1 - oi.discount_rate)) DESC) AS rnk
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN products p ON oi.product_id = p.product_id
    WHERE o.status IN ('shipped', 'delivered')
    GROUP BY c.region, p.name
)
SELECT 
    rs.region,
    rs.total_customers AS customers,
    CAST(rs.total_revenue AS DECIMAL(10,2)) AS revenue,
    tp.product_name AS top_product_by_revenue
FROM RegionalStats rs
JOIN TopProductPerRegion tp ON rs.region = tp.region
WHERE tp.rnk = 1;



-- 4. PERFORMANCE TIPS (Optional/EXPLAIN ANALYZE)
-------------------------------------------------------------------------------
/*
- Used SET STATISTICS IO ON; to see disk activity.
- Used SET STATISTICS TIME ON; to see CPU time.
- TO Check Execution Plan (Ctrl+L in SSMS) to identify Index Scans vs Index Seeks.
*/

SET STATISTICS IO ON;


-- Example query to analyze
SELECT * FROM vw_monthly_revenue;
SET STATISTICS IO OFF;