# Golfers by month

One point per calendar month, joined by a line. The value is the sum of
daily rounds. In the city extract a round is one golfer who played the
course. A range-only visit is not included. A month in which every round
count is missing is omitted.

## Usage

``` r
plot_monthly_golfers(data)
```

## Arguments

- data:

  Daily rows from
  [`dobson_operating_daily()`](https://jlocke1979.github.io/golf-revenue-management/reference/dobson_operating_daily.md).

## Value

A ggplot object.
