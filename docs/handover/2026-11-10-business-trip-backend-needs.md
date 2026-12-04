Date: 2026-11-10

# ESS business trip: backend needs (2026-11-10)

For: api-employee-self-service and api-hris teams · From: mobile ESS

Earlier needs (1–8) are in `2026-11-04-business-trip-ess-backend-needs.md`.

| # | Need | Type | API | Priority |
|---|---|---|---|---|
| 1 | Bus, Train and Ship use the city, not a terminal, station or port | Change | Shared master (ESS, api-hris) | Medium |
| 2 | More than one booking file and issue file (OM) | Change | api-hris | Medium |
| 3 | OM cannot process a reschedule: an empty reason is refused | Bug | api-hris | High |

## 1. Bus, Train and Ship use the city, not a terminal, station or port (shared master)

**The decision (Excel, 2026-11-10):** Bus, Train and Ship take the departure and destination **city**, typed. Taxi is already typed.

**Backend today:** `mst_transport_type` (seed `api-hris/docs/sql/2026-10-31-dinas-masters.sql`, line 143) gives these three a location type:

| Type | `kode_location_type` today | Wanted |
|---|---|---|
| BUS | `BUS_TERM` | `NULL` |
| TRAIN | `STATION` | `NULL` |
| SHIP | `PORT` | `NULL` |
| TAXI | `NULL` | `NULL` (already done) |

Because of this, the main ticket in the app (`screen_trip_form.dart`, "From / To bus terminal, station, port") and the OM row form in web-hris (`dialog_form_dinas_row.dart`, Origin / Destination search) still ask for a location from the list. As an **Other transport**, the app already takes typed cities for these three.

**Needed:**
- Set `kode_location_type` to `NULL` for BUS, TRAIN and SHIP, in a dated SQL file. The station, port and bus terminal rows in `mst_transport_location` can stay for Airplane's sake. Only AIRPORT is still used.
- Check both APIs once the master changes. `DinasRuleService` (api-hris, line 424) already follows the master: no location type means `origin_text` / `destination_text` are required and locations are refused. Confirm api-ess does the same on create, edit, return and reschedule.
- Rows already saved with a location keep showing it. Nothing to backfill.

**Then on mobile:** the main ticket shows typed **From / To** with a "City" hint for these three (today a type without a location type says "Pick-up place in …", which fits Taxi but not a city). The bus **One way / Round trip** choice becomes radio buttons, by Excel's request. web-hris shows the typed fields on its own once the master changes.

## 2. More than one booking file and issue file (OM, api-hris)

**The decision (Excel, 2026-11-10):** OM can attach more than one file when booking a row and when issuing a ticket to a passenger.

| Action | Types allowed | Files |
|---|---|---|
| Book / Re-Book a transport or hotel row | Not only PDF (today PDF, JPG, PNG) | One or more |
| Issue a ticket to a passenger | PDF only (already so) | One or more |

**Backend today:** `DinasOMController::book_row` (line 364) and the issue action (line 484) read one base64 `file`, and each row stores one path (`booking_file_path` on `trn_dinas_transport` / `trn_dinas_hotel`, the ticket file on the passenger row). web-hris picks one file (`om_widgets.dart`, `omPickFile`, `files.single`).

**Needed:**
- Accept `files` as a list of `{file, file_name}` on book, re-book and issue, and keep the single `file` working until web-hris moves over.
- Store the files in a child table per row (for example `trn_dinas_file` with row type, row id, kind `booking` / `issue`, path, name), and keep the current path column as the first file for old readers.
- Check the type on the server: issue = PDF only; booking = the list the team agrees (at least PDF, JPG, PNG; say if Excel/Word are wanted).
- Return the file list in the trip detail for OM (web-hris) and the traveller (ESS: booking and ticket files on the trip detail), and let `/ess_file` serve each one.
- Re-Book and re-issue: say whether new files replace the old ones or are added.

**Then on the front end:** web-hris picks several files and lists them in both dialogs; ESS shows each file on the trip detail.

## 3. OM cannot process a reschedule: an empty reason is refused (api-hris, bug)

**Found in the end-to-end test of 2026-11-10** (DNS/2026/11/00016, HARVEY YEO, flight CGK → SUB moved from 08:00 to 10:00, approved by the superior in ESS).

**What happens:** in web-hris, Process Reschedule with "New schedule: Available" and a fee of 150000 always fails:

```
PATCH /process_dinas_reschedule
{"id":"3","id_round":"1911","available":1,"biaya_reschedule":150000,"reason":""}
-> 400 {"code":"reschedule_decision_invalid","message":"Available must be 0 or 1, reschedule fee a whole amount, and reason text"}
```

**Why:** `bootstrap/app.php` (line 50) runs `ConvertEmptyStringsToNull`, so `"reason": ""` reaches the controller as `null`. `DinasRescheduleController::process` (line 66) checks `is_string($request->input('reason', ''))`; the default `''` is not used because the key is there, so `is_string(null)` is false and the request is refused. The "Available" dialog has no reason field, so every Available answer fails. The reschedule stays open and the old ticket stays valid.

**Needed:** treat a missing or `null` reason as empty text, for example `$reason = $request->input('reason') ?? '';` and check `is_string($reason)`. The same check is also in:
- `DinasRescheduleController` (superior decision, line 50)
- `DinasEmployeeBookingController::confirm` (line 21)

A rejected reason that must not be empty (Not available) can keep its own rule.

**Front end:** no change needed. web-hris may also leave `reason` out when it is empty, but the backend fix covers both.
