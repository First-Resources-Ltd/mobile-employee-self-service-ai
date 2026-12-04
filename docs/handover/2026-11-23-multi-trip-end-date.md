Date: 2026-11-23 (WIB)

# Multi trip: an end date on each destination (2026-11-23)

For: api-hris / web-hris team · From: mobile ESS

On a multi trip, each destination except one that goes back to the origin city (the way home) now has an **End date**: the last day at that destination.
Mobile sends it as the leg's `return_date`. The next destination may not start before it. The trip's own `start_date` / `end_date`
are unchanged (first departure, last departure).

| # | Need | Type | API | Priority |
|---|---|---|---|---|
| 1 | Copy the `check_legs` change in `DinasRuleService` from api-ess, so a multi trip with leg `return_date` is not refused when Office Management edits or books it | Small change, keep in sync | api-hris `app/Services/DinasRuleService.php` (file says "Keep in sync with api-ess") | High |
| 2 | Show the End date per destination on a multi trip in web-hris (trip detail) | Small change | web-hris | Medium |

## What api-ess does now

`DinasRuleService::check_legs`:

- Round trip: unchanged (`return_date` required).
- Multi trip (`min_legs > 1`, not round): `return_date` is optional on every destination except one whose `destination_city` is the trip `origin_city`. When given, it is between the leg's
  `departure_date` and the trip `end_date`, and the next destination's `departure_date` may not be before it
  (refusal `value_departure_date_must_not_be_before_the_previous_end_date`, en/id in `lang/*/domain.php`).
- Single trip, and a multi trip destination back at the origin city: still refused with `value_return_date_is_only_for_a_round_trip`.
- Old multi trips without `return_date` stay valid.

The window for transport and hotel rows on a destination did not change: up to the next destination's departure (`window_end`).

## Until api-hris has the change

api-hris still refuses `return_date` on a multi trip leg (`value_return_date_is_only_for_a_round_trip`). A multi trip made in the
new mobile app may then be refused when Office Management saves it on the web.
