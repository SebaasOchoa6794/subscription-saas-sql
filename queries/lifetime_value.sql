SELECT 
    c.full_name,
    SUM(i.amount) AS lifetime_value
FROM customers c
JOIN subscriptions s ON s.customer_id = c.customer_id
JOIN invoices i ON i.subscription_id = s.subscription_id
WHERE i.status = 'paid'
GROUP BY c.customer_id;