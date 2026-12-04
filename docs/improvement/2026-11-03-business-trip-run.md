# Run: business trip new flow (mobile and web-hris)

To start, Excel opens a new chat and says: **"run docs/improvement/2026-11-03-business-trip-run.md"**. Excel can also name a part: "run it, mobile only" or "run it, web only".

The backend team is doing the backend work now. This file covers what's left for us: the canvas, the mobile app and web-hris.

Status: **ready, not started.** Update the checkboxes here as work finishes, so the next chat can pick up where this one stopped.

---

## Read these first

1. `docs/improvement/2026-11-03-business-trip-todo.md`: the decisions. Where it differs from anything else, it wins.
2. The four diagrams and the table `dinas.png` in `C:\Users\ASUS\Downloads\New Flow Business Trip\`.
3. The hotel handover: `api-hris/docs/handover/2026-11-03-dinas-hotel-rooms-frontend.md` on the backend branch. Its `approve_dinas` trigger is replaced by final approval (to-do C2).
4. The contracts, read from the backend branch: `api-employee-self-service/docs/api/dinas.md` and `api-hris/docs/api/ess/dinas.md`.

## Rules for this run

- **Real API only.** No dummy data, no guessed endpoints, no client-side stand-in for a missing backend rule.
- **Buttons follow the API:** use `can_*` flags and the status from the backend, not rules rebuilt in the app.
- **Follow the current style** on mobile: no new card shapes, colours or `Color(0x...)`.
- **Touch only what this file lists.** Ask before editing shared files, such as `lib/redesign/utils/enum.dart`.
- **Don't commit or push** until Excel asks. In web-hris, use the `commit-split` skill when Excel does.
- **Testing on mobile:** use the emulator app Excel already has running, driven by adb, against the server in `environment.dart`. No probes, rebuilds or local PHP without asking.
- **Testing on web-hris:** use the `e2e-mock-test` skill, so the shared dev DB doesn't change.
- **Test data** uses plain words, such as "Test trip".
- **Write-ups stay in chat.** Ask before creating an Artifact or a Claude Doc.
- Report in plain language. Excel reviews designs, not diffs.

**Canvas:** Excel moved it to another account on 2026-11-03: skip Step 1 here and don't wait for design approval. That account adds the boards from `docs/canvas-handoff/business-trip-new-flow/README.md`. Build to `docs/canvas-handoff/business-trip-new-flow/preview.png` and the boards in that folder.

---

## Step 0: Check the backend. Always do this first

The backend owner works on branches and merges through pull requests. **Check `origin/main` and `origin/feat/dinas-hotel-stars-masters`.** Until that branch is merged, build against it and expect it may still change. Newer backend branches count too.

1. In `api-hris` and `api-employee-self-service`, fetch with `git -c http.sslBackend=schannel fetch origin`, and read those branches with `git show` and `git grep`. Don't switch or pull those repos without asking.
2. Check each signal below in the code and the contract. Use the `sync-api` skill for web-hris calls.
3. Show Excel a table of each part: ready or not ready.
4. Build only the ready parts. List the rest as waiting. If a contract differs from the to-do, stop and ask Excel.

| Signal on those branches | Unlocks |
|---|---|
| `jumlah_kamar`, `rooms`, `assign_dinas_hotel_rooms`, `generate_gl_dinas_hotel` | M2 (hotel fields), M3, W2 |
| Smoking choice on the hotel request | M2 (smoking), W2 (showing it) |
| `Pending OM` removed; no OM step on normal trips | M1, W1 |
| Employee phone from biodata; guest and passport rules | M2 (passengers) |
| Confirm and reject per item | M4, W4 |
| Reschedule and cancel requests; cancel one item | M5, M6, W5 |
| OM return of transport, hotel or both | M3 (reason), W3 |
| `kode_dinas_media`, `kode_dinas_metode_pembayaran`, `kode_dinas_kelas_maskapai` | W2 (issue form), W6 |
| Arrival time; travel agent on hotel | W2 |
| Candidate changes | W7 |

---

## Step 1: Canvas (mobile design)

Use the `ess-canvas` skill. Design everything in the to-do's Mobile list, even parts whose backend isn't ready, so the design is reviewed once.

- [x] Form: biodata details, passport on international flights, departure time only, room quantity, smoking dropdown, no room type.
- [x] Detail: what's-next card, booking check, reason chips, rooms, GL.
- [x] Badges: `Trip Approved` and `Reschedule Rejected` together.
- [x] "Change or cancel trip", reschedule screen, cancel warning pop-up, cancel one item.
- [x] List: "Needs your action".
- [x] MSS: request labels, old and new dates.

Merge into the live canvas, and render each popup and screen to PNG at Excel's device size to check it. Status on 2026-11-03: 17 boards drawn (`TripNF*`, planned as row 5c from x=7117, y=8574), **not published**: this session's account has read-only access to the canvas, and the canvas has a newer version than the one these were built on. Waiting for Excel's review.

**Then stop and show Excel. Start the mobile code only after Excel approves the design.**

---

## Step 2: Mobile (`lib/redesign/modules/`)

Do these in order. Run `flutter analyze` and `flutter test` after each one.

- [ ] **M1, Approval moment.** `trip/model/model_dinas.dart`: `omApproved`, `canAddReturn` and the status mapping. `trip/screen/screen_trip.dart:185` and `trip/screen/screen_trip_form.dart:761`: remove "Waiting Office Management". Update the wording that says Office Management approves, including the guest wording.
- [ ] **M2, Form.** `trip/screen/screen_trip_form.dart`, `trip/controller/controller_trip_form.dart`, `trip/model/model_trip_form.dart`. Send `jumlah_kamar` (default 1, from 1 to 50) and remove `kode_room_type_requested` (`controller_trip_form.dart:539`). Add the smoking dropdown, starting on Non-smoking, and remove the "Non-smoking" hint from the hotel note. Add the NIK lookup, biodata details and passport on international flights. Ask for departure time only. Update `test/trip_include_body_test.dart`.
  - Done 2026-11-03 (uncommitted): `jumlah_kamar` with the room quantity buttons, room type removed. Employee option removed: mobile has Myself and Guest only. Waiting on the backend: smoking dropdown, biodata details, passport rule.
- [ ] **M3, Detail.** `ScreenTripDinasDetail` in `screen_trip_form.dart`, `trip/controller/controller_trip_dinas_detail.dart`. What's-next card. `rooms`, `tanggal_pesan` and `no_gl`, read only, falling back to old fields when `rooms` is empty. A null `breakfast_included` means not confirmed yet. Lock room quantity once `rooms` isn't empty. Show OM's return reason.
  - Done 2026-11-03 (uncommitted): rooms, `tanggal_pesan` and `no_gl` in the detail, with old fields as fallback. The app has no hotel edit, so there is no room quantity to lock yet. Waiting on the backend: what's-next card, OM's return reason.
- [ ] **M4, Booking check.** Confirm or reject per item, Confirm all, reason chips. Reuse the existing `EssBookingBox` look.
- [ ] **M5, Change or cancel.** `trip/services/service_dinas.dart` and new screens in `trip/screen/`. One entry button. Choose items and new dates. Cancel with the warning pop-up. Cancel one item. "Your ticket is still valid". The two badges. Hide Reschedule after a manager rejection, and keep Cancel.
- [ ] **M6, MSS.** `mss/controller/controller_mss.dart`, `mss/model/model_mss.dart`, `mss/services/service_mss_history.dart`. New item types, labels, old and new dates. Update `test/mss_history_dinas_test.dart`.
- [ ] **M7, List and notifications.** `trip/controller/controller_travel_history.dart` and `screen_trip.dart`: "Needs your action" group. `notification/screen/screen_notification.dart`: open the exact trip. Check `requests/controller/controller_requests.dart`, which also reads trips.

**Finished when:** each trip type (Myself, Guest) has been run on the emulator from request to issue, plus a reschedule and a cancel. Report anything that couldn't be tested.

---

## Step 3: Web-hris (`D:/Workspace/web-hris`)

Excel asked for separate agents, so **start this part as its own agent** after Step 0, pointing it at this file and the to-do. It doesn't need to wait for the canvas. Follow the agent's result and report it to Excel.

Main folder: `lib/modules/ess/om_transaction/dinas_reservation/`. Run `flutter analyze` after each part. Follow the order in the to-do's section 2.

- [ ] **W1, Approval.** Remove Approve and Reject from the normal flow: `screen/screen_ess_dinas_reservation_detail.dart`, `controller/controller_ess_dinas_reservation_detail.dart`, `services/service_ess_dinas_reservation.dart`. Keep candidate trips working.
- [ ] **W2, Booking and hotel.** The handover's checklist (its section 6), except that the system creates the GL with no button (see the to-do): room quantity, room list, assign rooms, add and remove rooms, required `tanggal_pesan`, "Create rooms" on older trips. Forms: `widgets/dialog_book_dinas_row.dart`, `widgets/dialog_form_dinas_row.dart`, `widgets/dinas_leg_card.dart`. Add arrival time, hotel travel agent, and the requester's smoking choice. Add payment and media on issue.
  - Partly done (uncommitted in web-hris, tested on mocks only): room quantity, room list, assign, add and remove rooms, automatic GL, required `tanggal_pesan`, "Create rooms", and media, payment method and airline class on issue. Waiting on backend: arrival time, hotel travel agent, the requester's smoking choice.
  - The GL is created when every room has a type. Excel tests against the real server once the branch is on dev.
- [ ] **W3, Return.** Return transport, hotel or both in one action, with a required reason.
- [ ] **W4, Confirmation.** Show rejection reasons. Issue only after confirmation. Re-book creates a new GL.
- [ ] **W5, Reschedule and Refund queues.** Availability, book, amount, payment option, issue. Refund amount, refund option, cancellation file. Reschedule keeps the GL with new dates. Whole-trip cancel appears here as Refund.
- [x] **W6, Masters.** Screens for media, payment method and airline class, using the `scaffold-feature` skill.
  - Screens done (uncommitted in web-hris, tested on mocks only). Nobody can open them until the backend adds the `ess_dinas_media`, `ess_dinas_metode_pembayaran` and `ess_dinas_kelas_maskapai` access seed.
- [ ] **W7, Candidate.** Match the diagram: amount, payment option and issued file while completing the trip, no separate booking step, issue within 30 days after MCU, recruiter contact, OM enters and edits the candidate's hotel.

**Finished when:** each flow in the to-do's section 2 has been tested with `e2e-mock-test`, and the results are reported.

---

## Not part of this run

- Backend and SQL: the backend team is doing these from the to-do.
- Portal Recruitment (`api-portal-recruitment`, `web-career`): automatic ticket sending. Mention in the report if it's still missing.
