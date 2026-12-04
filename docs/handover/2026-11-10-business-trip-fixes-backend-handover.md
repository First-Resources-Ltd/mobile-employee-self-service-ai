Date: 2026-11-10

# Business trip fixes: backend handover

For: api-hris and api-employee-self-service teams · From: mobile ESS and web-hris

Backend needs that came out of the 2026-11-10 business trip fixes. Earlier needs are in their own dated docs.

| # | Need | Type | API | Priority |
|---|---|---|---|---|
| 1 | Hotel Re-Book: save the rebook date, reason not required | Change | api-hris | Medium |
| 2 | Golden ticket flag in the trip list | Change | api-hris | Low |
| 3 | Issue ticket: save the travel agent | Change | api-hris | Medium |
| 4 | "Rescheduled" status after a finished reschedule | Change | api-hris, ESS | Medium |
| 5 | MSS re-approval: what changed | Change | ESS | Medium |
| 6 | Book transport: flight number and order date | New fields | api-hris | Medium |

Already taken over from the backend's FE handover of 2026-11-10 (Bus / Train / Ship city, several files): mobile shows typed cities and every booking and ticket file (rows "Booking 1 / 2" and "Issued Ticket 1 / 2" / "Issued booking 1 / 2", each with Open; file names are not shown, Excel's choice); web-hris picks up to 10 files of at most 5MB on Book and Issue and lists them by name.

The other fixes in this batch need nothing from the backend: the trip summary (Route / Depart rows, notes and accommodation requests) and the trip detail actions (⋯ sheets, separator) in the app.

## 1. Hotel Re-Book: save the rebook date, reason not required (api-hris)

**The decision (Excel, 2026-11-10):** the Re-Book Hotel dialog in web-hris drops the Reason field and asks for a **Rebook date** (required) and a **Travel agent**.

**web-hris now sends** to `PATCH /replace_dinas_hotel_offer`: `file` (optional), `kode_travel_agent`, `tanggal_pesan` (the rebook date, `Y-m-d`), and a fixed `reason` = "Re-booked by Office Management".

**Backend today** (`DinasLifecycleController::replace_offer`, line 54):
- `kode_travel_agent` is saved for a hotel. Nothing to do.
- `tanggal_pesan` is **ignored**: only `book_row` (`DinasOMController.php:373`) saves it. So the rebook date OM picks is not stored, and the trip keeps the first order date.
- `reason` is **required** (`required_reason`, line 242), so web-hris sends the fixed text above to get through.

**Needed:**
- On `/replace_dinas_hotel_offer`, accept `tanggal_pesan`, check it the same way as `book_row` (valid `Y-m-d`), and save it on the hotel row. It's already in the archived round fields (`DinasBookingRoundService.php:134`), so the old date stays in history.
- Make `reason` optional on the hotel replacement, or fall back to a default text when it's empty. The transport Re-Book still asks for a reason.

**Then on web-hris:** stop sending the fixed reason once it's optional. Nothing else changes.

## 2. Golden ticket flag in the trip list (api-hris)

**The decision (Excel, 2026-11-10):** HRIS shows who approved or canceled a trip. web-hris now shows:

| Trip | Status |
|---|---|
| Employee trip, approved by the manager | Approved by Manager |
| Golden ticket trip | Approved (Golden ticket) |
| Candidate trip (OM) | Approved by OM / Canceled by OM |
| Employee trip, canceled | Canceled by Employee |

**Gap:** a golden ticket trip is approved automatically, not by a manager. The detail shows it (the approval row has `is_auto` = 1), so the trip panel says "Approved (Golden ticket)". The list `GET /trn_dinas` (`DinasTripFormatter::list`) has no such field, so the list card says "Approved by Manager" for it.

**Needed:** add `is_golden_ticket` (or `approved_auto`) to each row of the trip list, true when the current revision was approved automatically. web-hris will read it.

**Not needed:** "Canceled by Employee" holds for every non-candidate trip, because only the employee can ask to cancel. `canceled_by` stores the manager who approved the cancellation, so web-hris doesn't read it.

## 3. Issue ticket: save the travel agent (api-hris)

**The decision (Excel, 2026-11-10):** the Issue Ticket dialog in HRIS shows **Travel Agent** instead of Media.

**web-hris now sends** `kode_travel_agent` to `PATCH /issued_dinas_transport_passenger` and `/issued_dinas_hotel_passenger`, only when OM changes it. The picker starts with the travel agent saved at Book.

**Backend today:** the issue reads only the finance fields (`DinasBookingService::finance_changes`: media, payment method, airline class). `kode_travel_agent` is ignored there; it is saved only at Book (`agent_for`).

**Needed:** on both issue endpoints, accept `kode_travel_agent` (checked with `check_agent`) and save it on the transport / hotel row. Say if `kode_dinas_media` should be retired, since the dialog no longer sends it.

## 4. "Rescheduled" status after a finished reschedule (api-hris, ESS)

**The decision (Excel, 2026-11-10):** when a reschedule is finished and the replacement ticket is issued, the row shows **Rescheduled**.

**Backend today:** `DinasTripFormatter::row_status` returns `Reschedule` only while a reschedule is open (`active_reschedule`). Once it is `issued`, the row goes back to `Issued`, and the detail doesn't say a reschedule happened (`current_round.reschedules` is loaded but not sent).

**Needed:** in both APIs, return `Rescheduled` from `row_status` when the current round has a reschedule with status `issued` and nothing open, or send a flag such as `rescheduled: true` on the row. Both front ends will show it next to Issued.

## 5. MSS re-approval: what changed (ESS)

**The decision (Excel, 2026-11-10):** when a trip comes back for approval after a change (for example a return transport added to a single trip), the manager sees **only what changed**: the added, edited or removed transport / hotel with route, departure, requested provider and passengers.

**Backend today:** the change log is recorded (`DinasChangeLogService::record` / `record_item`, `trn_dinas_change_log`) and `present()` can describe it, but no endpoint gives it to the approver. The MSS item only has the trip summary and legs.

**Needed:** on the approval item for a dinas revision above 1 (or on `GET /dinas_request/detail` for the approver), add `changes`: the change log entries of the revision waiting for approval, in the `present()` shape (type transport / hotel / destination, action added / edited / removed, before and after values with names).

**Then on mobile:** the MSS approval sheet shows a "What changed" section from `changes`. Until then it shows the trip summary as today.

## 6. Book transport: flight number and order date (api-hris)

**The decision (Excel, 2026-11-10):** the OM Book Transport form asks for a **Flight Number** (airplane only) and an **Order date**. Book Hotel now also has a **Travel Agent** field; that one already works (`book_row` saves `kode_travel_agent` for a hotel).

**web-hris now sends** to `PATCH /book_dinas_transport`: `flight_number` (text, max 20, only for AIRPLANE, left out when empty) and `tanggal_pesan` (`Y-m-d`, optional).

**Backend today:** `DinasBookingService::book` (line 303) saves `tanggal_pesan` only for a hotel round, and there is no flight number column. Both values are ignored on a transport.

**Needed:**
- Add a flight number column on the booking round (and the transport row, as the other booked values are), e.g. `flight_number varchar(20)`, saved on Book, archived with the round (`DinasBookingRoundService.php:134`), and returned in the trip detail of both APIs.
- Save `tanggal_pesan` for a transport round too, checked like the hotel one, and return it.
- Say if the flight number should be required for an airplane.

**Then on the front ends:** web-hris shows both on the booked transport; the app shows the flight number on the ticket.
