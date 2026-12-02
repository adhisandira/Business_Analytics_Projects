USE Olist_Marketplace;


/* 1. Row Count */

SELECT 'raw_orders' AS table_name, COUNT(*) AS total_rows
FROM dbo.raw_orders

UNION ALL

SELECT 'raw_customers', COUNT(*)
FROM dbo.raw_customers

UNION ALL

SELECT 'raw_order_items', COUNT(*)
FROM dbo.raw_order_items

UNION ALL

SELECT 'raw_order_payments', COUNT(*)
FROM dbo.raw_order_payments

UNION ALL

SELECT 'raw_order_reviews', COUNT(*)
FROM dbo.raw_order_reviews

UNION ALL

SELECT 'raw_products', COUNT(*)
FROM dbo.raw_products

UNION ALL

SELECT 'raw_sellers', COUNT(*)
FROM dbo.raw_sellers

UNION ALL

SELECT 'raw_category_translation', COUNT(*)
FROM dbo.raw_category_translation

UNION ALL

SELECT 'raw_geolocation', COUNT(*)
FROM dbo.raw_geolocation;


/* 2. ID Matching Check */

-- Items without orders
SELECT COUNT(*) AS unmatched_order_items
FROM dbo.raw_order_items oi
LEFT JOIN dbo.raw_orders o
    ON oi.order_id = o.order_id
WHERE o.order_id IS NULL;


-- Orders without customers
SELECT COUNT(*) AS unmatched_customers
FROM dbo.raw_orders o
LEFT JOIN dbo.raw_customers c
    ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;


-- Items without products
SELECT COUNT(*) AS unmatched_products
FROM dbo.raw_order_items oi
LEFT JOIN dbo.raw_products p
    ON oi.product_id = p.product_id
WHERE p.product_id IS NULL;


-- Items without sellers
SELECT COUNT(*) AS unmatched_sellers
FROM dbo.raw_order_items oi
LEFT JOIN dbo.raw_sellers s
    ON oi.seller_id = s.seller_id
WHERE s.seller_id IS NULL;


-- Payments without orders
SELECT COUNT(*) AS unmatched_payments
FROM dbo.raw_order_payments p
LEFT JOIN dbo.raw_orders o
    ON p.order_id = o.order_id
WHERE o.order_id IS NULL;


-- Reviews without orders
SELECT COUNT(*) AS unmatched_reviews
FROM dbo.raw_order_reviews r
LEFT JOIN dbo.raw_orders o
    ON r.order_id = o.order_id
WHERE o.order_id IS NULL;


-- Categories without English translation
SELECT COUNT(*) AS unmatched_categories
FROM dbo.raw_products p
LEFT JOIN dbo.raw_category_translation ct
    ON p.product_category_name = ct.product_category_name
WHERE p.product_category_name IS NOT NULL
    AND ct.product_category_name IS NULL;


-- Category details
SELECT
    p.product_category_name,
    COUNT(*) AS total_products
FROM dbo.raw_products p
LEFT JOIN dbo.raw_category_translation ct
    ON p.product_category_name = ct.product_category_name
WHERE p.product_category_name IS NOT NULL
    AND ct.product_category_name IS NULL
GROUP BY p.product_category_name;