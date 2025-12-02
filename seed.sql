USE saas_subscriptions;

INSERT INTO customers (full_name, email, created_at) VALUES
('Juan Pérez', 'juan@example.com', '2024-01-10'),
('María Gómez', 'maria@example.com', '2024-02-15'),
('Carlos Ruiz', 'carlos@example.com', '2024-03-05');

INSERT INTO plans (plan_name, price, billing_cycle) VALUES
('Basic', 10.00, 'monthly'),
('Pro', 25.00, 'monthly'),
('Enterprise', 100.00, 'yearly');

INSERT INTO subscriptions (customer_id, plan_id, status, started_at, ended_at) VALUES
(1, 2, 'active', '2024-01-10', NULL),
(2, 1, 'past_due', '2024-02-15', NULL),
(3, 3, 'canceled', '2024-03-05', '2024-04-05');

INSERT INTO invoices (subscription_id, amount, invoice_date, status) VALUES
(1, 25.00, '2024-04-01', 'paid'),
(2, 10.00, '2024-05-01', 'failed'),
(3, 100.00, '2024-03-10', 'paid');

INSERT INTO payments (invoice_id, paid_at, method, status) VALUES
(1, '2024-04-01', 'credit_card', 'successful'),
(2, NULL, 'credit_card', 'failed'),
(3, '2024-03-10', 'bank_transfer', 'successful');
