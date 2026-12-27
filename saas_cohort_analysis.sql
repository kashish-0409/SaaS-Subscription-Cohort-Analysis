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
saas_analytics