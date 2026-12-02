USE Olist_Marketplace;


/* 1. Delivery Data Quality Overview */

WITH DeliveryStatus AS (
    SELECT
        CASE
            WHEN order_delivered_customer_date IS NULL
                OR order_estimated_delivery_date IS NULL
                THEN 'Missing Date'
            WHEN order_delivered_customer_date <= order_estimated_delivery_date
                THEN 'On Time'
            WHEN DATEDIFF(
                DAY,
                order_estimated_delivery_date,
                order_delivered_customer_date
            ) BETWEEN 1 AND 5
                THEN 'Slightly Late'
            ELSE 'Very Late'
        END AS delivery_status
    FROM dbo.raw_orders
    WHERE order_status = 'delivered'
)
SELECT
    delivery_status,
    COUNT(*) AS total_orders,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER ()
        AS DECIMAL(5,2)
    ) AS percentage
FROM DeliveryStatus
GROUP BY delivery_status
ORDER BY
    CASE delivery_status
        WHEN 'On Time' THEN 1
        WHEN 'Slightly Late' THEN 2
        WHEN 'Very Late' THEN 3
        WHEN 'Missing Date' THEN 4
    END;

-- Out of 96,478 delivered orders, 88,644 (91.88%) were delivered on time.
-- A total of 2,770 orders (2.87%) were slightly late,
-- while 5,056 orders (5.24%) were very late.
-- Only 8 orders (0.01%) had missing delivery dates.
-- Overall, 7,826 orders were delivered late,
-- representing approximately 8.11% of delivered orders.


/* 2. Delivery Timestamp Validation */

SELECT
    COUNT(*) AS total_delivered_orders,
    SUM(CASE
        WHEN order_approved_at < order_purchase_timestamp
        THEN 1 ELSE 0
    END) AS invalid_purchase_to_approval,
    SUM(CASE
        WHEN order_delivered_carrier_date < order_approved_at
        THEN 1 ELSE 0
    END) AS invalid_approval_to_carrier,
    SUM(CASE
        WHEN order_delivered_customer_date < order_delivered_carrier_date
        THEN 1 ELSE 0
    END) AS invalid_carrier_to_customer,
    SUM(CASE
        WHEN order_purchase_timestamp IS NOT NULL
            AND order_approved_at IS NOT NULL
            AND order_delivered_carrier_date IS NOT NULL
            AND order_delivered_customer_date IS NOT NULL
            AND order_approved_at >= order_purchase_timestamp
            AND order_delivered_carrier_date >= order_approved_at
            AND order_delivered_customer_date >= order_delivered_carrier_date
        THEN 1 ELSE 0
    END) AS valid_four_stage_orders
FROM dbo.raw_orders
WHERE order_status = 'delivered';

-- Out of 96,478 delivered orders, 95,082 had valid timestamps
-- across all four delivery stages.
-- A total of 1,350 orders had invalid approval-to-carrier timestamps,
-- while 23 orders had invalid carrier-to-customer timestamps.
-- No invalid purchase-to-approval timestamps were identified.
-- These inconsistencies should be excluded from analyses
-- that depend on the affected delivery stages.


/* 3. Delivery Time Overview */

SELECT
    COUNT(*) AS total_valid_delivered_orders,
    CAST(AVG(CAST(
        DATEDIFF(
            DAY,
            order_purchase_timestamp,
            order_delivered_customer_date
        ) AS FLOAT
    )) AS DECIMAL(10,2)) AS avg_delivery_days,
    MIN(DATEDIFF(
        DAY,
        order_purchase_timestamp,
        order_delivered_customer_date
    )) AS min_delivery_days,
    MAX(DATEDIFF(
        DAY,
        order_purchase_timestamp,
        order_delivered_customer_date
    )) AS max_delivery_days
FROM dbo.raw_orders
WHERE order_status = 'delivered'
    AND order_purchase_timestamp IS NOT NULL
    AND order_delivered_customer_date IS NOT NULL
    AND order_delivered_customer_date >= order_purchase_timestamp;

