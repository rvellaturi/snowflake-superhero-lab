CREATE OR REPLACE TABLE CUSTOMERS AS
WITH base AS (
    SELECT
        ROW_NUMBER() OVER (ORDER BY SEQ4()) AS customer_id
    FROM TABLE(GENERATOR(ROWCOUNT => 10000))
)
SELECT
    customer_id,
    'Customer_' || LPAD(customer_id::VARCHAR, 5, '0') AS customer_name,
    'customer' || customer_id || '@example.com' AS email,
    CASE MOD(customer_id, 4)
        WHEN 0 THEN 'EAST'
        WHEN 1 THEN 'WEST'
        WHEN 2 THEN 'CENTRAL'
        ELSE 'SOUTH'
    END AS region,
    DATEADD('day', -MOD(customer_id, 1000), CURRENT_DATE()) AS signup_date,
    CURRENT_TIMESTAMP() AS loaded_at
FROM base;


CREATE OR REPLACE TABLE ORDERS AS
WITH base AS (
    SELECT
        ROW_NUMBER() OVER (ORDER BY SEQ4()) AS order_id
    FROM TABLE(GENERATOR(ROWCOUNT => 100000))
)
SELECT
    order_id,
    MOD(order_id - 1, 10000) + 1 AS customer_id,
    DATEADD(
        'minute',
        -MOD(order_id * 37, 525600),
        CURRENT_TIMESTAMP()
    ) AS order_ts,
    CASE MOD(order_id, 4)
        WHEN 0 THEN 'COMPLETED'
        WHEN 1 THEN 'SHIPPED'
        WHEN 2 THEN 'PROCESSING'
        ELSE 'CANCELLED'
    END AS order_status,
    ROUND(
        20
        + MOD(order_id * 17, 980)
        + MOD(order_id, 100) / 100.0,
        2
    ) AS order_total,
    CURRENT_TIMESTAMP() AS loaded_at
FROM base;


CREATE OR REPLACE TABLE ORDER_ITEMS AS
WITH base AS (
    SELECT
        ROW_NUMBER() OVER (ORDER BY SEQ4()) AS order_item_id
    FROM TABLE(GENERATOR(ROWCOUNT => 300000))
)
SELECT
    order_item_id,
    MOD(order_item_id - 1, 100000) + 1 AS order_id,
    MOD(order_item_id * 13, 2000) + 1 AS product_id,
    MOD(order_item_id, 5) + 1 AS quantity,
    ROUND(
        5
        + MOD(order_item_id * 19, 195)
        + MOD(order_item_id, 100) / 100.0,
        2
    ) AS unit_price,
    CURRENT_TIMESTAMP() AS loaded_at
FROM base;


-- VALIDATION QUERIES.

SELECT 'CUSTOMERS' AS table_name, COUNT(*) AS row_count
FROM CUSTOMERS

UNION ALL

SELECT 'ORDERS', COUNT(*)
FROM ORDERS

UNION ALL

SELECT 'ORDER_ITEMS', COUNT(*)
FROM ORDER_ITEMS;


SELECT * FROM CUSTOMERS LIMIT 5;
SELECT * FROM ORDERS LIMIT 5;
SELECT * FROM ORDER_ITEMS LIMIT 5;