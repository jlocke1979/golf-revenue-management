# Estimate Dobson rounds and green-fee revenue for specific dates (Dobson)

Uses the same chronological design as
[`forecast_dobson_rounds()`](https://jlocke1979.github.io/golf-revenue-management/reference/forecast_dobson_rounds.md):
a weekday-and-month seasonal mean, and one linear model of observed
rounds on weekday and month. Both are fit on played days before the
holdout. The residual band is the 10th and 90th percentile of eligible
holdout errors. It is an empirical band from that holdout, not a
regression confidence interval, and it is not widened automatically for
a longer horizon. The band uses the whole holdout. A date inside the
holdout therefore uses errors from other holdout days, including later
days. A March date in a 2025 holdout uses the rest of 2025. That band
was not available in March 2025.

## Usage

``` r
estimate_observed_activity(
  dates,
  rounds = NULL,
  holdout_start = as.Date("2025-01-01"),
  holdout_end = as.Date("2025-12-31"),
  role = c("forecast", "retrospective"),
  weather = NULL,
  events = NULL
)
```

## Arguments

- dates:

  Dates to estimate.

- rounds:

  Optional result of
  [`prepare_dobson_rounds()`](https://jlocke1979.github.io/golf-revenue-management/reference/prepare_dobson_rounds.md).

- holdout_start, holdout_end:

  Chronological split used to fit and to build the residual band.

- role:

  `forecast` refuses observed weather. `retrospective` allows it and
  still does not add it to the formula.

- weather:

  Optional
  [`course_weather()`](https://jlocke1979.github.io/golf-revenue-management/reference/course_weather.md)
  table.

- events:

  Optional
  [`course_events()`](https://jlocke1979.github.io/golf-revenue-management/reference/course_events.md)
  table.

## Value

A `golfops_activity_estimate` list.

## Details

Applicability: Dobson Ranch operating days. The outcome is recorded
rounds, not latent demand.

Green-fee revenue is the rounds estimate times realized green-fee yield
on played training days. Yield is a ratio of sums. It is not a posted
price. The band around revenue uses that same yield, so it does not add
a separate yield uncertainty.

Weather is accepted only to enforce a timing rule. Observed weather
cannot be used when `role = "forecast"`. No weather term is added,
because the extract does not include a validated weather series. An
event table is listed beside the date and does not change the number.
