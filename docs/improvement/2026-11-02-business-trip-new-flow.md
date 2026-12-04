# Business trip: moving to the new flow (DRAFT)

For: ESS mobile, api-employee-self-service, api-hris and web-hris teams · Date: 2026-11-02 · Status: **draft, nothing built yet**

**Updated decisions and the to-do per repo are in `2026-11-03-business-trip-todo.md`. Where the two differ, that file wins.**

The analyst sent four new flow diagrams (Self, Other Employee, Guest, Candidate). Excel's decision: **follow the new flows**, and keep
a record of the current system so it can be looked at later. This draft is the path for the upgrade.

- **Section 1** is what we are building towards.
- **Section 7** is the record of the current system.
- **Section 8** lists what still needs an answer. Anything marked "Assumed" in this draft is not decided yet.

Source diagrams: `C:\Users\ASUS\Downloads\New Flow Business Trip\` (`Flow Business Trip Self / Other Employee / Guest / Candidate.drawio.png`).

---

## 1. Decisions

### Flow

| # | Topic | Decision |
|---|---|---|
| D1 | Booking confirmation | Follow the new flow: the requester checks each booking and confirms or rejects it. A rejection sends OM back to re-book. |
| D2 | Reschedule after issue | Follow the new flow: a request in ESS with the new date, manager approves (not on guest trips), OM checks with the agent, then books, confirms and issues again. |
| D3 | Cancellation after issue | Follow the new flow: a request in ESS, manager approves (not on guest trips), OM checks with the agent, then refunds. |
| D4 | Guest trip approval | Follow the new flow: no manager approval, the trip goes straight to OM. |
| D5 | OM approval step | Follow the new flow: **removed**. After the manager approves, OM picks the travel agent and books. |
| D6 | Other Employee | Follow the new flow: type a NIK, details fill in by themselves, and that employee's manager approves. |
| D7 | Notifications | Follow the new flow: the user is told when a trip or a cancellation is rejected. |

### Form fields

| # | Field | Decision |
|---|---|---|
| F1 | Room quantity | Default **1**, with `<  1  >` buttons. Cannot go below 1. |
| F2 | Smoking / non-smoking | A dropdown in the app. The backend stores only true / false. |
| F3 | Room type | **Removed from ESS.** It belongs to HRIS: OM decides it. |
| F4 | Arrival date and time | Follow the new flow: asked in the transport step. |
| F5 | Employee passport | Follow the new flow. |
| F6 | Employee phone | Follow the new flow. |
| F7 | Guest identity | Follow the new flow. |
| F8 | Payment option | OM enters it, chosen from **master data** (Travel Agent / Credit Card). |
| F9 | Refund option and cancellation file | OM enters them. |

### What stays from the current app

| # | Feature | Decision |
|---|---|---|
| K1 | Hotel-only and no-booking trips | Follow the current app (see 3.3). |
| K2 | Edit request | Stays. While the trip is not approved yet, an edit does **not** trigger re-approval. |
| K3 | Add return transport | Stays. |
| K4 | Finish trip | Stays. Do not remove. |

---

## 2. The new flow, step by step

### 2.1 The three trip types

| Step | Self | Other Employee | Guest |
|---|---|---|---|
| Who the trip is for | Self | Type the NIK. Name, job title, job level, company, department and working location fill in. | KTP number, full name, company to be charged |
| Trip type | Domestic / International | Same | Same |
| Route type | Single / Round / Multi | Same | Same |
| Request type | Transport & Hotel | Same | Same |
| Transport | Transport info, passenger info, transport name, description (optional) | Same | Same |
| Hotel (if wanted) | Hotel info, guest info, hotel name, breakfast, room quantity, smoking, description (optional) | Same | Same |
| Approval | The employee's manager | **The assigned employee's** manager | **None** |
| Booking and after | 2.2 | 2.2 | 2.2 |
| Reschedule, cancel | Manager approves | Assigned employee's manager approves | **No manager**, straight to OM |

### 2.2 After approval (same for all three)

```
OM picks travel agent  ->  OM books (booking file)
        |
Requester checks the booking
   |-- Rejects  ->  OM picks agent  ->  OM re-books  ->  requester checks again (repeats)
   '-- Confirms ->  OM enters amount and payment option  ->  OM issues (issued file)

