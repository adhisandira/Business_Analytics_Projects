
# Olist E-Commerce Analysis

## Project Overview

This project analyzes the business performance of Olist, a Brazilian online marketplace, using transactional data covering orders, customers, products, sellers, payments, and customer reviews.

The analysis examines marketplace sales, customer purchasing behavior, product category performance, seller operations, and delivery experience. SQL Server was used for data preparation and business analysis, Python for supplementary exploratory analysis, and Power BI for data modeling and interactive reporting.

## Business Objectives

The project focuses on five key business areas:

1. **Sales Performance:** Evaluate sales results, order activity, and payment methods.
2. **Customer Behavior:** Understand purchasing patterns, repeat purchases, customer distribution, and customer segments.
3. **Product Performance:** Identify leading product categories and assess their contribution to sales.
4. **Seller Operations:** Examine seller contributions and order processing efficiency.
5. **Delivery and Customer Satisfaction:** Evaluate delivery reliability and its relationship with customer review scores.

## Tools & Technologies

| Tool | Application |
|---|---|
| SQL Server | Data preparation, data quality checks, data profiling, business analysis, and analytical views |
| Python | Exploratory data analysis, statistical analysis, and delivery timestamp validation |
| Power BI | Data modeling, DAX measures, KPI development, and interactive dashboards |

## Analysis Workflow

### 1. SQL Server

SQL Server was used to prepare and analyze the marketplace datasets. The work included:

- Data profiling and data quality assessment.
- Examination of missing values, duplicate records, and data types.
- Analysis of relationships across marketplace tables.
- Sales, product, customer, payment, seller, and delivery analysis.
- Development of analytical views for Power BI.

### 2. Python

Python was used for supplementary exploratory analysis, with a particular focus on delivery performance.

The analysis included:

- Delivery duration distribution and statistical summaries.
- Comparison of mean and median delivery times.
- Identification of unusually long delivery intervals.
- Validation of missing and inconsistent timestamps.
- Examination of negative intervals between delivery stages.

### 3. Power BI

Power BI was used to develop the analytical data model and interactive dashboard.

The work included:

- Data modeling and relationship design.
- Development of DAX measures and calculated columns.
- KPI development and performance monitoring.
- Customer segmentation and seller performance analysis.
- Interactive reporting across five dashboard pages.

## Dashboard Overview

The Power BI dashboard consists of five pages covering different aspects of marketplace performance.

### 1. Executive Overview

Presents the main marketplace KPIs, including total sales, delivered orders, units sold, average order value, and on time delivery rate.

![Executive Overview](./image/preview_1.png)

### 2. Sales & Product Performance

Examines sales trends, product category contributions, and the distribution of sales across product categories.

![Sales & Product Performance](./image/preview_2.png)

### 3. Customer Analysis

Explores customer purchasing behavior, repeat purchase activity, geographic distribution, and RFM customer segments.

![Customer Analysis](./image/preview_3.png)

### 4. Seller Performance

Evaluates seller contributions through sales, units sold, order processing time, and delivery performance.

![Seller Performance](./image/preview_4.png)

### 5. Delivery & Customer Satisfaction

Examines delivery outcomes, delivery duration, and customer review scores across delivery performance categories.

![Delivery & Customer Satisfaction](./image/preview_5.png)

## Key Findings & Business Insights

### 1. Sales Performance

**Delivered orders generated R$13.22 million in sales.**

The analysis recorded R$13,221,498.11 in sales across 96,478 delivered orders, with an average order value of R$137.04.

**Sales contributions were distributed across multiple product categories.**

| Product Category | Share of Total Sales |
|---|---:|
| Health & Beauty | 9.33% |
| Watches & Gifts | 8.82% |
| Bed, Bath & Table | 7.74% |

The three leading categories contributed 25.89% of total sales. Health & Beauty ranked first, but its contribution remained below 10%, indicating that sales were not dominated by a single product category.

**Credit cards were the most frequently used payment method.**

Credit card payments covered 74,304 orders, compared with 19,191 orders paid through boleto. This shows a substantial difference in payment method usage across the marketplace.

### 2. Customer Behavior and Retention

**Repeat purchasing activity was relatively limited.**

Of the 93,358 customers with delivered orders, only 2,801 made repeat purchases, representing approximately 3.00% of the customer base. These returning customers generated 5,921 delivered orders.

