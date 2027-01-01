-- Active subscriptions per plan. Plans with none still appear, with 0.
USE saas_subscriptions;

SELECT
    p.plan_name,
    p.billing_cycle,
    COUNT(s.subscription_id) AS subscribers
FROM plans p
LEFT JOIN subscriptions s
       ON s.plan_id = p.plan_id
      AND s.status = 'active'
GROUP BY p.plan_id, p.plan_name, p.billing_cycle
ORDER BY subscribers DESC;
