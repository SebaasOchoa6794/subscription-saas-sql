-- Unpaid invoices that can still be recovered, oldest first.
-- Failed invoices of canceled subscriptions are left out: nobody is retrying those.
USE saas_subscriptions;

SET @as_of = DATE '2025-12-31';

SELECT
    i.invoice_id,
    c.email,
    p.plan_name,
    i.amount,
    i.invoice_date,
    DATEDIFF(@as_of, i.invoice_date) AS days_overdue,
    COUNT(pay.payment_id) AS attempts,
    MAX(pay.attempted_at) AS last_attempt
FROM invoices i
JOIN subscriptions s ON s.subscription_id = i.subscription_id
JOIN customers c ON c.customer_id = s.customer_id
JOIN plans p ON p.plan_id = s.plan_id
LEFT JOIN payments pay ON pay.invoice_id = i.invoice_id
WHERE i.status = 'failed'
  AND s.status = 'past_due'
GROUP BY i.invoice_id, c.email, p.plan_name, i.amount, i.invoice_date
ORDER BY i.invoice_date, i.invoice_id;
