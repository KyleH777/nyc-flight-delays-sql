# Data

Every flight in the source dataset that was scheduled to leave JFK, LaGuardia or Newark in 2023.

| File | Rows | Contents |
| :--- | :--- | :--- |
| `flights.csv.gz` | 435,352 | Scheduled and actual times, delays, routes |
| `weather.csv` | 26,207 | Hourly weather at the three airports |
| `airports.csv` | 1,255 | Airport codes and names |
| `airlines.csv` | 14 | Airline codes and names |

**Source:** the [nycflights23](https://github.com/moderndive/nycflights23) package (CC0 license). Its flight records come from the [US Bureau of Transportation Statistics](https://www.transtats.bts.gov/DL_SelectFields.asp?Table_ID=236).

The package's files were converted to CSV, the year, month and day columns were combined, and columns this project doesn't use were left out.
| `flights_jan_jun.csv` | 222,402 | Scheduled and actual times, delays, routes |
| `flights_jul_dec.csv` | 212,950 | The same columns for July to December |
