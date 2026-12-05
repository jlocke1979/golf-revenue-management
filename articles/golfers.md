# 2.1 Understanding Golfer Activity

``` r

library(golfops)
sample <- dobson_operating_daily()
```

A round in the city file is one golfer who played the course. Someone
who only used the range is not in that count. Range sales are recorded
in dollars. The file has no count of range customers.

``` r

plot_monthly_golfers(sample)
```

![Line chart of golfers by month, from July 2021 through April
2026.](golfers_files/figure-html/monthly-golfers-1.png)

Cart rentals are a count of carts, not a count of golfers. The drop
through 2025 is fewer recorded rentals, not fewer rounds.

``` r

plot_monthly_carts(sample)
```

![Line chart of cart rentals by month. Months with no recorded cart
count are omitted.](golfers_files/figure-html/monthly-carts-1.png)

Annual revenue, the mix, and RevPATR are in [3.1 Understanding Golf
Course
Revenue](https://jlocke1979.github.io/golf-revenue-management/articles/revenue-and-golfers.md).
