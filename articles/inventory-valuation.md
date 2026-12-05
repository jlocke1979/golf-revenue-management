# 4.1 Inventory Valuation and Business Opportunities

## Valuing Golf Inventory

A course can look back at a season and see rounds that the daylight
estimate allowed and that nobody played. Pricing that gap is a scenario,
not a measurement of golfers who were turned away. Three judgments have
to be made before the arithmetic means anything:

1.  What percentage of the historically unused inventory do we believe
    we can sell?
2.  What discount relative to historical green-fee yield might we offer?
3.  How much ancillary revenue might each additional golfer generate?

Those three answers are supplied by the operator. Dobson Ranch 2025 can
show how many daylight rounds went unused, what green-fee yield those
days actually produced, and what ancillary spending the golfers who
already played produced. It cannot show that a future golfer will accept
a discount, or what that golfer will spend in the grill or on a cart.

The unused-round count is the city’s daylight estimate minus rounds
played, floored at zero on each day. It is not a tee sheet, and it is
not confirmed bookable inventory. The calculation excludes incremental
operating cost. It also assumes the extra rounds are new rounds, rather
than golfers who would have paid the full fee anyway.

## Understanding the Revenue Opportunity

The first question is what 2025 already recorded. The call below adds no
promotion. It reads the year and prices none of the unused rounds.

``` r

library(golfops)
y2025 <- dobson_operating_daily()
y2025 <- y2025[y2025$calendar_year == 2025, ]
year <- value_inventory(y2025)
```

| What 2025 recorded on days with play |         Amount |
|:-------------------------------------|---------------:|
| Days in the year                     |            365 |
| Days with at least one round         |            354 |
| Rounds played                        |         96,443 |
| Green fees collected                 | \$3,755,049.02 |
| Ancillary revenue collected          | \$6,081,227.98 |
| Total facility revenue               | \$9,836,277.00 |
| Green fee per round played           |        \$38.94 |
| Ancillary revenue per round played   |        \$63.06 |
| Facility revenue per round played    |       \$101.99 |

Golfers played 96,443 rounds on 354 days. A played round brought in
about \$102 of facility revenue. About \$39 of that was the green fee
and about \$63 was everything else: carts, food, range, merchandise, and
club rental. The \$63 figure is the average spent by golfers who already
played. It is not an assumption about the next golfer.

| Daylight inventory left beside the recorded year |      Amount |
|:-------------------------------------------------|------------:|
| Unused daylight rounds on days with play         |      24,169 |
| Days that exceeded the daylight estimate         |          20 |
| Rounds above that estimate                       |         840 |
| Days with no recorded rounds                     |          11 |
| Daylight rounds on those days                    |       3,480 |
| Ancillary revenue on those days                  | \$94,941.00 |
| Green fees on those days                         |      \$0.00 |

On days that had play, the daylight estimate left 24,169 rounds unused.
Twenty days ran past that estimate, by 840 rounds in total. Those 840
rounds are not subtracted from the 24,169.

Eleven other days, October 6 through 16, have no recorded rounds. They
carry 3,480 daylight rounds and \$94,941.00 of ancillary revenue, with
no green fees. This page leaves them out of the inventory being priced.
The file does not say the course was closed, and it does not say those
times were for sale. Adding them would price 27,649 daylight rounds
instead of 24,169.

The scenarios below use only the 24,169 rounds on days with play.

## Designing a Promotional Scenario

A promotion is three answers to the questions at the top of the page.
The same 24,169 unused rounds are used each time. Only the answers
change.

The first trial tries to sell 10 percent of the unused rounds at half
the 2025 green-fee yield, and assumes the additional golfer buys nothing
else. The second tries to sell 25 percent, at 25 percent off the 2025
green fee, and assumes \$30 of ancillary spending. The third tries to
sell 10 percent at the recorded green-fee yield. Its ancillary amount is
the recorded \$63 average, typed in on purpose. The function does not
apply that average unless it is typed in. Left alone, the ancillary
assumption is \$0.

``` r

half_price <- value_inventory(
  y2025,
  capture_rate = 0.10,
  green_fee_discount = 0.50
)
modest <- value_inventory(
  y2025,
  capture_rate = 0.25,
  green_fee_discount = 0.25,
  ancillary_per_incremental_round = 30
)
recorded_bundle <- value_inventory(
  y2025,
  capture_rate = 0.10,
  ancillary_per_incremental_round = year$recorded$ancillary_per_played_round
)
```

| Scenario | Share of unused rounds we try to sell | Discount off the 2025 green fee | Ancillary spending per added golfer |
|:---|:---|:---|---:|
| Half-price trial | 10% | 50% off | \$0.00 |
| Broader, milder discount | 25% | 25% off | \$30.00 |
| Repeat the 2025 averages | 10% | No discount | \$63.06 |

| Scenario | Additional rounds | Green fee used | Additional ancillary revenue | Additional facility revenue |
|:---|---:|---:|---:|---:|
| Half-price trial | 2,416.9 | \$19.47 | \$0.00 | \$47,051.51 |
| Broader, milder discount | 6,042.2 | \$29.20 | \$181,267.50 | \$357,710.67 |
| Repeat the 2025 averages | 2,416.9 | \$38.94 | \$152,398.00 | \$246,501.02 |

Selling 10 percent of the gap at half price, with no extra ancillary
spending, comes to \$47,051.51. Selling that same 10 percent at the
recorded green fee and the recorded ancillary average comes to
\$246,501.02. The larger number assumes the additional golfer pays what
2025 golfers paid and buys what they bought. The distance between the
two results is the assumption, not a measured response to a price.

