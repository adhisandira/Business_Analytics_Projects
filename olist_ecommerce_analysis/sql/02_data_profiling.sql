USE Olist_Marketplace;


-- Preview order data
SELECT TOP 10 *
FROM dbo.raw_orders;


-- Check the number of orders by status
SELECT
    order_status,
    COUNT(*) AS total_orders
FROM dbo.raw_orders
GROUP BY order_status
ORDER BY total_orders DESC;


-- Check the earliest and latest order dates
SELECT
    MIN(order_purchase_timestamp) AS first_order_date,
    MAX(order_purchase_timestamp) AS last_order_date
FROM dbo.raw_orders;


-- Check for missing purchase dates
SELECT
    COUNT(*) AS total_orders,
    COUNT(order_purchase_timestamp) AS orders_with_purchase_date,
    COUNT(*) - COUNT(order_purchase_timestamp) AS missing_purchase_date
FROM dbo.raw_orders;


-- Count orders placed each day
SELECT
    CAST(order_purchase_timestamp AS DATE) AS purchase_date,
    COUNT(*) AS total_orders
FROM dbo.raw_orders
GROUP BY CAST(order_purchase_timestamp AS DATE)
ORDER BY purchase_date;


-- Check for missing dates across the order timeline
SELECT
    COUNT(*) - COUNT(order_approved_at) AS missing_approved_date,
    COUNT(*) - COUNT(order_delivered_carrier_date) AS missing_carrier_date,
    COUNT(*) - COUNT(order_delivered_customer_date) AS missing_delivered_date,
    COUNT(*) - COUNT(order_estimated_delivery_date) AS missing_estimated_date
FROM dbo.raw_orders;


-- Check missing dates by order status
SELECT
    order_status,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN order_approved_at IS NULL THEN 1 ELSE 0 END) AS missing_approved,
    SUM(CASE WHEN order_delivered_carrier_date IS NULL THEN 1 ELSE 0 END) AS missing_carrier,
    SUM(CASE WHEN order_delivered_customer_date IS NULL THEN 1 ELSE 0 END) AS missing_delivered
FROM dbo.raw_orders
GROUP BY order_status
ORDER BY total_orders DESC;


-- Check for invalid delivery dates
SELECT
    COUNT(*) AS invalid_delivery_sequence
FROM dbo.raw_orders
WHERE
    order_delivered_customer_date < order_delivered_carrier_date;


-- Show orders with invalid delivery dates
SELECT
    order_id,
    order_status,
    order_delivered_carrier_date,
    order_delivered_customer_date
FROM dbo.raw_orders
WHERE
    order_delivered_customer_date < order_delivered_carrier_date;


-- Preview order items data
SELECT TOP 10 *
FROM dbo.raw_order_items;


-- Check the total number of order items
SELECT
    COUNT(*) AS total_order_items,
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(DISTINCT product_id) AS total_products,
    COUNT(DISTINCT seller_id) AS total_sellers
FROM dbo.raw_order_items;


-- Check how many items are included in each order
SELECT TOP 10
    order_id,
    COUNT(*) AS total_items
FROM dbo.raw_order_items
GROUP BY order_id
ORDER BY total_items DESC;


-- Check the price and freight value ranges
SELECT
    MIN(price) AS min_price,
    MAX(price) AS max_price,
    AVG(price) AS avg_price,
    MIN(freight_value) AS min_freight,
    MAX(freight_value) AS max_freight,
    AVG(freight_value) AS avg_freight
FROM dbo.raw_order_items;


-- Check sample product prices and freight values
SELECT TOP 10
    order_id,
    price,
    freight_value
FROM dbo.raw_order_items;


-- Check how many items are included in each order
SELECT
    item_count,
    COUNT(*) AS total_orders
FROM (
    SELECT
        order_id,
        COUNT(*) AS item_count
    FROM dbo.raw_order_items
    GROUP BY order_id
) AS order_summary
GROUP BY item_count
ORDER BY item_count;
-- Result: Most orders contain only one item.
-- A small number of orders contain multiple items.


-- Check for zero or negative prices and freight values
SELECT
    SUM(CASE WHEN price <= 0 THEN 1 ELSE 0 END) AS negative_prices,
    SUM(CASE WHEN freight_value < 0 THEN 1 ELSE 0 END) AS negative_freight_values
