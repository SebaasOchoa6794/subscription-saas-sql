-- Revenue collected from each customer so far, across all their subscriptions.
-- This is historical value, not a forecast. Customers who never paid show 0.
USE saas_subscriptions;

SELECT
    c.customer_id,
    c.full_name,
    COUNT(DISTINCT s.subscription_id) AS subscriptions,
    COALESCE(SUM(i.amount), 0) AS lifetime_value
FROM customers c
LEFT JOIN subscriptions s ON s.customer_id = c.customer_id
LEFT JOIN invoices i
       ON i.subscription_id = s.subscription_id
      AND i.status = 'paid'
GROUP BY c.customer_id, c.full_name
ORDER BY lifetime_value DESC, c.customer_id;
