CREATE DATABASE IF NOT EXISTS saas_subscriptions;
USE saas_subscriptions;

CREATE TABLE customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100),
    email VARCHAR(150),
    created_at DATE
);

CREATE TABLE plans (
    plan_id INT PRIMARY KEY AUTO_INCREMENT,
    plan_name VARCHAR(50),
    price DECIMAL(10,2),
    billing_cycle ENUM('monthly', 'yearly')
);

CREATE TABLE subscriptions (
    subscription_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT,
    plan_id INT,
    status ENUM('active', 'past_due', 'canceled'),
    started_at DATE,
    ended_at DATE,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (plan_id) REFERENCES plans(plan_id)
);

CREATE TABLE invoices (
    invoice_id INT PRIMARY KEY AUTO_INCREMENT,
    subscription_id INT,
    amount DECIMAL(10,2),
    invoice_date DATE,
    status ENUM('paid', 'failed'),
    FOREIGN KEY (subscription_id) REFERENCES subscriptions(subscription_id)
);

CREATE TABLE payments (
    payment_id INT PRIMARY KEY AUTO_INCREMENT,
    invoice_id INT,
    paid_at DATE,
    method VARCHAR(50),
    status ENUM('successful', 'failed'),
    FOREIGN KEY (invoice_id) REFERENCES invoices(invoice_id)
);
