# Business trip (dinas): how the flow works

Date: 2026-11-05 · Updated: 2026-11-06 · For: every developer working on business trips

Read this first. It explains the whole flow in one place: who does what, each status, and what happens in each case. For request and response fields, see the API docs in section 15.

Charts to share: `flow_charts/`, one PNG per trip kind in the analyst's format, plus `Flow Business Trip.drawio` to edit them.

**Checked by reading the code** on `main`: api-employee-self-service `5510b4d8`, api-hris `a827ad47`, api-users-new `d407f2c`, and this app. Nothing here was run on the server.

**"Today"** means what the code does now. Where that differs from a decision, the case says so and points to section 13. Those corrections are listed in `docs/handover/2026-11-04-business-trip-ess-backend-needs.md`.

## 1. The systems

| System | Used by | Does what |
|---|---|---|
| Mobile ESS (this repo, `lib/redesign/modules/trip`, `mss`) | Requester, traveller, manager | Create, edit, accept, reschedule, cancel, approve |
| web-hris (`dinas_reservation`) | Office Management (OM) | Book, issue, process requests, create OM and candidate trips |
| api-employee-self-service (`dinas_request/*`) | Mobile | Requester and manager rules |
| api-hris (`dinas_request/*` and OM routes) | Web | OM rules, plus the same employee routes as ESS |
| api-users-new | Both | Access keys, for example `hris_web.ess.ess_dinas_reservation.book` |

Both APIs share the same `ess_transaction` tables, and several service files are kept in sync by hand. A rule changed in one API usually has to change in the other.

## 2. Words used

| Word | Meaning |
|---|---|
| Requester | The person who created the trip (`created_by`) |
| Traveller | The employee on the trip (`nik`). On a guest trip this is the sponsor |
| Manager | The superior who approves (`approver_nik`) |
| OM | Office Management, the team that books with the travel agent |
| Destination (leg) | One stop on the route. It holds transports and hotels |
| Item (row) | One transport or one hotel |
| Offer (round) | OM's booking of an item, with a version number. It's what gets accepted or rejected |
| Book | OM has booked with the agent and uploaded the file. No ticket yet |
| Issue | OM has bought the ticket and entered the price |
| Reschedule | New dates on an item that's already issued |
| Refund | An issued item cancelled with the agent |
| Golden ticket | An employee whose trips need no approval |

## 3. Trip kinds

| Kind | Who travels | Who creates it | Approver | Who accepts a booking | Where |
|---|---|---|---|---|---|
| Myself | The requester | Employee | Own superior | Requester | Mobile |
| Employee | Employee B, created by A | A, if an admin gave access (`/dinas_target_access`), or A's job grade (C to H) lets A pick their own superiors (ESS PR #16) | B's superior | Requester or traveller, the first answer counts | Mobile |
| Guest | Guests, no employee | Employee as sponsor | Requester's superior | Requester | Mobile |
| Candidate | A hiring candidate, with or without family, or family only | OM only | None, approved on creation | OM, with a note | Web only |

Rules on the approver:

