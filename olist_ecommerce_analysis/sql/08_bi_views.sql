USE Olist_Marketplace;


/* 1. Check Available Source Tables */

SELECT
    TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
    AND TABLE_NAME IN (
        'raw_orders',
        'raw_order_items',
        'raw_customers',
        'raw_products',
        'raw_sellers',
        'raw_order_payments',
        'raw_order_reviews',
        'raw_geolocation',
        'raw_category_translation'
    )
ORDER BY TABLE_NAME;


/* 2. Inspect Source Table Columns */

SELECT
    TABLE_NAME,
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME IN (
    'raw_orders',
    'raw_order_items',
    'raw_customers',
    'raw_products',
    'raw_sellers',
    'raw_order_payments',
    'raw_order_reviews',
    'raw_geolocation',
    'raw_category_translation'
)
ORDER BY
    TABLE_NAME,
    ORDINAL_POSITION;


/* 3. Check Duplicate Product Category Mapping */

SELECT
    product_category_name,
    COUNT(*) AS total_rows
FROM dbo.raw_category_translation
GROUP BY
    product_category_name
HAVING COUNT(*) > 1
ORDER BY
    total_rows DESC;


/* 4. Check Unmatched Product Categories */

SELECT
    p.product_category_name,
    COUNT(*) AS total_products
FROM dbo.raw_products p
LEFT JOIN dbo.raw_category_translation c
    ON p.product_category_name = c.product_category_name
WHERE
    p.product_category_name IS NOT NULL
    AND c.product_category_name IS NULL
GROUP BY
    p.product_category_name
ORDER BY
    total_products DESC;


/* 5. Check Missing Product Categories */

SELECT
    COUNT(*) AS total_products,
    SUM(CASE
        WHEN product_category_name IS NULL THEN 1
        ELSE 0
    END) AS missing_category,
    SUM(CASE
        WHEN product_category_name IS NOT NULL THEN 1
        ELSE 0
    END) AS categorized_products
FROM dbo.raw_products;

/* 6. Check Missing English Category Translation */

SELECT
    COUNT(*) AS total_rows,
    SUM(CASE
        WHEN product_category_name IS NULL THEN 1
        ELSE 0
    END) AS missing_original_category,
    SUM(CASE
        WHEN product_category_name_english IS NULL THEN 1
        ELSE 0
    END) AS missing_english_category
FROM dbo.raw_category_translation;

/* 7. Create Product Dimension View */

CREATE OR ALTER VIEW dbo.vw_dim_product AS
SELECT
    p.product_id,
    p.product_category_name,
    c.product_category_name_english,
    COALESCE(
        c.product_category_name_english,
        p.product_category_name,
        'Unknown'
    ) AS product_category,
    p.product_name_lenght,
    p.product_description_lenght,
    p.product_photos_qty,
    p.product_weight_g,
    p.product_length_cm,
    p.product_height_cm,
    p.product_width_cm
FROM dbo.raw_products AS p
LEFT JOIN dbo.raw_category_translation AS c
    ON p.product_category_name = c.product_category_name;


/* 8. Create Customer Dimension View */

CREATE OR ALTER VIEW dbo.vw_dim_customer AS
SELECT
    customer_id,
    customer_unique_id,
    customer_zip_code_prefix,
    customer_city,
    customer_state
FROM dbo.raw_customers;


/* 9. Create Seller Dimension View */

CREATE OR ALTER VIEW dbo.vw_dim_seller AS
SELECT
    seller_id,
    seller_zip_code_prefix,
    seller_city,
    seller_state
FROM dbo.raw_sellers;


/* 10. Create Order Fact View */

CREATE OR ALTER VIEW dbo.vw_fact_order AS
SELECT
    order_id,
    customer_id,
    order_status,
    order_purchase_timestamp,
    order_approved_at,
    order_delivered_carrier_date,
    order_delivered_customer_date,
    order_estimated_delivery_date,

    -- Delivery status
    CASE
        WHEN order_status IS NULL OR order_status <> 'delivered'
            THEN 'Not Delivered'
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
    END AS delivery_status,

    -- Actual delivery duration
    CASE
        WHEN order_status = 'delivered'
         AND order_purchase_timestamp IS NOT NULL
         AND order_delivered_customer_date IS NOT NULL
         AND order_delivered_customer_date >= order_purchase_timestamp
            THEN DATEDIFF(
                DAY,
                order_purchase_timestamp,
                order_delivered_customer_date
            )
        ELSE NULL
    END AS delivery_days,

    -- Positive delay duration for late deliveries only
    CASE
        WHEN order_status = 'delivered'
         AND order_delivered_customer_date IS NOT NULL
         AND order_estimated_delivery_date IS NOT NULL
         AND order_delivered_customer_date > order_estimated_delivery_date
            THEN DATEDIFF(
                DAY,
                order_estimated_delivery_date,
                order_delivered_customer_date
            )
        ELSE NULL
    END AS delivery_delay_days,

    -- Purchase to carrier handover duration
    CASE
        WHEN order_status = 'delivered'
         AND order_purchase_timestamp IS NOT NULL
         AND order_delivered_carrier_date IS NOT NULL
         AND order_delivered_carrier_date >= order_purchase_timestamp
            THEN DATEDIFF(
                DAY,
                order_purchase_timestamp,
                order_delivered_carrier_date
            )
        ELSE NULL
    END AS purchase_to_carrier_days

FROM dbo.raw_orders;



/* 11. Create Sales Fact View */

