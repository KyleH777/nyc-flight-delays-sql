-- Q3. What time of day should you fly?
-- Skills: date parts, percentiles
SELECT EXTRACT(HOUR FROM sched_dep)::int AS hour,
       COUNT(*) AS flights,
       ROUND(100 * AVG((arr_delay >= 15)::int), 1) AS late_pct,
       PERCENTILE_CONT(0.9) WITHIN GROUP (ORDER BY arr_delay) AS p90_delay_min
FROM flights
WHERE status = 'completed'
GROUP BY 1
HAVING COUNT(*) >= 1000
ORDER BY 1;

-- Q4. Which weeks were the worst, and how far above normal were they?
-- Skills: moving average over earlier rows
-- "Disrupted" means late or cancelled. Weeks start on Monday.
WITH weekly AS (
    SELECT date_trunc('week', sched_dep)::date AS week_start,
           COUNT(*) AS flights,
           100.0 * COUNT(*) FILTER (WHERE status = 'cancelled') / COUNT(*) AS cancelled_pct,
           100.0 * COUNT(*) FILTER (WHERE status = 'cancelled' OR arr_delay >= 15)
               / COUNT(*) AS disrupted_pct
    FROM flights
    GROUP BY 1
    HAVING COUNT(DISTINCT sched_dep::date) = 7
),
compared AS (
    SELECT *,
           AVG(disrupted_pct) OVER (
               ORDER BY week_start ROWS BETWEEN 4 PRECEDING AND 1 PRECEDING
           ) AS prior_4_week_avg
    FROM weekly
)
SELECT week_start, flights,
       ROUND(cancelled_pct, 1) AS cancelled_pct,
       ROUND(disrupted_pct, 1) AS disrupted_pct,
       ROUND(prior_4_week_avg, 1) AS prior_4_week_avg
FROM compared
ORDER BY compared.disrupted_pct DESC
LIMIT 5;
