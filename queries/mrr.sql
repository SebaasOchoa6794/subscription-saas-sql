-- Monthly recurring revenue (MRR).
-- Yearly plans count as 1/12 of their price.
-- past_due is shown separately: that money is at risk, not secured.
USE saas_subscriptions;

SELECT
    s.status,
    COUNT(*) AS subscriptions,
    ROUND(SUM(CASE p.billing_cycle
                  WHEN 'yearly' THEN p.price / 12
                  ELSE p.price
              END), 2) AS mrr
FROM subscriptions s
JOIN plans p ON p.plan_id = s.plan_id
WHERE s.status IN ('active', 'past_due')
GROUP BY s.status
ORDER BY s.status;
