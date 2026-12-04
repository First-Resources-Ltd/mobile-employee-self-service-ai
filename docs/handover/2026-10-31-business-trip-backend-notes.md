# Business trip (dinas flow baru): notes and open points for the backend

For: api-employee-self-service / api-hris team · From: ESS mobile · Date: 2026-10-31

The team decided to fold **Transport** and **Hotel** into **Business trip**: one request carries the travellers, the
legs, and the transport and hotel for each leg. The backend already built this flow (`feat/dinas-flow-baru`, merged and
deployed). The mobile app **follows the backend as it is**. This note records what the app does, and lists what we
wanted that the backend doesn't have yet, so you can tell us whether to add it, change it, or drop it.

References:
- Mobile contract: `api-employee-self-service/docs/api/dinas.md`
- Design: `api-hris/docs/superpowers/specs/2026-10-31-dinas-flow-baru-design.md`
- FE handover: `api-hris/docs/handover/2026-10-31-dinas-flow-baru-frontend.md`
- App design: ESS Redesign canvas, row "5 · Business trip" (boards `TripHistory`, `TripInfo`, `TripForm`, `TripHotel`,
  `TripReview`, `RequestDetail`, `TripApproval` and their popups). Rows 6 (Transport) and 7 (Hotel) are marked retired.

## What the app does

| Screen | Endpoints |
|---|---|
| History (Pending / Approved / Finished / Rejected / Canceled) | `GET /dinas_request` |
| Step 1 · Trip: request for, approver (read only), company, travellers (employee + guests), purpose, trip type, request type, route type, dates, description | `GET /dinas_request/types`, `GET /dinas_request/employees` |
| Step 2 · Route & transport: one card per leg (from / to city, dates), transports inside the leg (type, operator, locations, times, travellers) | `GET /dinas_request/locations`, `GET /dinas_request/operators`, city list |
| Step 3 · Hotel: hotels per leg (partner hotel for the employee's job level, or other hotel), check-in / out, guests | `GET /dinas_request/hotels` |
| Review → submit (one call) | `POST /dinas_request` |
| Detail: progress, travellers, legs with per-row status and per-traveller ticket / booking | `GET /dinas_request/detail` (buttons from `can_edit`, `can_cancel`, `can_finish`) |
| Edit (warns when it will go back for approval), cancel, finish trip | `PUT/POST/DELETE /dinas_request/*`, `PATCH /dinas_request/cancel`, `PATCH /dinas_request/finish` |
| MSS approval (superior) | `GET /get_trn_approval` (`type = dinas_request`), `PATCH /dinas_request/approve`, `/reject` |

Decisions taken on our side:
- **Editing** follows the backend: allowed until a row is booked, and an edit after the superior approved goes back to
  approval (revision + 1). Our first idea was "edit only until approved"; we dropped it.
- **Operator ("Maskapai / Penyedia")** is shown for every transport type, because the backend supports it. The team's first
  idea was "airline, only for airplanes".
- **Old Transport and Hotel screens** are hidden in the app (code commented out, not deleted). Old trips stay readable.
- The OM side (approve, book, issue, prices, ticket upload) stays on the **web** only.

## Open points

| # | Topic | Backend today | Ask |
|---|---|---|---|
| 1 | Request on behalf of a superior (web-hris) | OM can edit trips but not create them | OM-side create for O.M Transaction Officers |
| 2 | Trip for a guest only | Every trip has exactly one travelling employee | Decide if a guest-only trip is allowed |
| 3 | Company list | `kode_perusahaan` defaults to the employee's company | A list for the picker (all group companies) |
| 4 | Email Information / Email Approval | Not returned; notifications not built | Return the emails, plan the notifications |
| 5 | Hotel room type and breakfast | Not stored | New master + columns |
| 6 | Coming back later than the estimated end date | Days stay "business trip" until finished | Rule for absent days |
| 7 | Reschedule and refund fees | Non-goal | Columns for the O.M Transaction Officer |
| 8 | Travel agent next to airline | Agent is an operator with no type | Separate field? |
| 9 | "Car" as transport type | Taxi and Rental car (local) are seeded | Company car / own car? |
| 10 | Price visible on mobile | `harga` is in the detail | Who may see it |
| 11 | Approver when superior 01 and 02 are empty | Create is refused | Third fallback? |
| 12 | Ticket files on mobile | `file_path` per traveller | Confirm the employee can download them |
| 13 | One person per trip; guests only on a guest trip | One employee + optional guests on any trip | Refuse guests on employee trips; guest-only trips with KTP NIK, phone, passport |

### 1. Request on behalf of a superior (web-hris, not mobile)

The team wants an assistant role (e.g. the **O.M Transaction Officer**) to create a trip for someone above them.
Example: A is Head of Finance, B is O.M Transaction Officer. A asks B to create A's business trip. The approver must be
**A's** superior, not B's.

**Where:** this happens in **web-hris** (the OM web), not in the mobile app. Mobile keeps the backend rule as it is:
yourself or your direct subordinates (`/dinas_request/employees`).

What api-hris would need (today OM can edit any trip but not create one):
- `POST /trn_dinas` (or the name you prefer) on the OM side, same payload and rules (B–F) as `POST /dinas_request`, with
  a required `nik` = the traveller. Behind a new action on `ess_dinas_reservation`, e.g. `create`, given to the
  O.M Transaction Officer positions.
- An employee search for the picker (all employees, or the companies the user may handle).
- Approver stays the traveller's superior (`nik_superior_01`, else `_02` of **A**), stored in `approver_nik`. Step 1 then
  shows in A's superior's mobile inbox like any other trip.
- `created_by` = B. Rule A3 (step 1 auto-approved when approver = requester) must not fire, since B is not A's superior.
- Visibility: A sees the trip in mobile (as the employee, read only). Who edits or cancels it later: B on the web only,
  or A too? Today only the requester edits (rule I), and B has no mobile screen for it.
- Should OM approval (step 2) be skipped or still required when OM staff created the trip?

### 2. Trip for a guest only

The app's first step starts with **Assign for: Employee / Myself / Guest** (canvas boards `TripInfoEmployee`, `TripInfo`,
`TripInfoGuest`). Employee and Myself work with today's backend: Employee picks from `/dinas_request/employees` without
the `is_self` row (your direct team; you are their superior, so step 1 is approved automatically), Myself sends your own
`nik`. **Guest needs the change below.**

