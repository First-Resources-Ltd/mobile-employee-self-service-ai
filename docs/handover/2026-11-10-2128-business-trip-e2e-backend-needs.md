Date: 2026-11-10 21:28 (WIB), updated 2026-11-11

# Business trip end-to-end test: backend needs (2026-11-10 21:28)

For: api-employee-self-service and api-hris teams (Ryu) · From: mobile ESS

From the end-to-end test of 2026-11-10 evening (DNS/2026/11/00016, HARVEY YEO; OM account 2099300001 on web-hris; superior EVAN 2021030141).
Earlier needs of today are in `2026-11-10-business-trip-backend-needs.md`; its #3 (empty reschedule reason refused) is already fixed by Ryu.

**Status (2026-11-11):** #1 to #4 below are open, for Ryu to build. They are all about the trip **lists** (ESS `GET /dinas_request`
and OM `GET /trn_dinas`). A frontend agent had written a draft on a local branch in both APIs; Excel reverted it on 2026-11-11 so
the backend team makes the change. The draft is described in "Suggested fix" at the end, with three points to check. Both apps
already read the new fields, so they show up as soon as the backend is deployed. This file replaces the 23:18 note of the same day.

## Which issues need the backend

| # | Issue found | Who fixes | Backend needed? |
|---|---|---|---|
| A | After a refund the traveller only sees "Canceled" (no refund option, fee, OM note or proof file) | ESS app | No: **fixed**. The detail already sends `completed_booking_cancellation`, `biaya_refund`, `harga_refund`, and `/dinas_request/file` serves the proof |
| B | Trip list card says only "Trip Approved" while a booking waits for the traveller or a refund is open | ESS app (done) + **api-ess** | **Yes, #1 below** |
| C | Trip list card does not show an open reschedule (waiting for the superior or for OM) | ESS app (done) + **api-ess** | **Yes, #1 below** |
| D | OM list card loses "Supplier follow-up needed" while a reschedule still waits for OM | web-hris (done) + **api-hris** | **Yes, #2 below** |
| E | Approvals: badge 32, View all 33, "32 of 32" | ESS app | No: **fixed** |
| F | After approving from the Trip filter, the next item opened is a Leave request | ESS app | No: **fixed** |
| G | Approvals list showed "13:58" for a request sent at 20:58 | ESS app | No: **fixed** (UTC time now shown as local) |
| H | "If you reject, The current ticket…" | ESS app | No: **fixed** |
| I | Home says SITE KEBUN, Profile says BCPA for the same person | ESS app | No: **fixed** (Home shows the unit like Profile) |
| J | Reschedule / Request refund buttons before the booking is accepted | — | No: by design (before issue "Reschedule" is the Edit, decision 2026-11-10; refund = cancel the booking, allowed by `can_request_booking_cancellation`) |
| K | web-hris: flight number and order date not shown on the booked flight | web-hris | No: api-hris returns `flight_number` / `tanggal_pesan` |
| L | web-hris: refresh reloads the list but not the open trip | web-hris | No: **fixed** |
| M | web-hris: hotel Issue dialog says "Ticket price" and "Upload the ticket file" | web-hris | No |
| N | Trip list card says only "Trip Approved" while the trip cancellation waits | ESS app (done) + **api-ess** | **Yes, #3 below** |
| O | Canceled trip card loses its Transport and Hotel chips | ESS app + **api-ess** | **Yes, #4 below** |

## 1. ESS trip list: send the booking summaries and an open reschedule (api-ess)

**Today:** `DinasTripFormatter::side_summary()` returns `null` when `transports` / `hotels` are not loaded. `DinasRequestController::list`
(line 366) loads only `DinasTripFormatter::LIST_WITH`; `LIST_BOOKING_WITH` (formatter line 27) is defined but used nowhere. So every
ESS list row has `"transport_summary": null, "hotel_summary": null`.

The summaries also do not know about an open reschedule. `row_state()` (line 176) gives `not_booked`, `waiting_acceptance`,
`needs_new_offer`, `accepted_awaiting_issue` or `issued`, so a ticket with a reschedule waiting for the superior or for OM still
counts as `issued`. `supplier_follow_up` only covers a pending supplier cancellation (refund).

**Seen:** 00016 flight, reschedule approved by EVAN and waiting for OM: the list row says the flight is issued and nothing else.

**Needed:**
- Load `LIST_BOOKING_WITH` in the list query, so the summaries (`counts.waiting_acceptance`, `supplier_follow_up`) are filled.
- In each summary, a count of rows with an open reschedule, by who holds the next step:

```json
"transport_summary": {
  "state": "issued",
  "counts": {"...": 0},
  "supplier_follow_up": false,
  "reschedule_open": {"waiting_superior": 0, "waiting_om": 1, "waiting_acceptance": 0}
}
```

**On the app (done):** the card shows "Check your booking", "Refund in progress", "Reschedule waiting for your leader" and
"Reschedule with Office Management" from these fields.

## 2. OM list: an approved reschedule is work for OM (api-hris)

