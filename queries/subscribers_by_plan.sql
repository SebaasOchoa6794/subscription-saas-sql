SELECT 
    plans.plan_name,
    COUNT(*) AS subscribers
FROM subscriptions
JOIN plans ON subscriptions.plan_id = plans.plan_id
WHERE subscriptions.status = 'active'
GROUP BY plans.plan_name;