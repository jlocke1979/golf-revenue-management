# Package index

## Supply and Capacity

Daylight and tee-sheet capacity, utilization, and the standardized
course tables. A title ending in (Dobson) reads the City of Mesa
extract. A title ending in (Peoria) is the Peoria rate card, not Dobson
Ranch. Those marks are used in every section. A title without a mark is
general-purpose, follows the golfops daily schema, or is synthetic.
course_capacity() and daily_utilization() are general tee-sheet tools.
playable_capacity() applies a threshold you state.
summarize_golf_rounds() is the golfops_rounds summary, including
open_daylight_rounds. The four groups organize the reference.

- [`golfops`](https://jlocke1979.github.io/golf-revenue-management/reference/golfops-package.md)
  [`golfops-package`](https://jlocke1979.github.io/golf-revenue-management/reference/golfops-package.md)
  : golfops: Revenue Management Analytics for Golf Courses
- [`apply_operating_capacity()`](https://jlocke1979.github.io/golf-revenue-management/reference/apply_operating_capacity.md)
  : Resolve capacity and operating status for prepared daily rows
- [`audit_golf_rounds()`](https://jlocke1979.github.io/golf-revenue-management/reference/audit_golf_rounds.md)
  : Audit a prepared Dobson Ranch table (Dobson)
- [`course_capacity()`](https://jlocke1979.github.io/golf-revenue-management/reference/course_capacity.md)
  : Daily tee times and player slots from an operating window
- [`course_period()`](https://jlocke1979.github.io/golf-revenue-management/reference/course_period.md)
  : One row per course and period for participation
- [`course_weather()`](https://jlocke1979.github.io/golf-revenue-management/reference/course_weather.md)
  : Optional weather observations or forecast-time weather
- [`daily_utilization()`](https://jlocke1979.github.io/golf-revenue-management/reference/daily_utilization.md)
  : Daily tee-sheet use against a course capacity schedule
- [`dobson_column_names()`](https://jlocke1979.github.io/golf-revenue-management/reference/dobson_column_names.md)
  : Column names in the City of Mesa Dobson Ranch export (Dobson)
- [`dobson_course_period()`](https://jlocke1979.github.io/golf-revenue-management/reference/dobson_course_period.md)
  : Dobson operating rows in the course-period shape (Dobson)
- [`dobson_operating_daily()`](https://jlocke1979.github.io/golf-revenue-management/reference/dobson_operating_daily.md)
  : Daily Dobson Ranch rows used for operating charts and forecasts
  (Dobson)
- [`dobson_rounds`](https://jlocke1979.github.io/golf-revenue-management/reference/dobson_rounds.md)
  : Dobson Ranch golf rounds and realized revenue (Dobson)
- [`dobson_rounds_example()`](https://jlocke1979.github.io/golf-revenue-management/reference/dobson_rounds_example.md)
  : Path to the bundled Dobson Ranch example extract (Dobson)
- [`future_operator_exports()`](https://jlocke1979.github.io/golf-revenue-management/reference/future_operator_exports.md)
  : Names of operator exports that are not yet importers
- [`metric_definitions()`](https://jlocke1979.github.io/golf-revenue-management/reference/metric_definitions.md)
  : Definitions for the participation and revenue metrics
- [`operating_calendar()`](https://jlocke1979.github.io/golf-revenue-management/reference/operating_calendar.md)
  : Optional operating calendar for one course
- [`playable_capacity()`](https://jlocke1979.github.io/golf-revenue-management/reference/playable_capacity.md)
  : Playable capacity from stated time, closures, or an optional weather
  scenario
- [`plot_calendar_day()`](https://jlocke1979.github.io/golf-revenue-management/reference/plot_calendar_day.md)
  : Capacity or utilization for each calendar day
- [`plot_capacity_demand()`](https://jlocke1979.github.io/golf-revenue-management/reference/plot_capacity_demand.md)
  : Capacity, demand, and utilization for each year
- [`plot_daylight_share()`](https://jlocke1979.github.io/golf-revenue-management/reference/plot_daylight_share.md)
  : Daily share of the daylight estimate
- [`plot_seasonal_overlay()`](https://jlocke1979.github.io/golf-revenue-management/reference/plot_seasonal_overlay.md)
  : Plot one seasonal series with a line for each year
- [`plot_utilization_heatmap()`](https://jlocke1979.github.io/golf-revenue-management/reference/plot_utilization_heatmap.md)
  : Calendar heatmap of utilization against resolved capacity
- [`prepare_dobson_rounds()`](https://jlocke1979.github.io/golf-revenue-management/reference/prepare_dobson_rounds.md)
  : Prepare the City of Mesa Dobson Ranch rounds export (Dobson)
- [`prepare_dobson_weather()`](https://jlocke1979.github.io/golf-revenue-management/reference/prepare_dobson_weather.md)
  : Historical weather for the Dobson Ranch operating window (Dobson)
- [`review_dobson_anomalies()`](https://jlocke1979.github.io/golf-revenue-management/reference/review_dobson_anomalies.md)
  : Review the largest Dobson participation and range-revenue days
  (Dobson)
- [`sample_tee_sheet`](https://jlocke1979.github.io/golf-revenue-management/reference/sample_tee_sheet.md)
  : Synthetic municipal tee sheet
- [`seasonal_overlay_data()`](https://jlocke1979.github.io/golf-revenue-management/reference/seasonal_overlay_data.md)
  : January–December values by year for the operating sample
- [`summarize_golf_rounds()`](https://jlocke1979.github.io/golf-revenue-management/reference/summarize_golf_rounds.md)
  : Summarize participation and revenue for one grain
- [`utilization_calendar()`](https://jlocke1979.github.io/golf-revenue-management/reference/utilization_calendar.md)
  : Calendar of daily utilization, including dates the extract skipped

## Demand and Forecasting

Observed golfer activity and chronological forecasts of recorded rounds.
prepare_demand(), the seasonal baseline, and the linear model are
general. forecast_dobson_rounds() and estimate_observed_activity() read
the Dobson extract. The 2025 holdout band is retrospective.
synthetic_tournament_tickets() is a demonstration series, not Dobson
Ranch. Course marks are explained under Supply and Capacity.

- [`compare_demand_forecasts()`](https://jlocke1979.github.io/golf-revenue-management/reference/compare_demand_forecasts.md)
  : Compare a seasonal baseline with one demand model
- [`course_events()`](https://jlocke1979.github.io/golf-revenue-management/reference/course_events.md)
  : Optional event list documented independently of the rounds file
- [`dobson_rounds_demand()`](https://jlocke1979.github.io/golf-revenue-management/reference/dobson_rounds_demand.md)
  : Dobson Ranch daily rounds as a demand series (Dobson)
- [`estimate_observed_activity()`](https://jlocke1979.github.io/golf-revenue-management/reference/estimate_observed_activity.md)
  : Estimate Dobson rounds and green-fee revenue for specific dates
  (Dobson)
- [`evaluate_forecast()`](https://jlocke1979.github.io/golf-revenue-management/reference/evaluate_forecast.md)
  : Score forecasts against observed outcomes
- [`forecast_demand_model()`](https://jlocke1979.github.io/golf-revenue-management/reference/forecast_demand_model.md)
  : Forecast with one interpretable linear model
- [`forecast_dobson_rounds()`](https://jlocke1979.github.io/golf-revenue-management/reference/forecast_dobson_rounds.md)
  : Compare Dobson Ranch round forecasts on a chronological holdout
  (Dobson)
- [`forecast_seasonal_baseline()`](https://jlocke1979.github.io/golf-revenue-management/reference/forecast_seasonal_baseline.md)
  : Forecast with training means for the same calendar keys
- [`forecast_tournament_tickets()`](https://jlocke1979.github.io/golf-revenue-management/reference/forecast_tournament_tickets.md)
  : Forecast the synthetic tournament with its own model
- [`plot_annual_golfers()`](https://jlocke1979.github.io/golf-revenue-management/reference/plot_annual_golfers.md)
  : Golfers by year
- [`plot_forecast()`](https://jlocke1979.github.io/golf-revenue-management/reference/plot_forecast.md)
  : Plot holdout actuals against both forecasts
- [`plot_monthly_golfers()`](https://jlocke1979.github.io/golf-revenue-management/reference/plot_monthly_golfers.md)
  : Golfers by month
- [`plot_participation()`](https://jlocke1979.github.io/golf-revenue-management/reference/plot_participation.md)
  : Plot rounds or utilization from a summary
- [`prepare_demand()`](https://jlocke1979.github.io/golf-revenue-management/reference/prepare_demand.md)
  : Prepare a demand series for a shared forecast workflow
- [`split_chronological()`](https://jlocke1979.github.io/golf-revenue-management/reference/split_chronological.md)
  : Split a demand series on a date, without shuffling
- [`synthetic_tournament_tickets()`](https://jlocke1979.github.io/golf-revenue-management/reference/synthetic_tournament_tickets.md)
  : Synthetic ticket sales for a hypothetical golf tournament

## Revenue and Pricing

Historical revenue and yield on the golfops_rounds schema, plus posted
rate fences. revenue_per_available_round() divides by the daylight
estimate, not by tee times. peoria_rate_card() and peoria_rate_fences()
are Peoria prices, not Dobson Ranch. Course marks are explained under
Supply and Capacity.

- [`course_revenue()`](https://jlocke1979.github.io/golf-revenue-management/reference/course_revenue.md)
  : Revenue categories for the same course period
- [`dobson_course_revenue()`](https://jlocke1979.github.io/golf-revenue-management/reference/dobson_course_revenue.md)
  : Dobson revenue categories in the course-revenue shape (Dobson)
- [`join_course_revenue()`](https://jlocke1979.github.io/golf-revenue-management/reference/join_course_revenue.md)
  : Attach revenue to participation without adding a month to a day
- [`peoria_rate_card()`](https://jlocke1979.github.io/golf-revenue-management/reference/peoria_rate_card.md)
  : Posted prices from the Peoria rate sheet (Peoria)
- [`peoria_rate_fences()`](https://jlocke1979.github.io/golf-revenue-management/reference/peoria_rate_fences.md)
  : Rate fences on the Peoria posted card (Peoria)
- [`plot_annual_carts()`](https://jlocke1979.github.io/golf-revenue-management/reference/plot_annual_carts.md)
  : Cart rentals by year
- [`plot_annual_revenue()`](https://jlocke1979.github.io/golf-revenue-management/reference/plot_annual_revenue.md)
  : Annual revenue by type
- [`plot_annual_revenue_mix()`](https://jlocke1979.github.io/golf-revenue-management/reference/plot_annual_revenue_mix.md)
  : Annual revenue mix
- [`plot_monthly_carts()`](https://jlocke1979.github.io/golf-revenue-management/reference/plot_monthly_carts.md)
  : Cart rentals by month
- [`plot_revenue()`](https://jlocke1979.github.io/golf-revenue-management/reference/plot_revenue.md)
  : Plot realized revenue per round from a summary
- [`plot_revenue_by_golfers()`](https://jlocke1979.github.io/golf-revenue-management/reference/plot_revenue_by_golfers.md)
  : Daily revenue against golfers
- [`plot_revenue_mix()`](https://jlocke1979.github.io/golf-revenue-management/reference/plot_revenue_mix.md)
  : Dollars per golfer, stacked
- [`plot_revpatr()`](https://jlocke1979.github.io/golf-revenue-management/reference/plot_revpatr.md)
  : RevPATR by year
- [`revenue_per_available_round()`](https://jlocke1979.github.io/golf-revenue-management/reference/revenue_per_available_round.md)
  : Revenue per available round by year
- [`revenue_per_golfer()`](https://jlocke1979.github.io/golf-revenue-management/reference/revenue_per_golfer.md)
  : Revenue per golfer by year
- [`revenue_relationships()`](https://jlocke1979.github.io/golf-revenue-management/reference/revenue_relationships.md)
  : Historical revenue per dollar of green-fee revenue

## Scenarios and Simulations

Inventory valuation, price-volume scenarios, tournament baselines, and
synthetic price associations. value_inventory() and
simulate_price_volume() use assumptions you supply.
estimate_price_elasticity() is ordinary least squares on a
caller-supplied or synthetic table. Course marks are explained under
Supply and Capacity.

- [`aggregate_segment_rounds()`](https://jlocke1979.github.io/golf-revenue-management/reference/aggregate_segment_rounds.md)
  : Round-weighted daily price from segment rows
- [`apply_volume_scenario()`](https://jlocke1979.github.io/golf-revenue-management/reference/apply_volume_scenario.md)
  : Rescale a forecast by an assumed volume change
- [`estimate_price_elasticity()`](https://jlocke1979.github.io/golf-revenue-management/reference/estimate_price_elasticity.md)
  : Estimate a log-log price association
- [`simulate_elasticity_sample()`](https://jlocke1979.github.io/golf-revenue-management/reference/simulate_elasticity_sample.md)
  : Synthetic samples with a known price elasticity
- [`simulate_price_volume()`](https://jlocke1979.github.io/golf-revenue-management/reference/simulate_price_volume.md)
  : Apply a user-specified price and volume scenario
- [`tournament_breakeven()`](https://jlocke1979.github.io/golf-revenue-management/reference/tournament_breakeven.md)
  : Break-even baseline for hosting a course tournament
- [`value_inventory()`](https://jlocke1979.github.io/golf-revenue-management/reference/value_inventory.md)
  : Value unused daylight inventory under stated assumptions
