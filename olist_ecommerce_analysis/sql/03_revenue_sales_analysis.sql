USE Olist_Marketplace;


/* 1. Monthly Revenue & MoM Growth */

;WITH DateRange AS (
    SELECT
        DATEFROMPARTS(
            YEAR(MIN(order_purchase_timestamp)),
            MONTH(MIN(order_purchase_timestamp)),
            1
        ) AS start_month,
        DATEFROMPARTS(
            YEAR(MAX(order_purchase_timestamp)),
            MONTH(MAX(order_purchase_timestamp)),
            1
        ) AS end_month
    FROM dbo.raw_orders
),
MonthCalendar AS (
    SELECT
        start_month AS month_start,
        end_month
    FROM DateRange

    UNION ALL

    SELECT
        DATEADD(MONTH, 1, month_start),
        end_month
    FROM MonthCalendar
    WHERE month_start < end_month
),
MonthlySales AS (
    SELECT
        mc.month_start,
        COUNT(DISTINCT o.order_id) AS total_orders,
        COALESCE(SUM(oi.price), 0) AS monthly_revenue
    FROM MonthCalendar mc
    LEFT JOIN dbo.raw_orders o
        ON YEAR(o.order_purchase_timestamp) = YEAR(mc.month_start)
        AND MONTH(o.order_purchase_timestamp) = MONTH(mc.month_start)
        AND o.order_status = 'delivered'
    LEFT JOIN dbo.raw_order_items oi
        ON o.order_id = oi.order_id
    GROUP BY mc.month_start
),
MonthlyComparison AS (
    SELECT
        month_start,
        total_orders,
        monthly_revenue,
        LAG(monthly_revenue) OVER (
            ORDER BY month_start
        ) AS previous_month_revenue
    FROM MonthlySales
)
SELECT
    YEAR(month_start) AS year,
    MONTH(month_start) AS month,
    total_orders,
    monthly_revenue,
    previous_month_revenue,
    CASE
        WHEN previous_month_revenue IS NULL
            OR previous_month_revenue = 0
        THEN NULL
        ELSE
            (monthly_revenue - previous_month_revenue)
            * 100.0 / previous_month_revenue
    END AS mom_growth_pct
FROM MonthlyComparison
ORDER BY month_start
OPTION (MAXRECURSION 100);

/*
Insight:
- Monthly revenue peaked in November 2017 at R$987,765.37.
- Revenue declined by 26.50% in December 2017, following the November peak.
- Monthly revenue reached R$977,544.69 in May 2018, the highest level in 2018.
- Extreme growth rates in October 2016 and January 2017 were driven by very low previous-month revenue.
*/


/* 2. Revenue Contribution by Category */

;WITH CategorySales AS (
    SELECT
        COALESCE(
            ct.product_category_name_english,
            p.product_category_name,
            'Unknown'
        ) AS product_category,
        SUM(oi.price) AS total_sales
    FROM dbo.raw_orders o
    JOIN dbo.raw_order_items oi
        ON o.order_id = oi.order_id
    JOIN dbo.raw_products p
        ON oi.product_id = p.product_id
    LEFT JOIN dbo.raw_category_translation ct
        ON p.product_category_name = ct.product_category_name
    WHERE o.order_status = 'delivered'
    GROUP BY
        COALESCE(
            ct.product_category_name_english,
            p.product_category_name,
            'Unknown'
        )
),
CategoryContribution AS (
    SELECT
        product_category,
        total_sales,
        total_sales * 100.0
            / SUM(total_sales) OVER () AS revenue_contribution_pct
    FROM CategorySales
)
SELECT
    product_category,
    total_sales,
    revenue_contribution_pct,
    SUM(revenue_contribution_pct) OVER (
        ORDER BY total_sales DESC
        ROWS UNBOUNDED PRECEDING
    ) AS cumulative_revenue_pct
FROM CategoryContribution
ORDER BY total_sales DESC;

/*
Insight:
- Health & Beauty generated the highest revenue at R$1,233,131.72 (9.33%).
- The top 5 categories contributed 39.83% of total revenue.
- 18 categories accounted for approximately 81.29% of total revenue.
- Unknown categories contributed 1.29% of total revenue.
*/


/* 3. Monthly Revenue & YoY Growth */