Once issued, the requester can:
   |-- Reschedule -> enters new date -> manager approves* -> OM checks with the agent
   |                    |-- Not available: back to the requester, who may still cancel
   |                    '-- Available: OM books -> requester confirms or rejects (same loop)
   |                                       -> amount, payment option -> issued -> done
   '-- Cancel     -> manager approves* -> OM checks with the agent
                        |-- Manager rejects: requester is notified
                        |-- Not available: ends, the ticket stays
                        '-- Available: refund amount, refund option, cancellation file -> done

* Not on guest trips.
```

OM can edit every value at the book, re-book and issue steps: transport, passengers, transport name, hotel, guests, hotel name,
breakfast, room quantity and travel agent.

### 2.3 Candidate

OM only, on HRIS. **The mobile app does not change**, because candidate trips stay hidden from it.

The new flow: OM creates the trip (departure, arrival, date, city), assigns the candidate, sets ticket quantity (up to the number of
family members), completes the trip information and issues the tickets, within 30 days after MCU. Family that isn't ready is added
later by editing the trip. Saving sends the issued tickets to the recruiter, and the system sends or updates them on Portal Recruitment.

---

## 3. What changes in the request form

### 3.1 Fields

| Step | Field | Today | New flow | Backend needed |
|---|---|---|---|---|
| Other Employee | NIK | Picked from the direct team | **Typed**, any employee | Yes: lookup, and remove the "subordinates only" rule |
| Other Employee | Name, job title, job level, company, department, working location | Name and NIK only | **Auto-filled, read only** | Yes: lookup |
| Guest | KTP, full name, company | Yes | Same | No |
| Guest | Phone | Required | Not in the guest form (see Q5) | Yes, if no longer required |
| Passengers | Full name, NIK / passport | Passport for guests only | **Employee too** | No: `employee.passport_*` already exists |
| Passengers | Employee phone | Not asked | **Asked** (see Q5) | Yes: new field |
| Transport | Departure date and time | Yes | Same | No |
| Transport | **Arrival date and time** | No | **New** | Yes: new field |
| Transport | Transport name | Optional ("Any") | Not marked optional in the flow (see Q6) | No |
| Transport | Description | Optional | Same | No |
| Hotel | Check-in, check-out, guests, hotel name | Yes | Same | No |
| Hotel | Breakfast | Optional ("No preference") | Not marked optional in the flow (see Q6) | No |
| Hotel | **Room quantity** | No | **New:** default 1, minimum 1 | Yes: new field |
| Hotel | **Smoking / non-smoking** | Free-text hint only | **New:** dropdown, stored true / false | Yes: new field |
| Hotel | Room type | Optional wish | **Removed from ESS** | No: stop sending it |
| Hotel | Description | Optional | Same | No |

### 3.2 Room type

- Remove the picker from the hotel step and from the Summary.
- Keep showing the final room type in the trip detail once OM has set it.
- Old trips that already hold a wish still display it. Nothing is deleted.
- The backend wish fields can stay unused. OM already sets the final value when booking (`kode_room_type`).

### 3.3 Hotel-only and no-booking trips (K1)

These are not in the diagrams, which always start with transport. They work as they do today, with the two Include switches.
They still get manager approval. The diagram's "With Hotel? No" arrow goes straight to the end, which we read as a drawing mistake:
**a transport-only trip continues to approval and booking.**

Still open from before: a no-booking trip needs a backend request type with no ticket and no hotel, which isn't seeded yet. Without
it the app shows "A trip without transport or a hotel is not available yet".

---

## 4. What changes after submitting

### 4.1 Approval (D4, D5, D6)

| Trip | Today | New flow |
|---|---|---|
| Self | Manager, then OM approval, then booking | Manager, then booking |
| Other Employee | Requester's team member only; the requester is the superior, so it is approved automatically; then OM approval | Any employee; that employee's manager approves; then booking |
| Guest | Requester's superior, then OM approval, then booking | Straight to booking |

**What removing the OM approval step touches.** Today "final approval" means OM approved, and other rules depend on it:

| Depends on final approval | What must change |
|---|---|
| Booking is allowed only after it | Allowed after the manager approves (guest trips: right away) |
| Attendance records are written at it (`DinasActivitySync`) | Written when the manager approves |
| Finish trip (K4) needs it | Same new moment |
| Add return transport (K3) needs it (`omApproved` in the app) | Same new moment |
| Status `Pending OM`, "Waiting Office Management" in the app, `om_approved` in the MSS timeline | Removed |
| OM web `approve_dinas`, `reject_dinas` | Removed. See Q1: can OM still refuse a trip? |
| Trips already waiting at `Pending OM` | Need moving across at release |

### 4.2 Booking confirmation (D1)

The backend spec removed this step (`2026-10-31-dinas-flow-baru-design.md`: "the requester does not confirm bookings"), so it is new
work there.

- New row step: `Pending` -> `Booked` -> **`Confirmed`** -> `Issued`. A rejection returns the row to OM for re-booking.
- OM can only issue a row after it is confirmed.
- OM's re-book already exists: booking a row again replaces the file. OM needs to see the requester's rejection.
- App: the trip detail gets Confirm / Reject. The app already has this box (`EssBookingBox`), used by the old trips.
- Assumed: a rejection needs a reason, as on the old trips. The diagrams don't show one.

### 4.3 Reschedule and cancellation (D2, D3)

Nothing exists for these yet. Both are a **request attached to an issued trip**: the ticket stays valid until the request completes.

| | Reschedule | Cancellation |
|---|---|---|
| Requester enters | New date | Reason (assumed, as cancel has today) |
| Approval | Manager; none on guest trips | Manager; none on guest trips |
| Manager inbox | New item in MSS | New item in MSS |
| OM checks with agent | Yes | Yes |
| If not available | Requester told, can still cancel | Ends, ticket stays, requester told (assumed) |
| OM records | Booking file, then amount, payment option, issued file | Refund amount, refund option, cancellation file |
| Attendance | Must move to the new dates | Must be removed |

Today's fee fields (`biaya_reschedule`, `biaya_refund`, `catatan_biaya`) can hold the amounts. They are OM-only and are not sent to mobile.

Cancelling **before** anything is booked stays as today: immediate, no approval (assumed, see Q3).

### 4.4 OM fields (F8, F9)

| Field | Where | Backend |
|---|---|---|
| Payment option | Issue, re-issue | New master in HRIS (Travel Agent, Credit Card), with its CRUD screen |
| Total price amount | Issue | Exists **per passenger** today (`harga`). See Q7. |
| Refund option | Refund | New |
| Cancellation file (image / pdf) | Refund | New |
| Room type | Book | Exists |
| Room quantity, smoking | Book, editable | New, shared with F1 and F2 |

### 4.5 Notifications (D7)

The diagrams draw two: **trip rejected** and **cancellation rejected**. Nothing is wired today (`dinas.md`: "Notifikasi belum dipasang").
Suggested additions, because each one leaves someone waiting without knowing: manager has something to approve, booking is ready to
confirm, ticket is issued, reschedule or cancellation result. The spec notes `TransactionNotificationService` already supports type `dinas`.

### 4.6 Features that stay (K2, K3, K4)

| Feature | Rule in the new flow | Change needed |
|---|---|---|
| Edit request | Not approved yet: no re-approval. The backend already works this way. | None for this rule. See Q2 for after approval. |
| Add return transport | Single trip, after final approval | Move from "OM approved" to the new moment. The dialog wording that mentions Office Management changes. |
| Finish trip | Requester or employee, once approved and started | Move to the new moment |

---

## 5. Work by team

### api-employee-self-service

1. Guest trips skip approval. Other Employee: remove the subordinates-only rule; the approver is the assigned employee's manager.
2. New employee lookup by NIK (name, job title, job level, company, department, working location).
3. New fields: arrival date and time, room quantity (minimum 1), smoking (true / false), employee phone.
4. Confirm and reject a booking.
5. Reschedule and cancellation requests, including their manager approval and MSS inbox items.
6. Remove `Pending OM`. Move the final-approval moment and everything in 4.1.
7. Notifications.

### api-hris and web-hris

1. Remove the OM approve and reject actions from the flow.
2. Issue only after confirmation. Show the requester's booking rejection for re-booking.
3. Payment option master, with its screen. Payment option on issue.
4. Reschedule and cancellation work queues: availability result, book, amount, issue, refund.
5. Refund option and cancellation file.
6. Room quantity, smoking and arrival time on the OM forms.
7. Candidate: send and update issued tickets on Portal Recruitment. Today OM sends them by hand and nothing goes to the portal.

### Mobile app

1. Form: Other Employee NIK lookup; employee passport and phone; arrival date and time; room quantity buttons; smoking dropdown; remove room type.
2. Detail: Confirm / Reject booking; show the final room type; new statuses.
3. New: Request reschedule, Request cancellation, and their status in the detail.
4. MSS: approve or reject reschedule and cancellation requests. Remove "Waiting Office Management".
5. Move Add return transport and Finish trip to the new final-approval moment.
6. Guest wording: today's form says the leader approves first. Change it.

### ESS Redesign canvas

Update the design before coding: the fields in 3.1, the booking confirmation, and the reschedule and cancellation screens. Not changed by this draft.

---

## 6. Suggested order

| Phase | Scope | Depends on |
|---|---|---|
| 0 | Answer section 8, update the canvas | Analyst, Excel |
| 1 | **Approval:** remove the OM step, guest without approval, Other Employee by NIK | Backend first |
| 2 | **Form fields:** F1 to F7 | Backend fields |
| 3 | **Booking confirmation** and OM payment option | Phase 1 |
| 4 | **Reschedule and cancellation** with refund | Phase 3 |
| 5 | **Notifications** and Candidate to Portal Recruitment | Can run alongside |

Phase 1 comes first because it changes the moment everything else depends on (see 4.1). Mobile and backend should release Phase 1 together.

---

## 7. Record of the current system

The system as it stands today, kept for reference.

Code at: mobile `55cae85` (branch `new_ess`) · api-employee-self-service `4536dd7` · api-hris `4ec9bcaa` · web-hris `77a9448` (local, 1 commit ahead of `origin/main`).
Contract: `api-employee-self-service/docs/api/dinas.md`. Design: `api-hris/docs/superpowers/specs/2026-10-31-dinas-flow-baru-design.md`.

### Flow today

```
Employee / Myself / Guest -> Main -> Transport -> Hotel -> Summary -> POST /dinas_request
    -> Pending Superior  (skipped when the requester is the employee's superior: is_auto)
    -> Pending OM        (OM approves or rejects on web)
    -> Approved          (OM books, then issues per passenger; the requester does not confirm)
    -> Finished          (Finish trip, or the route ended at the origin city and the date has passed)
Any open trip can end as Rejected or Canceled.
Row status: Pending -> Booked -> Issued, or Canceled.
```

### Rules today

| Area | Rule |
|---|---|
| Who can travel | Employee: a direct subordinate only, one person. Myself: one person. Guest: one or more guests; the requester is the sponsor. |
| Approver | `nik_superior_01`, else `nik_superior_02`. Guest trips use the requester's superior. If the approver is the requester, approved automatically. |
| Guest data | Name, 16-digit KTP and phone required. Passport and expiry required on international trips. A KTP belonging to an active employee is refused. |
| Employee data | Identity from biodata. Passport optional in the API; the app does not ask for it. |
| Transport | Type, optional preferred operator, locations or free text, departure time, return time on round trips, passengers, note. No arrival time. |
| Hotel | Partner or other hotel, check-in, check-out, optional room type and breakfast wish, guests, note. No room quantity or smoking field. |
| Edit | Requester only, while open and the row isn't booked. After the manager approved: revision + 1, approvals wiped, **both** steps run again; bookings stay. The app edits purpose, dates and description only. |
| Add return | Single trip after OM approved, as a new leg back to origin (`POST /dinas_request/destination`). Sends the trip for approval again. |
| Cancel | Requester only, reason required, no approval, **refused once any row is booked** ("please ask Office Management"). |
| Finish | Requester or employee, once OM has approved and the trip has started. Sets the actual return date; attendance runs to the earlier of estimated and actual return. |
| OM | Approve, reject, book (file, final operator, travel agent, room type, breakfast), issue per passenger (number, price, file), reschedule and refund fees, full edit, create trip for someone else. |
| Attendance | Written at OM approval, removed on cancel or reject. Guest trips write none. |
| Prices | Shown in the mobile detail. Fees are OM-only. |
| Notifications | None. |
| Candidate | OM only, hidden from mobile. Approved on create. 30 days after MCU based on the day OM acts. Tickets sent by hand. |

### Endpoints today

- **Mobile:** `/dinas_request` create and list, `/detail`, `/file`, `/types`, `/locations`, `/operators`, `/hotels`, `/employees`, `/companies`; `/header`, `/guest`, `/passenger`, `/destination`, `/transport`, `/hotel`; `PATCH /cancel`, `/finish`, `/approve`, `/reject`.
- **MSS:** `GET /get_trn_approval`, `GET /get_trn_approval_history?type=dinas_request`.
- **OM:** `trn_dinas`, `trn_dinas_detail`, `dinas_file`, `approve_dinas`, `reject_dinas`, `finish_dinas`, `book_dinas_transport`, `book_dinas_hotel`, `issued_dinas_*_passenger`, `dinas_*_passenger_fee`, `dinas_header` and row edits, `dinas_candidate*`.

### Worth remembering from the current design

What the current design gives us that the new flow changes. This is our reading of the effects, not reasons the backend team stated:

- The requester didn't confirm bookings, so a trip had fewer round trips between the requester and OM.
- Two approval steps meant OM could refuse a trip before spending anything.
- A guest trip had a superior approving a cost charged to a company.
- Only a direct superior or the employee could raise a trip, so nobody could raise a trip for an unrelated employee.

---

## 8. Open questions

| # | Question | Why it matters | Assumed in this draft |
|---|---|---|---|
| Q1 | Can OM still refuse a trip, now that its approval step is gone? | Otherwise OM's only option is to not book it, and the trip waits forever. | No refuse action |
| Q2 | Editing **after** the manager approved, before booking: still re-approve, or locked? Excel's rule covers only "not approved yet". | Decides the Edit menu and the warning dialog. | Re-approval stays, as today, until booked |
| Q3 | Cancelling a trip that is booked but **not issued yet**: what happens? The diagrams only draw cancellation after issue. | The current rule refuses this and sends the user to OM. | Same as cancellation after issue |
| Q4 | Who confirms the booking on Other Employee and Guest trips? The lane says Employee, but guests can't log in. | Decides who sees Confirm / Reject. | The requester |
| Q5 | Phone and passport: the Self box lists phone, the Other Employee and Guest boxes don't, but the side note lists it for all. Does "NIK/Passport No" mean passport only on international trips? Do guests still need a phone? | Decides what's required per trip type, and whether a backend rule relaxes. | Phone on all trips; NIK on domestic, passport on international |
| Q6 | Are Transport name and Breakfast required? The flow marks only Description as optional. Today both can be left open. | "Any" and "No preference" would go away. What about transport types with no provider list? | Stay optional |
| Q7 | Total price: per passenger as today, or one total per booking? | "Total Price Amount" reads as per booking; today's issue is per passenger. | Per passenger |
| Q8 | Confirming: per row or the whole trip at once? The diagram shows one decision for "Ticket & Hotel". | OM books rows separately. Per row means a good ticket isn't re-booked because of a bad hotel. | Per row |
| Q9 | Reschedule: whole trip, or chosen tickets and hotels? Can it be requested again? | Multi trips have several tickets. The diagram ends after one. | Chosen rows, can repeat |
| Q10 | Reschedule rejected by the manager: the diagram has no "No" arrow, unlike cancellation. | Needed for the MSS screen. | Same as cancellation: rejected, requester notified, ticket stays |
| Q11 | Add return transport after final approval: does it still re-approve the whole trip? | Today it does, and it's the same trip being approved twice. | Re-approval stays, as today |
| Q12 | Other Employee when the requester **is** that employee's manager: still approved automatically? | The diagram always shows the manager approving. | Automatic, as today |
| Q13 | Other Employee lookup lets any employee see any other's job title, level, department and location by NIK. Is that acceptable? | Privacy, and anyone could raise a trip for anyone. | Allowed, per the diagram |
| Q14 | More than one guest on a guest trip? The diagram shows one set of details. Excel's rule from 10-31 allows family. | Decides the guest list screen. | Several, as today |
| Q15 | Smoking: is there a default, or must the user pick? True / false leaves no "no preference". | Dropdown's starting value. | Must pick |
| Q16 | Candidate: "Bring Family? No" leads to "Assign Tickets to Family Member". Are Yes and No swapped? | Only OM web is affected. | Drawing mistake |
| Q17 | Who pays for guests? The flow charges the guest's company; the candidate handover says company costs cover only employees. | Cost reports. | Charged company, per the flow |

### Small slips in the diagrams

Noted so nobody builds them by accident:

- "With Hotel? No" ends the flow (see 3.3).
- Cancel and Refund: the step says "Input Payment Option", the list says "Input Refund Option". This draft uses refund option.
- Cancel and Refund list numbering restarts: 9, then 5, 6, 7.
- Guest hotel list has two item 6.
- "Other Employee" transport box spells "Tranport". "Puchased" appears throughout.
