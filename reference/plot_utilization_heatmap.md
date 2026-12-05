# Calendar heatmap of utilization against resolved capacity

Applicability: Dobson operating days. This draws one cell per day. It
does not draw the month-by-weekday summary in the
operational-opportunities vignette. That summary is a separate chart of
pooled cells.

## Usage

``` r
plot_utilization_heatmap(data, calendar = NULL, layout = c("month", "weekday"))
```

## Arguments

- data:

  Daily rows from
  [`dobson_operating_daily()`](https://jlocke1979.github.io/golf-revenue-management/reference/dobson_operating_daily.md).

- calendar:

  Optional
  [`operating_calendar()`](https://jlocke1979.github.io/golf-revenue-management/reference/operating_calendar.md).

- layout:

  `month` puts the day of the month on the horizontal axis. `weekday`
  uses a Monday-through-Sunday calendar, one week per row.

## Value

A ggplot object.

## Details

Each panel is a year. Fill is ColorBrewer's colorblind-safe PRGn
palette, reversed so green is below the median played day and purple is
above it, including days above 100 percent. The light color is that
median. Each hue is spaced in equal steps of utilization. Missing dates,
confirmed closures, and zero-round days of unknown status are drawn off
that scale. A cross marks a day above 120 percent.
