# Business trip: test status

Date: 2026-11-07, end of day · Testing: emulator app against the dev server, plus OM in web-hris

This is how far the Part 4 flows in `2026-11-06-business-trip-finish.md` have been tested. Results are from the live app unless a row says otherwise.

## Where we are

**Of the 10 flows: 2 passed, 2 are partly done and 6 are not started.**

| # | Flow | Status | Tested on | What's left |
|---|---|---|---|---|
| 1 | Self | Partly done | `00007` | OM books, requester accepts, OM issues |
| 2 | Other Employee | **Passed** | `00008`, `00011` | Book and issue the `00008` return |
| 3 | Guest | **Passed, one rule not tested** | `00009` | Book and issue the return. Only the requester can accept: can't be tested, because a guest has no login |
| 4 | Reschedule | Partly done | `00009` | The manager-approved path, through to OM |
| 5 | Cancel, OM available | Not started | - | Everything |
| 6 | Cancel, not available | Not started | - | Everything |
| 7 | Cancel, reschedule active | Not started | - | Everything |
| 8 | City change on a booked item | Not started | - | Everything |
| 9 | Candidate | Not started | - | Everything |
| 10 | MSS history | Not started | - | Everything |

## First thing next session

**The returns on `00008` and `00009` were not booked at the last check.** Both were still Pending on the phone at 23:31, and on the server at 23:32. Both still offered Book to OM, and nothing on the server blocked it.

**Check this first:** after 23:32 the web-hris agent allowed two Book calls, and can't tell if they went through. The emulator then went offline, so nobody has read the result. Reopen both trips before booking again, so a return isn't booked twice.

1. Excel reads the error shown when submitting Book on a return, and sends the wording. It's still unknown.
2. Check whether Issue on the OM screen belongs to the outbound (KNO → CGK, 25 Nov), not the return. This is a guess. Issue stays on an issued outbound, because OM can re-issue it.
3. Book from a normal browser. The web-hris agent's window has a write guard, and may not attach the file.
4. The booking is done only when the status leaves Pending. Then check mobile, accept and issue.

## Trips

| Trip | Type | Traveller | Now | Next step |
|---|---|---|---|---|
| `DNS/2026/11/00007` | Self | EXCEL | Trip Approved | OM books |
| `DNS/2026/11/00008` | Employee, single trip | Evan | Outbound issued, ticket 123456. Return Pending at 23:32, 27 Nov 08:00 | Check the return, then book if still Pending |
| `DNS/2026/11/00009` | Guest, single trip | Test Guest | Outbound issued, ticket 12344. Return Pending at 23:32, 27 Nov 08:00 | Check the return, then book if still Pending |
| `DNS/2026/11/00010` | Employee, no booking | Evan | Canceled | Nothing |
| `DNS/2026/11/00011` | Employee, Rental car, round trip | Evan | Issued, ticket test-00011 | Nothing |

## Results by flow

### 1. Self

| Case | Result |
|---|---|
| Cancellation rejected with a reason | Passed. The notice arrives and opens the trip, and the trip unfreezes |
| Trip Approved badge on list and detail | Passed |
| OM books, requester accepts, OM issues | Not tested |

### 2. Other Employee

| Case | Result |
|---|---|
| Employee picker | Passed. Shows EDBERT and EVAN, by job level |
| First approval goes to the traveller's superior | Passed. ANTO TONI approved `00008`, `00010` and `00011` |
| An edit goes back for approval, to the requester's superior | Passed, but see the self-approval bug below |
| OM books, traveller accepts | Passed on `00008`. Evan accepted |
| The first answer counts | Passed. DUMMY SEKRETARIS then sees Accepted, with no Confirm |
| OM issues | Passed on `00008` and `00011` |
| Rental car: no return leg, free-text pick-up and drop-off | Passed on `00011` |
| Rental car: booked, accepted, issued | Passed on `00011` |

