-- Active subscriptions with their customer and plan, newest first.
USE saas_subscriptions;

SELECT
    s.subscription_id,
    c.full_name,
    c.email,
    p.plan_name,
    p.billing_cycle,
    s.started_at
FROM subscriptions s
JOIN customers c ON c.customer_id = s.customer_id
JOIN plans p ON p.plan_id = s.plan_id
WHERE s.status = 'active'
ORDER BY s.started_at DESC, s.subscription_id DESC;
