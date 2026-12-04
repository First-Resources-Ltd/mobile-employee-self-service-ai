# Business trip: decisions and to-do per repo

Date: 2026-11-03 · Status: **open tasks only. Finished work is removed from this file.** Section 6 lists where the backend differs from the decisions.

Backend docs, in `api-hris` and `api-employee-self-service`: `docs/handover/2026-11-03-dinas-release-b-frontend-guide.md` (screens), `2026-11-03-dinas-release-b-frontend.md` (contract). Hotel docs: `api-hris/docs/handover/2026-11-03-dinas-hotel-rooms-frontend.md`. Language of ESS messages: `message-localization.md`.

**The base flow:** the four diagrams (`C:\Users\ASUS\Downloads\New Flow Business Trip\`), the table `dinas.png` in the same folder, and the
hotel handover `api-hris/docs/handover/2026-11-03-dinas-hotel-rooms-frontend.md`.

This file replaces `2026-11-02-business-trip-new-flow.md` wherever the two differ. That draft still holds the background and the record of the old system.

---

## 1. Decisions

### Who approves

| Topic | Decision |
|---|---|
| Approver | Every employee has superior 1 and superior 2. Superior 1 approves. If the requester is superior 1, superior 2 approves. See C1. |
| Guest trips | **Excel, 2026-11-05: approval by the requester's superior, for the trip, a reschedule and a cancellation.** This replaces the earlier straight-to-OM decision. See `2026-11-04-business-trip-ess-backend-needs.md` section 1. |
| Employee trips | **No guests.** Only the employee travels. Guests go through a guest trip. |
| Who can create what | **Mobile ESS: Myself and Guest, plus Employee for users given access. Excel, 2026-11-04: follow the backend. An admin sets who may pick whom (`/dinas_target_access`), the list comes from `GET /employee_option`, and there is no automatic "above the user" rule in ESS.** HRIS has three separate buttons: Create Dinas (employee), Create Candidate Dinas and Create Guest Dinas (no more "Employee Travels" switch). Myself exists only in mobile ESS. Backend: `2026-11-04-business-trip-ess-backend-needs.md`. |
| Removing the OM approval step | Manager approval becomes final. See C2 for hotel rooms. |
| OM and cancelling a trip | **OM has no authority to cancel or refuse a trip.** Only the requester can ask, and the manager decides. Today `reject_dinas` lets OM end a whole trip, and it must go (see api-hris). |

### Request form

| Field | Decision |
|---|---|
| Who is this trip for | The app's sheet: Myself, Guest, and Employee for users with access. Summary and the submit confirm stay. |
| Employee passenger details | Name, NIK and phone come from the master data (biodata). **On an international flight, the user enters the passport in the transport form.** |
| Guest | One or more guests. KTP and phone required. **On an international flight, the user enters the passport in the transport form.** |
| Hotel-only international trip | **No passport.** The employee buys their own transport. |
| Passport on Domestic | **Never asked.** Passport appears only on an international trip, in the transport form, for the people on a flight. |
| Multi trip hotel | The user first picks which trip the hotel is for. Only hotels in that trip's To city are listed, and the dates stay within that city's stay. A trip that returns to the starting city can't have a hotel. Example: JKT→PKU lists PKU hotels, PKU→PNK lists PNK hotels, PNK→JKT isn't offered. |
| Arrival time | **Not shown in ESS.** The user enters only the departure time, as the estimate for booking. OM enters arrival in HRIS, because OM needs all the data. |
| Room quantity | Default 1, from 1 to 50. Locked for the requester after final approval; only OM can change it then. |
| Smoking | **The requester picks it on the form, using a dropdown.** Starts on Non-smoking. Copied to each room, and OM can adjust single rooms. |
| Room type | Removed from ESS. OM sets it per room. |
| Breakfast and Transport name | "No preference" and "Any" stay. Breakfast is a wish per hotel; the final value is per room. |

### Booking

| Topic | Decision |
|---|---|
| Price | **Excel, 2026-11-05: the requester has no part in the price, because the company covers the trip.** OM enters the amount at Issue, after the requester confirms. |
| Who confirms | Requester or traveller, whoever responds first. Guest trips: requester. |
| How | Per ticket or hotel, plus Confirm all. Reason chips on reject. |
| OM hotel steps | Assign rooms, then book with `tanggal_pesan` (required, entered by OM). **The system creates the GL as soon as every room has a type; there is no Create GL button.** OM has the number in time for the hotel email. |
| GL number | **Re-book: a new number**, because it is a new booking. **Reschedule: the same number, with the new dates.** |
| OM can't process | OM processes transport and hotel: **either one, or both in one action**. If OM can't book an item, for example the flight or hotel is full, OM sends that item back to the requester with a required reason. **This doesn't cancel the item or the trip.** **To confirm:** Excel is deciding whether this step stays. |

### Changes after approval

| Topic | Decision |
|---|---|
| Edits | **Excel, 2026-11-04: transport and hotel changes go straight to OM, and OM sees the change history. Everything else goes back for approval, notes included.** Booked items can be edited (OM updates the offer, the user accepts again). Issued items: refund or reschedule only. See `2026-11-04-business-trip-ess-backend-needs.md`. |
| Reschedule | Requester picks the items and new dates. Manager approves, then OM checks with the agent. **Excel, 2026-11-05: on every trip, the requester's superior approves, and any later approval belongs to the requester too.** |
| Reschedule rejected by manager | **Excel, 2026-11-06: no more reschedule requests on that item only. Other items can still be rescheduled.** The employee keeps the previous ticket and can still cancel. |
| **Status badges** | **The trip can show two badges: `Trip Approved` (renamed from Approved) and `Reschedule Rejected` (new).** |
| Cancel the whole trip | **Cancels everything: the trip, its transport and its hotels.** A warning pop-up explains this first. **On the OM side, this is called Refund.** |
| Refund request | **Excel, 2026-11-04: only the requester (the trip's creator).** OM can also request one. The backend calls this supplier cancellation. |
| Superiors | **Changed 2026-11-06 (ESS PR #17, live on dev):** ESS no longer requires both superiors. Superior 1 approves. If superior 1 is missing or is the requester, superior 2 does. The trip is refused only when neither can. A golden ticket holder needs none. |
| Cancel one item | **From the trip detail, the user can cancel a single transport or hotel. Excel, 2026-11-06: a Pending item is removed at once, and a Book or Issued item goes straight to OM, with no manager step.** **When every item is cancelled, the trip ends as Cancelled, the same as a cancelled trip.** |
| Cancel with booked or issued items | **Excel, 2026-11-05: follow the diagrams.** Requester asks, manager approves, OM checks with the agent. Not available: the flow ends and the ticket stays. Available: refund amount, refund option, cancellation file. Booked but not issued: same steps without the refund amount (assumed, to confirm). |

### Candidate

**Excel, 2026-11-06: follow the backend where it differs from the diagram.** OM does this by hand in web-hris, and mobile doesn't change. OM books, records the candidate's acceptance with a required note, then issues. This applies to a candidate with no family too. Steps are in `docs/ESS_Knowledge/trip/business_trip_flow.md` section 4.
**Issued tickets reach Portal Recruitment automatically, by the system (parked while Evan works on recruitment).** OM still sends them to the recruiter by hand.
**OM enters the candidate's hotel, and can edit it in HRIS.** The candidate does not enter it.

---

## 2. Web-hris must match the diagrams

Build the OM side in the order below. Steps marked **(handover)** come from the hotel handover and are not drawn in the diagrams.

| Flow | OM steps |
|---|---|
| **Book** | Pick travel agent → assign rooms **(handover)**; the system creates the GL when every room has a type → book with booking file and `tanggal_pesan` **(handover)** |
| **Requester rejects** | Pick travel agent → re-book with a **new GL** → requester checks again (repeats) |
| **Requester confirms** | Enter amount → payment option → issue with issued file |
| **Reschedule** | Check with the agent → if not available, back to the requester → book → requester confirms or rejects → amount → payment option → issue. **Same GL, new dates.** |
| **Cancel / Refund** | Check with the agent → if not available, ends and the ticket stays → refund amount → refund option → cancellation file |

OM can edit these at book, re-book and issue: transport, passengers, transport name, hotel, guests, hotel name, breakfast, room quantity, travel agent.
Remove Approve and Reject from the normal trip flow.

---

## 3. To-do

### Database (SQL in `api-hris/docs/sql`, reviewed before it runs)

- [ ] `trn_dinas_transport`: arrival date and time, entered by OM.
- [ ] `trn_dinas_hotel`: travel agent (`kode_travel_agent`, same as `2026-11-01-dinas-travel-agent.sql` does for transport).
- [ ] Transport and hotel rows: OM return time, person and reason. **Only if the return step stays.**
- [ ] New tables for reschedule requests, with items and approvals. Hold the new ticket on the request until it is issued, so `nomor_tiket` and `file_path` aren't overwritten.
- [ ] Refund option and cancellation file. `harga_refund` is calculated, so decide whether OM enters `biaya_refund` or the refund amount the diagram shows.
- [ ] `mst_dinas_media`, `mst_dinas_metode_pembayaran`, `mst_dinas_kelas_maskapai`: no `CREATE TABLE` was found on `main`, yet `2026-11-02-dinas-ticket-finance.sql` says to run after them. Add the scripts and confirm the `nama` length (the web forms use 100, from room type).
- [ ] `trn_dinas_new_approval.step`: decide the values for normal trips. Candidate trips still log `om`.
- [ ] Plan how trips waiting at `Pending OM` move across at release.

### api-employee-self-service

- [ ] Final approval = manager approval. On a guest trip, the requester's superior approves.
- [ ] Approver rule from section 1: if the requester is superior 1, superior 2 approves. No automatic approval on normal trips (`DinasRequestController.php:187`).
- [ ] Move what depends on `om` approved: attendance, Finish, Add return.
- [ ] Read employee name, NIK and phone from biodata (`no_telp_01`, `no_telp_02`).
- [ ] Passport rule: required only when OM books a flight for that person, employee or guest. Not required on a hotel-only international trip. Today `DinasRuleService.php:177-183` requires it for every guest on an international trip, so the server refuses a hotel-only international guest trip until this is done.
- [ ] Room quantity lock: it keys off OM approval; move it to the manager approval.
- [ ] Reschedule requests, with the block after a manager rejection, and their MSS items.
- [ ] Only big changes re-approve. Today every edit goes through `reset_for_reapproval` (`DinasRequestEditController.php:286`); check it and keep notes and small corrections out.
- [ ] A status for each trip's badges, so the app can show `Trip Approved` and `Reschedule Rejected` together.
- [ ] Notifications.
- [ ] **Language:** Release B refusals are hard-coded English (`DinasCancellationService.php:213`, `DinasRequestLifecycleController.php:45`) and have no entry in `lang/id`, so Indonesian users get mixed languages. Add them to both catalogs.
- [ ] **Stale and frozen refusals need a code.** The Release B guide (section 3) says to react to messages by how they start, for example "Dinas revision is stale". The localization doc says never to compare message text, and it adds no codes. Add a field such as `code` for the stale, frozen and blocked cases, so the apps can reload or show the right prompt in either language.
- [ ] Section 6: D1, D2 and D3 are decided, see `2026-11-04-business-trip-ess-backend-needs.md` section 12 for D1 and D3. D2 needs no change.

### api-hris

- [ ] Remove `approve_dinas` and `reject_dinas` from the normal flow. **OM must not be able to end a trip.** Keep candidate trips working.
- [ ] Check OM's `DELETE /dinas_destination`, `/dinas_transport` and `/dinas_hotel`: confirm that removing the last active item can't leave OM effectively cancelling a normal trip.
- [ ] Create empty rooms at the final approval moment instead of inside `approve_dinas` (C2). The call is `DinasBookingService::ensure_rooms`. Check candidate trips as well.
- [ ] Return transport, hotel or both in one action, with a reason. **Only if the return step stays.**
- [ ] Create the GL on the server when every room has a type: in `assign_dinas_hotel_rooms`, and in `DELETE /dinas_hotel_room` when the last untyped room is removed. Until then web-hris calls `generate_gl_dinas_hotel` right after those saves.
- [ ] "Create rooms" on older trips: copy the old room type into the new rooms. Check whether this still leaves the old type blank.
- [ ] `GET /dinas_types`: also accept the `.issue` access key (`config/access_routes.php:624` has `.create`, `.book`, `.edit`), so a user with only `.issue` can load media, payment method and airline class.
- [ ] Access seed in `api-users-new`: view, create, edit and delete for `ess_dinas_media`, `ess_dinas_metode_pembayaran` and `ess_dinas_kelas_maskapai`, for HRIS Super Admin plus grants, the same way as `2026-11-01-seed-hris-web-dinas-room-type.sql`. It wasn't found in that repo, and without it the three master screens stay hidden.
- [ ] Reschedule keeps the GL and updates the dates.
- [ ] Travel agent on hotel booking.
- [ ] Reschedule and Refund queues: availability, book, amount, issue, refund option, cancellation file.
- [ ] Arrival time on the OM booking forms.
- [ ] Re-issue path: none exists yet. Refund option is new.
- [ ] Candidate: send and update issued tickets to Portal Recruitment automatically. `cancel_dinas_candidate` stays for now; **to confirm** with Excel, as OM creates these trips itself.
- [ ] Publish the contract for web-hris.

### web-hris

- [ ] The flows in section 2.
- [ ] Remove the extra GL call after assigning rooms once the server creates the GL itself.
- [ ] Show the requester's smoking choice and rejection reasons.
- [ ] **Release B (after the current tests):** book with `prices`, issue with `id_round` and `offer_version`, buttons from `capabilities`, confirmation badges, replace offer, supplier cancellation, re-book, booking history, fees, candidate confirmation.
- [ ] Arrival time and hotel travel agent on the OM forms.
- [ ] Reschedule and Refund queues, with the cancellation file.
- [ ] Return transport, hotel or both in one action, with a reason.
- [ ] Candidate, following the backend: recruiter's contact for sending tickets (the screen only gives the candidate's); OM enters and edits the candidate's hotel.

### Portal Recruitment (`api-portal-recruitment`, `web-career`)

- [ ] Receive and update a candidate's issued tickets from the system.
- [ ] Show them in the portal.

### Mobile (`lib/redesign/modules/trip`): canvas first, code only when asked

- [ ] Form: employee details from biodata, passport in the transport form on international flights (today it is on the first step), smoking dropdown.
- [ ] Copy hotel dates and guests from transport.
- [ ] Badges: `Trip Approved` and `Reschedule Rejected` for trips only, **using the status the backend sends**. Done when the backend's badge status is ready. `AppStatus.fromApi` turns any status containing "approve" into the shared `Approved` label, so trips must show the backend's text. `utils/enum.dart` stays as it is.
- [ ] List: "Needs your action" group at the top.
- [ ] One "Change or cancel trip" button. Show "Your ticket is still valid" during a request. Hide Reschedule after a manager rejection.
- [ ] Cancel one transport or hotel from the detail. When every item is cancelled, show the trip as Cancelled.
- [ ] MSS: a Reschedule row with old and new dates side by side, once the backend sends it. New trip and Cancellation labels are done.
- [ ] Remove "Waiting Office Management". Move Add return and Finish to the new approval moment.
- [ ] **Release B (after the current tests):** supplier cancellation, booking history.
- [ ] **Edit request covers the whole trip:** bring Company, Trip type, Request, Route, transport, hotel, guests, passport and destination cities into `screen_trip_dinas_edit.dart`, using the existing routes. **Excel, 2026-11-05: For, Employee and Traveller are not editable; the user cancels and creates a new trip.** Requester email and Approver stay read-only. Still to decide: whether changing Trip type, Route or Request clears the rows that become invalid, and how one save holding both header and transport edits handles approval.
- [ ] **Room quantity:** lock it after final approval. Today the app locks it only after OM creates rooms, so an approved trip still shows the stepper and the server refuses the change.

**Bugs from the live test, 2026-11-04.** Emulator, real data, account NIK 2099999998, trip `DNS/2026/11/00007`. Bugs 1 and 2 were fixed in code on 2026-11-05 and not yet run on the emulator. The rest are open.

| # | What happens | What should happen | Severity | Where |
|---|---|---|---|---|
| 1 | Cancel request always fails with "Dinas revision is stale; reload this trip". Reloading doesn't help | The app sends `revision`, and the request goes to the superior | Blocks use | `service_dinas.dart:138` sends only `id` and `reason` |
| 2 | After bug 1 is fixed, the app would say "Request canceled" while the server only sends it to the superior. No pending state is shown | Say it was sent for approval, and show `cancellation_pending` | Wrong data, read from code | `controller_trip_dinas_detail.dart:64` |
| 3 | Add hotel: the partner hotel picker shows no list, toast or loading sign on a saved trip, for over two minutes. New trip works for the same city | The list opens, or a message shows | Blocks use, Other hotel still works | `screen_trip_item_edit.dart:158`. Cause not confirmed |
| 4 | The Remove sheet shows the purpose `tes`, not the item, says "Reason for cancelling", and its red button says "Cancel request" | Name the item and say Remove | Cosmetic, risky | `controller_trip_dinas_detail.dart:116` |
| 5 | A transport note saves, but the trip detail never shows it | Show the note on the row | Cosmetic | Trip detail in `screen_trip_form.dart` |
| 6 | Remove shows "Saved" | Show "Removed" | Cosmetic | `controller_trip_dinas_detail.dart:118` |
| 7 | X closes New trip without asking | Ask before losing the form | Cosmetic | Seen in the first test |
| 8 | City shows "(none)" | Show a clean empty value | Cosmetic | Seen in the first test |

**Live test, 2026-11-06.** Emulator, real API, requester DUMMY SEKRETARIS (2099300002), superior and test traveller Evan (2021030141).

| Trip | Type | Result so far |
|---|---|---|
| `DNS/2026/11/00008` | Employee, for Evan | Update 2026-11-07: ANTO TONI approved. An edit went back to Evan, who approved it. Two cancel requests reached Evan, froze the trip, and both were rejected, which unfroze it. OM booked it, and Evan, the traveller, accepted on mobile. DUMMY SEKRETARIS then sees Accepted with no Confirm, so the first answer counts. Waiting for OM to issue |
| `DNS/2026/11/00009` | Guest, Test Guest | Evan, the requester's superior, approved it in MSS. Update 2026-11-07: OM booked it, and DUMMY SEKRETARIS accepted on mobile. OM issued it (TEST-00009). A reschedule went to Evan, who rejected it: Reschedule Rejected shows beside Trip Approved, the notice arrived and opens the trip, Reschedule is gone and Request refund stays. A refund went straight to OM with no superior step. Waiting for OM to process the refund |
| `DNS/2026/11/00011` | Employee, Rental car, round trip | 2026-11-07. Form hides the return leg and takes free-text pick-up and drop-off. The server accepted it, and ANTO TONI approved it. Waiting for OM to book |
| `DNS/2026/11/00010` | Employee, no booking | 2026-11-07. ANTO TONI approved, an edit went back to Evan, Evan approved it, then approved the whole-trip cancel. Canceled, nothing for OM to do |

The Employee option also works: the picker shows EDBERT and EVAN, who come from job level (ESS PR #16). Earlier submits were refused with "Kedua atasan karyawan harus sudah diatur" until PR #17 went live.

**To fix in the next update, from this test:**

| # | What happens | What should happen | Severity | Where |
|---|---|---|---|---|
| 9 | A Guest trip looks like the requester's own trip in MSS. The card and approval page show the requester and "New trip", with no guest until Open full trip | Show that it's a Guest trip and name the guests | Risky | MSS approval card and approval page |
| 10 | Trip detail shows the guest's full KTP number to the approver, while the form hides the middle digits | Hide the middle digits on the detail too, if showing it in full isn't intended. **Excel to confirm** | Privacy | Guests card in the trip detail |
| 11 | New trip form took about 40 seconds on grey blocks for this account. Taps made during the wait still land once it loads, which typed "Test tripTest trip" | Load faster, and ignore input until the form is ready | Slow, confusing | `controller_trip_form.dart` load step |
| 12 | Success toast "Perjalanan dinas disetujui" is Indonesian on an English screen, with the language set to Bahasa Indonesia | One language per screen | Cosmetic | Server message shown as is |
| 13 | If `/employee_option` fails, the Employee option just disappears with no message. It was written that way before the target access table existed | Show an error when the call fails. **Excel to confirm** | Small | `service_dinas.dart:38` |
| 14 | The Guest form names an approver from the app's own lookup, and only the final submit finds out the server refuses. With a requester who has no usable superior, the whole form is filled for nothing | Warn before the form is filled. Check the rule again after PR #17 | Small | `controller_approver.dart`, `controller_trip_form.dart:134` |

**For the next test.** Use the running app on the emulator. Logins are shared by Excel, not kept here.

| Who | NIK | Used for |
|---|---|---|
| DUMMY SEKRETARIS | 2099300002 | Requester on both trips |
| Evan | 2021030141 | Traveller on `00008`, requester's superior |
| ANTO TONI | 2026070002 | Evan's superior, first approver on `00008` |
| OM | Web-hris | Books both trips |

**Still to test on these trips:**

- [x] `00008`: ANTO TONI approves.
- [x] `00009`: check how the approved trip looks to DUMMY SEKRETARIS.
- [x] `00009`: the requester sees OM's booking and accepts it (2026-11-07).
- [x] `00009`: OM issues, then check the issued view on mobile (2026-11-07).
- [x] `00008`: OM books, then DUMMY SEKRETARIS or Evan accepts, and the first answer counts (2026-11-07).
- [x] `00009`: a rejected reschedule blocks that item only, and a refund goes straight to OM (2026-11-07).
- [ ] `00009`: OM processes the refund, then check it on mobile.
- [ ] `00008`: OM issues, then a reschedule that Evan approves, through to OM.
- [ ] `00011`: OM books the Rental car, then accept and issue.
- [x] `00008`: edit and cancel approvals go to Evan, the requester's superior (2026-11-07).

**Not tested yet:** the Guest rule that only the requester can accept, because a guest has no login.

**Open test data:** `DNS/2026/11/00007` is still Pending because of bug 1. It has 2 rooms and the description `test description`. After the fix, cancel it from the app, which sends it to EDBERT FELIX FANGASADHA to approve. Otherwise that approver can reject it.

---

## 4. Release notes

- **Release B cutover:** write pause, structure SQL and backfill, clear the Laravel config cache in both APIs, then switch both frontends. Old app builds misbehave after this: cancel no longer cancels, and book and issue need new fields.
- **Language change:** coordinate with the mobile release, so the app already sends `Accept-Language`.

---

## 5. Assumptions

| # | Point | Written here as |
|---|---|---|
| C1 | If the requester is superior 2, or a superior raises a trip for someone else, does anything skip approval? | Nobody approves their own request, and nothing is automatic |
| C2 | The handover creates rooms inside `approve_dinas`, which the flow removes. | Rooms are created at final approval: manager approval, guest trips included |

---

## 6. Where the backend differs from the decisions

**D1, D2 and D3 are decided. The backend can change D1 and D3, and D2 already matches.**

| # | Topic | Decision in this file | Backend on `main` |
|---|---|---|---|
| D1 | Who accepts a booking | **Decided, Excel, 2026-11-05:** requester or traveller, whoever responds first. Guest trips: requester. | Only the employee on the trip (`$trip->nik`, `DinasRequestLifecycleController.php:44`). |
| D2 | Cancel one item | **Decided, Excel, 2026-11-06:** a Book or Issued item goes straight to OM, with no manager step. | Requester asks and OM completes or rejects, with no manager. Only the trip's creator can ask from ESS. |
| D3 | Cancel a trip with booked items | **Decided, Excel, 2026-11-05:** follow the diagrams, see "Cancel with booked or issued items" in section 1. | Refused with `cancel_blockers` until OM has cancelled those bookings. |
