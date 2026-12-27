-- Load the raw files. Run from the top folder of the repo.
\copy airlines FROM 'data/airlines.csv' WITH (FORMAT csv, HEADER)
\copy airports FROM 'data/airports.csv' WITH (FORMAT csv, HEADER)
\copy stg_weather FROM 'data/weather.csv' WITH (FORMAT csv, HEADER)
\copy stg_flights FROM 'data/flights_jan_jun.csv' WITH (FORMAT csv, HEADER)
\copy stg_flights FROM 'data/flights_jul_dec.csv' WITH (FORMAT csv, HEADER)