**Today:** `DinasListQueryService::QUEUES` (line 12) = `needs_booking`, `waiting_acceptance`, `ready_to_issue`, `needs_new_offer`,
`supplier_follow_up`. `supplier_follow_up` (line 84) only looks at `current_round.pending_cancellation`. A reschedule that the
superior approved and OM must now check with the agent is in no queue and sets no flag on the row.

**Seen:** 00016 at 21:04: after OM completed the hotel refund, the card dropped "Supplier follow-up needed" although the flight
reschedule (approved 21:01) still waits for OM.

**Needed:** a queue `reschedule_to_process` with its count in `queue_counts()`, and `reschedule_open` on the OM list rows' summaries
(same as #1).

**On web-hris (done):** the card shows "Reschedule to process" from `reschedule_open.waiting_om`, and the filter offers the queue
only once `summary.queues` counts it.

## 3. ESS trip list: a waiting trip cancellation (api-ess)

**Seen:** while HARVEY's cancellation waited for the superior, the ESS list card said only "Trip Approved".

**Today:** `DinasTripFormatter::list()` sends `status` and `badges` (`['Trip Approved']` for an approved trip) but nothing about
`pending_cancellation`. The detail has `cancellation_pending`; the list does not, and `LIST_WITH` does not load `pending_cancellation`.

**Needed:** in each list row, the same flag the detail has, true while the trip cancellation waits for the superior or for OM:

```json
"cancellation_pending": true
```

**On the app (done):** the card shows a "Cancellation pending" badge next to "Trip Approved".

## 4. Canceled trip: the card loses its Transport and Hotel chips (api-ess)

**Seen:** after the cancellation was approved, the 00016 card no longer showed the Transport and Hotel chips.

**Today:** `is_transport` / `is_hotel` come from `active_transport_count` / `active_hotel_count` (`DinasListQueryService::with_counts`,
line 146), which count only rows with `canceled_at` null (line 137). Cancelling the trip only sets `trip.canceled_at`; each row gets
`canceled_at` when OM completes its supplier cancellation. Once every row is done, both become `false`.

**Needed:** on a canceled trip, count the rows that were canceled with the trip, so `is_transport` / `is_hotel` stay `true`.
(Other option: add `had_transport` / `had_hotel`; then the app has to read the two new fields.)

## Suggested fix (all four, both APIs)

This is the reverted draft, reviewed by reading only and never run. The same change goes in api-ess and api-hris.

| Need | Where | Change |
|---|---|---|
| #1 booking summaries | `DinasRequestController::list` (api-ess, line 366), `DinasEmployeeRequestController::list` (api-hris, line 364) | `->with(array_merge(DinasTripFormatter::LIST_WITH, DinasTripFormatter::LIST_BOOKING_WITH))` |
| #1 / #2 open reschedule | `DinasTripFormatter::LIST_BOOKING_WITH` and `side_summary()` | Load `transports.active_reschedule` and `hotels.active_reschedule`. Add `reschedule_open` from the active rows' `active_reschedule.status`: `waiting_superior` → waiting_superior; `waiting_om`, `booking`, `issuing` → waiting_om; `waiting_confirmation` → waiting_acceptance. Return `null` when the relation is not loaded |
| #2 OM queue | `DinasListQueryService::QUEUES` and `queue()` | Add `reschedule_to_process`: approved, not canceled, rejected or finished trips with a `reschedule_requests` row where `pending_key` is not null and the status is `waiting_om`, `booking` or `issuing`. `queue_counts()` picks it up from `QUEUES` |
| #3 `cancellation_pending` | `DinasTripFormatter::LIST_WITH` and `list()` | Load `pending_cancellation`. Send `cancellation_pending` = relation loaded and not null. `pending_id_dinas` stays set while the superior decides and while booked items wait for OM, so it covers both |
| #4 chips on a canceled trip | `DinasListQueryService::with_counts()` and `list()` | Add `transports as all_transport_count` and `hotels as all_hotel_count`. On a Canceled trip, `is_transport` / `is_hotel` read these instead of the active counts |

Docs: `docs/api/dinas.md` (api-ess) and `docs/api/ess/dinas.md` (api-hris), for the new fields and the new queue.

**Points to check (from the review):**
1. **Removed rows count on a canceled trip.** `all_*_count` also counts a row that was deleted before the trip was canceled, for
   example a hotel removed in an edit, so the card could show a Hotel chip the trip no longer had. A stricter count takes only rows
   canceled at or after `trip.canceled_at`, or rows that were booked.
2. **The queue can keep a trip with nothing to do.** `reschedule_to_process` checks the trip's reschedule requests but not whether
   their row is still active. If cancelling a row does not clear the reschedule's `pending_key`, the trip stays in the queue. Either
   filter on the row's `canceled_at` or confirm `pending_key` is cleared.
3. **Tests.** The draft had a unit test in api-ess only (`tests/Unit/DinasListSummaryTest.php`: the `reschedule_open` mapping with
   relations set in memory, `null` when not loaded, and the queue name). Please add the same to api-hris, plus a case for
   `cancellation_pending` and for the chips on a canceled trip.

**Release:** no SQL. Deploy both APIs together, then refresh both CHANGELOGs.
