-- How much does an index help when looking up one route?
-- Compare the scan type and execution time in the two plans.
DROP INDEX IF EXISTS idx_flights_route;

EXPLAIN ANALYZE
SELECT AVG(arr_delay) FROM flights WHERE origin = 'JFK' AND dest = 'SEA';

-- INCLUDE stores arr_delay in the index, so the table can be skipped.
CREATE INDEX idx_flights_route ON flights (origin, dest) INCLUDE (arr_delay);
VACUUM ANALYZE flights;

EXPLAIN ANALYZE
SELECT AVG(arr_delay) FROM flights WHERE origin = 'JFK' AND dest = 'SEA';
