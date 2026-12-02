# Olist E-Commerce Analysis

## Project Overview

This project analyzes the Brazilian Olist e-commerce marketplace dataset to understand sales performance, customer behavior, product performance, seller operations, and delivery experience.

The goal is to transform raw transactional data into actionable business insights through an end-to-end Business Intelligence workflow using SQL, Python, and Power BI.

## Business Objectives

This analysis aims to answer several key business questions:

- How does the marketplace perform in terms of sales, orders, and average order value?
- Which product categories contribute the most to total sales?
- How do customers behave, particularly in terms of repeat purchases and customer segmentation?
- How do sellers perform in terms of sales, order volume, and delivery processing?
- How does delivery performance relate to customer satisfaction?

## Tools & Technologies

| Tool | Purpose |
|---|---|
| SQL Server | Data exploration, data quality checks, analytical queries, and view creation |
| Python (Pandas, Matplotlib) | Supplementary exploratory data analysis and delivery data validation |
| Power BI | Data modeling, DAX measures, and interactive dashboard development |

## Analysis Workflow

### SQL Server

- Checked the raw tables, column types, missing values, and duplicate records.
- Queried sales, customer purchases, product categories, seller performance, and delivery results.
- Prepared SQL views for the Power BI data model.

### Python

- Focused on delivery data, from purchase approval to carrier handover and customer delivery.
- Checked missing timestamps and negative delivery durations.
- Compared delivery time calculations with SQL results.

### Power BI

- Connected the analytical views and set up relationships between tables.
- Created DAX measures for sales, orders, customers, and delivery performance.
- Built five dashboard pages to explore the results from different angles.

## Dashboard

The Power BI dashboard contains five pages.

### 1. Executive Overview

![Executive Overview](image/preview_1.png)

Shows the main marketplace figures, including sales, orders, units sold, average order value, and on-time delivery rate.

### 2. Sales & Product Performance

![Sales & Product Performance](image/preview_2.png)

Looks at sales trends, product category contributions, and the best-performing categories.

### 3. Customer Analysis

![Customer Analysis](image/preview_3.png)

Covers customer distribution, purchase frequency, repeat customers, and RFM segmentation.

### 4. Seller Performance

![Seller Performance](image/preview_4.png)

Compares sellers based on sales, order volume, processing time, and delivery performance.

### 5. Delivery & Customer Satisfaction

![Delivery & Customer Satisfaction](image/preview_5.png)

Looks at delivery time, late deliveries, review scores, and the differences in customer ratings across delivery statuses.

## Key Findings

### Sales & Product Performance

- Delivered orders generated **R$13.22 million** in sales from **96,478 orders**.
- Health & Beauty had the largest sales contribution at **9.33%**.
- Watches & Gifts contributed **8.82%**, followed by Bed, Bath & Table at **7.74%**.

### Customer Analysis

- There were **93,358 customers** with delivered orders.
- Only around **3%** made repeat purchases.
- Most customers placed just one order during the observed period.

### Seller Performance

- The marketplace had approximately **3,000 active sellers**.
- Average order processing time was **3.24 days**.
- Seller performance varied in sales contribution, order volume, and delivery reliability.

### Delivery & Customer Satisfaction

- **91.89%** of delivered orders with valid delivery dates arrived on time.
- **8.11%** were delivered late.
- Average delivery time was approximately **12.50 days**.
- The average review score was **4.09 out of 5**.

Review scores also varied by delivery status:

| Delivery Status | Average Review Score |
|---|---:|
| On Time | 4.29 |
| Slightly Late | 2.99 |
| Very Late | 2.34 |

Orders with longer delivery delays generally received lower review scores.

## Business Takeaways

- **Customer Retention:** With only around 3% of customers making repeat purchases, improving repeat purchase rates could be an area to explore.
- **Product Performance:** Health & Beauty and Watches & Gifts were the two largest sales contributors.
- **Seller Operations:** Differences in seller processing time and delivery performance provide useful areas for further investigation.
- **Delivery Experience:** The lower review scores among late deliveries highlight the importance of monitoring delivery performance.

## Repository Structure

```text
olist_ecommerce_analysis/
│
├── dashboard/
│   └── Olist_dashboard.pbix
│
├── image/
│   ├── preview_1.png
│   ├── preview_2.png
│   ├── preview_3.png
│   ├── preview_4.png
│   └── preview_5.png
│
├── sql/
│   ├── 01_data_quality_checks.sql
│   ├── 02_data_profiling.sql
│   ├── 03_revenue_sales_analysis.sql
│   ├── 04_customer_analysis.sql
│   ├── 05_product_analysis.sql
│   ├── 06_seller_performance.sql
│   ├── 07_delivery_review_analysis.sql
│   └── 08_bi_views.sql
│
├── python/
│   └── Olist_Supplementary_EDA.ipynb
│
└── README.md
