-- Running this file again rebuilds the tables from scratch.
CREATE DATABASE IF NOT EXISTS saas_subscriptions CHARACTER SET utf8mb4;
USE saas_subscriptions;

DROP TABLE IF EXISTS payments, invoices, subscriptions, plans, customers;

CREATE TABLE customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    created_at DATE NOT NULL
);

CREATE TABLE plans (
    plan_id INT PRIMARY KEY AUTO_INCREMENT,
    plan_name VARCHAR(50) NOT NULL UNIQUE,
    price DECIMAL(10,2) NOT NULL,                    -- per billing cycle
    billing_cycle ENUM('monthly', 'yearly') NOT NULL
);

CREATE TABLE subscriptions (
    subscription_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT NOT NULL,
    plan_id INT NOT NULL,
    status ENUM('active', 'past_due', 'canceled') NOT NULL,
    started_at DATE NOT NULL,
    ended_at DATE,                                   -- only set when canceled
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (plan_id) REFERENCES plans(plan_id),
    CHECK ((status = 'canceled') = (ended_at IS NOT NULL)),
    CHECK (ended_at >= started_at)
);

CREATE TABLE invoices (
    invoice_id INT PRIMARY KEY AUTO_INCREMENT,
    subscription_id INT NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    invoice_date DATE NOT NULL,
    status ENUM('paid', 'failed') NOT NULL,
    FOREIGN KEY (subscription_id) REFERENCES subscriptions(subscription_id)
);

-- One row per attempt: an invoice can fail first and be paid on a retry.
CREATE TABLE payments (
    payment_id INT PRIMARY KEY AUTO_INCREMENT,
    invoice_id INT NOT NULL,
    attempted_at DATE NOT NULL,
    method VARCHAR(50) NOT NULL,
    status ENUM('successful', 'failed') NOT NULL,
    FOREIGN KEY (invoice_id) REFERENCES invoices(invoice_id)
);
