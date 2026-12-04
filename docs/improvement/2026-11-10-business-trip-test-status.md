# Business trip: test status

Date: 2026-11-10, end of day · Testing: emulator app against the dev server, plus OM in web-hris

End-to-end test of one trip through booking, rejection, re-offer, reschedule, refund and cancellation:
**DNS/2026/11/00016**, traveller HARVEY YEO, superior EVAN (2021030141), OM account 2099300001 on web-hris.
The backend notes from the same test are in `docs/handover/2026-11-10-2128-business-trip-e2e-backend-needs.md`.

## What the test covered

| Step | Result |
|---|---|
| OM books flight and hotel, HARVEY rejects the flight ("Wrong time · Prefer a later flight") | Works. Screens had bugs 1 and 7 below |
| OM sends a new offer with a reason, HARVEY accepts | Works. OM's reason was not shown (bug 2) |
| OM issues, HARVEY reschedules the flight, EVAN approves, OM processes with a Rp 150.000 fee | Works. HARVEY never saw the fee (bug 6) |
| Hotel refund: requested, OM completes it | Works. The list said "Ready to issue" meanwhile (bug 9) |
| Whole-trip cancellation: HARVEY asks, EVAN approves | Works. List card and approval screen were missing information (bugs 3, 4, 5); web-hris did not reload (bug 8) |

## Bugs found and where they stand

| # | Bug | App | Status |
|---|---|---|---|
| 1 | Rejected leg still shows a blue "Booked" badge, Reschedule and Request refund | ESS | **Fixed**: "New offer pending" badge, no buttons until the new offer |
| 2 | Re-booked offer does not show OM's reason | ESS | **Fixed**: reason on the card and in the booking check, read from `/dinas_request/booking/history` |
| 3 | List card says only "Trip Approved" during a cancellation; canceled card loses Transport / Hotel chips | ESS + api-ess | **Fixed** in the app; Ryu built the backend on 2026-11-11 (api-ess PR #35, api-hris PR #33), deployed per Excel |
| 4 | Success message is the server's raw "Dinas cancellation decision recorded" | ESS | **Fixed**: app's own translated text |
| 5 | Cancellation approval does not say the trip is for a guest or that a ticket is issued | ESS | **Fixed** |
| 6 | HARVEY never sees the Rp 150.000 reschedule fee | ESS | **Fixed**: on the card, the booking check and per passenger |
| 7 | OM sees "Rejected, needs new offer" without HARVEY's reason | web-hris | **Fixed** |
| 8 | Open trip does not reload after changes (same as L in the 21:28 note) | web-hris | **Fixed**: Refresh reloads it, a refused action reloads it, and it reloads every 30 s |
| 9 | "Hotel: Ready to issue" while the hotel cancellation was pending | web-hris | **Fixed**: "Cancellation pending" |

Also from the 21:28 note: B, C (list badges for bookings and an open reschedule) and D (OM queue for an approved reschedule)
are done in the app, and Ryu built the backend on 2026-11-11 (api-ess PR #35, api-hris PR #33); Excel says it is deployed.

## Not tested yet

- None of today's fixes have been checked on the emulator or in the browser. Checked with `flutter analyze` and unit tests only.
- The list backend needs (3, B, C, D) are built by Ryu and deployed per Excel, but not yet checked end to end with the app.

## First thing next session

1. Hot-restart the app and re-run 00016's screens: rejected leg, re-offer reason, reschedule fee, cancellation approval.
2. In web-hris, check the open trip reloads by itself, and the "Reschedule to process" queue appears now that the backend is live.
