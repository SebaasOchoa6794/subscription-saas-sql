-- Annual recurring revenue (ARR) from active subscriptions, by plan.
-- Monthly plans count 12 times; yearly plans count once.
USE saas_subscriptions;

SELECT
    COALESCE(p.plan_name, 'TOTAL') AS plan_name,
    COUNT(*) AS subscriptions,
    SUM(CASE p.billing_cycle
            WHEN 'yearly' THEN p.price
            ELSE p.price * 12
        END) AS arr
FROM subscriptions s
JOIN plans p ON p.plan_id = s.plan_id
WHERE s.status = 'active'
GROUP BY p.plan_name WITH ROLLUP;
