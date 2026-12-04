# Business Trip (Dinas): Coverage Map

Generated 2026-11-12 from a read-only review of the code in:

| Layer | Project | Main location |
|---|---|---|
| Backend (HRIS / OM) | `api-hris` | `app/Http/Controllers/Dinas*.php`, `app/Services/Dinas*.php`, `routes/api.php` |
| Backend (ESS) | `api-employee-self-service` | `app/Http/Controllers/Dinas*.php`, `app/Services/Dinas*.php`, `routes/api.php`, `routes/web.php` (approval links) |
| Web HRIS (OM) | `web-hris` | `lib/modules/ess/om_transaction/dinas_reservation/`, `lib/modules/ess/master/dinas_*` |
| Mobile ESS | `mobile_employee_self_service` | `lib/redesign/modules/trip/`, `lib/redesign/modules/mss/` (approvals) |

Design specs: `api-hris/docs/superpowers/specs/2026-10-31 … 2026-11-09-dinas-*.md`.

"OM" means the Office Management staff who book trips from the web.

---

## 1. Trip flow

### Trip statuses (`TrnDinasNewModel`)

```
Pending Superior ──► Pending OM ──► Approved ──► Finished
        │                 │             │
        ▼                 ▼             ▼
     Rejected          Rejected      Canceled (via cancellation request)
```

- **Pending Superior**: waiting for the superior (step 1).
- **Pending OM**: the superior approved; waiting for OM (step 2).
- **Approved**: final approval; OM can book.
- **Finished**: `finished_at` or the actual return date is set.
- **Rejected / Canceled**: final.
- A golden ticket holder's trip is approved automatically.
- An edit after approval sends the trip back for re-approval.

### Booking item lifecycle (one transport or hotel row)

```
not booked ──► OM books + publishes offer ──► requester accepts ──► OM issues per passenger
                         ▲                         │
                         │                    requester rejects
                         └── needs new offer (a city changed after booking)
```

After booking, changes go through one of these:

- a **booking change request** (OM declines it, or the requester withdraws it)
- a **reschedule** (the requester asks → the superior approves → OM processes it → rebook → the requester confirms → OM issues)
- a **supplier cancellation** (the requester asks → OM completes it with a refund, or rejects it)

### OM work queues (`DinasListQueryService::QUEUES`)

| Queue | Meaning |
|---|---|
| `needs_booking` | Approved, row not booked yet |
| `waiting_acceptance` | Offer published, waiting for the requester |
| `ready_to_issue` | Offer accepted, waiting for OM to issue |
| `needs_new_offer` | A city changed after booking, so the offer is outdated |
| `supplier_follow_up` | A supplier cancellation is waiting for OM |
| `reschedule_to_process` | A reschedule is approved and waiting for OM |

---

## 2. Coverage by case

Legend: ✅ covered · ❌ API exists but the client does not use it · – not applicable to that layer

