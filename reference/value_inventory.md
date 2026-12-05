# Value unused daylight inventory under stated assumptions

Records historical rounds and revenue on the daily rows you supply, then
prices the unused portion of estimated capacity. Unused rounds are
[`summarize_golf_rounds()`](https://jlocke1979.github.io/golf-revenue-management/reference/summarize_golf_rounds.md)
`open_daylight_rounds`: each day's `rounds_possible` minus rounds
played, floored at zero, then summed. Applicability: a daily
`golfops_rounds` table. On Dobson Ranch, `rounds_possible` is the city's
daylight estimate, not a tee sheet and not confirmed bookable inventory.

## Usage

``` r
value_inventory(
  data,
  capture_rate = 0,
  green_fee_yield = NULL,
  green_fee_discount = NULL,
  ancillary_per_incremental_round = 0,
  include_zero_round_days = FALSE,
  duplicates = c("abort", "drop_extra", "keep")
)
```

## Arguments

- data:

  Daily `golfops_rounds` rows, already filtered to the days you want to
  value. Monthly rows are rejected.

- capture_rate:

  Share of the unused capture base valued as incremental rounds. From 0
  to 1.

- green_fee_yield:

  Green-fee dollars per incremental round. Omit to use the historical
  played yield, or to apply `green_fee_discount`.

- green_fee_discount:

  Discount off the historical played yield, from 0 to 1. A value of 0.50
  uses half the historical yield.

- ancillary_per_incremental_round:

  Ancillary dollars assumed for each incremental round. This is not the
  historical average unless you pass that average yourself.

- include_zero_round_days:

  Whether zero-round days with positive capacity join the capture base.
  Their daylight total is still not confirmed bookable inventory.

- duplicates:

  Passed to
  [`summarize_golf_rounds()`](https://jlocke1979.github.io/golf-revenue-management/reference/summarize_golf_rounds.md)
  before the rows are valued. `abort` stops on a repeated date.
  `drop_extra` keeps one copy when the copies match. `keep` retains
  every row and will double count.

## Value

A `golfops_inventory` list with `recorded`, `capacity`, `assumptions`,
`valuation`, and `notes`. `recorded` holds historical rounds and
revenue. `capacity$unused_daylight_rounds_on_played_days` is the floored
daylight gap on days with play.
`capacity$unused_daylight_rounds_in_capture_base` is the gap priced
below. `valuation$theoretical_green_fee_value` is that base times the
reference yield. `valuation$incremental_rounds` is the base times
`capture_rate`. `valuation$potential_facility_revenue_lift` adds
incremental green fees and the stated ancillary amount. It is not a
profit.

## Details

The reference green-fee yield is the historical yield on played rounds
unless you pass `green_fee_yield` or `green_fee_discount`. Pass one of
those, not both. A discount of 0.25 prices incremental rounds at 75
percent of the historical yield. Historical ancillary revenue per played
round is reported and is not reused. Incremental ancillary revenue uses
`ancillary_per_incremental_round`, which defaults to 0.

Zero-round days are counted and their daylight rounds are reported. They
enter the capture base only when `include_zero_round_days` is TRUE. Days
with missing or nonpositive capacity stay in the recorded totals and
stay out of capacity. Days above the capacity estimate contribute no
unused rounds, and the rounds above the estimate are not subtracted.

Incremental operating cost is excluded. Cannibalization is not modeled:
incremental rounds are treated as additional. The result is not unmet
demand, lost revenue, or a forecast.

## Examples

``` r
y2025 <- dobson_operating_daily()
y2025 <- y2025[y2025$calendar_year == 2025, ]
value_inventory(y2025, capture_rate = 0.10, green_fee_discount = 0.50)
#> Inventory valuation
#> Recorded history is separate from unused daylight capacity. The valuation applies the assumptions below. It is not unmet demand, lost revenue, or a forecast.
#> 
#> Recorded
#> # A tibble: 1 × 13
#>   n_days n_played_days n_zero_round_days rounds_played green_fee_revenue
#>    <int>         <int>             <int>         <dbl>             <dbl>
#> 1    365           354                11         96443          3755049.
#> # ℹ 8 more variables: ancillary_revenue <dbl>,
#> #   ancillary_revenue_on_played_days <dbl>,
#> #   ancillary_revenue_on_zero_round_days <dbl>, total_revenue <dbl>,
#> #   total_revenue_on_played_days <dbl>, green_fee_per_played_round <dbl>,
#> #   ancillary_per_played_round <dbl>, facility_revenue_per_played_round <dbl>
#> 
#> Capacity
#> # A tibble: 1 × 11
#>   n_days_with_positive_capacity n_missing_capacity_days n_nonpositive_capacity…¹
#>                           <int>                   <int>                    <int>
#> 1                           365                       0                        0
#> # ℹ abbreviated name: ¹​n_nonpositive_capacity_days
#> # ℹ 8 more variables: n_above_capacity_days <int>, rounds_above_daylight <dbl>,
#> #   daylight_capacity_rounds <dbl>,
#> #   unused_daylight_rounds_on_played_days <dbl>,
#> #   unused_daylight_rounds_on_zero_round_days <dbl>,
#> #   unused_daylight_rounds_in_capture_base <dbl>,
#> #   utilization_on_played_days <dbl>, …
#> 
#> Assumptions
#> # A tibble: 1 × 7
#>   capture_rate include_zero_round_days green_fee_yield_historical
#>          <dbl> <lgl>                                        <dbl>
#> 1          0.1 FALSE                                         38.9
#> # ℹ 4 more variables: green_fee_yield_reference <dbl>,
#> #   green_fee_discount <dbl>, reference_yield_source <chr>,
#> #   ancillary_per_incremental_round <dbl>
#> 
#> Valuation
#> # A tibble: 1 × 5
#>   theoretical_green_fee_value incremental_rounds incremental_green_fee_revenue
#>                         <dbl>              <dbl>                         <dbl>
#> 1                     470515.              2417.                        47052.
#> # ℹ 2 more variables: incremental_ancillary_revenue <dbl>,
#> #   potential_facility_revenue_lift <dbl>
#> 
#> - Unused daylight rounds equal rounds_possible minus rounds played on each day, floored at zero, then summed. This is summarize_golf_rounds()$open_daylight_rounds. It is not unmet demand, lost revenue, or a forecast.
#> - Theoretical green-fee value multiplies the capture base by the reference yield. Potential facility-revenue lift is the capture rate applied to that base, plus ancillary revenue at the stated amount per incremental round.
#> - Incremental operating cost is excluded. Potential facility-revenue lift is not profit.
#> - Cannibalization is not modeled. Incremental rounds are treated as additional rounds.
#> - Historical ancillary revenue per played round is the recorded average on days with play. It is not applied to incremental rounds unless you pass that amount as ancillary_per_incremental_round. The default is 0.
#> - Zero-round days are reported and left out of the capture base. Their daylight rounds are not confirmed bookable inventory.
#> - Days above the capacity estimate contribute zero unused rounds. Rounds above the estimate are reported and are not subtracted from unused capacity.
#> - Days with missing or nonpositive capacity remain in the recorded rounds and revenue. They are excluded from capacity and from the capture base.
```
