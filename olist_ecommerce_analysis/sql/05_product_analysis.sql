USE Olist_Marketplace;


/* 1. Sales Performance by Product Category */

SELECT
    COALESCE(
        ct.product_category_name_english,
        p.product_category_name,
        'Unknown'
    ) AS product_category,
    COUNT(*) AS total_items_sold,
    COUNT(DISTINCT oi.product_id) AS total_products,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(oi.price) AS total_sales

FROM dbo.raw_orders AS o
INNER JOIN dbo.raw_order_items AS oi
    ON o.order_id = oi.order_id
INNER JOIN dbo.raw_products AS p
    ON oi.product_id = p.product_id
LEFT JOIN dbo.raw_category_translation AS ct
    ON p.product_category_name = ct.product_category_name

WHERE o.order_status = 'delivered'

GROUP BY
    COALESCE(
        ct.product_category_name_english,
        p.product_category_name,
        'Unknown'
    )

ORDER BY total_sales DESC;

-- Insight:
-- Health & Beauty generated the highest sales at R$1,233,131.72.
-- Bed Bath Table recorded the highest sales volume with 10,953 items sold.
-- Watches & Gifts ranked second in revenue at R$1,166,176.98.
-- The highest-revenue category is not necessarily the category
-- with the highest number of items sold.


/* 2. Top 10 Best-Selling Products */

SELECT TOP 10
    oi.product_id,
    COALESCE(
        ct.product_category_name_english,
        p.product_category_name,
        'Unknown'
    ) AS product_category,
    COUNT(*) AS total_items_sold,
    SUM(oi.price) AS total_sales

FROM dbo.raw_orders AS o
INNER JOIN dbo.raw_order_items AS oi
    ON o.order_id = oi.order_id
INNER JOIN dbo.raw_products AS p
    ON oi.product_id = p.product_id
LEFT JOIN dbo.raw_category_translation AS ct
    ON p.product_category_name = ct.product_category_name

WHERE o.order_status = 'delivered'

GROUP BY
    oi.product_id,
    COALESCE(
        ct.product_category_name_english,
        p.product_category_name,
        'Unknown'
    )

ORDER BY
    total_items_sold DESC,
    oi.product_id;

-- Insight:
-- The best-selling product was in Furniture & Decor, with 520 items sold.
-- Garden Tools ranked second with 484 items sold.
-- Bed Bath Table ranked third with 477 items sold.
-- High sales volume does not always translate into the highest revenue,
-- as product prices also influence total sales.


/* 3. Top 10 Products by Revenue */

SELECT TOP 10
    oi.product_id,
    COALESCE(
        ct.product_category_name_english,
        p.product_category_name,
        'Unknown'
    ) AS product_category,
    COUNT(*) AS total_items_sold,
    SUM(oi.price) AS total_sales

FROM dbo.raw_orders AS o
INNER JOIN dbo.raw_order_items AS oi
    ON o.order_id = oi.order_id
INNER JOIN dbo.raw_products AS p
    ON oi.product_id = p.product_id
LEFT JOIN dbo.raw_category_translation AS ct
    ON p.product_category_name = ct.product_category_name

WHERE o.order_status = 'delivered'

GROUP BY
    oi.product_id,
    COALESCE(
        ct.product_category_name_english,
        p.product_category_name,
        'Unknown'
    )

ORDER BY
    total_sales DESC,
    oi.product_id;

-- Insight:
-- The highest-revenue product belonged to Health & Beauty,
-- generating R$63,560.00 from 194 items sold.
-- The second product generated R$53,652.30 from 153 items sold.
-- A Computers product ranked third with R$45,949.35 from only 33 items.
-- Products with fewer units sold can still generate high revenue
-- when their selling prices are higher.


/* 4. Top 3 Products per Category */

