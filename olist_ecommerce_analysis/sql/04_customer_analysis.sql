USE Olist_Marketplace;


/* 1. Customer Overview */

SELECT
    COUNT(DISTINCT c.customer_unique_id) AS total_customers,
    COUNT(DISTINCT o.order_id) AS total_orders
FROM dbo.raw_orders AS o
INNER JOIN dbo.raw_customers AS c
    ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered';

/*
Insight:
- 93,358 unique customers generated 96,478 delivered orders.
- The small difference between customer and order counts reflects the low repeat purchase rate.
*/


/* 2. Customer Repeat Rate */

;WITH CustomerOrderCount AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS order_count
    FROM dbo.raw_orders AS o
    INNER JOIN dbo.raw_customers AS c
        ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT
    CASE
        WHEN order_count = 1 THEN 'One-Time'
        ELSE 'Repeat'
    END AS customer_type,
    COUNT(*) AS total_customers,
    SUM(order_count) AS total_orders,
    COUNT(*) * 100.0 / SUM(COUNT(*)) OVER () AS customer_percentage
FROM CustomerOrderCount
GROUP BY
    CASE
        WHEN order_count = 1 THEN 'One-Time'
        ELSE 'Repeat'
    END
ORDER BY total_customers DESC;

/*
Insight:
- 97% of customers placed only one delivered order.
- Only 3% of customers made repeat purchases, representing 2,801 customers.
- Repeat customers generated 5,921 delivered orders.
- The low repeat rate indicates an opportunity to improve customer retention.
*/


/* 3. Customer Purchase Frequency */

;WITH CustomerOrders AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS total_orders
    FROM dbo.raw_orders AS o
    INNER JOIN dbo.raw_customers AS c
        ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT
    total_orders,
    COUNT(*) AS total_customers
FROM CustomerOrders
GROUP BY total_orders
ORDER BY total_orders;

/*
Insight:
- 90,557 customers placed only one delivered order.
- Only 181 customers placed three orders.
- The highest purchase frequency was 15 orders from a single customer.
- Customer purchase frequency is heavily concentrated around one-time purchases.
*/


/* 4. Customer Recency Analysis */

