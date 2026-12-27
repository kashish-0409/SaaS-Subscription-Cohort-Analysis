SHOW VARIABLES LIKE "secure_file_priv";

CREATE DATABASE IF NOT EXISTS saas_analytics;
USE saas_analytics;

-- 1. ACCOUNTS
DROP TABLE IF EXISTS accounts;
CREATE TABLE accounts (
    account_id VARCHAR(50), account_name VARCHAR(100), industry VARCHAR(50),
    country VARCHAR(10), signup_date DATE, referral_source VARCHAR(50),
    plan_tier VARCHAR(50), seats INT, is_trial VARCHAR(10), churn_flag VARCHAR(10)
);
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/ravenstack_accounts.csv'
INTO TABLE accounts FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS;

-- 2. SUBSCRIPTIONS
DROP TABLE IF EXISTS subscriptions;
CREATE TABLE subscriptions (
    subscription_id VARCHAR(50), account_id VARCHAR(50), start_date DATE,
    end_date VARCHAR(50), plan_tier VARCHAR(50), seats INT,
    mrr_amount DECIMAL(10,2), arr_amount DECIMAL(10,2), is_trial VARCHAR(10),
    upgrade_flag VARCHAR(10), downgrade_flag VARCHAR(10), churn_flag VARCHAR(10),
    billing_frequency VARCHAR(50), auto_renew_flag VARCHAR(10)
);
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/ravenstack_subscriptions.csv'
INTO TABLE subscriptions FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS;

-- 3. SUPPORT TICKETS
DROP TABLE IF EXISTS support_tickets;
CREATE TABLE support_tickets (
    ticket_id VARCHAR(50), account_id VARCHAR(50), submitted_at DATETIME,
    closed_at VARCHAR(50), resolution_time_hours DECIMAL(10,2), priority VARCHAR(30),
    first_response_time_minutes INT, satisfaction_score VARCHAR(20), escalation_flag VARCHAR(10)
);
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/ravenstack_support_tickets.csv'
INTO TABLE support_tickets FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS;

-- 4. CHURN EVENTS
DROP TABLE IF EXISTS churn_events;
CREATE TABLE churn_events (
    churn_event_id VARCHAR(50), account_id VARCHAR(50), churn_date DATE,
    reason_code VARCHAR(50), refund_amount_usd DECIMAL(10,2), preceding_upgrade_flag VARCHAR(10),
    preceding_downgrade_flag VARCHAR(10), is_reactivation VARCHAR(10), feedback_text TEXT
);
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/ravenstack_churn_events.csv'
INTO TABLE churn_events FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS;

-- 5. FEATURE USAGE
DROP TABLE IF EXISTS feature_usage;
CREATE TABLE feature_usage (
    usage_id VARCHAR(50), subscription_id VARCHAR(50), usage_date DATE,
    feature_name VARCHAR(100), usage_count INT, usage_duration_secs INT,
    error_count INT, is_beta_feature VARCHAR(10)
);
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/ravenstack_feature_usage.csv'
INTO TABLE feature_usage FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS;

SELECT COUNT(*) AS loaded_subscriptions FROM subscriptions;

USE saas_analytics;

-- Query 1: Monthly Recurring Revenue (MRR) & MoM Growth

WITH monthly_revenue AS (
    SELECT 
        DATE_FORMAT(start_date, '%Y-%m-01') AS revenue_month,
        SUM(mrr_amount) AS total_mrr,
        COUNT(DISTINCT account_id) AS active_accounts
    FROM subscriptions
    WHERE churn_flag = 'False'
    GROUP BY 1
)
SELECT 
    revenue_month,
    active_accounts,
    total_mrr,
    LAG(total_mrr) OVER (ORDER BY revenue_month) AS prev_month_mrr,
    ROUND(((total_mrr - LAG(total_mrr) OVER (ORDER BY revenue_month)) / 
        NULLIF(LAG(total_mrr) OVER (ORDER BY revenue_month), 0)) * 100, 2) AS mom_growth_pct
FROM monthly_revenue
ORDER BY revenue_month;

-- Query 2: User Cohort Retention Matrix

WITH user_cohort AS (
    SELECT account_id, DATE_FORMAT(MIN(start_date), '%Y-%m-01') AS cohort_month
    FROM subscriptions GROUP BY account_id
),
user_activities AS (
    SELECT s.account_id, c.cohort_month,
        TIMESTAMPDIFF(MONTH, c.cohort_month, DATE_FORMAT(s.start_date, '%Y-%m-01')) AS month_number
    FROM subscriptions s JOIN user_cohort c ON s.account_id = c.account_id
)
SELECT cohort_month,
    COUNT(DISTINCT CASE WHEN month_number = 0 THEN account_id END) AS month_0,
    COUNT(DISTINCT CASE WHEN month_number = 1 THEN account_id END) AS month_1,
    COUNT(DISTINCT CASE WHEN month_number = 2 THEN account_id END) AS month_2,
    COUNT(DISTINCT CASE WHEN month_number = 3 THEN account_id END) AS month_3
FROM user_activities GROUP BY cohort_month ORDER BY cohort_month;

-- Query 3: Churn Rate & Support Ticket Impact by Plan Tier
SELECT 
    s.plan_tier,
    COUNT(DISTINCT s.account_id) AS total_users,
    COUNT(DISTINCT ce.account_id) AS churned_users,
    ROUND(COUNT(DISTINCT ce.account_id) * 100.0 / COUNT(DISTINCT s.account_id), 2) AS churn_rate_pct,
    ROUND(AVG(st.ticket_count), 1) AS avg_support_tickets
FROM subscriptions s
LEFT JOIN churn_events ce ON s.account_id = ce.account_id
LEFT JOIN (SELECT account_id, COUNT(*) AS ticket_count FROM support_tickets GROUP BY account_id) st 
    ON s.account_id = st.account_id
GROUP BY s.plan_tier ORDER BY churn_rate_pct DESC;

-- Query 4: Top 20% Revenue Share (Pareto Analysis)

WITH account_ltv AS (
    SELECT account_id, SUM(mrr_amount) AS lifetime_revenue,
        NTILE(5) OVER (ORDER BY SUM(mrr_amount) DESC) AS revenue_quintile
    FROM subscriptions GROUP BY account_id
)
SELECT revenue_quintile, COUNT(account_id) AS account_count,
    SUM(lifetime_revenue) AS segment_revenue,
    ROUND(SUM(lifetime_revenue) * 100.0 / SUM(SUM(lifetime_revenue)) OVER (), 2) AS revenue_share_pct
FROM account_ltv GROUP BY revenue_quintile ORDER BY revenue_quintile;

-- QUERY 5: Top Churn Reasons & Financial Refund Loss (churn_events Table)
SELECT 
    reason_code,
    COUNT(churn_event_id) AS total_churn_events,
    SUM(refund_amount_usd) AS total_refund_loss,
    ROUND(AVG(refund_amount_usd), 2) AS avg_refund
FROM churn_events
GROUP BY reason_code
ORDER BY total_churn_events DESC;

-- QUERY 6: Product Feature Adoption vs. Error Rate (feature_usage Table)

SELECT 
    feature_name,
    SUM(usage_count) AS total_uses,
    SUM(error_count) AS total_errors,
    ROUND(SUM(error_count) * 100.0 / NULLIF(SUM(usage_count), 0), 2) AS error_rate_pct
FROM feature_usage
GROUP BY feature_name
ORDER BY total_uses DESC
LIMIT 10;
