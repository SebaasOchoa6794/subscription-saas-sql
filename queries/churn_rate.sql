-- Monthly subscription churn for the 12 months up to the snapshot date.
-- churn % = subscriptions canceled during the month / subscriptions open when it began
-- A subscription that starts and ends inside the same month is in neither number.
USE saas_subscriptions;

SET @as_of = DATE '2025-12-31';

WITH RECURSIVE months AS (
    SELECT CAST(DATE_FORMAT(@as_of, '%Y-%m-01') AS DATE) - INTERVAL 11 MONTH AS month_start
    UNION ALL
    SELECT month_start + INTERVAL 1 MONTH
    FROM months
    WHERE month_start + INTERVAL 1 MONTH <= @as_of
)
SELECT
    DATE_FORMAT(m.month_start, '%Y-%m') AS month,
    COUNT(s.subscription_id) AS open_at_start,
    COUNT(CASE WHEN s.ended_at < m.month_start + INTERVAL 1 MONTH THEN 1 END) AS canceled,
    ROUND(100 * COUNT(CASE WHEN s.ended_at < m.month_start + INTERVAL 1 MONTH THEN 1 END)
              / NULLIF(COUNT(s.subscription_id), 0), 1) AS churn_pct
FROM months m
LEFT JOIN subscriptions s
       ON s.started_at < m.month_start
      AND (s.ended_at IS NULL OR s.ended_at >= m.month_start)
GROUP BY m.month_start
ORDER BY m.month_start;
