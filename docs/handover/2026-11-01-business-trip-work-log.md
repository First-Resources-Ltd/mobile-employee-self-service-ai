# Business trip: work log

For: ESS mobile team · Date: 2026-11-01 · Branch: `feat/business-trip-v2`

What happened today on the new business trip (dinas flow baru): what the backend shipped, what the app does with it,
what was tested on the emulator, and what is still open. Earlier notes: `2026-10-31-business-trip-backend-notes.md`
(open points, all answered by the backend today) and `2026-10-31-business-trip-v2-test-report.md`.

## 1. Backend changes today

All by the backend team, merged to `main` on 2026-11-01.

**api-employee-self-service** (the API the app uses), `docs/api/dinas.md`:

| Commit | Change |
|---|---|
| `a3448cc` | Guest-only trips: `employee_travels` (1 = the employee travels, 0 = guest trip). An Employee or Myself trip has exactly one traveller and no guests. A guest trip has one or more guests, each with name, KTP number and phone. New `GET /dinas_request/companies`. |
| `100e688` | Detail returns `email_requester`, `email_employee`, `email_approver` and the travel agent. Hotels take a room type and breakfast **wish**, which Office Management (OM) confirms later; `room_types` in `GET /dinas_request/types`. A guest whose KTP belongs to a current employee is refused. |
| `bd93443` | `GET /dinas_request/file?id=&file_path=`: serves only the ticket and booking files of that trip, with file name and type. |
| `d594e51` | Finish is allowed from the start date on. Attendance runs to the earlier of the estimated end date and the actual return date. Detail has `late_return_days`; days after the estimated end count as absent. |

**api-hris** (OM web, not the app): OM can create a trip for someone else, record reschedule and refund fees, set the
travel agent, and manage room types. Fees are not sent to mobile.

## 2. App commits today

| Commit | Change |
|---|---|
| `9a640e9` | Model and service for `dinas_request`. |
| `b5f9d63` | The trip form sends to `dinas_request` (Myself, Employee, Guest). History, Requests and the trip detail read the new trips. Room type and breakfast in the hotel step. |
| `c00e1ff` | History card says "Waiting Office Management" when the leader already approved. |
| `f24407e` | **Leader approval of new trips.** Before, the inbox showed a new trip as a "Medical claim" and Approve or Reject failed with "Type not found". Now: shown as Trip; approve and reject use `PATCH /dinas_request/approve` and `/reject`; "Open full trip" link; a note when the requester changed an approved trip; Team trips history includes new trips and shows "waiting Office Management". New test `test/mss_history_dinas_test.dart`. |
| `9221e6c` | **⋮ menu on the Business trip list** for new trips, following what the server allows: View details, Edit request, Finish trip, Cancel request. **Edit request** changes purpose, dates and description (`PUT /dinas_request/header`) and warns when the change sends an approved trip back for approval. |
| `4755bc3` | **Open button for the booking file** of a whole transport or hotel booking in the trip detail (through `/dinas_request/file`). |

## 3. Backend features in the app

| Backend change | In the app |
|---|---|
| Guest trip, guests with KTP and phone, passport on international trips | Yes: form and detail |
| Company list for guest trips | Yes |
| Room type and breakfast wish, OM's confirmed values | Yes: hotel step and detail |
| Requester and approver email | Yes: detail (the employee's email is read but not shown) |
| Travel agent | Yes: detail |
| Ticket and booking files through `/dinas_request/file` | Yes: per traveller and per booking |
| Finish from the start date, late return days | Yes |
| Leader approve / reject of new trips | Yes (`f24407e`) |
| Edit | Purpose, dates and description only. Editing travellers, transport and hotel (backend endpoints exist) is not built. |

Checks: `flutter analyze` on the trip and MSS modules shows no issues; `flutter test` (23 tests) passes.

## 4. Emulator test

Android emulator, app hot-restarted from VS Code, logged in as EVAN CRISTIAN SEMBIRING (NIK 2021030141), server from
`environment.dart`.

| Check | Result |
|---|---|
| ⋮ on the pending new trip `DNS/2026/11/00004`; none on the canceled `00005` | Pass |
| Menu shows View details, Edit request, Cancel request; no Finish (trip not approved yet) | Pass |
| Edit request opens with the trip's purpose and dates | Pass |
| Save with description "Test edit": toast "Trip changed", detail shows "Description: Test edit" | Pass (trip `00004` now has this description on the server) |
| Leader inbox (MSS) | **Not tested**: the server answers "Access service is not available, try again later" |
| Open booking file | **Not tested**: no trip has been booked by OM yet |

## 5. Open points

1. **Server access check is down.** `CheckAccess.php` (api-employee-self-service) cannot reach the access service, so
   every call that needs a permission is refused: approval inbox, team activity, approve / reject. Trip calls without
   a permission (list, detail, edit) work. For the backend / server team.
2. **Leader approval needs live data.** The only waiting new trip is Evan's own (approver ANTO TONI). A member of
   Evan's team has to send a trip before approve and reject can be tested from Evan's inbox.
3. **Booking file button** can be checked once OM books a trip on the web and uploads a file.
4. **Emails not shown** in the detail of `00004`. Either the server the app uses does not have today's backend
   changes deployed yet, or those people have no email in biodata. Not confirmed.
5. **Before production** (backend release handover, `api-hris/docs/handover/2026-11-01-dinas-flow-baru-release-handover.md`):
   nothing has run on production. The SQL files (including today's guest trip, travel agent, fees and room type), the
   access seeds and the production `.env` still have to be applied, and the feature branches merged.
6. **Not built in the app:** editing travellers, transport and hotel of a trip; showing the employee's email.

Test data on the server: trips `DNS/2026/11/00004` (pending) and `00005` (canceled), made before today, named
"Test trip Claude…".
