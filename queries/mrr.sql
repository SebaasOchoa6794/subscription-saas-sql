SELECT 
    SUM(plans.price) AS MRR
FROM subscriptions
JOIN plans ON subscriptions.plan_id = plans.plan_id
WHERE subscriptions.status = 'active'
AND plans.billing_cycle = 'monthly';
