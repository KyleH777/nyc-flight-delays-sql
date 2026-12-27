-- "Late" means arriving 15 or more minutes after schedule.

-- Q1. Which airlines run late most often, and is that fair to them?
-- Skills: CTEs, window average, conditional aggregation
-- Some airlines fly harder routes. vs_same_route compares each flight with
-- the late rate for every airline on that same route in the same month.
WITH scored AS (
    SELECT carrier,
           (arr_delay >= 15)::int AS late,
           AVG((arr_delay >= 15)::int) OVER (
               PARTITION BY origin, dest, date_trunc('month', sched_dep)
           ) AS route_late_rate
    FROM flights
    WHERE status = 'completed'
)
SELECT a.name AS airline,
       COUNT(*) AS flights,
       ROUND(100 * AVG(s.late), 1) AS late_pct,
       ROUND(100 * AVG(s.late - s.route_late_rate), 1) AS vs_same_route
FROM scored AS s
JOIN airlines AS a USING (carrier)
GROUP BY a.name
HAVING COUNT(*) >= 1000
ORDER BY late_pct DESC;

-- Q2. What are the worst 3 destinations from each airport?
-- Skills: ranking within groups, minimum sample size
WITH routes AS (
    SELECT origin, dest,
           COUNT(*) AS flights,
           100 * AVG((arr_delay >= 15)::int) AS late_pct
    FROM flights
    WHERE status = 'completed'
    GROUP BY origin, dest
    HAVING COUNT(*) >= 365
),
ranked AS (
    SELECT *, RANK() OVER (PARTITION BY origin ORDER BY late_pct DESC) AS rnk
    FROM routes
)
SELECT r.origin, r.rnk, r.dest, ap.name AS destination,
       r.flights, ROUND(r.late_pct, 1) AS late_pct
FROM ranked AS r
JOIN airports AS ap ON ap.faa = r.dest
WHERE r.rnk <= 3
ORDER BY r.origin, r.rnk;
