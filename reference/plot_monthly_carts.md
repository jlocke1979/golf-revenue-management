# Cart rentals by month

One point per calendar month, joined by a line. The value is the sum of
daily cart rentals. A month in which every cart count is missing is
omitted rather than drawn as zero.

## Usage

``` r
plot_monthly_carts(data)
```

## Arguments

- data:

  Daily rows from
  [`dobson_operating_daily()`](https://jlocke1979.github.io/golf-revenue-management/reference/dobson_operating_daily.md).

## Value

A ggplot object.