;WITH CustomerRecency AS (
    SELECT
        c.customer_unique_id,
        MAX(o.order_purchase_timestamp) AS last_purchase_date,
        DATEDIFF(
            DAY,
            MAX(o.order_purchase_timestamp),
            '2018-10-17'
        ) AS recency_days
    FROM dbo.raw_orders AS o
    INNER JOIN dbo.raw_customers AS c
        ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT
    customer_unique_id,
    last_purchase_date,
    recency_days
FROM CustomerRecency
ORDER BY recency_days;


/* 5. Customer Recency Summary */

;WITH CustomerRecency AS (
    SELECT
        c.customer_unique_id,
        DATEDIFF(
            DAY,
            MAX(o.order_purchase_timestamp),
            '2018-10-17'
        ) AS recency_days
    FROM dbo.raw_orders AS o
    INNER JOIN dbo.raw_customers AS c
        ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT
    COUNT(*) AS total_customers,
    MIN(recency_days) AS min_recency_days,
    MAX(recency_days) AS max_recency_days,
    AVG(CAST(recency_days AS DECIMAL(10,2))) AS avg_recency_days
FROM CustomerRecency;

/*
Insight:
- Average customer recency was 286.48 days as of October 17, 2018.
- The most recent purchase was 49 days before the reference date.
- The longest recency period was 762 days.
*/


/* 6. Customer Monetary Analysis */

;WITH CustomerMonetary AS (
    SELECT
        c.customer_unique_id,
        SUM(oi.price) AS monetary
    FROM dbo.raw_orders AS o
    INNER JOIN dbo.raw_customers AS c
        ON o.customer_id = c.customer_id
    INNER JOIN dbo.raw_order_items AS oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT
    customer_unique_id,
    monetary
FROM CustomerMonetary
ORDER BY monetary DESC;


/* 7. Customer Monetary Summary */

;WITH CustomerMonetary AS (
    SELECT
        c.customer_unique_id,
        SUM(oi.price) AS monetary
    FROM dbo.raw_orders AS o
    INNER JOIN dbo.raw_customers AS c
        ON o.customer_id = c.customer_id
    INNER JOIN dbo.raw_order_items AS oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT
    COUNT(*) AS total_customers,
    MIN(monetary) AS min_monetary,
    MAX(monetary) AS max_monetary,
    AVG(monetary) AS avg_monetary
FROM CustomerMonetary;

/*
Insight:
- Average customer monetary value was R$141.62.
- The highest customer monetary value reached R$13,440.00.
- Customer spending varied considerably across the dataset.
- Monetary value represents product prices and excludes freight.
*/


/* 8. Customer RFM Segmentation */

;WITH CustomerOrders AS (
    SELECT
        c.customer_unique_id,
        o.order_id,
        o.order_purchase_timestamp,
        oi.price
    FROM dbo.raw_customers AS c
    INNER JOIN dbo.raw_orders AS o
        ON c.customer_id = o.customer_id
    INNER JOIN dbo.raw_order_items AS oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
),
RFMBase AS (
    SELECT
        customer_unique_id,
        MAX(order_purchase_timestamp) AS last_order_date,
        COUNT(DISTINCT order_id) AS frequency,
        SUM(price) AS monetary
    FROM CustomerOrders
    GROUP BY customer_unique_id
)
SELECT
    customer_unique_id,
    frequency,
    monetary,
    DATEDIFF(
        DAY,
        last_order_date,
        '2018-10-17'
    ) AS recency_days,
    NTILE(4) OVER (
        ORDER BY DATEDIFF(
            DAY,
            last_order_date,
            '2018-10-17'
        ) DESC
    ) AS recency_score,
    NTILE(4) OVER (
        ORDER BY frequency ASC
    ) AS frequency_score,
    NTILE(4) OVER (
        ORDER BY monetary ASC
    ) AS monetary_score
FROM RFMBase
ORDER BY monetary DESC;


/* 9. RFM Score Distribution */

;WITH CustomerOrders AS (
    SELECT
        c.customer_unique_id,
        o.order_id,
        o.order_purchase_timestamp,
        oi.price
    FROM dbo.raw_customers AS c
    INNER JOIN dbo.raw_orders AS o
        ON c.customer_id = o.customer_id
    INNER JOIN dbo.raw_order_items AS oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
),
RFMBase AS (
    SELECT
        customer_unique_id,
        MAX(order_purchase_timestamp) AS last_order_date,
        COUNT(DISTINCT order_id) AS frequency,
        SUM(price) AS monetary
    FROM CustomerOrders
    GROUP BY customer_unique_id
),
RFMScores AS (
    SELECT
        customer_unique_id,
        NTILE(4) OVER (
            ORDER BY DATEDIFF(
                DAY,
                last_order_date,
                '2018-10-17'
            ) DESC
        ) AS recency_score,
        NTILE(4) OVER (
            ORDER BY frequency ASC
        ) AS frequency_score,
        NTILE(4) OVER (
            ORDER BY monetary ASC
        ) AS monetary_score
    FROM RFMBase
)
SELECT
    'Recency' AS rfm_metric,
    recency_score AS score,
    COUNT(*) AS total_customers
FROM RFMScores
GROUP BY recency_score

UNION ALL

SELECT
    'Frequency',
    frequency_score,
    COUNT(*)
FROM RFMScores
GROUP BY frequency_score

UNION ALL

SELECT
    'Monetary',
    monetary_score,
    COUNT(*)
FROM RFMScores
GROUP BY monetary_score

ORDER BY rfm_metric, score;

/*
Insight:
- Customers were distributed almost equally across the four RFM score groups.
- Each score group contained approximately 23,340 customers.
- The balanced distribution reflects the NTILE(4) segmentation method.
*/


/* 10. RFM Matrix */

SELECT
    recency_score,
    frequency_score,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN monetary_score = 1 THEN 1 ELSE 0 END) AS M1,
    SUM(CASE WHEN monetary_score = 2 THEN 1 ELSE 0 END) AS M2,
    SUM(CASE WHEN monetary_score = 3 THEN 1 ELSE 0 END) AS M3,
    SUM(CASE WHEN monetary_score = 4 THEN 1 ELSE 0 END) AS M4
FROM dbo.vw_customer_rfm
GROUP BY
    recency_score,
    frequency_score
ORDER BY
    recency_score DESC,
    frequency_score DESC;


/* 11. Customer & Revenue by State */

SELECT
    c.customer_state,
    COUNT(DISTINCT c.customer_unique_id) AS total_customers,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(oi.price) AS total_sales
FROM dbo.raw_customers AS c
INNER JOIN dbo.raw_orders AS o
    ON c.customer_id = o.customer_id
INNER JOIN dbo.raw_order_items AS oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY total_sales DESC;

/*
Insight:
- São Paulo generated the highest sales at R$5.07 million.
- Rio de Janeiro and Minas Gerais ranked second and third.
- The top three states contributed approximately 63.4% of total sales.
- Customer and revenue distribution is concentrated in a few major states.
*/


/* 12. Customers Associated with Multiple States */

SELECT
    c.customer_unique_id,
    COUNT(DISTINCT c.customer_state) AS total_states
FROM dbo.raw_customers AS c
INNER JOIN dbo.raw_orders AS o
    ON c.customer_id = o.customer_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_unique_id
HAVING COUNT(DISTINCT c.customer_state) > 1
ORDER BY total_states DESC;


/* 13. Customer Behavior by Payment Type */

SELECT
    p.payment_type,
    COUNT(DISTINCT c.customer_unique_id) AS total_customers,
    COUNT(DISTINCT o.order_id) AS total_orders,
    AVG(CAST(p.payment_installments AS DECIMAL(10,2))) AS avg_installments,
    AVG(p.payment_value) AS avg_payment,
    SUM(p.payment_value) AS total_payment_value
FROM dbo.raw_customers AS c
INNER JOIN dbo.raw_orders AS o
    ON c.customer_id = o.customer_id
INNER JOIN dbo.raw_order_payments AS p
    ON o.order_id = p.order_id
WHERE o.order_status = 'delivered'
GROUP BY p.payment_type
ORDER BY total_payment_value DESC;

/*
Insight:
- Credit cards dominated delivered orders with 74,304 orders.
- Credit card transactions averaged 3.50 installments.
- Credit cards generated the highest payment value at R$12.10 million.
- Vouchers recorded the lowest average payment at R$62.45.
*/