;WITH DateRange AS (
    SELECT
        DATEFROMPARTS(
            YEAR(MIN(order_purchase_timestamp)),
            MONTH(MIN(order_purchase_timestamp)),
            1
        ) AS start_month,
        DATEFROMPARTS(
            YEAR(MAX(order_purchase_timestamp)),
            MONTH(MAX(order_purchase_timestamp)),
            1
        ) AS end_month
    FROM dbo.raw_orders
),
MonthCalendar AS (
    SELECT
        start_month AS month_start,
        end_month
    FROM DateRange

    UNION ALL

    SELECT
        DATEADD(MONTH, 1, month_start),
        end_month
    FROM MonthCalendar
    WHERE month_start < end_month
),
MonthlySales AS (
    SELECT
        mc.month_start,
        COUNT(DISTINCT o.order_id) AS total_orders,
        COALESCE(SUM(oi.price), 0) AS monthly_revenue
    FROM MonthCalendar mc
    LEFT JOIN dbo.raw_orders o
        ON YEAR(o.order_purchase_timestamp) = YEAR(mc.month_start)
        AND MONTH(o.order_purchase_timestamp) = MONTH(mc.month_start)
        AND o.order_status = 'delivered'
    LEFT JOIN dbo.raw_order_items oi
        ON o.order_id = oi.order_id
    GROUP BY mc.month_start
),
MonthlyComparison AS (
    SELECT
        month_start,
        total_orders,
        monthly_revenue,
        LAG(monthly_revenue) OVER (
            PARTITION BY MONTH(month_start)
            ORDER BY YEAR(month_start)
        ) AS previous_year_revenue
    FROM MonthlySales
)
SELECT
    YEAR(month_start) AS year,
    MONTH(month_start) AS month,
    total_orders,
    monthly_revenue,
    previous_year_revenue,
    CASE
        WHEN previous_year_revenue IS NULL
            OR previous_year_revenue = 0
        THEN NULL
        ELSE
            (monthly_revenue - previous_year_revenue)
            * 100.0 / previous_year_revenue
    END AS yoy_growth_pct
FROM MonthlyComparison
ORDER BY month_start
OPTION (MAXRECURSION 100);

/*
Insight:
- Monthly revenue in January–August 2018 was higher than the same months in 2017.
- January 2018 recorded the highest YoY growth at 727.06%.
- YoY growth generally slowed from 727.06% in January to 51.18% in August 2018.
- September and October 2018 recorded zero delivered revenue, so these months require caution when interpreting YoY declines.
*/


/* 4. Annual Revenue & YoY Growth */

;WITH AnnualSales AS (
    SELECT
        YEAR(o.order_purchase_timestamp) AS year,
        COUNT(DISTINCT o.order_id) AS total_orders,
        SUM(oi.price) AS total_revenue,
        AVG(oi.price) AS avg_item_price
    FROM dbo.raw_orders o
    JOIN dbo.raw_order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY YEAR(o.order_purchase_timestamp)
),
AnnualComparison AS (
    SELECT
        year,
        total_orders,
        total_revenue,
        avg_item_price,
        LAG(total_revenue) OVER (
            ORDER BY year
        ) AS previous_year_revenue
    FROM AnnualSales
)
SELECT
    year,
    total_orders,
    total_revenue,
    avg_item_price,
    previous_year_revenue,
    CASE
        WHEN previous_year_revenue IS NULL
            OR previous_year_revenue = 0
        THEN NULL
        ELSE
            (total_revenue - previous_year_revenue)
            * 100.0 / previous_year_revenue
    END AS yoy_growth_pct
FROM AnnualComparison
ORDER BY year;

/*
Insight:
- Revenue increased from R$5.96 million in 2017 to R$7.22 million in 2018.
- Delivered orders increased from 43,428 in 2017 to 52,783 in 2018.
- Average item price decreased slightly from R$120.33 to R$119.66.
- The reported 21.05% YoY growth is not a full-year comparison because 2018 covers only part of the year.
*/


/* 5. Order Value Distribution */

;WITH OrderValues AS (
    SELECT
        o.order_id,
        SUM(oi.price) AS order_value
    FROM dbo.raw_orders o
    JOIN dbo.raw_order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY o.order_id
),
OrderValueBuckets AS (
    SELECT
        order_id,
        order_value,
        CASE
            WHEN order_value < 50 THEN '0-50'
            WHEN order_value < 100 THEN '50-100'
            WHEN order_value < 200 THEN '100-200'
            WHEN order_value < 500 THEN '200-500'
            ELSE '500+'
        END AS order_value_range
    FROM OrderValues
),
BucketSummary AS (
    SELECT
        order_value_range,
        COUNT(*) AS total_orders,
        AVG(order_value) AS avg_order_value
    FROM OrderValueBuckets
    GROUP BY order_value_range
)
SELECT
    order_value_range,
    total_orders,
    avg_order_value,
    total_orders * 100.0
        / SUM(total_orders) OVER () AS percentage_of_orders
FROM BucketSummary
ORDER BY
    CASE order_value_range
        WHEN '0-50' THEN 1
        WHEN '50-100' THEN 2
        WHEN '100-200' THEN 3
        WHEN '200-500' THEN 4
        WHEN '500+' THEN 5
    END;

/*
Insight:
- The R$0–50 range contained the largest share of delivered orders at 29.84%.
- 84.82% of delivered orders had an order value below R$200.
- Only 3.63% of delivered orders had an order value above R$500.
*/