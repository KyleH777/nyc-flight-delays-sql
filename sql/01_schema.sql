-- Tables for one year of flights leaving New York's three main airports.
DROP TABLE IF EXISTS flights, weather, airports, airlines, stg_flights, stg_weather CASCADE;

CREATE TABLE airlines (
    carrier TEXT PRIMARY KEY,
    name    TEXT NOT NULL
);

CREATE TABLE airports (
    faa  TEXT PRIMARY KEY,
    name TEXT NOT NULL
);

-- Staging tables hold the files exactly as they arrive.
-- Times come in as numbers, so 5:07 PM is 1707.
CREATE TABLE stg_flights (
    flight_date    DATE,
    carrier        TEXT,
    flight         INT,
    tailnum        TEXT,
    origin         TEXT,
    dest           TEXT,
    sched_dep_time INT,
    dep_time       INT,
    dep_delay      INT,
    sched_arr_time INT,
    arr_time       INT,
    arr_delay      INT,
    air_time       INT,
    distance       INT
);

CREATE TABLE stg_weather (
    origin       TEXT,
    observed_utc TIMESTAMP,
    temp_f       NUMERIC,
    wind_mph     NUMERIC,
    visibility   NUMERIC
);

-- Clean tables used by every analysis
CREATE TABLE flights (
    flight_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    carrier   TEXT NOT NULL REFERENCES airlines (carrier),
    flight    INT NOT NULL,
    tailnum   TEXT,
    origin    TEXT NOT NULL REFERENCES airports (faa),
    dest      TEXT NOT NULL REFERENCES airports (faa),
    sched_dep TIMESTAMP NOT NULL,   -- New York local time
    dep_delay INT,                  -- minutes, negative means early
    arr_delay INT,
    distance  INT NOT NULL CHECK (distance > 0),
    status    TEXT NOT NULL CHECK (status IN ('completed', 'cancelled', 'no_arrival'))
);

CREATE TABLE weather (
    origin        TEXT NOT NULL REFERENCES airports (faa),
    observed_hour TIMESTAMPTZ NOT NULL,
    temp_f        NUMERIC,
    wind_mph      NUMERIC,
    visibility    NUMERIC,          -- miles
    PRIMARY KEY (origin, observed_hour)
);