FROM dbo.raw_order_items;


-- Check the overall payment data
SELECT
    COUNT(*) AS total_payment_records,
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(DISTINCT payment_type) AS total_payment_types,
    MIN(payment_value) AS min_payment_value,
    MAX(payment_value) AS max_payment_value,
    AVG(payment_value) AS avg_payment_value
FROM dbo.raw_order_payments;


-- Check the number of records and payment value by payment type
SELECT
    payment_type,
    COUNT(*) AS total_records,
    SUM(payment_value) AS total_payment_value,
    AVG(payment_value) AS avg_payment_value
FROM dbo.raw_order_payments
GROUP BY payment_type
ORDER BY total_records DESC;


-- Check the number of payment records per order
SELECT
    payment_sequential,
    COUNT(*) AS total_records
FROM dbo.raw_order_payments
GROUP BY payment_sequential
ORDER BY payment_sequential;


-- Check payment installments by payment type
SELECT
    payment_type,
    payment_installments,
    COUNT(*) AS total_records
FROM dbo.raw_order_payments
GROUP BY
    payment_type,
    payment_installments
ORDER BY
    payment_type,
    payment_installments;


-- Check the overall review data
SELECT
    COUNT(*) AS total_review_records,
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(DISTINCT review_score) AS total_review_scores,
    MIN(review_creation_date) AS first_review_date,
    MAX(review_creation_date) AS last_review_date
FROM dbo.raw_order_reviews;


-- Check the distribution of review scores
SELECT
    review_score,
    COUNT(*) AS total_reviews
FROM dbo.raw_order_reviews
GROUP BY review_score
ORDER BY review_score;


-- Check for missing or invalid review scores
SELECT
    SUM(CASE WHEN review_score IS NULL THEN 1 ELSE 0 END) AS missing_scores,
    SUM(CASE WHEN review_score NOT BETWEEN 1 AND 5 THEN 1 ELSE 0 END) AS invalid_scores
FROM dbo.raw_order_reviews;


-- Check the number of reviews per order
SELECT
    review_count,
    COUNT(*) AS total_orders
FROM (
    SELECT
        order_id,
        COUNT(*) AS review_count
    FROM dbo.raw_order_reviews
    GROUP BY order_id
) AS order_summary
GROUP BY review_count
ORDER BY review_count;


-- Check the overall product data
SELECT
    COUNT(*) AS total_products,
    COUNT(DISTINCT product_category_name) AS total_categories,
    SUM(CASE WHEN product_category_name IS NULL THEN 1 ELSE 0 END) AS products_without_category
FROM dbo.raw_products;


-- Check the number of products by category
SELECT
    product_category_name,
    COUNT(*) AS total_products
FROM dbo.raw_products
GROUP BY product_category_name
ORDER BY total_products DESC;


-- Check missing product attributes
SELECT
    SUM(CASE WHEN product_weight_g IS NULL THEN 1 ELSE 0 END) AS missing_weight,
    SUM(CASE WHEN product_length_cm IS NULL THEN 1 ELSE 0 END) AS missing_length,
    SUM(CASE WHEN product_height_cm IS NULL THEN 1 ELSE 0 END) AS missing_height,
    SUM(CASE WHEN product_width_cm IS NULL THEN 1 ELSE 0 END) AS missing_width
FROM dbo.raw_products;


-- Check products with missing weight or dimensions
SELECT
    product_id,
    product_category_name,
    product_weight_g,
    product_length_cm,
    product_height_cm,
    product_width_cm
FROM dbo.raw_products
WHERE product_weight_g IS NULL
   OR product_length_cm IS NULL
   OR product_height_cm IS NULL
   OR product_width_cm IS NULL;


-- Check seller distribution by state
SELECT
    seller_state,
    COUNT(*) AS total_sellers
FROM dbo.raw_sellers
GROUP BY seller_state
ORDER BY total_sellers DESC;


-- Check seller distribution by city
SELECT TOP 10
    seller_city,
    seller_state,
    COUNT(*) AS total_sellers
FROM dbo.raw_sellers
GROUP BY
    seller_city,
    seller_state
ORDER BY total_sellers DESC;