-- The analysis covered 96,470 delivered orders with valid
-- purchase and customer delivery timestamps.
-- Average delivery time was 12.50 days,
-- with a minimum of 0 days and a maximum of 210 days.
-- The large difference between minimum and maximum delivery time
-- suggests substantial variation in delivery duration.


/* 4. On-Time vs Late Delivery Performance */

WITH DeliveryPerformance AS (
    SELECT
        CASE
            WHEN order_delivered_customer_date <= order_estimated_delivery_date
                THEN 'On Time'
            ELSE 'Late'
        END AS delivery_status
    FROM dbo.raw_orders
    WHERE order_status = 'delivered'
        AND order_delivered_customer_date IS NOT NULL
        AND order_estimated_delivery_date IS NOT NULL
)
SELECT
    delivery_status,
    COUNT(*) AS total_orders,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER ()
        AS DECIMAL(5,2)
    ) AS percentage
FROM DeliveryPerformance
GROUP BY delivery_status
ORDER BY
    CASE delivery_status
        WHEN 'On Time' THEN 1
        WHEN 'Late' THEN 2
    END;

-- A total of 88,644 orders (91.89%) were delivered on time,
-- while 7,826 orders (8.11%) were delivered late.
-- This analysis excludes 8 delivered orders with missing
-- delivery or estimated dates.


/* 5. Review Score Distribution */

SELECT
    r.review_score,
    COUNT(*) AS total_reviews,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER ()
        AS DECIMAL(10,2)
    ) AS review_percentage
FROM dbo.raw_order_reviews AS r
WHERE r.review_score IS NOT NULL
GROUP BY r.review_score
ORDER BY r.review_score DESC;

-- Review score distribution shows that 57,328 reviews (57.78%)
-- received a score of 5, making it the most common rating.
-- Ratings of 4 and 5 accounted for 77.07% of all reviews.
-- However, 11.51% of reviews received a score of 1,
-- indicating a notable share of negative customer experiences.


/* 6. Monthly Review Score Trend */

SELECT
    YEAR(r.review_creation_date) AS review_year,
    MONTH(r.review_creation_date) AS review_month,
    COUNT(*) AS total_reviews,
    CAST(AVG(r.review_score * 1.0) AS DECIMAL(10,2))
        AS avg_review_score
FROM dbo.raw_order_reviews AS r
WHERE r.review_score IS NOT NULL
    AND r.review_creation_date IS NOT NULL
GROUP BY
    YEAR(r.review_creation_date),
    MONTH(r.review_creation_date)
ORDER BY
    review_year,
    review_month;

-- Average review scores fluctuated throughout the observed period.
-- In 2017, the average score declined to 3.93 in December,
-- following higher scores in the preceding months.
-- In 2018, the average score reached its lowest point in March at 3.73,
-- before improving to 4.29 in July.
-- August 2018 recorded the highest review volume at 8,987 reviews,
-- with an average score of 4.21.
-- Monthly averages should be interpreted alongside review volume,
-- especially for months with relatively few reviews.


/* 7. Delivery Delay vs. Review Score */

WITH DeliveryReview AS (
    SELECT
        r.review_id,
        r.review_score,
        CASE
            WHEN o.order_delivered_customer_date <= o.order_estimated_delivery_date
                THEN 'On Time'
            WHEN DATEDIFF(
                DAY,
                o.order_estimated_delivery_date,
                o.order_delivered_customer_date
            ) BETWEEN 1 AND 5
                THEN 'Slightly Late'
            ELSE 'Very Late'
        END AS delivery_status
    FROM dbo.raw_orders AS o
    INNER JOIN dbo.raw_order_reviews AS r
        ON o.order_id = r.order_id
    WHERE o.order_status = 'delivered'
        AND o.order_delivered_customer_date IS NOT NULL
        AND o.order_estimated_delivery_date IS NOT NULL
        AND r.review_score IS NOT NULL
)
SELECT
    delivery_status,
    COUNT(DISTINCT review_id) AS total_reviews,
    CAST(AVG(CAST(review_score AS FLOAT)) AS DECIMAL(10,2))
        AS avg_review_score
