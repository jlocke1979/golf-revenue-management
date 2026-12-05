daily_rows <- function() {
  rounds <- prepare_dobson_rounds(toy_dobson_csv(tempfile(fileext = ".csv")))
  rounds[rounds$grain == "day" & rounds$date >= as.Date("2024-01-02") &
           rounds$date <= as.Date("2024-01-05"), ]
}

test_that("played-day unused capacity matches the floored daylight gap", {
  rows <- daily_rows()
  valued <- value_inventory(rows)
  played <- rows[rows$rounds_played > 0, ]
  played$calendar_year <- 1L
  summary <- summarize_golf_rounds(played, by = "year")

  expect_equal(valued$capacity$unused_daylight_rounds_on_played_days, summary$open_daylight_rounds)
  expect_equal(valued$capacity$unused_daylight_rounds_on_played_days, 120)
  expect_equal(valued$capacity$unused_daylight_rounds_on_zero_round_days, 200)
  expect_equal(valued$capacity$unused_daylight_rounds_in_capture_base, 120)
  expect_equal(valued$capacity$n_above_capacity_days, 1)
  expect_equal(valued$capacity$rounds_above_daylight, 50)
  expect_equal(valued$recorded$rounds_played, 530)
  expect_equal(valued$recorded$green_fee_per_played_round, 50)
  expect_equal(valued$recorded$n_zero_round_days, 1)
  expect_equal(valued$recorded$ancillary_revenue_on_zero_round_days, 500)
  expect_equal(valued$assumptions$ancillary_per_incremental_round, 0)
  expect_gt(valued$recorded$ancillary_per_played_round, 0)
  expect_equal(valued$valuation$incremental_rounds, 0)
  expect_equal(valued$valuation$theoretical_green_fee_value, 6000)
  expect_equal(valued$valuation$potential_facility_revenue_lift, 0)
  expect_match(paste(valued$notes, collapse = " "), "not unmet demand")
  expect_match(paste(valued$notes, collapse = " "), "Cannibalization is not modeled")
  expect_match(paste(valued$notes, collapse = " "), "Incremental operating cost is excluded")
})

test_that("a discount and a stated ancillary rate are applied only to incremental rounds", {
  valued <- value_inventory(
    daily_rows(),
    capture_rate = 0.10,
    green_fee_discount = 0.50,
    ancillary_per_incremental_round = 0
  )
  expect_equal(valued$assumptions$green_fee_yield_reference, 25)
  expect_equal(valued$assumptions$reference_yield_source, "discount_on_historical_yield")
  expect_equal(valued$valuation$incremental_rounds, 12)
  expect_equal(valued$valuation$incremental_green_fee_revenue, 300)
  expect_equal(valued$valuation$incremental_ancillary_revenue, 0)
  expect_equal(valued$valuation$potential_facility_revenue_lift, 300)
  expect_equal(valued$valuation$theoretical_green_fee_value, 3000)

  stated <- value_inventory(
    daily_rows(),
    capture_rate = 0.10,
    include_zero_round_days = TRUE,
    green_fee_yield = 50,
    ancillary_per_incremental_round = 30
  )
  expect_equal(stated$capacity$unused_daylight_rounds_in_capture_base, 320)
  expect_equal(stated$assumptions$reference_yield_source, "stated_yield")
  expect_equal(stated$valuation$incremental_rounds, 32)
  expect_equal(stated$valuation$incremental_green_fee_revenue, 1600)
  expect_equal(stated$valuation$incremental_ancillary_revenue, 960)
  expect_equal(stated$valuation$potential_facility_revenue_lift, 2560)
})

test_that("missing capacity and nonpositive capacity stay out of the capture base", {
  missing_capacity <- daily_rows()
  missing_capacity$rounds_possible[missing_capacity$date == as.Date("2024-01-02")] <- NA
  valued <- value_inventory(missing_capacity)
  expect_equal(valued$capacity$n_missing_capacity_days, 1)
  expect_equal(valued$capacity$unused_daylight_rounds_on_played_days, 20)
  expect_equal(valued$recorded$rounds_played, 530)

  closed <- daily_rows()
  closed$rounds_possible[closed$date == as.Date("2024-01-03")] <- 0
  valued <- value_inventory(closed)
  expect_equal(valued$capacity$n_nonpositive_capacity_days, 1)
  expect_equal(valued$capacity$unused_daylight_rounds_on_played_days, 100)
  expect_equal(valued$recorded$rounds_played, 530)
})

