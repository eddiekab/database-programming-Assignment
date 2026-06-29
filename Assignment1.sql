CREATE TABLE Customers (
    customer_id INT PRIMARY KEY,
    first_name VARCHAR2(50) NOT NULL,
    email VARCHAR2(100) UNIQUE NOT NULL,
    signup_date DATE NOT NULL
);

CREATE TABLE Orders (
    order_id INT PRIMARY KEY,
    customer_id INT,
    order_date DATE NOT NULL,
    order_status VARCHAR2(20) NOT NULL,
    total_order_amount NUMBER(10,2) NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id)
);

CREATE TABLE Order_Items (
    item_id INT PRIMARY KEY,
    order_id INT,
    product_name VARCHAR2(100) NOT NULL,
    quantity INT NOT NULL,
    unit_price NUMBER(10,2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES Orders(order_id)
);

INSERT INTO Customers VALUES (1, 'Alice', 'alice@email.com', TO_DATE('2026-01-10', 'YYYY-MM-DD'));
INSERT INTO Customers VALUES (2, 'Bob', 'bob@email.com', TO_DATE('2026-02-15', 'YYYY-MM-DD'));
INSERT INTO Customers VALUES (3, 'Charlie', 'charlie@email.com', TO_DATE('2026-03-20', 'YYYY-MM-DD'));

INSERT INTO Orders VALUES (501, 1, TO_DATE('2026-06-01', 'YYYY-MM-DD'), 'Delivered', 1250.00);
INSERT INTO Orders VALUES (502, 1, TO_DATE('2026-06-15', 'YYYY-MM-DD'), 'Shipped', 45.00);
INSERT INTO Orders VALUES (503, 2, TO_DATE('2026-06-16', 'YYYY-MM-DD'), 'Delivered', 800.00);
INSERT INTO Orders VALUES (504, 3, TO_DATE('2026-06-20', 'YYYY-MM-DD'), 'Processing', 120.00);
INSERT INTO Orders VALUES (505, 2, TO_DATE('2026-06-25', 'YYYY-MM-DD'), 'Delivered', 310.00);

INSERT INTO Order_Items VALUES (1001, 501, 'Laptop', 1, 1200.00);
INSERT INTO Order_Items VALUES (1002, 501, 'Wireless Mouse', 2, 25.00);
INSERT INTO Order_Items VALUES (1003, 502, 'Phone Case', 1, 45.00);
INSERT INTO Order_Items VALUES (1004, 503, 'Smartphone', 1, 800.00);
INSERT INTO Order_Items VALUES (1005, 504, 'Keyboard', 1, 70.00);
INSERT INTO Order_Items VALUES (1006, 504, 'HDMI Cable', 2, 25.00);
INSERT INTO Order_Items VALUES (1007, 505, 'Monitor', 1, 260.00);
INSERT INTO Order_Items VALUES (1008, 505, 'USB Hub', 1, 50.00);

COMMIT;


-- 2. PART A: COMMON TABLE EXPRESSIONS (CTEs)


-- CTE 1: Simple CTE filtering premium e-commerce orders
WITH HighValueOrders AS (
    SELECT order_id, total_order_amount 
    FROM Orders 
    WHERE total_order_amount > 500
)
SELECT * FROM HighValueOrders;

-- CTE 2: Multiple CTEs tracking cumulative VIP platform spending
WITH CustomerSpending AS (
    SELECT customer_id, SUM(total_order_amount) AS total_spent
    FROM Orders
    GROUP BY customer_id
),
VipCustomers AS (
    SELECT customer_id, total_spent 
    FROM CustomerSpending 
    WHERE total_spent > 1000
)
SELECT c.first_name, v.total_spent 
FROM VipCustomers v
JOIN Customers c ON v.customer_id = c.customer_id;

-- CTE 3: Recursive CTE modeling a 5-day handling dispatch sequence
WITH DeliveryDays(day_num) AS (
    SELECT 1 FROM DUAL
    UNION ALL
    SELECT day_num + 1 FROM DeliveryDays WHERE day_num < 5
)
SELECT day_num AS processing_day_window FROM DeliveryDays;

-- CTE 4: CTE with Aggregation calculating product density counts per cart
WITH OrderItemCounts AS (
    SELECT order_id, COUNT(item_id) AS items_count, SUM(quantity) AS total_items
    FROM Order_Items
    GROUP BY order_id
)
SELECT o.order_id, o.total_order_amount, oic.total_items
FROM Orders o
JOIN OrderItemCounts oic ON o.order_id = oic.order_id;

-- CTE 5: CTE combined with JOIN operations to pair order rows with customer data
WITH DetailedItems AS (
    SELECT oi.order_id, oi.product_name, oi.unit_price, o.customer_id 
    FROM Order_Items oi
    JOIN Orders o ON oi.order_id = o.order_id
)
SELECT c.first_name, di.product_name, di.unit_price
FROM DetailedItems di
JOIN Customers c ON di.customer_id = c.customer_id;


-- 3. PART B: SQL WINDOW FUNCTIONS
-- =====================================================================

-- Window 1: Ranking Functions
SELECT 
    order_id, 
    total_order_amount,
    ROW_NUMBER() OVER (ORDER BY total_order_amount DESC) AS seq_num,
    RANK() OVER (ORDER BY total_order_amount DESC) AS order_rank,
    DENSE_RANK() OVER (ORDER BY total_order_amount DESC) AS dense_order_rank,
    PERCENT_RANK() OVER (ORDER BY total_order_amount DESC) AS spending_percentile
FROM Orders;

-- Window 2: Aggregate Window Functions
SELECT 
    order_id, 
    customer_id, 
    total_order_amount,
    SUM(total_order_amount) OVER () AS total_platform_revenue,
    AVG(total_order_amount) OVER () AS average_cart_value,
    MIN(total_order_amount) OVER () AS cheapest_order,
    MAX(total_order_amount) OVER () AS priciest_order
FROM Orders;

-- Window 3: Navigation Functions
SELECT 
    order_id, 
    order_date, 
    total_order_amount,
    LAG(total_order_amount, 1, 0) OVER (ORDER BY order_date) AS previous_order_val,
    LEAD(total_order_amount, 1, 0) OVER (ORDER BY order_date) AS following_order_val
FROM Orders;

-- Window 4: Distribution Functions
SELECT 
    item_id, 
    unit_price,
    NTILE(3) OVER (ORDER BY unit_price DESC) AS price_tier,
    CUME_DIST() OVER (ORDER BY unit_price DESC) AS price_cumulative_dist
FROM Order_Items;
