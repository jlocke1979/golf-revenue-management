# 1.3 Weather and Playable Capacity

``` r

library(golfops)
```

[1.1 Course Capacity and
Utilization](https://jlocke1979.github.io/golf-revenue-management/articles/dobson-ranch.md)
compares Dobson Ranch rounds with the city’s daylight estimate. This
page leaves that estimate in place and joins historical weather to the
same days. The weather charts are associations in the observed file. The
synthetic log-log checks are in [4.2 Synthetic Price
Elasticity](https://jlocke1979.github.io/golf-revenue-management/articles/synthetic-price-elasticity.md).

## Weather on the operating dates

Temperature and wind are Phoenix Sky Harbor, GHCND station
`USW00023183`. Local precipitation is the Mesa 4.3 SW CoCoRaHS gauge,
`US1AZMR0260`. The gauge does not report temperature or wind. Airport
precipitation is stored beside the local gauge and is not copied into
it. The files were retrieved from NCEI on 2026-11-19. This vignette
reads the bundled extract.

``` r

weather <- prepare_dobson_weather()
attr(weather, "stations")
#> # A tibble: 5 × 11
#>   role        station_id station_name latitude longitude elevation_m distance_km
#>   <chr>       <chr>      <chr>           <dbl>     <dbl>       <dbl>       <dbl>
#> 1 course      dobson_ra… Dobson Ranc…     33.4     -112.         NA        NA   
#> 2 precipitat… US1AZMR02… MESA 4.3 SW…     33.4     -112.        367.        0.81
#> 3 temperature USW000231… PHOENIX AIR…     33.4     -112.        339.       13.9 
#> 4 wind        USW000231… PHOENIX AIR…     33.4     -112.        339.       13.9 
#> 5 airport_pr… USW000231… PHOENIX AIR…     33.4     -112.        339.       13.9 
#> # ℹ 4 more variables: variables <chr>, coordinate_note <chr>, source_url <chr>,
#> #   retrieved <chr>
attr(weather, "coverage")
#> # A tibble: 6 × 4
#>   variable          n_days n_missing pct_missing
#>   <chr>              <int>     <int>       <dbl>
#> 1 temp_min_c          1765         0        0   
#> 2 temp_max_c          1765         0        0   
#> 3 temp_avg_c          1765         0        0   
#> 4 precip_mm           1765       139        7.88
#> 5 precip_mm_airport   1765         0        0   
#> 6 wind_speed_ms       1765         2        0.11
```

``` r

attr(weather, "decisions")
#>  [1] "Temperature and wind are Phoenix Sky Harbor, GHCND USW00023183."                                             
#>  [2] "The airport station is 13.91 km from the OpenStreetMap centroid of Dobson Ranch."                            
#>  [3] "Local precipitation is MESA 4.3 SW, GHCND US1AZMR0260, a CoCoRaHS gauge."                                    
#>  [4] "The local gauge is 0.81 km from the course centroid. It does not report temperature or wind."                
#>  [5] "Airport precipitation is precip_mm_airport. It is not copied into precip_mm."                                
#>  [6] "Monsoon rain is convective, so the airport gauge can disagree with the course on a single day."              
#>  [7] "temp_avg_c is the average of the daily minimum and maximum. GHCND TAVG is empty for this station and window."
#>  [8] "Units are degrees Celsius, millimeters, and meters per second, converted from GHCND tenths."                 
#>  [9] "A non-blank GHCND quality flag withdraws the value. A measurement flag of T is a trace stored as 0."         
#> [10] "Multiday precipitation totals are not spread across the days they cover."                                    
#> [11] "The NCEI access files were retrieved on 2026-11-19. This function does not download them."                   
#> [12] "The bundled date span is 2021-07-01 through 2026-04-30 and includes 2024-12-10."                             
#> [13] "Local precipitation is missing on 46.7% of the days in 2026 through the end of this file."
```

`temp_avg_c` is the average of the daily minimum and maximum. GHCND did
not publish an average temperature for Sky Harbor on these dates. Units
are degrees Celsius, millimeters, and meters per second. A non-blank
quality flag withdraws the value. A trace is stored as zero. A multiday
accumulation is not assigned to one date. Local precipitation is missing
on 139 of 1,765 days, and the gap is wider in 2026. Monsoon rain is
convective, so the airport total can disagree with the course on a
single day.

Hot days show up in the rounds, not in the capacity denominator. The
daylight estimate is not reduced because the maximum was high. The file
has average wind speed and no wind gust. It has no snowfall column.

``` r

daily <- dobson_operating_daily()
played <- merge(
  daily[daily$rounds_played > 0, c(
    "date", "rounds_played", "month", "weekday", "calendar_year"
  )],
  weather[, c(
    "date", "temp_avg_c", "temp_max_c", "precip_mm", "precip_trace",
    "precip_missing", "wind_speed_ms", "wind_missing"
  )],
  by = "date"
)
played$weekend <- played$weekday %in% c("Saturday", "Sunday")
```

``` r

ggplot2::ggplot(played, ggplot2::aes(temp_avg_c, rounds_played)) +
  ggplot2::geom_point(alpha = 0.25, color = "#3d5c4a") +
  ggplot2::labs(
    x = "Average of daily minimum and maximum temperature (C)",
    y = "Rounds played",
    caption = "Days with at least one round. The cloud is nearly flat. High temperature does not reduce playable capacity."
  )
```

![Played rounds against the average of the daily minimum and maximum
temperature.](weather-and-elasticity_files/figure-html/heat-1.png)

``` r

temp_cor <- stats::cor(played$temp_avg_c, played$rounds_played)
temp_fit <- stats::lm(
  rounds_played ~ temp_avg_c + month + weekend + calendar_year,
  played
)
played$temp_sq <- played$temp_avg_c^2
temp_curve <- stats::lm(
  rounds_played ~ temp_avg_c + temp_sq + month + weekend + calendar_year,
  played
)
played$hot <- played$temp_max_c >= 40
hot_fit <- stats::lm(
  rounds_played ~ hot + month + weekend + calendar_year,
  played
)
temp_rows <- data.frame(
  contrast = c(
    "Raw correlation, average temperature and rounds",
    "Rounds per degree C, after month, weekend, and a linear year",
    "Days with a maximum of 40 C or more, same controls"
  ),
  estimate = c(
    temp_cor,
    unname(stats::coef(temp_fit)[["temp_avg_c"]]),
    unname(stats::coef(hot_fit)[["hotTRUE"]])
  ),
  std_error = c(
    NA_real_,
    summary(temp_fit)$coefficients["temp_avg_c", "Std. Error"],
    summary(hot_fit)$coefficients["hotTRUE", "Std. Error"]
  ),
  n = c(nrow(played), nrow(played), sum(played$hot)),
  stringsAsFactors = FALSE
)
temp_rows
#>                                                       contrast    estimate
#> 1              Raw correlation, average temperature and rounds   0.0603154
#> 2 Rounds per degree C, after month, weekend, and a linear year   0.3939335
#> 3           Days with a maximum of 40 C or more, same controls -14.3765945
#>   std_error    n
#> 1        NA 1708
#> 2 0.3477413 1708
#> 3 4.1096905  438
```

The raw correlation is about 0.06. A straight line, after month,
weekend, and a linear year, is about 0.4 rounds per degree. Adding a
squared term raises the fit’s R-squared from 0.265 to 0.290. Days whose
maximum reaches 40 C are common in this file, 438 played days, and those
days have about 14 fewer rounds after the same calendar controls. That
is an association. The daily average does not say whether the heat fell
during playing hours, and it is not a change in Rounds Possible.

## Rainfall and rounds

Local precipitation is missing on 137 of the 1,708 played days,
including much of 2026. Traces are stored as zero and counted on their
own. A multiday accumulation is not assigned to one date. The bars use
the days the local gauge reported.

``` r

rain <- played[!played$precip_missing, ]
rain$category <- ifelse(
  rain$precip_trace, "Trace",
  ifelse(rain$precip_mm == 0, "None",
    ifelse(rain$precip_mm < 1, "Under 1 mm",
      ifelse(rain$precip_mm < 5, "1 to under 5 mm", "5 mm or more")))
)
rain$category <- factor(
  rain$category,
  levels = c("None", "Trace", "Under 1 mm", "1 to under 5 mm", "5 mm or more")
)
rain_summary <- do.call(rbind, lapply(split(rain, rain$category), function(block) {
  data.frame(
    category = block$category[1],
    n = nrow(block),
    mean_rounds = mean(block$rounds_played),
    stringsAsFactors = FALSE
  )
}))
rain_summary$label <- paste0("n = ", rain_summary$n)
ggplot2::ggplot(rain_summary, ggplot2::aes(category, mean_rounds)) +
  ggplot2::geom_col(fill = "#3d5c4a", width = 0.72) +
  ggplot2::geom_text(
    ggplot2::aes(label = label),
    vjust = -0.4,
    size = 3.2
  ) +
  ggplot2::scale_y_continuous(expand = ggplot2::expansion(mult = c(0, 0.12))) +
  ggplot2::labs(
    x = "Local precipitation",
    y = "Mean rounds played",
    caption = "Played days with a local observation. A daily total is not rain during the tee sheet. Means are not adjusted for season or weekday."
  ) +
  ggplot2::theme(
    plot.background = ggplot2::element_rect(fill = "white", colour = NA),
    plot.caption = ggplot2::element_text(size = 8, colour = "grey30")
  )
```

![Mean rounds on played days by local precipitation category, with the
number of days on each
bar.](weather-and-elasticity_files/figure-html/rain-1.png)

``` r

rain$wet <- !rain$precip_trace & rain$precip_mm > 0
rain$heavy <- rain$precip_mm >= 5
wet_fit <- stats::lm(
  rounds_played ~ wet + month + weekend + calendar_year,
  rain
)
heavy_fit <- stats::lm(
  rounds_played ~ heavy + month + weekend + calendar_year,
  rain
)
rain_rows <- data.frame(
  contrast = c(
    "Wet day, more than a trace",
    "5 mm or more"
  ),
  rounds = c(
    unname(stats::coef(wet_fit)[["wetTRUE"]]),
    unname(stats::coef(heavy_fit)[["heavyTRUE"]])
  ),
  std_error = c(
    summary(wet_fit)$coefficients["wetTRUE", "Std. Error"],
    summary(heavy_fit)$coefficients["heavyTRUE", "Std. Error"]
  ),
  n_days = c(sum(rain$wet), sum(rain$heavy)),
  n_compared = c(nrow(rain), nrow(rain)),
  stringsAsFactors = FALSE
)
rain_rows
#>                     contrast    rounds std_error n_days n_compared
#> 1 Wet day, more than a trace -21.59905  4.111951    149       1571
#> 2               5 mm or more -36.16768  6.778599     50       1571
```

The raw bars are not the whole comparison. After month, weekend, and a
linear year, a wet day is associated with about -22 rounds and a day of
5 mm or more with about -36. The heavier bin has 50 played days. Both
figures are associations. A storm overnight and a storm at noon are the
same daily total in this file.

Average wind, in meters per second, has the same kind of association and
a weaker chart. After month, weekend, and a linear year, the coefficient
is about -5.0 rounds per meter per second, on 1,706 played days. Only 15
of those days reach 6 m/s. Gusts are not in the extract, so this page
does not add a wind chart.

## Playable capacity

Theoretical capacity is the column passed in. Here that column is the
city’s daylight estimate. A stated loss of hours reduces it in
proportion to daylight hours. Those hours are a statement in the table.
A daily rain total does not produce them.

``` r

stated <- data.frame(
  date = as.Date("2024-07-01"),
  rounds_possible = 240,
  daylight_hours = 14,
  unavailable_hours = 3
)
playable_capacity(
  stated,
  unavailable_hours = "unavailable_hours",
  daylight_hours = "daylight_hours"
)
#> Playable capacity
#> - theoretical_capacity is the capacity column passed into this function. course_capacity() and rounds_possible are not modified.
#> - High temperature does not reduce playable capacity. Temperature can be compared with rounds when the question is demand.
#> - Unavailable hours reduce theoretical capacity in proportion to daylight hours. The hours are a statement in the table. They are not calculated from precipitation, wind, or temperature.
#> - A stated fraction is applied as given. It is not inferred from a daily weather total.
#> 
#> # A tibble: 1 × 8
#>   date       theoretical_capacity playable_capacity unavailable_fraction_applied
#>   <date>                    <dbl>             <dbl>                        <dbl>
#> 1 2024-07-01                  240              189.                        0.214
#> # ℹ 4 more variables: unavailable_hours_stated <dbl>, restriction <chr>,
#> #   restriction_source <chr>, weather_assumption_met <lgl>
```

Three hours out of fourteen removes 3/14 of the 240-round estimate. That
proportion is the assumption. It is not a tee sheet.

A caller can mark a day closed. That label sets playable capacity to
zero and records `observed_closure`. The label is the caller’s
statement. The Dobson extract does not provide one. Earlier drafts of
this vignette passed the October zero-round dates in as that statement.
This page no longer does. Those dates stay zero-round days of unknown
status, and this example uses the one-day table above rather than the
Dobson history.

``` r

marked <- playable_capacity(
  stated,
  calendar = operating_calendar(date = as.Date("2024-07-01"), status = "closed")
)
marked[, c("date", "playable_capacity", "restriction_source")]
#> Playable capacity
#> - theoretical_capacity is the capacity column passed into this function. course_capacity() and rounds_possible are not modified.
#> - High temperature does not reduce playable capacity. Temperature can be compared with rounds when the question is demand.
#> - Unavailable hours reduce theoretical capacity in proportion to daylight hours. The hours are a statement in the table. They are not calculated from precipitation, wind, or temperature.
#> - A stated fraction is applied as given. It is not inferred from a daily weather total.
#> - A calendar status of closed sets playable capacity to zero. That label is the caller's observed closure.
#> 
#> # A tibble: 1 × 3
#>   date       playable_capacity restriction_source
#>   <date>                 <dbl> <chr>             
#> 1 2024-07-01                 0 observed_closure
```

A precipitation threshold is a different call and a different claim. At
10 mm or more, the day is treated as fully unavailable. Lost hours stay
missing. The label is `weather_assumption`, not `observed_closure`.

``` r

rainy <- playable_capacity(daily, weather = weather, precip_unplayable_mm = 10)
table(rainy$restriction_source)
#> 
#>               none weather_assumption    weather_missing 
#>               1597                 29                138
```

Days the local gauge missed stay missing under that scenario. They are
not filled with the airport total unless the caller names
`precip_mm_airport`. High temperature is not a threshold.