CREATE OR ALTER VIEW dbo.vw_fact_sales AS
SELECT
    order_id,
    order_item_id,
    product_id,
    seller_id,
    shipping_limit_date,
    price,
    freight_value
FROM dbo.raw_order_items;


/* 12. Create Review Fact View */

CREATE OR ALTER VIEW dbo.vw_fact_review AS
SELECT
    review_id,
    order_id,
    review_score,
    review_comment_title,
    review_comment_message,
    review_creation_date,
    review_answer_timestamp
FROM dbo.raw_order_reviews;


/* 13. Create Payment Fact View */

CREATE OR ALTER VIEW dbo.vw_fact_payment AS
SELECT
    order_id,
    payment_sequential,
    payment_type,
    payment_installments,
    payment_value
FROM dbo.raw_order_payments;


/* 14. Validate BI Views */

SELECT 'vw_dim_product' AS view_name, COUNT(*) AS total_rows
FROM dbo.vw_dim_product

UNION ALL

SELECT 'vw_dim_customer', COUNT(*)
FROM dbo.vw_dim_customer

UNION ALL

SELECT 'vw_dim_seller', COUNT(*)
FROM dbo.vw_dim_seller

UNION ALL

SELECT 'vw_fact_order', COUNT(*)
FROM dbo.vw_fact_order

UNION ALL

SELECT 'vw_fact_sales', COUNT(*)
FROM dbo.vw_fact_sales

UNION ALL

SELECT 'vw_fact_review', COUNT(*)
FROM dbo.vw_fact_review

UNION ALL

SELECT 'vw_fact_payment', COUNT(*)
FROM dbo.vw_fact_payment;


/* 15. Validate Primary Keys and Data Grain */

SELECT
    'vw_dim_product' AS view_name,
    COUNT(*) AS duplicate_groups
FROM (
    SELECT product_id
    FROM dbo.vw_dim_product
    GROUP BY product_id
    HAVING COUNT(*) > 1
) AS d

UNION ALL

SELECT
    'vw_dim_customer',
    COUNT(*)
FROM (
    SELECT customer_id
    FROM dbo.vw_dim_customer
    GROUP BY customer_id
    HAVING COUNT(*) > 1
) AS d

UNION ALL

SELECT
    'vw_dim_seller',
    COUNT(*)
FROM (
    SELECT seller_id
    FROM dbo.vw_dim_seller
    GROUP BY seller_id
    HAVING COUNT(*) > 1
) AS d

UNION ALL

SELECT
    'vw_fact_order',
    COUNT(*)
FROM (
    SELECT order_id
    FROM dbo.vw_fact_order
    GROUP BY order_id
    HAVING COUNT(*) > 1
) AS d

UNION ALL

SELECT
    'vw_fact_sales',
    COUNT(*)
FROM (
    SELECT order_id, order_item_id
    FROM dbo.vw_fact_sales
    GROUP BY order_id, order_item_id
    HAVING COUNT(*) > 1
) AS d

UNION ALL

SELECT
    'vw_fact_payment',
    COUNT(*)
FROM (
    SELECT order_id, payment_sequential
    FROM dbo.vw_fact_payment
    GROUP BY order_id, payment_sequential
    HAVING COUNT(*) > 1
) AS d

UNION ALL

SELECT
    'vw_fact_review_composite',
    COUNT(*)
FROM (
    SELECT review_id, order_id
    FROM dbo.vw_fact_review
    GROUP BY review_id, order_id
    HAVING COUNT(*) > 1
) AS d;

/* 16. Create Order Fact Seller Order */

CREATE OR ALTER VIEW dbo.vw_fact_seller_order AS
SELECT
    oi.seller_id,
    oi.order_id,
    o.order_status,

    -- Seller delivery performance
    CASE
        WHEN o.order_status = 'delivered'
         AND o.order_delivered_customer_date IS NOT NULL
         AND o.order_estimated_delivery_date IS NOT NULL
            THEN
                MAX(
                    CASE
                        WHEN o.order_delivered_customer_date >
                             o.order_estimated_delivery_date
                            THEN 1
                        ELSE 0
                    END
                )
        ELSE NULL
    END AS is_late,

    -- Positive delay duration for late deliveries
    CASE
        WHEN o.order_status = 'delivered'
         AND o.order_delivered_customer_date IS NOT NULL
         AND o.order_estimated_delivery_date IS NOT NULL
         AND o.order_delivered_customer_date >
             o.order_estimated_delivery_date
            THEN DATEDIFF(
                DAY,
                o.order_estimated_delivery_date,
                o.order_delivered_customer_date
            )
        ELSE NULL
    END AS delay_days,

    -- Seller processing duration
    CASE
        WHEN o.order_status = 'delivered'
         AND o.order_purchase_timestamp IS NOT NULL
         AND o.order_delivered_carrier_date IS NOT NULL
         AND o.order_delivered_carrier_date >= o.order_purchase_timestamp
            THEN DATEDIFF(
                DAY,
                o.order_purchase_timestamp,
                o.order_delivered_carrier_date
            )
        ELSE NULL
    END AS processing_days

FROM dbo.raw_order_items oi
INNER JOIN dbo.raw_orders o
    ON oi.order_id = o.order_id
GROUP BY
    oi.seller_id,
    oi.order_id,
    o.order_status,
    o.order_purchase_timestamp,
    o.order_delivered_carrier_date,
    o.order_delivered_customer_date,
    o.order_estimated_delivery_date;