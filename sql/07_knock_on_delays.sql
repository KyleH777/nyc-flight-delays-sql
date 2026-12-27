-- Q6. When a plane leaves New York late, is its next New York departure
--     that day late too?
-- Skills: LAG across rows for the same aircraft
WITH legs AS (
    SELECT dep_delay,
           LAG(dep_delay) OVER (
               PARTITION BY tailnum, sched_dep::date
               ORDER BY sched_dep, flight_id
           ) AS previous_delay
    FROM flights
    WHERE tailnum IS NOT NULL
      AND dep_delay IS NOT NULL
)
SELECT CASE WHEN previous_delay < 15 THEN '1. on time'
            WHEN previous_delay < 60 THEN '2. 15 to 59 min late'
            ELSE '3. 60+ min late' END AS previous_departure,
       COUNT(*) AS next_departures,
       ROUND(100 * AVG((dep_delay >= 15)::int), 1) AS next_late_pct
FROM legs
WHERE previous_delay IS NOT NULL
GROUP BY 1
ORDER BY 1;
