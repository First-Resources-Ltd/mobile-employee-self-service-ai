Date: 2026-11-10

# ESS business trip detail tabs: backend handover (2026-11-10)

For: api-employee-self-service team · From: mobile ESS

The trip detail screen was redesigned with the SA and approved: it now has four tabs, **Trip · Itinerary · Transport · Hotel**
(ESS Redesign canvas, row 5b, boards `TripTabTrip`, `TripTabItinerary`, `TripTabTransport`, `TripTabHotel`, the `TripTabCase*` boards
and `TripStatuses`). It is mostly a front-end change. Mobile reads the same `GET /dinas_request/detail`.

This file lists only what the new screen needs from the backend. Earlier needs are in `2026-11-04-business-trip-ess-backend-needs.md`,
`2026-11-10-business-trip-backend-needs.md` and `2026-11-10-business-trip-fixes-backend-handover.md`.

| # | Need | Type | API | Priority |
|---|---|---|---|---|
| 1 | Name of the person who approves a trip cancellation | Add field | api-employee-self-service | Medium |
| 2 | Tell the app that a ticket or hotel was rescheduled | Add field or status | api-employee-self-service | Low |

## 1. Name of the person who approves a trip cancellation

**The screen:** while a cancellation waits for the leader, the Trip tab says
"Waiting for **Budi Santoso** to approve the cancellation. Your booking or ticket stays valid until then." (board `TripTabNotes`).

**Backend today:** `DinasTripFormatter::cancellation()` (line 538) returns the `trn_dinas_cancellation` row as is. It has
`approver_nik` but no name. The trip's `nama_approver` (line 259) is the approver of the trip itself, which is not always the same person:
for an Employee trip (A asks for B), the cancellation goes to **A's** superior (`DinasCancellationService`, line 371), but the trip was
approved by **B's** superior.

**Needed:** add `nama_approver` (from `approver_nik`) to the `cancellation` object in the trip detail.

**Mobile until then:** names the trip approver for Myself and Guest trips, and says "your leader" for an Employee trip, so it never
shows the wrong name.

## 2. Tell the app that a ticket or hotel was rescheduled

**The screen:** each ticket and hotel card has a badge. After Office Management issues the new ticket of a reschedule, the badge changes
from **Reschedule** to **Rescheduled** (green), "Office Management issued the rescheduled ticket" (board `TripStatuses`, part 3 and 5).

**Backend today:** `row_status()` (line 393) returns `Reschedule` only while `active_reschedule` is open (`pending_key` not null).
After the reschedule is done the row goes back to `Issued`, and the detail has nothing that says it was rescheduled.

**Needed (either one):**
- return `Rescheduled` from `row_status()` when the row's current tickets come from a completed reschedule, or
- keep `Issued` and add `rescheduled_at` (date of the last completed reschedule, `null` if none) on each transport and hotel row.

Say which one you pick, so mobile reads the right field. If the status changes, check that web-hris and the `can_*` capabilities
treat `Rescheduled` like `Issued` (refund and a further reschedule should work the same as they do today on the re-issued ticket).

**Mobile until then:** shows **Issued** for a rescheduled ticket. The badge code already handles `Rescheduled` once it arrives.

## Already in the API (no change needed)

Checked against `DinasTripFormatter.php` on 2026-11-10:
- airline / operator name (`nama_operator`, `nama_operator_requested`), location short codes for the CGK → PKU line, departure and return times;
- travel agent on transport **and hotel** rows (`nama_travel_agent`; mobile now reads it on hotels too), booking files, ticket number,
  per-passenger ticket files and price (shown as Amount);
- hotel rooms, GL no., booking date, notes (`deskripsi`), room count;
- item statuses Pending, Book, Issued, Reschedule (with its step in `after_issue_request.status`), Refund, Canceled; refund or
  cancellation in progress (`booking_cancellation`); change waiting (`pending_change`);
- trip notes: waiting approver (`nama_approver`), cancellation pending / approved / rejected / OM denied with reasons, rejected and
  canceled reasons, late return days, `badges`;
- buttons from `can_edit`, `can_cancel`, `cancel_denial_reason`, `can_finish` and the row `capabilities`.

The canvas shows a flight number ("AirAsia · QZ 250"), but the status board says airline name only, so no flight number field is asked for.
