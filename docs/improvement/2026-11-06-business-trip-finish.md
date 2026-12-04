# Run: finish business trip (2026-11-06)

To start, Excel opens a chat and says: **"run docs/improvement/2026-11-06-business-trip-finish.md"**. Excel can also name a part, such as "run Part 2 only".

Status: **in progress.** Step 0 was done on 2026-11-06. Tick the boxes as work finishes, so the next chat can pick up where this one stopped.

---

## Where we are

**48 of 55 flow steps are in the code (87%), counted on 2026-11-05.** Ryuivan's merges on 2026-11-06 add the 4 steps listed in Part 1, which makes 52 of 55. That is this plan's estimate, not a recount. Nothing has been tested end to end on a real server.

| Flow | Done |
|---|---|
| Self | 13 of 14 |
| Guest | 13 of 14 |
| Other Employee | 12 of 14 |
| Candidate | 10 of 13 |

**Tomorrow's target is 52 of 55 (95%), tested on the dev server.** The last 2 steps are parked: Portal Recruitment send and the candidate trip update wait for Evan's recruitment work.

**We can't finish alone.** Part 1 belongs to the backend team, and it decides how far the rest can go.

## Rules for this run

- **Front end only.** Never edit `api-hris`, `api-employee-self-service` or `api-users-new`. Read them only, from `origin`, without pulling or switching their branches. Backend gaps go in `docs/handover/2026-11-04-business-trip-ess-backend-needs.md`.
- **Check both sides before reporting a gap.** Open the file and quote it.
- **Real API only.** Buttons follow the API's `can_*` flags. No dummy data or guessed endpoints.
- **Follow the current style** on mobile. Palette colours and existing widgets only.
- **Testing on mobile:** use the emulator app Excel already has running, driven by adb, against the server in `environment.dart`. No probes or rebuilds without asking.
- **Testing on web:** use the `e2e-mock-test` skill, so the shared dev database doesn't change.
- **Test data** uses plain words, such as "Test trip".
- **Commits:** only when Excel asks. Don't push. Never commit `pubspec.lock`.
- **Partial staging:** never use `git apply --unidiff-zero`. Check each commit builds before starting the next. Treat every commit as public as soon as it's made.
- **Write-ups stay in chat.** Ask before creating an Artifact or a Claude Doc.
- Report in plain language.

---

## Step 0: check the backend first

- [x] Fetch all three API repos. Use `http.sslBackend=schannel`.
- [x] Is `feat/dinas-backend-fixes-2026-11-06` merged into `api-hris` main? Yes, PR #17.
- [x] Does `api-hris` have the whole-trip cancel? Yes.
- [x] Is `can_complete_booking_cancellation` still blocked while the trip is frozen in `api-hris`? No, OM can answer.
- [x] Do cancellation, reschedule and re-approval on an Employee trip now go to A's superior? Yes, but that manager can't open the trip. See section 1 of the needs doc.
- [x] Has the backend answered whether `docs/sql/2026-11-06-dinas-trip-cancellation-link.sql` was run, and whether ESS `main` is deployed? Yes, deployed (Excel, 2026-11-06).
- [x] Tell Excel what changed before starting work.

## Part 1: needs the backend team

Excel sends this to Ryuivan first thing. **Priority: item 1 can freeze real trips.**

| # | Ask | Steps gained |
|---|---|---|
| 1 | Copy the whole-trip cancel, accept, guest and city-change rules from ESS to `api-hris`. Until then OM has no buttons, and an approved cancel leaves the trip frozen. Hold ESS `main` back from going live until this is in. | 3 |
| 2 | Run the SQL file before deploying either API. | Needed for item 1 |
| 3 | On an Employee trip, send cancellation, reschedule and re-approval to A's superior. All three use B's today. | 1 |
| 4 | Put OM's "not available" reason on `cancellation`, or confirm the app should read it from the inbox. | 0 |
| 5 | ~~Add the 30-day limit~~ Decided 2026-11-06: removed for good. | 0 |

