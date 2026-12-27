-- Data checks. Any failure stops the run with an error.
DO $$
BEGIN
    ASSERT (SELECT COUNT(*) FROM flights) = 435352,
        'Expected 435,352 flights';
    ASSERT (SELECT COUNT(*) FROM flights) = (SELECT COUNT(*) FROM stg_flights),
        'Cleaning gained or lost flights';
    ASSERT NOT EXISTS (
        SELECT 1 FROM flights
        WHERE sched_dep < '2023-01-01' OR sched_dep >= '2024-01-01'
    ), 'Found a flight outside 2023';
    ASSERT NOT EXISTS (
        SELECT 1 FROM flights
        WHERE (status = 'completed') <> (arr_delay IS NOT NULL)
    ), 'A flight status does not match its arrival data';
    -- At least 95% of flights should find a weather reading
    ASSERT (
        SELECT AVG((w.origin IS NOT NULL)::int)
        FROM flights AS f
        LEFT JOIN weather AS w
          ON w.origin = f.origin
         AND w.observed_hour = date_trunc('hour', f.sched_dep) AT TIME ZONE 'America/New_York'
    ) >= 0.95, 'Too many flights have no weather match';
    RAISE NOTICE 'All data checks passed';
END $$;
