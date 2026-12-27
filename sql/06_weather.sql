-- Q5. How much does low visibility hurt?
-- Skills: joining on time across time zones, bucketing
SELECT CASE WHEN w.visibility < 1 THEN '1. under 1 mile'
            WHEN w.visibility < 3 THEN '2. 1 to 3 miles'
            WHEN w.visibility < 10 THEN '3. 3 to 10 miles'
            ELSE '4. 10+ miles' END AS visibility,
       COUNT(*) AS flights,
       ROUND(100.0 * COUNT(*) FILTER (WHERE f.status = 'cancelled') / COUNT(*), 1) AS cancelled_pct,
       ROUND(100.0 * COUNT(*) FILTER (WHERE f.dep_delay >= 15)
             / COUNT(*) FILTER (WHERE f.dep_delay IS NOT NULL), 1) AS late_departure_pct
FROM flights AS f
JOIN weather AS w
  ON w.origin = f.origin
 AND w.observed_hour = date_trunc('hour', f.sched_dep) AT TIME ZONE 'America/New_York'
WHERE w.visibility IS NOT NULL
GROUP BY 1
ORDER BY 1;
