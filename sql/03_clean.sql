-- Turn the raw rows into clean tables.

-- 1. Convert number times (1707) into real timestamps.
-- 2. Label each flight. No departure time means it was cancelled. A departure
--    with no arrival delay means it was diverted or its arrival wasn't recorded.
INSERT INTO flights (carrier, flight, tailnum, origin, dest, sched_dep,
                     dep_delay, arr_delay, distance, status)
SELECT carrier, flight, tailnum, origin, dest,
       flight_date + make_time(sched_dep_time / 100, sched_dep_time % 100, 0),
       dep_delay, arr_delay, distance,
       CASE WHEN dep_time IS NULL THEN 'cancelled'
            WHEN arr_delay IS NULL THEN 'no_arrival'
            ELSE 'completed' END
FROM stg_flights;

-- 3. Weather times are in UTC but flight times are in New York time.
--    Marking them as UTC here lets later joins line up correctly,
--    including across daylight saving changes.
INSERT INTO weather (origin, observed_hour, temp_f, wind_mph, visibility)
SELECT origin, observed_utc AT TIME ZONE 'UTC', temp_f, wind_mph, visibility
FROM stg_weather;

ANALYZE;

SELECT status, COUNT(*) AS flights,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct
FROM flights
GROUP BY status
ORDER BY flights DESC;
