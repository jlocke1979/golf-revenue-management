#' Value unused daylight inventory under stated assumptions
#'
#' Records historical rounds and revenue on the daily rows you supply, then
#' prices the unused portion of estimated capacity. Unused rounds are
#' [summarize_golf_rounds()] `open_daylight_rounds`: each day's
#' `rounds_possible` minus rounds played, floored at zero, then summed.
#' Applicability: a daily `golfops_rounds` table. On Dobson Ranch,
#' `rounds_possible` is the city's daylight estimate, not a tee sheet and not
#' confirmed bookable inventory.
#'
#' The reference green-fee yield is the historical yield on played rounds
#' unless you pass `green_fee_yield` or `green_fee_discount`. Pass one of
#' those, not both. A discount of 0.25 prices incremental rounds at 75 percent
#' of the historical yield. Historical ancillary revenue per played round is
#' reported and is not reused. Incremental ancillary revenue uses
#' `ancillary_per_incremental_round`, which defaults to 0.
#'
#' Zero-round days are counted and their daylight rounds are reported. They
#' enter the capture base only when `include_zero_round_days` is TRUE. Days
#' with missing or nonpositive capacity stay in the recorded totals and stay
#' out of capacity. Days above the capacity estimate contribute no unused
#' rounds, and the rounds above the estimate are not subtracted.
#'
#' Incremental operating cost is excluded. Cannibalization is not modeled:
#' incremental rounds are treated as additional. The result is not unmet
#' demand, lost revenue, or a forecast.
#'
#' @param data Daily `golfops_rounds` rows, already filtered to the days you
#'   want to value. Monthly rows are rejected.
#' @param capture_rate Share of the unused capture base valued as incremental
#'   rounds. From 0 to 1.
#' @param green_fee_yield Green-fee dollars per incremental round. Omit to use
#'   the historical played yield, or to apply `green_fee_discount`.
#' @param green_fee_discount Discount off the historical played yield, from 0
#'   to 1. A value of 0.50 uses half the historical yield.
#' @param ancillary_per_incremental_round Ancillary dollars assumed for each
#'   incremental round. This is not the historical average unless you pass
#'   that average yourself.
#' @param include_zero_round_days Whether zero-round days with positive
#'   capacity join the capture base. Their daylight total is still not
#'   confirmed bookable inventory.
#' @param duplicates Passed to [summarize_golf_rounds()] before the rows are
#'   valued. `abort` stops on a repeated date. `drop_extra` keeps one copy
#'   when the copies match. `keep` retains every row and will double count.
#' @return A `golfops_inventory` list with `recorded`, `capacity`,
#'   `assumptions`, `valuation`, and `notes`. `recorded` holds historical
#'   rounds and revenue. `capacity$unused_daylight_rounds_on_played_days` is
#'   the floored daylight gap on days with play.
#'   `capacity$unused_daylight_rounds_in_capture_base` is the gap priced
#'   below. `valuation$theoretical_green_fee_value` is that base times the
#'   reference yield. `valuation$incremental_rounds` is the base times
#'   `capture_rate`. `valuation$potential_facility_revenue_lift` adds
#'   incremental green fees and the stated ancillary amount. It is not a
#'   profit.
#' @export
#' @examples
#' y2025 <- dobson_operating_daily()
#' y2025 <- y2025[y2025$calendar_year == 2025, ]
#' value_inventory(y2025, capture_rate = 0.10, green_fee_discount = 0.50)
value_inventory <- function(
    data,
    capture_rate = 0,
    green_fee_yield = NULL,
    green_fee_discount = NULL,
    ancillary_per_incremental_round = 0,
    include_zero_round_days = FALSE,
    duplicates = c("abort", "drop_extra", "keep")) {
  data <- .require_rounds(data)
  duplicates <- match.arg(duplicates)
  .inventory_require_columns(data)
  if (any(data$grain == "month", na.rm = TRUE)) {
    abort(
      "Inventory valuation uses daily rows. Filter out grain == 'month' first.",
      class = "golfops_input_error"
    )
  }
  if (nrow(data) == 0) {
    abort("Inventory valuation needs at least one daily row.", class = "golfops_input_error")
  }
  if (!isTRUE(include_zero_round_days) && !isFALSE(include_zero_round_days)) {
    abort(
      "`include_zero_round_days` must be TRUE or FALSE.",
      class = "golfops_input_error"
    )
  }
  capture_rate <- .inventory_number(capture_rate, "capture_rate")
  if (capture_rate < 0 || capture_rate > 1) {
    abort(
      "`capture_rate` must be from 0 to 1. A rate above 1 would price more rounds than the unused capacity estimate.",
      class = "golfops_input_error"
    )
  }
  ancillary_per_incremental_round <- .inventory_number(
    ancillary_per_incremental_round,
    "ancillary_per_incremental_round"
  )
  if (ancillary_per_incremental_round < 0) {
    abort(
      "`ancillary_per_incremental_round` must be zero or positive.",
      class = "golfops_input_error"
    )
  }
  if (!is.null(green_fee_yield) && !is.null(green_fee_discount)) {
    abort(
      "Pass `green_fee_yield` or `green_fee_discount`, not both.",
      class = "golfops_input_error"
    )
  }
  if (!is.null(green_fee_yield)) {
    green_fee_yield <- .inventory_number(green_fee_yield, "green_fee_yield")
    if (green_fee_yield < 0) {
      abort("`green_fee_yield` must be zero or positive.", class = "golfops_input_error")
    }
  }
  if (!is.null(green_fee_discount)) {
    green_fee_discount <- .inventory_number(green_fee_discount, "green_fee_discount")
    if (green_fee_discount < 0 || green_fee_discount > 1) {
      abort(
        "`green_fee_discount` must be from 0 to 1. Pass `green_fee_yield` to state a dollar yield directly.",
        class = "golfops_input_error"
      )
    }
  }
  if (any(is.na(data$rounds_played)) || any(data$rounds_played < 0)) {
    abort(
      "`rounds_played` must be present and zero or positive on every row.",
      class = "golfops_input_error"
    )
  }
  missing_revenue <- is.na(data$green_fee_revenue) |
    is.na(data$total_revenue) |
    is.na(data$ancillary_revenue)
  if (any(missing_revenue)) {
    abort(
      paste0(
        "Missing green-fee, ancillary, or total revenue on ",
        sum(missing_revenue),
        " row",
        if (sum(missing_revenue) == 1) "" else "s",
        ". Filter those rows out or restore the amounts before valuing inventory."
      ),
      class = "golfops_input_error"
    )
  }

  data <- .resolve_duplicates(data, duplicates)
  data$flag_duplicate_date <- FALSE

  played <- data$rounds_played > 0
  rounds_played <- sum(data$rounds_played)
  rounds_on_played <- sum(data$rounds_played[played])
  green_fee_revenue <- sum(data$green_fee_revenue)
  ancillary_revenue <- sum(data$ancillary_revenue)
  total_revenue <- sum(data$total_revenue)
  green_on_played <- sum(data$green_fee_revenue[played])
  ancillary_on_played <- sum(data$ancillary_revenue[played])
  total_on_played <- sum(data$total_revenue[played])
  historical_yield <- if (rounds_on_played > 0) {
    green_on_played / rounds_on_played
  } else {
    NA_real_
  }
  ancillary_per_played <- if (rounds_on_played > 0) {
    ancillary_on_played / rounds_on_played
  } else {
    NA_real_
  }
  facility_per_played <- if (rounds_on_played > 0) {
    total_on_played / rounds_on_played
  } else {
    NA_real_
  }

  if (is.null(green_fee_yield) && is.na(historical_yield)) {
    abort(
      "These rows have no played rounds, so there is no historical green-fee yield. Pass `green_fee_yield`.",
      class = "golfops_input_error"
    )
  }
  if (is.null(green_fee_yield) && is.null(green_fee_discount)) {
    reference_yield <- historical_yield
    reference_source <- "historical_played_yield"
    discount_used <- 0
  } else if (!is.null(green_fee_discount)) {
    reference_yield <- historical_yield * (1 - green_fee_discount)
    reference_source <- "discount_on_historical_yield"
    discount_used <- green_fee_discount
  } else {
    reference_yield <- green_fee_yield
    reference_source <- "stated_yield"
    discount_used <- NA_real_
  }

  missing_capacity <- is.na(data$rounds_possible) | !is.finite(data$rounds_possible)
  nonpositive_capacity <- !missing_capacity & data$rounds_possible <= 0
  usable <- data[!missing_capacity & !nonpositive_capacity, , drop = FALSE]
  if (nrow(usable) == 0) {
    abort(
      "No row has positive capacity. Missing and nonpositive capacity are excluded from the daylight estimate.",
      class = "golfops_input_error"
    )
  }
  played_usable <- usable[usable$rounds_played > 0, , drop = FALSE]
  zero_usable <- usable[usable$rounds_played == 0, , drop = FALSE]
  sum_played <- .inventory_pool(played_usable)
  sum_zero <- .inventory_pool(zero_usable)

  unused_played <- .inventory_pool_value(sum_played, "open_daylight_rounds")
  unused_zero <- .inventory_pool_value(sum_zero, "open_daylight_rounds")
  played_capacity <- .inventory_pool_value(sum_played, "rounds_possible")
  zero_capacity <- .inventory_pool_value(sum_zero, "rounds_possible")
  capture_base <- if (include_zero_round_days) unused_played + unused_zero else unused_played
  played_rounds_usable <- .inventory_pool_value(sum_played, "rounds_played")
  utilization_played <- if (played_capacity > 0) {
    played_rounds_usable / played_capacity
  } else {
    NA_real_
  }
  utilization_with_zeros <- if ((played_capacity + zero_capacity) > 0) {
    played_rounds_usable / (played_capacity + zero_capacity)
  } else {
    NA_real_
  }

  incremental_rounds <- capture_base * capture_rate
  incremental_green <- incremental_rounds * reference_yield
  incremental_ancillary <- incremental_rounds * ancillary_per_incremental_round

  notes <- c(
    "Unused daylight rounds equal rounds_possible minus rounds played on each day, floored at zero, then summed. This is summarize_golf_rounds()$open_daylight_rounds. It is not unmet demand, lost revenue, or a forecast.",
    "Theoretical green-fee value multiplies the capture base by the reference yield. Potential facility-revenue lift is the capture rate applied to that base, plus ancillary revenue at the stated amount per incremental round.",
    "Incremental operating cost is excluded. Potential facility-revenue lift is not profit.",
    "Cannibalization is not modeled. Incremental rounds are treated as additional rounds.",
    "Historical ancillary revenue per played round is the recorded average on days with play. It is not applied to incremental rounds unless you pass that amount as ancillary_per_incremental_round. The default is 0.",
    if (include_zero_round_days) {
      "Zero-round days are in the capture base. Their daylight rounds are still not confirmed bookable inventory."
    } else {
      "Zero-round days are reported and left out of the capture base. Their daylight rounds are not confirmed bookable inventory."
    },
    "Days above the capacity estimate contribute zero unused rounds. Rounds above the estimate are reported and are not subtracted from unused capacity.",
    "Days with missing or nonpositive capacity remain in the recorded rounds and revenue. They are excluded from capacity and from the capture base."
  )

  structure(
    list(
      recorded = tibble(
        n_days = nrow(data),
        n_played_days = sum(played),
        n_zero_round_days = sum(!played),
        rounds_played = rounds_played,
        green_fee_revenue = green_fee_revenue,
        ancillary_revenue = ancillary_revenue,
        ancillary_revenue_on_played_days = ancillary_on_played,
        ancillary_revenue_on_zero_round_days = sum(data$ancillary_revenue[!played]),
        total_revenue = total_revenue,
        total_revenue_on_played_days = total_on_played,
        green_fee_per_played_round = historical_yield,
        ancillary_per_played_round = ancillary_per_played,
        facility_revenue_per_played_round = facility_per_played
      ),
      capacity = tibble(
        n_days_with_positive_capacity = nrow(usable),
        n_missing_capacity_days = sum(missing_capacity),
        n_nonpositive_capacity_days = sum(nonpositive_capacity),
        n_above_capacity_days = .inventory_pool_value(sum_played, "n_above_capacity_rows"),
        rounds_above_daylight = .inventory_pool_value(sum_played, "rounds_above_daylight"),
        daylight_capacity_rounds = played_capacity + zero_capacity,
        unused_daylight_rounds_on_played_days = unused_played,
        unused_daylight_rounds_on_zero_round_days = unused_zero,
        unused_daylight_rounds_in_capture_base = capture_base,
        utilization_on_played_days = utilization_played,
        utilization_including_zero_round_days = utilization_with_zeros
      ),
      assumptions = tibble(
        capture_rate = capture_rate,
        include_zero_round_days = include_zero_round_days,
        green_fee_yield_historical = historical_yield,
        green_fee_yield_reference = reference_yield,
        green_fee_discount = discount_used,
        reference_yield_source = reference_source,
        ancillary_per_incremental_round = ancillary_per_incremental_round
      ),
      valuation = tibble(
        theoretical_green_fee_value = capture_base * reference_yield,
        incremental_rounds = incremental_rounds,
        incremental_green_fee_revenue = incremental_green,
        incremental_ancillary_revenue = incremental_ancillary,
        potential_facility_revenue_lift = incremental_green + incremental_ancillary
      ),
      notes = notes
    ),
    class = "golfops_inventory"
  )
}

