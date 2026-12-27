# NYC Flight Delays in SQL

What makes flights out of New York late? I used PostgreSQL to analyze 435,352 real flights from JFK, LaGuardia and Newark in 2023.

**Built with:** PostgreSQL 16, GitHub Actions, and Claude

## What I found

A flight counts as late if it arrives 15 or more minutes after schedule.

| Question | Answer |
| :--- | :--- |
| When should you fly? | Early. 11% of flights scheduled in the 6 AM hour were late, compared with 31% in the 8 PM hour |
| Which airline was late most often? | Frontier, at 37.6%. That was 15 points worse than the average for the same routes and months |
| When was it worst? | Late June through July. In the week of June 26, 17% of flights were cancelled |
| Do delays carry over? | Yes. After a plane left New York 60+ minutes late, its next New York departure that day left late 78% of the time, compared with 21% after an on-time one |
| Does low visibility matter? | Yes. When visibility was under 10 miles, cancellations were about twice as common |

These are patterns in the data and don't prove what caused each delay.

## A data problem I had to solve

Flight times are recorded in New York time, but weather times are in UTC. Joining them directly matches each flight to weather from 4 or 5 hours off. I convert between time zones in the join, which also handles daylight saving changes. See `sql/03_clean.sql` and `sql/06_weather.sql`.

## Files

| File | What it shows |
| :--- | :--- |
| `sql/01_schema.sql` | Staging and clean tables, keys, constraints |
| `sql/02_load.sql` | Loading CSV files |
| `sql/03_clean.sql` | Converting times, labeling cancelled flights |
| `sql/04_airlines_and_routes.sql` | Fair airline comparison, worst routes |
| `sql/05_time_patterns.sql` | Time of day, percentiles, moving averages |
| `sql/06_weather.sql` | Joining flights to hourly weather |
| `sql/07_knock_on_delays.sql` | Following one plane through the day with `LAG` |
| `sql/08_performance.sql` | `EXPLAIN ANALYZE` before and after an index |
| `sql/09_tests.sql` | Data checks that fail the run if something is wrong |

## Run it

**See the results without installing anything:** open the **Actions** tab, choose the latest run, and expand "Run every SQL file in order".

**Run it locally** on Mac or Linux with PostgreSQL installed:

```bash
createdb flights
for f in sql/*.sql; do psql -d flights -v ON_ERROR_STOP=1 -f "$f"; done
```

## Data

The flight records come from the US Bureau of Transportation Statistics, through the CC0-licensed [nycflights23](https://github.com/moderndive/nycflights23) package. Details are in [`data/README.md`](data/README.md).