The team's form had "Assign for: Employee / Ourselves / Guest". For **Guest**, the trip is for someone who isn't an
employee, the approver is the requester's head, and the company can be any group company.

The backend has exactly one travelling employee per trip, with guests as extra passengers. If the requester is put in as
"the employee", they are blocked by rule F1 (overlapping trips, unfinished trips) for a trip they don't take.

Question: is a guest-only trip needed? If yes, one option is a header flag (e.g. `employee_travels = 0`) where `nik` is
the sponsor: they decide the approver and the company, but have no passenger row, no F1 check and no attendance
activity. If no, the app keeps guests as passengers on an employee's trip (what it does now).

### 3. Company list

The form shows the company (from the employee's profile) and lets the requester change it. For guests, the team wants to
pick from all group companies. Is there an endpoint for that list, or can one be added (e.g. `GET /dinas_request/companies`,
`kode`, `nama`)? Which companies may be picked?

### 4. Email Information and Email Approval

The team wants to show the requester's email ("Email Information") and the approver's email ("Email Approval"), filled
in automatically, and to notify both. The detail response has no emails, and notifications are a non-goal in the spec.

Ask: add `email_requester`, `email_employee` and `email_approver` to `GET /dinas_request/detail` (from biodata). And
when will notifications come (create, superior decision, OM decision, booking, issue)?

### 5. Hotel room type and breakfast

The team wants each hotel to carry a **room type** (fixed list) and whether **breakfast is included**.
Proposal (same pattern as the other masters):
- `mst_dinas_room_type` (`kode`, `nama`, `active`), CRUD on the OM web. Seed e.g. Standard, Superior, Deluxe, Suite.
- `trn_dinas_hotel.kode_room_type` NULL and `trn_dinas_hotel.breakfast_included` tinyint NULL.
- Room types in `GET /dinas_request/types`, and both fields in create / edit hotel and in the detail.

Is the requester's choice a wish (OM confirms when booking, like the operator), or binding?

### 6. Coming back later than the estimated end date

A single trip may have an **estimated** end date because the traveller doesn't know when they'll be back. The team's
rule: the trip ends when the last leg arrives at the home city (e.g. Jakarta → Pekanbaru, Pekanbaru → Bali on the 5th,
Bali → Jakarta on the 9th: done on the 9th). If the traveller comes back **later than the estimate**, the days after the
estimate count as **absent**, not business trip. A trip with no leg back home stays unfinished.

Backend today: the "finished" rule (F3) and manual finish (F4) match the first part. But the activity is written for
`start_date..end_date`, and manual finish is only allowed once `end_date` has passed.

Questions:
- What happens to the attendance days after the estimated `end_date` while the trip isn't finished: no activity
  (so they show as absent), or business trip?
- If the traveller extends, should they edit `end_date` (which goes back for approval), or is there another path?
- Should a late return be marked in the trip (e.g. `late_return_days`) for HR?

**Answer (decided 2026-11-01, built):**
- `end_date` stays the **estimate**; `actual_return_date` (set by `PATCH dinas_request/finish`) is the actual end. No new column.
- Attendance covers `start_date` to the **earlier** of the two. Back early: the later days are removed. Back late: the days after the
  estimate stay absent (not business trip).
- Editing `end_date` re-syncs attendance (it goes back for approval, that is also how to extend).
- **Finish is now allowed from `start_date` on** (not only after `end_date`), so an early return can be recorded. `actual_return_date`
  must be between `start_date` and today. `can_finish` follows this.
- `GET /dinas_request/detail` has a new `late_return_days` (days after `end_date`, 0 if on time / early / not finished).

### 7. Reschedule and refund fees

From the discussion, the **O.M Transaction Officer** records the reschedule fee and refund fee of a ticket. The spec
lists refund / reschedule as a non-goal. Proposal: `biaya_reschedule`, `biaya_refund` (int, NULL) and a short note on
`trn_dinas_transport_passenger`, entered on the OM web, shown read-only in the mobile detail (if prices are shown at all, see 10).

### 8. Travel agent next to the airline

The team's form had **Airline** and **Travel agent** as two fields (e.g. Garuda Indonesia, booked through agent X). In
the backend, an agent is an operator with no transport type, so a row holds either the airline or the agent, not both.
Should booking get a separate `kode_travel_agent` (OM side), or is one operator enough?

### 9. "Car" as a transport type

The team listed Train, Car, Airplane and Ship. The seed has Airplane, Bus, Train, Ship, Taxi, Rental car and Other. Is a
company car or the traveller's own car (reimbursed) a case to add? The OM can add types through the master; we only need
to know whether it needs special handling (no booking, no ticket).

**Answer (decided 2026-11-01):** no special handling. A company or own car is an ordinary type; the OM adds a "Car" type in the master if wanted.

### 10. Price visible on mobile

`GET /dinas_request/detail` returns `harga` per traveller. Should the requester and the employee see prices, and guest
prices? The app hides them until you confirm.

**Answer (decided 2026-11-01):** the backend keeps returning `harga`; the app decides whether to show it (and for whom).

### 11. Approver when superior 01 and 02 are empty

The team asked about a third fallback (`nik_superior_03`?). Today create is refused with "The employee's superior is
not set. Please contact HRIS". Keeping that is fine for us; just confirm it's the intended rule.

**Answer (decided 2026-11-01):** keep it. The approver is `nik_superior_01`, else `nik_superior_02`, else create is refused.

### 12. Ticket files on mobile

We keep the per-traveller ticket upload (OM web). The app wants to let the employee open each ticket / booking file from
the trip detail. Please confirm `ess_file` serves these paths to the requester and the employee. Guests have no login,
so the employee forwards guest tickets: OK?

**Answer (backend, 2026-11-01): OK, but use `GET /getFile?file_path=`, not `ess_file`.**
- `ess_file` is the api-hris web route, behind the OM reservation access keys. The app cannot use it.
- `GET /getFile?file_path=...` (api-employee-self-service, the route `FileService` already calls) needs only a logged-in
  user. It looks for the path in its own storage, then in api-hris storage (`HRIS_STORAGE_PATH`), where the OM uploads go.
- `GET /dinas_request/detail` returns `booking_file_path` on each transport / hotel row and `file_path` on each traveller.
  Only the requester, the employee and the step-1 approver can open a trip, so only they receive the paths.
- Guest tickets are in the same detail. The employee or requester opens them and forwards them. No guest login needed.
- `getFile` returns only the base64 string (no file name or mime type). Take the type from the path extension: png, jpg,
  webp or pdf.
- **Preferred: `GET /dinas_request/file?id={trip id}&file_path={path from the detail}`.** Same access as the detail
  (requester, employee, step-1 approver), and it serves only paths stored on that trip's rows. It returns
  `{file_name, mime_type, file}` with `file` as base64, so no guessing from the extension.
- `getFile` still works but does not check file ownership (same as other files it serves).

### 13. One person per trip, guests only on a guest trip

The team's rule (decided 2026-10-31, built in the app on sample data):
- The requester first picks **who the trip is for: Employee, Myself or Guest**. The form that follows depends on it.
- **Employee** (someone in your direct team, not yourself) and **Myself**: exactly **one** traveller, identified by
  the company NIK. No guests on these trips.
- **Guest**: one **or more** guests (e.g. a family), no employee travels. A guest is identified by the **KTP NIK and
  name**, plus phone number and **passport number** (required for an international trip). The approver is the
  requester's superior; the company is picked from all group companies (point 3).

Backend today: every trip has exactly one employee, and guests can ride along on any trip (spec example: family
travelling with the employee). So:
- Please refuse guests (`guests[]`, `POST /dinas_request/guest`) when the trip is for an employee (`nik` set).
- A guest-only trip needs the change in point 2 (no travelling employee; `nik` = sponsor for approver and company).
- `trn_dinas_passenger` for a guest needs `ktp_nik`, `phone` and `passport_no` (today: `guest_name` required,
  passport only on international trips). Is KTP NIK required, or name alone enough?

## Known limitations we will show in the app

- Locations are matched to the exact leg city (Badung vs Denpasar for DPS): the app tells the user to pick the city the
  airport serves.
- Legs can only be added at the end or canceled; the app has no "insert leg" action.
- A reject at either step is final; the app tells the requester to create a new trip.