### 3. Guest

| Case | Result |
|---|---|
| Requester's superior approves | Passed. Evan approved `00009` |
| Requester sees OM's booking and accepts | Passed |
| OM issues, then the issued view on mobile | Passed |
| Only the requester can accept | Not tested. A guest has no login |

### 4. Reschedule

| Case | Result |
|---|---|
| The request goes to the requester's superior | Passed. It went to Evan on `00009` |
| Manager rejects | Passed. The notice arrives and opens the trip |
| Reschedule Rejected badge beside Trip Approved | Passed |
| A rejection blocks that item only | Passed. Reschedule is gone, Request refund stays |
| The note and badge survive a later re-approval | Passed. Both are back on `00009` after Evan's approval |
| Manager approves, OM books, new offer accepted, OM issues | Not tested |
| OM says not available | Not tested |

### 5 to 10. Not started

| # | Check |
|---|---|
| 5 | Every item completed, refund option and file required, trip canceled |
| 6 | Trip unfreezes, ticket stays, requester is told |
| 7 | A cancel is refused while a reschedule is active |
| 8 | Accept and issue stop until OM makes a new offer |
| 9 | OM confirms with a note, then issues. Candidate Confirm has never been run |
| 10 | A not-available cancel shows as approved, not pending |

## Other cases tested

### Cancel and refund

| Case | Trip | Result |
|---|---|---|
| Whole-trip cancel with no bookings, manager approves | `00010` | Passed. Canceled, nothing for OM to do |
| Cancel requested while booked items exist: rejected twice | `00008` | Passed. Each one froze the trip, and rejecting unfroze it |
| Refund on one issued item | `00009` | Passed. Straight to OM with no manager, OM completed it, then opened round 2 and issued ticket 12344 |
| Request refund offered again on the new ticket | `00009` | Passed. That's correct, because it's a new ticket |

### Add return transport

| Case | Trip | Result |
|---|---|---|
| Button shows on a single trip (fix 533f352) | `00008`, `00009` | Passed |
| Button is absent on a round trip | `00011` | Passed |
| Button is gone once a return is added | `00008`, `00009` | Passed |
| Empty form shows an error, and the date has a lower limit | `00008` | Passed |
| Issued outbound stays as it is | `00008`, `00009` | Passed |
| Goes back for approval | `00008`, `00009` | Passed. Both went to Evan and are approved |
| Date past the trip end, with an unfinished trip for that person | `00008` | Refused, correctly, because Evan had unfinished `00011`. See the wording finding below |
| Trip Approved returns after re-approval | `00008`, `00009` | Passed |
| OM sees the trip again after re-approval | `00008`, `00009` | Passed. Both are in To Process. Both were missing there while Pending, only under Business Trip Request |

### One person on two tickets at once (new)

Excel's decision: one person can't be in two places at the same time. `00009` showed the gap: the server accepted both legs on 25 Nov at 08:00.

| Case | Result |
|---|---|
| Reschedule to the same time as the next ticket | **Passed in the app.** Refused with "This clashes with the Jakarta → Medan ticket on Fri 27 Nov at 08:00. Pick a time before it.", and nothing was sent |
| Edit transport | The calendar allows only that leg's date, so this was not tested in the app. The check is built in |
| Add return | Automated tests only. Neither `00008` nor `00009` can add another return |
| New trip, same day | Built, not tested |
| Edit destination | **Not covered by the check** |
| Arrival time | The app doesn't know it, so a return 10 minutes after the outbound still passes |

7 automated tests pass. The last run of the wider trip tests had 50 passing, and `flutter analyze` on the trip module found no issues. That analyze run was before the hot reload test, and the code hasn't changed since.

### Other