test_that("invalid assumptions and missing revenue are rejected", {
  rows <- daily_rows()
  expect_error(value_inventory(rows, capture_rate = 1.2), class = "golfops_input_error")
  expect_error(value_inventory(rows, capture_rate = -0.1), class = "golfops_input_error")
  expect_error(
    value_inventory(rows, green_fee_yield = 20, green_fee_discount = 0.2),
    class = "golfops_input_error"
  )
  expect_error(value_inventory(rows, green_fee_discount = 1.1), class = "golfops_input_error")
  expect_error(value_inventory(rows, green_fee_yield = -5), class = "golfops_input_error")
  expect_error(
    value_inventory(rows, ancillary_per_incremental_round = -1),
    class = "golfops_input_error"
  )
  expect_error(
    value_inventory(rows, include_zero_round_days = "yes"),
    class = "golfops_input_error"
  )
  rows$green_fee_revenue[1] <- NA
  expect_error(value_inventory(rows), class = "golfops_input_error")
})

test_that("monthly rows are rejected and a zero-round slice needs an explicit yield", {
  rounds <- prepare_dobson_rounds(toy_dobson_csv(tempfile(fileext = ".csv")))
  expect_error(value_inventory(rounds), class = "golfops_input_error")

  zero <- daily_rows()
  zero <- zero[zero$rounds_played == 0, ]
  expect_error(value_inventory(zero, green_fee_discount = 0.5), class = "golfops_input_error")
  valued <- value_inventory(
    zero,
    include_zero_round_days = TRUE,
    green_fee_yield = 10,
    capture_rate = 0.5
  )
  expect_equal(valued$valuation$incremental_rounds, 100)
  expect_equal(valued$valuation$incremental_green_fee_revenue, 1000)
  expect_true(is.na(valued$recorded$green_fee_per_played_round))
})

test_that("Dobson Ranch 2025 matches the audited daylight gap", {
  y2025 <- dobson_operating_daily()
  y2025 <- y2025[y2025$calendar_year == 2025, ]
  valued <- value_inventory(y2025)

  expect_equal(valued$recorded$n_days, 365)
  expect_equal(valued$recorded$n_played_days, 354)
  expect_equal(valued$recorded$n_zero_round_days, 11)
  expect_equal(valued$recorded$rounds_played, 96443)
  expect_equal(valued$capacity$unused_daylight_rounds_on_played_days, 24169)
  expect_equal(valued$capacity$unused_daylight_rounds_on_zero_round_days, 3480)
  expect_equal(valued$capacity$unused_daylight_rounds_in_capture_base, 24169)
  expect_equal(valued$capacity$n_above_capacity_days, 20)
  expect_equal(valued$capacity$rounds_above_daylight, 840)
  expect_equal(valued$capacity$n_missing_capacity_days, 0)
  expect_equal(round(valued$recorded$facility_revenue_per_played_round, 2), 101.99)
  expect_equal(round(valued$recorded$green_fee_per_played_round, 2), 38.94)
  expect_equal(round(valued$recorded$ancillary_per_played_round, 2), 63.06)
  expect_equal(valued$assumptions$ancillary_per_incremental_round, 0)

  half <- value_inventory(
    y2025,
    capture_rate = 0.10,
    green_fee_discount = 0.50
  )
  expect_equal(half$valuation$incremental_rounds, 2416.9)
  expect_equal(round(half$valuation$potential_facility_revenue_lift, 2), 47051.51)

  modest <- value_inventory(
    y2025,
    capture_rate = 0.25,
    green_fee_discount = 0.25,
    ancillary_per_incremental_round = 30
  )
  expect_equal(modest$valuation$incremental_rounds, 6042.25)
  expect_equal(round(modest$valuation$potential_facility_revenue_lift, 2), 357710.67)

  recorded_rate <- value_inventory(
    y2025,
    capture_rate = 0.10,
    ancillary_per_incremental_round = valued$recorded$ancillary_per_played_round
  )
  expect_equal(round(recorded_rate$valuation$incremental_green_fee_revenue, 2), 94103.02)
  expect_equal(round(recorded_rate$valuation$potential_facility_revenue_lift, 2), 246501.02)

  with_zeros <- value_inventory(y2025, include_zero_round_days = TRUE)
  expect_equal(with_zeros$capacity$unused_daylight_rounds_in_capture_base, 27649)

  played <- y2025[y2025$rounds_played > 0, ]
  played$calendar_year <- 1L
  summary <- summarize_golf_rounds(played, by = "year")
  expect_equal(
    valued$capacity$unused_daylight_rounds_on_played_days,
    summary$open_daylight_rounds
  )
})