- [ ] Sent to Ryuivan
- [x] Item 1 answered (PR #17)
- [x] Item 2 answered. Deployed, Excel confirmed on 2026-11-06
- [x] Item 3 answered (PR #13)
- [x] Item 4 answered (PR #13)

**New on 2026-11-06:** sections 1 to 4 of `docs/handover/2026-11-04-business-trip-ess-backend-needs.md` go to Ryuivan next.

- [ ] New items sent to Ryuivan

## Part 2: mobile app, we can start now

**Trip inbox.** The contract is `docs/handover/2026-11-06-dinas-inbox-mobile-frontend.md` in `api-employee-self-service`. It uses `GET /dinas_notification` and `PATCH /dinas_notification/read`.

- [x] List with unread count, and open the trip from a row
- [x] Mark one or all as read. Send ids as numbers
- [x] Never branch on the text. Every kind opens the trip, and an unknown kind still shows as a plain row
- [x] Entry point: Excel chose the existing Notifications list (2026-11-06), so no canvas change
- [x] Show OM's "not available" reason
- [x] Arrival time stays out of ESS. OM enters it in HRIS (Excel, 2026-11-06)
- [x] MSS history shows OM's answer as its own step
- [x] Tests, then `flutter analyze` and `flutter test`

- [x] Tapping a trip push opens the trip, with the app in the background, closed or open (Excel, 2026-11-06). Not tested on a phone yet; the backend's push is still on a branch

**Wording.** Done. "Your superior approves first" in `tripCancelNote` is now true on every trip.

## Part 3: web-hris, after `feat/dinas-backend-fixes-2026-11-06` merges

The contract is `docs/handover/2026-11-06-business-trip-backend-fixes-frontend.md` in `api-hris`. Check `web-hris/docs/2026-11-05-business-trip-backend-fixes.md` for what web already asked.

- [ ] Book button follows `capabilities.can_book`
- [ ] Show `claimed_by` and `nama_claimed_by` on the trip detail
- [ ] Take over a claim, with a required reason
- [ ] Use `is_office_management` instead of guessing from access keys
- [ ] Read `after_issue_request.replaced_passengers` for reschedule progress
- [ ] Inbox handles the new kinds: `claim_taken_over`, `offer_needed`, `trip_cancel_denied`, `trip_canceled`
- [ ] A refused action shows the server's message, because `can_edit` doesn't follow the claim yet

## Part 4: test the flows

The whole-trip cancel tests need items 1 and 2 of Part 1. The candidate Confirm button has never been run, because `dinas_leg_card_test` can't load in Chrome here, so test it in the web screens.

| # | Flow | Check |
|---|---|---|
| - [ ] 1 | Self | Create, manager approves, OM books, requester accepts, OM issues |
| - [ ] 2 | Other Employee | Requester or traveller accepts, and the first answer counts |
| - [ ] 3 | Guest | Requester's superior approves, and only the requester accepts |
| - [ ] 4 | Reschedule | Manager approves, OM books, new offer accepted, OM issues |
| - [ ] 5 | Cancel, OM available | Every item completed, refund option and file required, trip canceled |
| - [ ] 6 | Cancel, not available | Trip unfreezes, ticket stays, requester is told |
| - [ ] 7 | Cancel, reschedule active | The request is refused |
| - [ ] 8 | City change on a booked item | Accept and issue stop until OM makes a new offer |
| - [ ] 9 | Candidate | OM confirms with a note, then issues |
| - [ ] 10 | MSS history | A not-available cancel shows as approved, not pending |

Report each failure with both sides checked: what the screen did and what the API returned.

**Progress, 2026-11-07:** flows 2 and 3 are still not finished, because both need OM. `00009` is issued, with a refund waiting for OM. `00008` is accepted, waiting for OM to issue. `00011` (Rental car) is approved, waiting for OM to book.

**Progress, 2026-11-06:** flows 2 and 3 are started, not finished. `DNS/2026/11/00008` (Employee) waits for ANTO TONI, and `DNS/2026/11/00009` (Guest) was approved by Evan and waits for OM to book. Results, new bugs 9 to 14 and the remaining checks are in `2026-11-03-business-trip-todo.md`, under Live test, 2026-11-06.

## Part 5: close out

- [ ] Recount the 55 steps against the code
- [ ] Update `docs/ESS_Knowledge/trip/business_trip_flow.md`, sections 3, 8, 9 and 13
- [ ] Update `docs/handover/2026-11-04-business-trip-ess-backend-needs.md`
- [ ] Commit when Excel asks

---

## Decisions Excel needs to make

1. ~~**30-day limit after MCU**~~ Decided 2026-11-06: removed for good.
2. ~~**Inbox in the app**~~ Decided 2026-11-06: inside Notifications.

## Still undecided, not in this run

- Cancelling a Book item
- Cancelling one Issued item: straight to OM, or through the manager as in the diagrams
- OM sending an item back with a reason
- Whether the city-change rule also covers date and purpose changes
- Trip badges
- Showing the reason for a failed reschedule

## If the backend doesn't answer tomorrow

Finish Part 2, then run tests 1 to 4, 8, 9 and 10 in Part 4. That leaves us at 48 of 55 in the code, with most of the flow tested. Whole-trip cancel stays open until `api-hris` has the change.