WITH product_sales AS (
    SELECT
        COALESCE(
            ct.product_category_name_english,
            p.product_category_name,
            'Unknown'
        ) AS product_category,
        oi.product_id,
        COUNT(*) AS total_items_sold,
        SUM(oi.price) AS total_sales,
        ROW_NUMBER() OVER (
            PARTITION BY COALESCE(
                ct.product_category_name_english,
                p.product_category_name,
                'Unknown'
            )
            ORDER BY
                SUM(oi.price) DESC,
                oi.product_id
        ) AS product_rank

    FROM dbo.raw_orders AS o
    INNER JOIN dbo.raw_order_items AS oi
        ON o.order_id = oi.order_id
    INNER JOIN dbo.raw_products AS p
        ON oi.product_id = p.product_id
    LEFT JOIN dbo.raw_category_translation AS ct
        ON p.product_category_name = ct.product_category_name

    WHERE o.order_status = 'delivered'

    GROUP BY
        COALESCE(
            ct.product_category_name_english,
            p.product_category_name,
            'Unknown'
        ),
        oi.product_id
)

SELECT
    product_category,
    product_id,
    total_items_sold,
    total_sales,
    product_rank
FROM product_sales
WHERE product_rank <= 3
ORDER BY
    product_category,
    product_rank;

-- Insight:
-- The analysis identifies the three highest-revenue products
-- within each product category.
-- In Health & Beauty, the top product generated R$63,560.00.
-- In Computers, the top product generated R$45,949.35.
-- In Bed Bath Table, the top product generated R$42,049.66.
-- This helps identify key revenue-generating products
-- within individual categories.


/* 5. Average Selling Price by Product Category */

SELECT
    COALESCE(
        ct.product_category_name_english,
        p.product_category_name,
        'Unknown'
    ) AS product_category,
    COUNT(*) AS total_items_sold,
    AVG(oi.price) AS avg_selling_price

FROM dbo.raw_orders AS o
INNER JOIN dbo.raw_order_items AS oi
    ON o.order_id = oi.order_id
INNER JOIN dbo.raw_products AS p
    ON oi.product_id = p.product_id
LEFT JOIN dbo.raw_category_translation AS ct
    ON p.product_category_name = ct.product_category_name

WHERE o.order_status = 'delivered'

GROUP BY
    COALESCE(
        ct.product_category_name_english,
        p.product_category_name,
        'Unknown'
    )

ORDER BY avg_selling_price DESC;

-- Insight:
-- Computers recorded the highest average selling price at R$1,098.92,
-- based on 199 items sold.
-- Small Appliances Home Oven and Coffee ranked second at R$638.21.
-- Home Appliances 2 ranked third at R$467.33.
-- Home Comfort 2 recorded the lowest average selling price at R$25.34.


/* 6. Product Price Distribution */

SELECT
    CASE
        WHEN oi.price < 50 THEN 'Below 50'
        WHEN oi.price < 100 THEN '50 - 99.99'
        WHEN oi.price < 200 THEN '100 - 199.99'
        WHEN oi.price < 500 THEN '200 - 499.99'
        WHEN oi.price < 1000 THEN '500 - 999.99'
        ELSE '1000 and above'
    END AS price_range,
    COUNT(*) AS total_items_sold,
    SUM(oi.price) AS total_sales

FROM dbo.raw_orders AS o
INNER JOIN dbo.raw_order_items AS oi
    ON o.order_id = oi.order_id

WHERE o.order_status = 'delivered'

GROUP BY
    CASE
        WHEN oi.price < 50 THEN 'Below 50'
        WHEN oi.price < 100 THEN '50 - 99.99'
        WHEN oi.price < 200 THEN '100 - 199.99'
        WHEN oi.price < 500 THEN '200 - 499.99'
        WHEN oi.price < 1000 THEN '500 - 999.99'
        ELSE '1000 and above'
    END

ORDER BY MIN(oi.price);

-- Insight:
-- Products priced below R$50 represented the largest volume,
-- with 38,244 items sold.
-- Products priced below R$100 accounted for 64.19% of items sold.
-- Products priced below R$200 accounted for 88.17% of items sold.
-- Only 814 items (0.74%) were priced at R$1,000 or above.
-- Delivered item sales were concentrated in lower-priced products.