## Business Case: Evaluating a Summer Tuesday Special

Summer Tuesdays are the pocket an operator would actually consider
papering. Before writing the offer, look at what those Tuesdays already
did in 2025.

``` r

summer_tuesday <- y2025[y2025$season == "Summer" & y2025$weekday == "Tuesday", ]
tuesday <- value_inventory(summer_tuesday)
```

| What summer Tuesdays already did |  Amount |
|:---------------------------------|--------:|
| Summer Tuesdays with play        |      13 |
| Rounds played                    |   3,714 |
| Green fee per round              | \$16.58 |
| Ancillary revenue per round      | \$45.75 |
| Facility revenue per round       | \$62.33 |
| Unused daylight rounds           |   1,366 |

Thirteen summer Tuesdays produced 3,714 rounds. The green fee was
\$16.58 per round, against about \$39 for the full year. Ancillary
spending was \$45.75 per round, against about \$63 for the year. The
daylight estimate still left 1,366 rounds unused.

Suppose the proposed special answers the three questions this way. We
believe we can sell 25 percent of those unused Tuesday rounds. We offer
half off the Tuesday green fee. We assume each additional golfer spends
\$30 beyond the green fee, rather than the \$45.75 those Tuesdays
averaged.

``` r

tuesday_special <- value_inventory(
  summer_tuesday,
  capture_rate = 0.25,
  green_fee_discount = 0.50,
  ancillary_per_incremental_round = 30
)
```

| Decision for the special                      | Our answer |
|:----------------------------------------------|-----------:|
| Share of unused Tuesday rounds we try to sell |        25% |
| Discount off the Tuesday green fee            |    50% off |
| Ancillary spending per added golfer           |    \$30.00 |

| What the special prices out to |      Amount |
|:-------------------------------|------------:|
| Additional rounds              |       341.5 |
| Green fee charged              |      \$8.29 |
| Additional ancillary revenue   | \$10,245.00 |
| Additional facility revenue    | \$13,075.67 |

The special is 341.5 additional rounds at a green fee of \$8.29, plus
\$30 of ancillary spending on each of those rounds. Additional facility
revenue is \$13,075.67. That is the number to put next to the offer in a
rate meeting. It is the offer priced under those three judgments. It
does not say the rounds will be played.

## Business Case: Evaluating a Tournament

An outing is a different decision. The question is not how many empty
daylight rounds might be sold. The question is whether the fee offered
for a day that already had public play is above or below the revenue
that day already recorded.

Take the March 2025 Saturday with the highest recorded green fees. An
organizer offers \$20,000 for the day. The table compares that offer
with the green fees, the ancillary revenue, and the two combined. No
operating costs have been entered. The differences are revenue
comparisons only.

``` r

march_saturday <- y2025[
  y2025$month == "March" & y2025$weekday == "Saturday" & y2025$rounds_played > 0,
  ,
  drop = FALSE
]
outing_date <- march_saturday$date[which.max(march_saturday$green_fee_revenue)]
outing <- tournament_breakeven(
  y2025,
  event_dates = outing_date,
  event_revenue = 20000
)
```

| Saturday outing | Amount |
|:---|---:|
| Date | March 29, 2025 |
| Rounds already played | 244 |
| Historical green-fee revenue | \$21,000.00 |
| Historical ancillary revenue | \$25,253.00 |
| Historical total facility revenue | \$46,253.00 |
| Assumed tournament revenue | \$20,000.00 |
| Revenue difference versus historical green fees | -\$1,000.00 |
| Revenue difference versus historical total facility revenue | -\$26,253.00 |

On March 29, 2025 the course recorded \$21,000.00 in green fees from 244
rounds and \$25,253.00 in ancillary revenue. Together that is
\$46,253.00 of facility revenue. The \$20,000 offer is below both
benchmarks. It is -\$1,000.00 relative to historical green fees and
-\$26,253.00 relative to historical facility revenue. A negative
difference means the assumed fee is short of that recorded amount.

Two assumptions sit under those differences. The comparison treats the
entire recorded Saturday as displaced regular play. It does not measure
how many of the 244 rounds would actually have been lost. It also
assumes the outing brings no ancillary revenue of its own. The \$20,000
is the only tournament revenue in the table. Historical ancillary
revenue stays in the benchmark. The comparison does not add banquet,
cart, or food revenue from the outing, and it does not subtract that
historical ancillary amount as a cost.

These differences compare one revenue figure with another. They do not
establish whether the outing would be profitable, because no costs have
been entered.

## From Scenarios to a Measurable Promotion

The capture rate in the Summer Tuesday special is one of the three
judgments typed into the scenario. It is not a prediction of how many
additional golfers a discount would bring.

An operator can turn that scenario into a small test. Name the golfer
the offer is for, such as a resident, a senior, or a league, and fence
the rate so the discount does not spread to Saturday morning. Give the
offer its own code and count those bookings apart from regular tee
times. Before the first Tuesday, write down the baseline: the summer
Tuesdays already recorded here, or a forecast of ordinary recorded
rounds for the dates of the test. After the promotion, compare rounds
played and facility revenue with that baseline. Separate golfers who
redeemed the offer from rounds that would have been played at the
regular fee. Then look for what the scenario cannot see: regular golfers
moving over from another day, a change in ancillary spending, and the
extra labor and cart cost of the rounds that did show up.

That test needs fields this extract does not have: a promotion
identifier, the rate code, the price actually charged, the date the
round was booked, and an anonymized label for the customer segment.
Promotion evaluation, the design of that test, and estimates of how
different golfers respond to price are future work for golfops. They are
not part of this version.
