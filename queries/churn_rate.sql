SELECT 
    COUNT(*) AS churned_customers
FROM subscriptions
WHERE status = 'canceled'
AND MONTH(ended_at) = MONTH(CURDATE());