FROM DeliveryReview
GROUP BY delivery_status
ORDER BY
    CASE delivery_status
        WHEN 'On Time' THEN 1
        WHEN 'Slightly Late' THEN 2
        WHEN 'Very Late' THEN 3
    END;

-- On-time orders received the highest average review score of 4.29.
-- Slightly late orders received an average score of 2.99,
-- while very late orders received the lowest score of 2.34.
-- The review score decreased as delivery delays became more severe,
-- indicating a negative association between delivery delays
-- and customer satisfaction.
-- The analysis is based on orders with available review scores.


/* 8. Average Delivery Time by Customer State */

WITH StateDelivery AS (
    SELECT
        c.customer_state,
        DATEDIFF(
            DAY,
            o.order_purchase_timestamp,
            o.order_delivered_customer_date
        ) AS delivery_days
    FROM dbo.raw_orders AS o
    INNER JOIN dbo.raw_customers AS c
        ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
        AND o.order_purchase_timestamp IS NOT NULL
        AND o.order_delivered_customer_date IS NOT NULL
        AND o.order_delivered_customer_date >= o.order_purchase_timestamp
)
SELECT
    customer_state,
    COUNT(*) AS total_orders,
    CAST(AVG(CAST(delivery_days AS FLOAT)) AS DECIMAL(10,2))
        AS avg_delivery_days
FROM StateDelivery
GROUP BY customer_state
ORDER BY avg_delivery_days DESC;

-- Delivery time varied considerably across customer states.
-- The national average was 12.50 days.
-- Roraima (RR) had the longest average delivery time at 29.34 days,
-- followed by Amapá (AP) at 27.18 days and Amazonas (AM) at 26.36 days.
-- São Paulo (SP) had the shortest average delivery time at 8.70 days.
-- These differences highlight geographic variation
-- in delivery performance across Brazil.


/* 9. Delivery Performance Trend */

SELECT
    YEAR(order_purchase_timestamp) AS purchase_year,
    MONTH(order_purchase_timestamp) AS purchase_month,
    COUNT(*) AS total_orders,
    CAST(AVG(CAST(
        DATEDIFF(
            DAY,
            order_purchase_timestamp,
            order_delivered_customer_date
        ) AS FLOAT
    )) AS DECIMAL(10,2)) AS avg_delivery_days
FROM dbo.raw_orders
WHERE order_status = 'delivered'
    AND order_purchase_timestamp IS NOT NULL
    AND order_delivered_customer_date IS NOT NULL
    AND order_delivered_customer_date >= order_purchase_timestamp
GROUP BY
    YEAR(order_purchase_timestamp),
    MONTH(order_purchase_timestamp)
ORDER BY
    purchase_year,
    purchase_month;

-- Average delivery time fluctuated throughout the observed period.
-- In 2017, delivery time reached 15.31 days in December.
-- In 2018, the average peaked at 16.87 days in February
-- before declining to 7.66 days in August.
-- The improvement from February to August 2018 suggests
-- shorter delivery times in the later observed months.
-- However, the 2016 and 2018 periods are incomplete,
-- so yearly comparisons should be interpreted carefully.


/* 10. Seller-Customer Distance vs. Delay */