| # | Case | API-HRIS | Web HRIS (OM) | API-ESS | Mobile ESS |
|---|---|---|---|---|---|
| 1 | Lookups: types, cities/locations, operators, hotels, companies | ✅ `/dinas_types`, `/dinas_locations`, … and `/dinas_request/*` | ✅ | ✅ `/dinas_request/types`, `/locations`, `/operators`, `/hotels`, `/companies` | ✅ |
| 2 | Create a trip for yourself or for another employee (target access) | ✅ `POST /dinas_request`, `/employee_option` | – | ✅ | ✅ |
| 3 | Guest trip (non-employee travellers, sponsored by the employee) | ✅ | ✅ passenger dialog | ✅ `/dinas_request/guest` | ✅ add / edit / delete guest |
| 4 | OM creates a trip | ✅ `POST /trn_dinas`, `/dinas_employees` | ✅ `dialog_create_dinas` | – | – |
| 5 | Candidate (recruitment) relocation trip + family | ✅ `/dinas_candidates`, `/dinas_candidate_family`, `/dinas_candidate`, `/cancel_dinas_candidate` | ✅ create / add family / cancel | – (api-hris only) | – |
| 6 | Requester edits header / destination / transport / hotel | ✅ `/dinas_request/header`, `/destination`, `/transport`, `/hotel` | – | ✅ | ✅ |
| 7 | OM edits passengers / transport / hotel / rooms | ✅ `/dinas_passenger`, `/dinas_transport`, `/dinas_hotel`, `/dinas_hotel_room` | ✅ | – | – |
| 8 | OM edits header / destinations | ✅ `PUT /dinas_header`, `/dinas_destination` | ❌ | – | – |
| 9 | Superior approves / rejects (step 1) | ✅ | – | ✅ `/dinas_request/approve`, `/reject`, plus email links `/approval/{token}` | ✅ MSS approvals |
| 10 | OM approves / rejects (step 2) | ✅ `/approve_dinas`, `/reject_dinas` | ✅ | – | – |
| 11 | Golden ticket auto-approve | ✅ `GoldenTicketService` | shown as a flag in the model | ✅ | – |
| 12 | Re-approval after an edit | ✅ `DinasApprovalService::reset_for_reapproval` | ✅ | ✅ | ✅ |
| 13 | OM claim / release / take over | ✅ `PATCH /dinas_request/claim` | ✅ | – | – |
| 14 | Book transport / hotel (file, operator, travel agent, order date, flight number, media) | ✅ `/book_dinas_transport`, `/book_dinas_hotel` | ✅ | – | – |
| 15 | Assign hotel rooms (room type, smoking, breakfast) | ✅ `/assign_dinas_hotel_rooms` | ✅ | – | – |
| 16 | Hotel GL number | ✅ `/generate_gl_dinas_hotel` (sending the email to the hotel is still a TODO) | ✅ | – | – |
| 17 | Rebook / replace offer | ✅ `/rebook_dinas_*`, `/replace_dinas_*_offer` | ✅ | – | – |
| 18 | Requester accepts / rejects an offer | ✅ | – (candidate: OM confirms with evidence via `/confirm_dinas_candidate_offer` ✅) | ✅ `/dinas_request/{transport\|hotel}/confirm` | ✅ |
| 19 | Issue per passenger (number, price, file) | ✅ `/issued_dinas_*_passenger` | ✅ | – | – |
| 20 | Passenger fees (reschedule / refund) | ✅ `/dinas_*_passenger_fee` | ✅ | – | – |
| 21 | Booking change request: decline / withdraw | ✅ `/decline_dinas_*_change`, `/dinas_request/*/change/withdraw` | ✅ decline | ✅ withdraw | ✅ withdraw |
| 22 | Reschedule an issued item | ✅ request, inbox, decision, process | ✅ request + `/process_dinas_reschedule` | ✅ `/dinas_request/*/reschedule`, `/reschedule/approvals`, `/reschedule/decision` | ✅ request + superior decision |
| 23 | Cancel one booked item (supplier cancellation) | ✅ `/complete_dinas_booking_cancellation`, `/reject_dinas_booking_cancellation` | ✅ complete / reject | ✅ `/dinas_request/*/cancellation` | ✅ request refund |
| 24 | OM starts a supplier cancellation | ✅ `/dinas_transport_cancellation`, `/dinas_hotel_cancellation` | ❌ | – | – |
| 25 | Cancel the whole trip (superior approves, then OM cancels with the supplier or answers "not available") | ✅ | ✅ OM side | ✅ `/dinas_request/cancel`, `/cancellation/approve`, `/cancellation/reject`, inbox, history | ✅ cancel + approve / reject |
| 26 | Finish a trip (actual return date) | ✅ `/finish_dinas` | ✅ | ✅ `/dinas_request/finish` | ✅ |
| 27 | Booking files / ticket files | ✅ `/dinas_file` | ✅ preview | ✅ `/dinas_request/file` | ✅ |
| 28 | Booking history | ✅ `/dinas_booking_history` | ❌ | ✅ `/dinas_request/booking/history` | ✅ (offer reasons) |
| 29 | Notifications inbox | ✅ `/dinas_notification` | ❌ | ✅ | ✅ |
| 30 | Change log (requester changes seen by OM) | ✅ `/dinas_change_log`, `/seen` | ❌ | – | – |
| 31 | Target access + golden ticket settings | ✅ `/dinas_target_access`, `/dinas_golden_ticket` | ❌ no screen | ✅ | ❌ |
| 32 | Master data: trip type, route type, request type, room type, booking media, payment method, airline class | ✅ `/ess_dinas_*` CRUD | ✅ 7 menus | – | – |
| 33 | Reminder for unbooked trips (cron) | ✅ `/dinas_remind_unbooked` | – | – | – |
| 34 | OM work queues + counts | ✅ `queue` param on `/trn_dinas` | ✅ filter panel, "To Process" tab | – | – |

---

## 3. Validation rules enforced by the backend

From `DinasRuleService`, `DinasBlockService` and `DinasApproverService`, which exist in both APIs.

### Header

- Trip type, route type and request type are required and must be active.
- Start and end dates are required, and the start date must not be after the end date.
- The end date can be estimated only on route types that allow it.
- Purpose is required.

### Passengers