| Case | Result |
|---|---|
| Overlapping trip for the same person | Refused, correctly. Evan has `00004` on 16 to 18 Nov |
| Badges: Pending, Trip Approved, Finished, Canceled | Passed |
| Badge: Rejected | Not seen yet |
| Trip notices in Notifications | Passed for the rejection notices. Three OM notices are still to test, listed in section 2 of the needs doc |
| Tapping a push | Not tested. The server sends no trip push yet |
| Refusal message in Indonesian | Not tested |

## Findings

### Backend

All are in `docs/handover/2026-11-04-business-trip-ess-backend-needs.md`.

| Finding | Priority | Needs doc |
|---|---|---|
| **A traveller can approve their own trip.** Evan approved a re-approval on `00008`, which Evan is travelling on. Excel's decision: the traveller's superior approves instead. Cancellation has the same gap, and reschedule still needs checking | **High** | Section 8 |
| The manager can't open the trip they decide | High | Section 1 |
| One person on two tickets: the server compares dates only | Not ranked | Section 2 |
| The requester isn't told when a manager approves | Medium | Section 2 |
| The first approver loses the trip from their history | Medium | Section 3 |
| Refund details on a whole-trip cancel | Medium | Section 4 |
| Trip badges | Medium | Section 6 |
| "A booking is ready" notice goes out of date, and a rejected reschedule's reason isn't on the trip | Not ranked | Section 2 |

### App, new from tonight, not fixed

| Finding | Suggested fix |
|---|---|
| Details say "Route: Single trip" on `00008` and `00009`, while the route is Medan → Jakarta → Medan | Excel decides what it should say after a return is added |
| The approval card says "New trip" on a re-approval of an issued trip | Show that it's a change, if the server can say why it came back. If not, it's a backend need |
| "The cancellation was rejected" stays on `00008` after a later re-approval | Excel decides if it should clear |
| The refusal says "before starting a new trip" on a return that extends a trip | Reword |
| The refusal is Indonesian on an English screen, and the toast is short | Same as the language item in section 5 of the needs doc |
| A red error stays after the fields are fixed | Clear it on change |
| The caption says "Your ticket" on a trip for someone else | Reword |
| Edit destination refuses a new date until the ticket's date is changed first | Explain the order, or handle it in one step |
| Old comments still say "disetujui OM" in the return controller and screen | Update them |

### Web-hris, to look at

- Issue stays on an issued outbound, and is easy to mistake for the return's button. Not confirmed as the cause.
- A trip disappears from Accommodation & Transport while Pending. It came back after approval, as expected, but OM has no sign of why it's gone.

### Older bugs

Bugs 1 to 14 are in `2026-11-03-business-trip-todo.md`, and weren't rechecked tonight. Bugs 15 to 19 and the four follow-ups were fixed, confirmed on the emulator and committed on 2026-11-07.

## Decisions tonight

| Decision | Status |
|---|---|
| One person can't be on two tickets at the same time | Built on mobile, commit `16ae5a3`. Server rule in the needs doc |
| A traveller never approves their own trip | Needs doc section 8. Replaces the 2026-11-06 "note only" entry in `docs/ESS_Knowledge/trip/business_trip_flow.md`, which still needs updating |

**Still to confirm:** the self-approval fix is written for when the requester's superior is the traveller. Every other trip stays with the 2026-11-05 decision. `00008` keeps Evan's approval unless Excel wants it redone.

## Commits

On `new_ess`, not pushed: `16ae5a3` (the ticket check and its tests) and `8dd954a` (the backend needs doc). This file is not committed, by Excel's choice.

## Next order of work

1. Check the two returns, book them if they're still Pending, then accept and issue them.
2. Flow 4: reschedule approved, on the `00008` outbound.
3. Flow 1: OM books `00007`, then accept and issue.
4. Flows 5, 6 and 7, cancel. Use a new trip for each, because a cancel ends the trip.
5. Flow 8, city change. Flow 9, candidate. Flow 10, MSS history.
6. Part 5 of the finish plan: recount the 55 steps and update the flow doc.
