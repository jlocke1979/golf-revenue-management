# 4.2 Synthetic Price Elasticity

``` r

library(golfops)
```

Everything on this page is generated. The samples are not Dobson Ranch,
not the weather file, and not a posted Dobson rate. A coefficient here
is a check of the estimator against a known equation. It is not an
estimate for the course. The Dobson weather associations are in [1.3
Weather and Playable
Capacity](https://jlocke1979.github.io/golf-revenue-management/articles/weather-and-elasticity.md).

[`simulate_price_volume()`](https://jlocke1979.github.io/golf-revenue-management/reference/simulate_price_volume.md)
still applies a volume change typed in by the user. The forecast still
predicts observed rounds from weekday and month. Neither function is a
price elasticity.

## A log-log coefficient is an association

Enz and Canina (2016) regress log rounds on log average daily price,
course characteristics, minimum temperature, precipitation, location
indicators, and a year fixed effect. Their standard errors are clustered
by course. The equation is on page 8 of the Cornell working paper,
<https://hdl.handle.net/1813/72428>. The transaction file is not public.
The fits below are synthetic samples with a known data-generating
process. They do not re-estimate the published coefficients.

[`estimate_price_elasticity()`](https://jlocke1979.github.io/golf-revenue-management/reference/estimate_price_elasticity.md)
uses [`lm()`](https://rdrr.io/r/stats/lm.html). The printed standard
error is the ordinary least-squares standard error. It is not a
clustered standard error. Rows with a missing, zero, or negative rounds
or price value are dropped because a logarithm is defined only for
positive numbers. The fit reports how many rows that removes.

Dobson realized green-fee yield is an average of revenue received. It is
not a posted price, and it mixes whoever played that day. This vignette
does not regress Dobson rounds on that yield.

``` r

coef_row <- function(label, fit) {
  data.frame(
    fit = label,
    elasticity = round(fit$elasticity, 3),
    ols_se = round(fit$std_error, 3),
    conf_low = round(fit$conf_low, 3),
    conf_high = round(fit$conf_high, 3),
    n_used = fit$n_used,
    pct_excluded = fit$pct_excluded,
    stringsAsFactors = FALSE
  )
}
```

## The equation that generated the rows

Price in this sample is independent of the demand shock. The structural
elasticity is -0.8. Weekend, temperature, and precipitation enter the
rounds equation and the fitted equation.

``` r

correct <- simulate_elasticity_sample(
  "correct_specification",
  n_days = 400,
  elasticity = -0.8,
  seed = 457
)
attr(correct, "dgp")
#> [1] "log(price) = 3.2 + 0.25 * weekend + 0.15 * z, with z standard normal and independent of the demand shock."      
#> [2] "log(rounds) = 5.5 + elasticity * log(price) + 0.30 * weekend - 0.02 * (temp_min_c - 16) - 0.05 * precip_mm + e."
#> [3] "e is normal with mean 0 and standard deviation 0.06."
correct_fit <- estimate_price_elasticity(
  correct,
  rounds = "rounds",
  price = "price",
  controls = c("weekend", "temp_min_c", "precip_mm")
)
coef_row("correct specification", correct_fit)
#>                     fit elasticity ols_se conf_low conf_high n_used
#> 1 correct specification     -0.779   0.02   -0.817     -0.74    400
#>   pct_excluded
#> 1            0
```

The estimate is close to -0.8 because the sample was built from that
equation. That is a check of the estimator. It is not evidence about
Dobson Ranch.

## Price set in anticipation of demand

In the next sample the course posts a higher price when it expects more
play. Weekend and temperature are part of that expectation, and so is a
shock that is not returned as a column. The structural elasticity is
still -0.8.

``` r

endogenous <- simulate_elasticity_sample("endogenous_price", elasticity = -0.8, seed = 457)
naive <- estimate_price_elasticity(endogenous, "rounds", "price")
controlled <- estimate_price_elasticity(
  endogenous,
  "rounds",
  "price",
  controls = c("weekend", "temp_min_c")
)
rbind(
  coef_row("naive log-log", naive),
  coef_row("weekend and temperature", controlled)
)
#>                       fit elasticity ols_se conf_low conf_high n_used
#> 1           naive log-log      0.042  0.034   -0.025     0.108    400
#> 2 weekend and temperature     -0.300  0.060   -0.418    -0.182    400
#>   pct_excluded
#> 1            0
#> 2            0
```

The naive coefficient sits near zero. Weekend and temperature move it
toward the structural value of -0.8 and leave it well short of that
value, because the unobserved piece of anticipated demand is still in
the price and in the residual. The controls do not establish a causal
elasticity, and they do not justify a price change.

## Customer mix with constant segment prices

Residents pay 28 and visitors pay 75 on every date. Segment rounds do
not depend on a price term. Visitors are a larger share of play in
winter, so the round-weighted average price and the total rounds can
rise together.

``` r

constant_mix <- simulate_elasticity_sample("segment_mix", seed = 457)
constant_daily <- aggregate_segment_rounds(constant_mix)
mix_fit <- estimate_price_elasticity(
  constant_daily,
  rounds = "rounds",
  price = "price",
  controls = "weekend"
)
coef_row("aggregate average price", mix_fit)
#>                       fit elasticity ols_se conf_low conf_high n_used
#> 1 aggregate average price      1.048  0.014     1.02     1.075    400
#>   pct_excluded
#> 1            0
resident_message <- tryCatch(
  estimate_price_elasticity(
    constant_mix[constant_mix$segment == "resident", ],
    rounds = "rounds",
    price = "price"
  ),
  error = function(e) conditionMessage(e)
)
resident_message
#> [1] "Price does not vary in the rows that remain, so the price coefficient is not identified."
```

The aggregate coefficient is positive. Inside the resident rows the
price does not vary, so the segment fit is refused. The positive number
is the winter mix. It is not a demand curve that slopes up.

## The same mix, with a known negative segment slope

Each segment now has modest price noise that is independent of the
demand shock, and both segments are generated with elasticity -0.8. The
winter shift in visitor share remains. The aggregate price is still the
round-weighted average.

``` r

varied <- simulate_elasticity_sample(
  "segment_mix_price_variation",
  elasticity = -0.8,
  seed = 457
)
resident_fit <- estimate_price_elasticity(
  varied[varied$segment == "resident", ],
  rounds = "rounds",
  price = "price",
  controls = c("weekend", "visitor_index")
)
visitor_fit <- estimate_price_elasticity(
  varied[varied$segment == "visitor", ],
  rounds = "rounds",
  price = "price",
  controls = c("weekend", "visitor_index")
)
varied_daily <- aggregate_segment_rounds(varied)
aggregate_fit <- estimate_price_elasticity(
  varied_daily,
  rounds = "rounds",
  price = "price",
  controls = "weekend"
)
rbind(
  coef_row("resident rows", resident_fit),
  coef_row("visitor rows", visitor_fit),
  coef_row("aggregate average price", aggregate_fit)
)
#>                       fit elasticity ols_se conf_low conf_high n_used
#> 1           resident rows     -0.814  0.017   -0.848    -0.781    400
#> 2            visitor rows     -0.814  0.018   -0.849    -0.778    400
#> 3 aggregate average price      0.620  0.045    0.532     0.709    400
#>   pct_excluded
#> 1            0
#> 2            0
#> 3            0
```

The segment fits stay near -0.8. The aggregate fit does not. A daily
operating extract that contains only total rounds and an average price
is the third row, not the first two. Putting that aggregate coefficient
into
[`simulate_price_volume()`](https://jlocke1979.github.io/golf-revenue-management/reference/simulate_price_volume.md)
would treat a composition pattern as a volume response. The simulator
does not take an elasticity object. The volume change remains an
assumption the user types in.

`visitor_index` is available here because the sample was simulated by
segment. A file of daily totals does not reveal it. Adding it to the
aggregate regression would use a column the operating extract does not
have, and it would still be a statistical control rather than a proof of
causation.

## What this does not settle

``` r

correct_fit$limitations
#> [1] "This is a methodological analogue of Enz and Canina (2016), working paper page 8. It does not re-estimate their published coefficients. Their transaction data are not public."                                                                     
#> [2] "The published equation uses log rounds, log average daily price, course characteristics, minimum temperature in degrees Fahrenheit, precipitation in inches, location indicators, and a year fixed effect."                                         
#> [3] "The standard error and confidence interval are ordinary least-squares statistics from lm(). They are not standard errors clustered by course."                                                                                                      
#> [4] "A column in group is a fixed effect. It does not cluster the standard errors. Course characteristics, weather, location, and year are included only when those columns are named."                                                                  
#> [5] "Rows with missing, zero, or negative rounds or prices are excluded because a logarithm is defined for positive numbers. The excluded share can change the sample when the omitted rows are closures or missing prices."                             
#> [6] "The coefficient is the association in the rows that remain under this specification. It is not a causal price elasticity. It is not a recommendation to change a posted price. A positive coefficient is not evidence that demand rises with price."
#> [7] "Rounds played can be censored at capacity. This fit does not correct for that."                                                                                                                                                                     
#> [8] "An average of prices paid is not a posted rack rate. A shift in customer mix can move that average and total rounds together."                                                                                                                      
#> [9] "A synthetic sample can recover a known coefficient when the data are generated from the fitted equation. That check is not a description of Dobson Ranch. Dobson realized green-fee yield is not a posted price."
```

Rounds observed at a full tee sheet are below the rounds that would have
been demanded. These fits do not correct for that censoring. One
synthetic course, or two customer segments on that course, is not the
80-course panel in the working paper. A positive coefficient, including
the positive signs the working paper reports for parts of its own
sample, is not a recommendation to raise a Dobson Ranch price.