- **A reschedule, a cancellation and a re-approval after an edit belong to the requester, so the requester's superior approves.** This matters on an Employee trip, where the first approval is B's superior. A trip OM creates follows the same rule, so its later approvals go to that OM user's superior.
- The approver is the employee's first superior. If that superior is missing or is the requester, it's the second superior.
- The trip is refused only when neither superior can approve. ESS no longer needs both set up (ESS PR #17, 2026-11-06).
- A golden ticket holder needs no superior, and the trip is approved at submit.
- Employee trips carry one traveller only. Guests go on a guest trip.

## 4. The main flow

| Step | Who | What happens | Trip status | Item status |
|---|---|---|---|---|
| 1 | Requester | Creates the trip | Pending Superior | Pending |
| 2 | Manager | Approves. This approval is final | Approved | Pending |
| 3 | OM | Books the item with the agent and uploads the booking file. **No price** | Approved | Book |
| 4 | Requester or traveller | Accepts the booking. On a guest trip, the requester | Approved | Book |
| 5 | OM | Enters the price and payment method, then issues the ticket | Approved | Issued |
| 6 | Requester, traveller or OM | Finishes the trip after it starts | Finished | Issued |

Each item moves through steps 3 to 5 on its own, so a trip can have one item Issued and another still Pending.

**Price:** only OM enters it, at step 5. The requester and mobile never enter or confirm a price.

If the manager rejects at step 2, the trip ends as Rejected. If the requester rejects at step 4, a reason is required, and OM answers with a new offer. That offer has to be accepted again.

### Candidate trips

Candidate trips follow the backend where it differs from the diagram (Excel, 2026-11-06). OM does every step in web-hris, and they never appear in mobile.

| Step | Who | What happens | Trip status | Item status |
|---|---|---|---|---|
| 1 | OM | Picks the candidate, and who travels: the candidate, with or without family, or family only | | |
| 2 | OM | Enters the one-way trip: transport, hotel and passengers | Approved | Pending |
| 3 | OM | Books the item and uploads the booking file | Approved | Book |
| 4 | OM | Records the candidate's acceptance. A note is required (`confirm_dinas_candidate_offer`) | Approved | Book |
| 5 | OM | Enters the price and payment method, then issues the ticket | Approved | Issued |
| 6 | OM | Sends the tickets to the recruiter by hand | Approved | Issued |
| 7 | OM | The trip finishes | Finished | Issued |

- A candidate with no family takes the same path. Step 4 is needed before issuing on every candidate trip.
- Passengers are set on each transport and hotel, so there's no separate Assign Tickets step.
- **Family not ready yet:** while the trip is open, OM adds them to it, then books, records acceptance and issues. After it closes, OM creates a new family-only trip.
- **Reschedule:** the normal flow in section 8 without the superior step, and OM records the acceptance with a note.
- **Cancel:** OM cancels with a reason, once any booked items have gone through supplier cancellation. The candidate can then travel on a new trip.

## 5. Statuses

**Trip** (`status`), worked out in this order: `Canceled`, `Rejected`, `Finished`, `Approved`, `Pending OM`, `Pending Superior`.

`Pending OM` is from the old flow, where OM approved as a second step. New trips never reach it. Only old records can show it, and only those can use OM's Approve and Reject buttons (`/approve_dinas`, `/reject_dinas`).

**Item** (`status` on each transport and hotel):

| Status | Meaning |
|---|---|
| Pending | Not booked yet |
| Book | Booked, not all passengers issued. Older data and docs say `Booked` |
| Issued | All active passengers issued |
| Reschedule | A reschedule is in progress. The old ticket stays valid |
| Refund | Issued, then cancelled with the agent |
| Canceled | Cancelled before any ticket was issued |

**Offer** (`confirmation_status`): `pending`, `confirmed`, `rejected`, `needs_offer` (a city changed, OM must make a new offer), and `legacy_exempt` for old records.

**Reschedule request:** `waiting_superior` → `waiting_om` → `booking` → `waiting_confirmation` → `issuing`, ending in `rejected` or `unavailable` if it fails.

**Item cancellation request:** `requested`, then `completed` or `rejected`.

**Whole-trip cancellation request:** `pending`, then `approved` or `rejected`. With bookings, `approved` stays open until OM finishes, or ends as `om_denied` if OM says not available.

## 6. Accepting a booking

- Each offer has a version. The accept call must send the current `id_round` and `offer_version`, or it's refused.
- Accepting doesn't touch the price.
- OM can't issue until the offer is `confirmed`.
- Accept is blocked while a change on that item is waiting for OM, while an offer is `needs_offer`, while a cancellation is pending, or on a closed trip.

## 7. Changes after approval

| What changes | Item status | What happens |
|---|---|---|
| Transport or hotel details | Pending | Saved. No re-approval, and OM is told |
| Transport or hotel details | Book | Saved as a pending change. The booking stays as it is, and OM must process it |
| Transport or hotel details | Issued | Refused. Use Reschedule |
| Remove an item | Pending | Removed with a reason. No re-approval |
| Remove an item | Book or Issued | Refused. Use Request cancellation or Request refund |
| Dates, purpose or trip fields | Pending | Back to the manager |
| Dates, purpose or trip fields | Book | Back to the manager, and the booking must be accepted again |
| Dates, purpose or trip fields | Any passenger issued | Refused |
| Destination city or a new destination | Pending | Back to the manager |
| Destination city or a new destination | Book | Back to the manager. A city change holds the booking until OM makes a new offer. Otherwise it must be accepted again |
| Destination city or a new destination | Any passenger issued | Refused. Also applies when the next destination is issued |
| For, Employee or Traveller | Any | Never editable |
| Room quantity | After final approval | Only OM can change it |

**Pending change on a Book item:** OM either applies it with a new offer, which the requester accepts, or declines it. The requester can withdraw it. A second edit replaces the waiting values, and each edit stays in the log. Declining or withdrawing republishes the original offer, so it has to be accepted again.

After the first approval, every requester edit goes into the change log, and OM sees it on the trip.

OM's own edits never need approval.

## 8. Reschedule

The requester can ask when all active passengers on the item are issued, the trip isn't finished, and no earlier reschedule on that item was rejected. New dates must stay inside the trip dates.

| Step | Who | What happens |
|---|---|---|
| 1 | Requester | Picks the item and new dates, with a reason |
| 2 | Requester's superior | Approves or rejects. Only candidate trips skip this |
| 3 | OM | Checks with the agent, available or not, and enters the reschedule fee |
| 4 | OM | Books the new offer with a new file |
| 5 | Requester or traveller | Accepts or rejects. On a guest trip, the requester. If rejected, it goes back to OM for another offer |
| 6 | OM | Issues each passenger. The new tickets replace the old ones only when all are issued |

| Failure | Result |
|---|---|
| Manager rejects | The ticket stays. No more reschedules on **that item**. Other items are not affected |
| OM says not available | The ticket stays. The requester can try again or cancel |

## 9. Cancelling

**One item:**

| Item status | What the requester uses | Path |
|---|---|---|
| Pending | Remove item | Done at once, no approval |
| Book | Request cancellation | Straight to OM, no manager step (Excel, 2026-11-06) |
| Issued | Request refund | Straight to OM, no manager step (Excel, 2026-11-06) |

OM completes the request with details, refund option (`money` or `voucher`) and a cancellation file, or rejects it with a reason. After it's completed, OM can re-book the item.

**The whole trip:** only the requester can ask, and booked or issued items no longer block it. It's refused only while a reschedule is active on the trip.

| Step | Who | What happens |
|---|---|---|
| 1 | Requester | Asks with a reason. The trip is frozen: no edits and no accepting |
| 2 | Requester's superior | Rejects: the trip unfreezes and carries on. Approves with nothing booked: the trip is cancelled |
| 3 | OM | Approved with bookings: one request per booked item appears in OM's queue. Tickets stay valid |
| 4 | OM | Available on every item: enters the refund option and file. After the last item the trip is cancelled and the requester is told |
| 5 | OM | Not available on any item: the request ends as `om_denied`, the trip unfreezes, tickets stay, and the requester is told with OM's reason. Items OM already cancelled stay cancelled |

OM has no authority to cancel or refuse a normal trip.

## 10. Finishing a trip

The requester or traveller can finish it, once it has final approval and has started. OM can also finish it from web. A trip also shows as Finished when its route ends back at the origin city and the date has passed. Finishing early trims attendance.

## 11. Notifications

Most events send an email and write to the inbox. Failed emails are logged and don't undo the action.

| Event | Who is told |
|---|---|
| Trip submitted | Manager, by email |
| Trip approved | OM, inbox only |
| Requester changed the trip | OM |
| Offer accepted or rejected | OM, inbox only |
| Item cancellation requested | OM |
| Booking ready | Requester and traveller (guest trip: requester) |
| Ticket issued | Requester and traveller, inbox only |
| OM can't cancel a trip | Requester, with OM's reason |
| Trip cancelled by OM finishing the last item | Requester |
| City changed on a booked item | OM, inbox only |
| Trip starting soon and not booked | The OM who claimed it, otherwise all OM |

OM reads the inbox from `GET /dinas_notification`, shown as the bell in web-hris. Everyone on the OM team shares the list, and each person has their own read state. ESS has the same route for mobile, limited to the caller's own events. The app shows them in the normal Notifications list and the Home bell. They have no phone alert and no delete: they clear 7 days after they're read.

## 12. What the app must follow

Never work out permissions in the app. Show a button only when the server says so, and show the server's refusal message.

| Level | Flags |
|---|---|
| Trip | `can_edit`, `can_cancel`, `cancel_denial_reason`, `can_finish`, `can_approve`, `can_decide_cancellation`, `cancellation_pending`, `cancel_blockers` |
| Item (`capabilities`) | `can_edit`, `can_confirm`, `can_issue`, `can_rebook`, `can_request_reschedule`, `can_request_booking_cancellation`, `can_complete_booking_cancellation`, `denial_reason` |
| Item data | `pending_change`, `after_issue_request` (only while a request is active) |

## 13. Where today's backend differs from decisions

Full details and fixes are in `docs/handover/2026-11-04-business-trip-ess-backend-needs.md`.

| # | Decision | Today |
|---|---|---|
| 13.1 | The approver of a later request can see the trip | On an Employee trip, A's superior can decide but can't open the trip |
| 13.2 | When the manager rejects, the requester is told | Nothing is sent for a rejected cancellation or reschedule, an approved cancellation with nothing booked, or a reschedule OM can't do |
| 13.3 | The first approver keeps the trip in their history | After a re-approval, B's superior loses it |
| 13.4 | Refund details belong to an issued item, and OM enters the amount at this step | Every item needs the option and file, and the amount is a separate, optional step |

## 14. Not decided yet

Don't build these either way until Excel decides.

- Whether OM can send an item back to the requester with a reason, for example when a flight is full.
- Whether the city-change hold also covers date and purpose changes.
- The traveller approving their own change, when the traveller is the requester's superior. Noted by Excel on 2026-11-06.
- Trip badges: decided by Excel on 2026-11-06, in `docs/handover/2026-11-06-business-trip-answers-for-backend.md`. The server still sends one status.
- A failed reschedule: the requester gets no reason in the app, because `after_issue_request` is only sent while the request is active.
- Sending candidate tickets to Portal Recruitment, and updating the candidate trip: parked for now, because Evan is working on recruitment. Nothing for it exists yet in `api-hris` or `api-portal-recruitment`.
- The candidate 30-day limit: removed for good, decided by Excel on 2026-11-06. The diagram still says max 30 days after MCU, but `booking_closes_on` stays null.

## 15. Endpoints

**Mobile, on api-employee-self-service:**

| Purpose | Route |
|---|---|
| Create, list, detail, file | `POST /dinas_request`, `GET /dinas_request`, `GET /dinas_request/detail`, `GET /dinas_request/file` |
| Form lookups | `GET /dinas_request/types`, `locations`, `operators`, `hotels`, `companies` |
| Edit trip | `PUT /dinas_request/header`, `POST` and `PUT /dinas_request/destination` |
| Edit people | `POST` and `DELETE /dinas_request/guest`, `PUT /dinas_request/passenger` |
| Edit items | `POST`, `PUT` and `DELETE /dinas_request/transport` and `/hotel` |
| Accept or reject a booking | `PATCH /dinas_request/transport/confirm`, `/hotel/confirm` |
| Withdraw a pending change | `PATCH /dinas_request/transport/change/withdraw`, `/hotel/change/withdraw` |
| Reschedule | `POST /dinas_request/transport/reschedule`, `/hotel/reschedule` |
| Manager, reschedule | `GET /dinas_request/reschedule/approvals`, `PATCH /dinas_request/reschedule/decision` |
| Item cancellation or refund | `POST /dinas_request/transport/cancellation`, `/hotel/cancellation` |
| Whole trip | `PATCH /dinas_request/cancel`, `PATCH /dinas_request/finish` |
| Inbox | `GET /dinas_notification`, `PATCH /dinas_notification/read` |
| Manager, trip | `PATCH /dinas_request/approve`, `/reject` |
| Manager, cancellation | `PATCH /dinas_request/cancellation/approve`, `/reject`, `GET .../inbox`, `.../history` |

**Web OM, on api-hris:**

| Purpose | Route |
|---|---|
| List and detail | `GET /trn_dinas`, `GET /trn_dinas_detail`, `GET /dinas_file` |
| Book | `PATCH /book_dinas_transport`, `/book_dinas_hotel`, `/assign_dinas_hotel_rooms` |
| New offer | `PATCH /replace_dinas_transport_offer`, `/replace_dinas_hotel_offer` |
| Decline a pending change | `PATCH /decline_dinas_transport_change`, `/decline_dinas_hotel_change` |
| Issue | `PATCH /issued_dinas_transport_passenger`, `/issued_dinas_hotel_passenger` |
| Re-book | `POST /rebook_dinas_transport`, `/rebook_dinas_hotel` |
| Reschedule | `PATCH /process_dinas_reschedule` |
| Cancellation | `POST /dinas_transport_cancellation`, `/dinas_hotel_cancellation`, `PATCH /complete_dinas_booking_cancellation`, `/reject_dinas_booking_cancellation` |
| Finish | `POST /finish_dinas` |
| Inbox and claim | `GET /dinas_notification`, `PATCH /dinas_notification/read`, `PATCH /dinas_request/claim` |
| Change log | `GET /dinas_change_log`, `PATCH /dinas_change_log/seen` |
| OM and candidate trips | `POST /trn_dinas`, `POST /dinas_candidate`, `PATCH /cancel_dinas_candidate`, `PATCH /confirm_dinas_candidate_offer` |
| Old flow only | `POST /approve_dinas`, `POST /reject_dinas` |

**Field-level docs:**

- `api-employee-self-service/docs/api/dinas.md` (requester)
- `api-hris/docs/api/ess/dinas.md` (OM)
- `api-employee-self-service/docs/handover/2026-11-06-dinas-later-approvals-frontend.md` and `2026-11-06-dinas-inbox-mobile-frontend.md` (newest for mobile)
- `api-hris/docs/handover/2026-11-06-business-trip-rules-from-ess-frontend.md` and `2026-11-05-dinas-backend-adjustments.md` (newest for web)

The first two are older than the handover. Where they differ, for example on notifications or the `Booked` status, the handover and this file are right.

Workflow diagrams: `Flow Business Trip Self`, `Other Employee`, `Guest` and `Candidate`. Where they differ from this file, this file is right. For example, one item's cancellation has no manager step, and a candidate trip keeps OM's recorded acceptance.
