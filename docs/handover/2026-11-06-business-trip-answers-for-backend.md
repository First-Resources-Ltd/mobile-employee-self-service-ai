Date: 2026-11-06

# Business trip: answers for the backend team

For: api-employee-self-service, api-hris · From: mobile ESS

This answers `2026-11-06-dinas-questions-for-mobile`. The items you built are on `feat/dinas-push-alerts`, so we can test them once that branch is merged and deployed to dev.

| # | Question | Answer | Backend work |
|---|---|---|---|
| 1 | Refund amount | Same step, per passenger | **Yes** |
| 2 | Trip badges | Table below | **Yes** |
| 3 | NIK on a reschedule row | Found, your fix covers it | No |
| 4 | Refund fields on an item with no ticket | Fixed in `web-hris` | No |
| 5 | Push tap and new kinds | Tap built, kinds are safe | One decision |

## 1. Refund amount

**Answer (Excel, 2026-11-06): same step.** On a whole-trip cancel, OM enters the amount with the refund option and the file.

`biaya_refund` is saved per passenger, but the cancel call is per item. An item can have several passengers, so one amount per item doesn't fit.

**Needed:** `complete_booking_cancellation` takes one amount for each issued passenger, and refuses the request if one is missing. Items with no ticket need none. Please send us the field name and shape, and we'll add it to the OM screen.

## 2. Trip badges

**Answer (Excel, 2026-11-06):**

| Trip state | Badges |
|---|---|
| `Pending Superior`, `Pending OM` | `Pending` |
| `Approved` | `Trip Approved` |
| `Approved`, with a rejected reschedule | `Trip Approved`, `Reschedule Rejected` |
| `Finished` | `Finished` |
| `Rejected` | `Rejected` |
| `Canceled`, even after approval | `Canceled` only |

1. `Trip Approved` is the main badge. `Reschedule Rejected` never shows alone.
2. `Pending` is on the trip. Row statuses don't change.
3. `Canceled` is on the trip, and replaces `Trip Approved`.
4. Keep `status` as it is, and add a `badges` list to the trip list and the detail.

**A rejected reschedule blocks that item only (Excel, 2026-11-06).** This matches your check in `DinasRescheduleService::request`. The trip shows `Reschedule Rejected` when any active item has one.

## 3. NIK on a reschedule row

The endpoint is `GET /dinas_request/reschedule/approvals` (`DinasRescheduleController::inbox`). It returns the request's own columns, so it has `created_by` but no name or route. The app fills those in from `GET /dinas_request/detail`, and shows `created_by` when the detail is refused.

Your assumption is right: the visibility fix solves it. We'll confirm on dev after the deploy, so nothing is needed from you.

## 4. Refund fields on an item with no ticket

Yes, the OM screen required them on every item of a whole-trip cancel. We've changed it to match your rule, so they're required only when a passenger on the item is issued. This needs your branch deployed first.

## 5. Push tap and the new kinds

**Tap:** built for the next app update. A tapped trip push opens the trip, whether the app was in the background, closed or open. We can't test it until your branch is deployed.

**New kinds:** safe. The app doesn't read `kind`, and shows any event as a plain row using `change`.

**Decision needed:** `remind_unbooked` pushes to the OM user who claimed the trip, but `visible_trip` doesn't admit OM users by role. Tapping it can answer "Business trip not found". Please either let the claimed OM user open the trip, or don't send this push to mobile.