.inventory_require_columns <- function(data) {
  needed <- c(
    "ancillary_revenue",
    "flag_zero_rounds",
    "flag_above_daylight_capacity"
  )
  missing <- setdiff(needed, names(data))
  if (length(missing) > 0) {
    abort(
      paste0(
        "Expected a golfops_rounds table. Missing columns: ",
        paste(missing, collapse = ", ")
      ),
      class = "golfops_input_error"
    )
  }
  invisible(data)
}

.inventory_number <- function(x, name) {
  if (!is.numeric(x) || length(x) != 1 || is.na(x) || !is.finite(x)) {
    abort(
      paste0("`", name, "` must be a single finite number."),
      class = "golfops_input_error"
    )
  }
  x
}

.inventory_pool <- function(data) {
  if (nrow(data) == 0) {
    return(NULL)
  }
  pooled <- data
  pooled$calendar_year <- 1L
  summary <- summarize_golf_rounds(pooled, by = "year", duplicates = "abort")
  if (nrow(summary) != 1) {
    abort(
      "Inventory valuation could not pool the supplied rows into one summary.",
      class = "golfops_input_error"
    )
  }
  summary
}

.inventory_pool_value <- function(summary, column) {
  if (is.null(summary)) {
    return(0)
  }
  value <- summary[[column]]
  if (length(value) != 1 || is.na(value)) {
    abort(
      paste0("`", column, "` was missing from the capacity summary."),
      class = "golfops_input_error"
    )
  }
  value
}

#' @export
print.golfops_inventory <- function(x, ...) {
  cat("Inventory valuation\n")
  cat("Recorded history is separate from unused daylight capacity. The valuation applies the assumptions below. It is not unmet demand, lost revenue, or a forecast.\n\n")
  cat("Recorded\n")
  print(x$recorded)
  cat("\nCapacity\n")
  print(x$capacity)
  cat("\nAssumptions\n")
  print(x$assumptions)
  cat("\nValuation\n")
  print(x$valuation)
  cat("\n")
  cat(paste0("- ", x$notes), sep = "\n")
  invisible(x)
}