- An employee trip has exactly one employee passenger, and it must be the travelling employee. That employee cannot be removed from the trip.
- A guest trip has no employee passenger and at least one guest. Guests are allowed only on a guest trip.
- A guest needs a name, KTP number and phone number. The guest's KTP must not belong to an employee, a guest has no NIK, and gender must be P or L.
- International flights need a passport that is still valid.

### Candidate trips

- Passengers must match the candidate's travel setting, and only recruitment passengers are allowed.
- It is a single trip with exactly one destination.
- The candidate (or the family) must keep an intercity transport.
- The latest MCU must be a pass; a closed trip refuses additions.

### Legs / destinations

- Each route type has a minimum number of legs, and the sequence numbers must be unique.
- The first leg starts from the origin city, and each leg starts where the previous one ends.
- A leg's origin and destination must differ, and departure must fall inside the trip dates without going before the previous leg.
- Round trip: exactly one destination; a return date is required and the trip ends on it.
- Some route types must end back at the origin city.

### Trip type

- A domestic trip has no destination outside Indonesia.
- An international trip has at least one destination outside Indonesia.

### Request type

- The request type controls whether transport and/or hotels are allowed.

### Transport

- Extra transport must be one-way and not a plane.
- Locations must match the transport type and be in the leg's city or province (or use free text where that type allows it).
- The operator must serve that transport type.
- Departure, return and drop-off times must fall inside the allowed dates.
- The same passenger cannot have two flights on the same leg.

### Hotels

- Pick a listed hotel or type one in, not both.
- The hotel must be in the destination city and match the employee's job level.
- Check-out comes after check-in, and the stay must fall inside the allowed dates.
- The same passenger cannot have two hotels on the same nights.

### Row passengers

- Every row passenger must be on the trip and listed only once.
- Each row needs at least one passenger.

### Blocking (`DinasBlockService`)

- The employee has leave on the trip dates.
- The employee already has an overlapping business trip, in the new or the old flow.
- An earlier trip of the employee is not finished yet.

### Approver (`DinasApproverService`)

- The approver is superior 1. If there is none, or superior 1 is the requester, superior 2 approves. With neither, the request is refused.
- A guest trip is approved by the requester's superior.
- Changes after creation (cancellation, reschedule, re-approval) are approved by the requester's superior, and a different superior must approve a change.

### Booking / OM guards

- **Who can act:**
  - Only OM can book, upload files and issue.
  - A trip claimed by one OM is locked for the other OMs.
- **When a row can be booked or issued:**
  - Booking needs the trip approved and the row not canceled.
  - Issuing needs the row booked and the passenger still on the trip.
  - A booking change that is still pending blocks issuing.
- **Rooms and GL:** a hotel needs every room typed before it can be booked or get a GL number.
- **Cancellation:**
  - A pending cancellation freezes the trip.
  - Booked items must be canceled before a candidate trip can be canceled.
  - Canceling the whole trip with issued tickets needs the refund option, payment method, file and refund amounts.
- **Reschedule:**
  - Only the requester can ask, and only for an issued item.
  - A rejected reschedule cannot be retried.
  - The new offer must be confirmed before OM can issue it.

---

## 4. Gaps and notes

1. **API endpoints that no web screen uses:**
   - OM header and destination edit (`/dinas_header`, `/dinas_destination`)
   - OM-started supplier cancellation (`/dinas_transport_cancellation`, `/dinas_hotel_cancellation`)
   - Booking history (`/dinas_booking_history`)
   - Notifications (`/dinas_notification`)
   - Change log (`/dinas_change_log`)
   - Target access and golden ticket settings (`/dinas_target_access`, `/dinas_golden_ticket`)
2. **The employee endpoints exist twice.** api-hris has `/dinas_request/*` as well as api-ess. The web uses only `claim` and `{transport|hotel}/reschedule` from api-hris; the mobile app talks to api-ess. The services carry "Keep in sync with api-employee-self-service" comments, so both copies have to be updated by hand.
3. **The old flow is still there.**
   - In api-ess: `/create_dinas`, `/get_dinas`, `/get_dinas_aktif`, `/cancel_dinas`, `/update_dinas`, `/create_transport`, `/create_akomodasi`, … (on the old table `trn_dinas`).
   - In mobile, `service_travel.dart` still calls them. The Transport and Hotel screens were merged into Business trip on 2026-10-31 and their routes are commented out, but `controller_requests.dart` still uses the old service.
   - In web, the old screens `transport_accommodation`, `transport_reservation` and `accommodation_reservation` still exist next to `dinas_reservation`.
4. **Candidate trips are web/OM only.** That is by design: only api-hris reads `talent_recruitment`.
5. **Hotel GL email is not sent yet.** `generate_gl_dinas_hotel` has a TODO because `mst_hotel` has no email column yet.
