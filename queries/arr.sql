SELECT SUM(price) * 12 AS ARR
FROM subscriptions s
JOIN plans p ON s.plan_id = p.plan_id
WHERE s.status = 'active' AND p.billing_cycle = 'monthly';