This indicates that most customers purchased only once during the analyzed period, making customer retention an important area for further investigation.

**RFM segmentation revealed a substantial proportion of customers in inactive and at risk segments.**

| RFM Segment | Customers | Share |
|---|---:|---:|
| Potential Loyalists | 23,692 | 25.38% |
| Lost Customers | 23,374 | 25.04% |
| At Risk | 23,306 | 24.96% |
| Loyal Customers | 17,644 | 18.90% |
| Champions | 5,342 | 5.72% |
| **Total** | **93,358** | **100%** |

Lost Customers and At Risk customers together represented approximately 50% of the customer base, while Champions accounted for only 5.72%.

Potential Loyalists formed the largest individual segment at 25.38%. This represents a sizeable customer group that could be evaluated for further engagement and progression toward more frequent purchasing.

The distribution highlights two important areas for customer strategy: re-engaging customers with declining purchasing activity and encouraging Potential Loyalists to develop stronger purchasing relationships with the marketplace.

**Customer activity was geographically concentrated in Brazil's Southeast region.**

The Southeast accounted for 68.53% of the customer base, indicating that marketplace activity was heavily concentrated in this region.

### 3. Product Performance

Health & Beauty recorded the largest sales contribution at 9.33%, followed by Watches & Gifts and Bed, Bath & Table.

Although these categories led sales contribution, the combined share of the three largest categories was 25.89%. This indicates that marketplace sales were spread across a broader product portfolio.

Category performance can therefore be evaluated not only through sales contribution, but also through order volume and units sold to understand differences in customer demand.

### 4. Seller Performance and Operations

The analysis covered approximately 3,000 sellers, with average order processing time of approximately 3.24 days.

Seller performance was examined through sales contribution, units sold, order processing time, and delivery outcomes.

These measures provide different perspectives on seller activity and fulfillment operations. Monitoring processing time alongside delivery performance can help identify operational areas that may require further evaluation.

### 5. Delivery Performance and Customer Satisfaction

**The on time delivery rate reached 91.89%.**

Of the 96,478 delivered orders, 88,644 arrived on time. Eight orders had missing delivery dates and could not be classified.

| Delivery Outcome | Orders | Share |
|---|---:|---:|
| On Time | 88,644 | 91.89% |
| Slightly Late | 2,770 | 2.87% |
| Very Late | 5,056 | 5.24% |
| Missing Date | 8 | Not classified |

Late deliveries accounted for 8.11% of the 96,470 orders with classified delivery outcomes.

**Customer review scores varied considerably across delivery outcomes.**

| Delivery Outcome | Average Review Score |
|---|---:|
| On Time | 4.29 |
| Slightly Late | 2.99 |
| Very Late | 2.34 |

The average review score declined as delivery performance moved from on time to increasingly late categories. The difference between on time and very late deliveries was 1.95 points.

This relationship highlights delivery reliability as an important consideration when evaluating customer satisfaction.

### 6. Supplementary Delivery Analysis with Python

The Python analysis examined 96,470 orders with valid delivery timestamps.

Average delivery duration was approximately 12.56 days, while the median was 10.22 days. The difference indicates that a portion of orders experienced substantially longer delivery durations, increasing the overall average.

Further validation identified missing timestamps and negative intervals between certain delivery stages. These records were treated as data quality issues rather than actual negative delivery durations.

This additional analysis provided a closer examination of delivery time variation and timestamp consistency.

## Business Implications

The findings highlight several areas relevant to marketplace performance.

**Customer retention:** The high proportion of one time buyers and the combined share of Lost Customers and At Risk segments indicate an opportunity to strengthen customer retention and re-engagement efforts.

**Product portfolio:** Sales distribution across multiple categories provides a basis for evaluating category performance, identifying customer demand patterns, and assessing opportunities for category growth.

**Seller operations:** Order processing time and delivery outcomes offer complementary measures for monitoring fulfillment efficiency and identifying potential operational improvements.

**Delivery reliability:** The substantial difference in review scores across delivery outcomes highlights the importance of monitoring delivery performance as part of the overall customer experience.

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
```

## Dataset

The project uses the [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce), publicly available on Kaggle.

The dataset contains marketplace transaction records covering orders, customers, products, sellers, payments, and customer reviews.
