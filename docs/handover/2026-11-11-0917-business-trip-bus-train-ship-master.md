Date: 2026-11-11 09:17 (WIB)

# Train and Ship go back to the location master; Bus stays typed (2026-11-11)

For: api-employee-self-service and api-hris teams (Ryu) · From: mobile ESS

**The decision (Excel, 2026-11-11):** this replaces part of #1 in `2026-11-10-business-trip-backend-needs.md`
("Bus, Train and Ship use the typed city").

| Type | Origin / destination | Master `kode_location_type` |
|---|---|---|
| Airplane | Airport from the list (unchanged) | `AIRPORT` |
| Train | **Station from the list** | `STATION` (back) |
| Ship | **Port from the list** | `PORT` (back) |
| Bus | Typed place, like Taxi (as decided on 11-10) | `NULL` |
| Taxi, Rental car | Typed place (unchanged) | `NULL` |

It covers the main ticket, the return ticket, Add / Edit transport and an **Other transport** (extra) Train or Ship.

**How the app picks a station or port:** a list of cities with an arrow to open each one. The city of the destination
opens first; opening another city loads its stations or ports with `GET /dinas_request/locations?kode_kota=…&kode_location_type=…`.
Each row reads "Stasiun Gambir - GMR" with the city under it. No new endpoint is needed for this.

| # | Need | Type | API | Priority |
|---|---|---|---|---|
| 1 | Give TRAIN and SHIP their location type back | Change (SQL) | Shared master | High |
| 2 | Extra Train / Ship rows take locations too | Change | api-ess, api-hris | High |
| 3 | Agree the city rule when the traveller picks a station in another city | Decision | api-ess, api-hris | Medium |

## 1. Give TRAIN and SHIP their location type back (shared master)

**Today:** `api-employee-self-service/docs/sql/2026-11-10-dinas-bus-train-ship-city.sql` sets `kode_location_type = NULL`
for BUS, TRAIN and SHIP, and `api-hris/docs/sql/2026-10-31-dinas-masters.sql` (commit `1b47a9ac`) seeds them that way.

**Needed:** a new dated SQL, and the api-hris seed changed to match:
- `TRAIN` → `STATION`, `SHIP` → `PORT`.
- `BUS` stays `NULL`. Keep the 11-10 SQL for Bus.
- Rows saved while Train / Ship had no location type keep their typed `origin_text` / `destination_text`. They must still
  open and show; nothing to backfill. Say whether editing such a row will now require a station or port.

**On the app:** done. The main ticket, return ticket and Edit transport follow `kode_location_type`; once the master is
back they show the station / port pickers.

## 2. Extra Train / Ship rows take locations too (api-ess and api-hris)

**Today:** `DinasRuleService::check` (api-ess, line 446) only uses locations when `$type->kode_location_type && ! $extra`.
An extra row always goes to the free-text branch and a location is refused with `value_uses_free_text_not_locations`
(line 463).

**Needed:** for an extra row whose type has a location type, require `origin_location` / `destination_location` of that
type, the same as the main ticket. Same change in api-hris (`DinasRuleService`, line 424), so OM edits follow it.

**On the app:** the extra Train / Ship still shows typed From / To until this is live; then it switches to the same pickers.
An extra Bus stays typed.

## 3. The city rule when a station is in another city (decision)

The picker lets the traveller open any city. The API checks that the origin serves the destination's origin city or its
province, and the arrival serves its destination city or province (`serves_city`, api-ess line 454-459). A station in
another province is refused on save, with the API's message. Please confirm this is wanted, or relax it (for example for
extra rows). The app does not filter the cities.

## Then on the front end

- **ESS (mobile):** city-grouped picker for stations and ports, done (`trip_location_sheet.dart`). Extra Train / Ship after #2.
- **web-hris (OM row form):** follows `kode_location_type` already; check once the master is back.
- **Canvas:** Train ticket with station pickers, a new board "station / port picker by city", Bus kept as a typed city,
  and the transport type sheet says station / city / port.
