# SaaS Subscription & Cohort Retention Analysis (MySQL)

## Project Overview
An end-to-end SQL analytics project analysing **5,000+ subscription records**, **500 accounts**, **25,000+ feature usage logs**, **2,000 support tickets**, and **600 churn events** across 5 relational tables in **MySQL 8.0**.

## Key SQL Techniques Used
* **Common Table Expressions (CTEs)** for modular multi-step data transformations
* **Window Functions** (`LAG`, `NTILE`) for Month-over-Month (MoM) MRR growth and Pareto revenue segmentation
* **Cohort Retention Modeling** using `TIMESTAMPDIFF` and conditional aggregation (`CASE WHEN`)
* **Multi-Table Left Joins & Subqueries** linking subscriptions, churn events, and support ticket volume

## Key Business Findings
* **Revenue Concentration (Pareto 80/20):** The top 20% of accounts (Quintile 1) generate **42.79% ($4.85M)** of total recurring revenue.
* **Churn & Plan Tier Analysis:** Basic-tier subscriptions show the highest churn rate at **70.42%** (338 of 480 users), followed closely by Enterprise (**70.35%**) and Pro (**70.04%**), with churned accounts averaging **4.0 support tickets**.
* **Cohort Retention Trend:** 2024 customer cohorts demonstrated stronger early retention, maintaining **54%–61% Month-1 retention** compared to early 2023 cohorts.
* **Primary Churn Drivers & Refund Loss:** Product features emerged as the top churn reason (114 churn events, $1,905.90 in total refunds), followed by support and budget constraints (104 events each).
* **Product Feature Adoption & Reliability:** feature_32 led product adoption with 6,686 total uses, while feature_26 exhibited the highest error rate among top-used features at 6.45% (417 errors).

## Files in Repository
* `saas_cohort_analysis.sql`: Complete SQL queries for MRR growth, cohort retention matrix, churn impact, and Pareto revenue quintiles.