WITH Geolocation AS (
    SELECT
        geolocation_zip_code_prefix,
        AVG(geolocation_lat) AS avg_latitude,
        AVG(geolocation_lng) AS avg_longitude
    FROM dbo.raw_geolocation
    GROUP BY geolocation_zip_code_prefix
),
SellerOrder AS (
    SELECT DISTINCT
        o.order_id,
        oi.seller_id,
        c.customer_zip_code_prefix,
        s.seller_zip_code_prefix,
        DATEDIFF(
            DAY,
            o.order_estimated_delivery_date,
            o.order_delivered_customer_date
        ) AS delay_days
    FROM dbo.raw_orders AS o
    INNER JOIN dbo.raw_order_items AS oi
        ON o.order_id = oi.order_id
    INNER JOIN dbo.raw_customers AS c
        ON o.customer_id = c.customer_id
    INNER JOIN dbo.raw_sellers AS s
        ON oi.seller_id = s.seller_id
    WHERE o.order_status = 'delivered'
        AND o.order_estimated_delivery_date IS NOT NULL
        AND o.order_delivered_customer_date IS NOT NULL
),
DistanceAnalysis AS (
    SELECT
        so.order_id,
        so.seller_id,
        so.delay_days,
        ABS(sg.avg_latitude - cg.avg_latitude)
            + ABS(sg.avg_longitude - cg.avg_longitude) AS coordinate_difference
    FROM SellerOrder AS so
    INNER JOIN Geolocation AS sg
        ON so.seller_zip_code_prefix = sg.geolocation_zip_code_prefix
    INNER JOIN Geolocation AS cg
        ON so.customer_zip_code_prefix = cg.geolocation_zip_code_prefix
),
DistanceCategory AS (
    SELECT
        CASE
            WHEN coordinate_difference < 5 THEN 'Near'
            WHEN coordinate_difference < 15 THEN 'Medium'
            ELSE 'Far'
        END AS distance_category,
        delay_days
    FROM DistanceAnalysis
)
SELECT
    distance_category,
    COUNT(*) AS total_seller_order_pairs,
    CAST(AVG(CASE
        WHEN delay_days > 0 THEN CAST(delay_days AS FLOAT)
    END) AS DECIMAL(10,2)) AS avg_late_delay_days
FROM DistanceCategory
GROUP BY distance_category
ORDER BY
    CASE distance_category
        WHEN 'Near' THEN 1
        WHEN 'Medium' THEN 2
        WHEN 'Far' THEN 3
    END;

-- Average delay among late seller-order pairs increased
-- with the distance category.
-- Near orders had an average delay of 9.47 days,
-- Medium orders 10.87 days,
-- and Far orders 12.26 days.
-- Far orders experienced approximately 2.79 more days
-- of average delay than Near orders.
-- This suggests an association between greater seller-customer
-- geographic separation and longer delivery delays.
-- Note: Distance categories use a simplified coordinate difference,
-- not actual distances in kilometers.


/* 11. Average Review Score by Category */

WITH CategoryReviews AS (
    SELECT DISTINCT
        r.review_id,
        r.review_score,
        COALESCE(
            ct.product_category_name_english,
            p.product_category_name,
            'Unknown'
        ) AS product_category
    FROM dbo.raw_order_reviews AS r
    INNER JOIN dbo.raw_order_items AS oi
        ON r.order_id = oi.order_id
    INNER JOIN dbo.raw_products AS p
        ON oi.product_id = p.product_id
    LEFT JOIN dbo.raw_category_translation AS ct
        ON p.product_category_name = ct.product_category_name
    WHERE r.review_score IS NOT NULL
)
SELECT TOP 15
    product_category,
    COUNT(DISTINCT review_id) AS total_reviews,
    CAST(AVG(CAST(review_score AS FLOAT)) AS DECIMAL(10,2))
        AS avg_review_score
FROM CategoryReviews
GROUP BY product_category
HAVING COUNT(DISTINCT review_id) >= 30
ORDER BY avg_review_score ASC;

-- Office Furniture received the lowest average review score
-- at 3.62 from 1,265 reviews.
-- Fashion Male Clothing followed at 3.70,
-- while Fashion Female Clothing received 3.73.
-- Among categories with larger review volumes,
-- Bed Bath Table received an average score of 3.97
-- from 9,324 reviews.
-- These lower-rated categories may require further investigation
-- into product quality, seller performance, and customer expectations.