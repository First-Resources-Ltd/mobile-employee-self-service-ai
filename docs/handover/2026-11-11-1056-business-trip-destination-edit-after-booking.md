Date: 2026-11-11 10:56 (WIB)

# Edit or add a destination only before booking (2026-11-11)

For: api-employee-self-service and api-hris teams (Ryu) · From: mobile ESS

| # | Need | Type | API | Priority |
|---|---|---|---|---|
| 1 | Refuse `update_destination` and `insert_destination` once a row on the destination is booked or the trip has started | Change | api-ess, api-hris | Medium |

## 1. Destination edit after booking

**Decision (Excel, 2026-11-11):** a booked transport or hotel changes through Reschedule, not by editing the destination.

**Today:** `DinasEmployeeRequestEditController::update_destination` and `insert_destination` refuse only when a row is issued.
A booked offer that is not issued yet can still be edited; the offers are then re-checked and the traveller must accept again.

**Needed:** refuse both calls when:
- a live row (not canceled) on the destination is not `Pending`: booked, issued or in a reschedule. For `update_destination`
  also check the next destination, because its origin city changes with it.
- the trip has started (`start_date` is today or earlier).

Use the API's own refusal text. `DELETE dinas_request/destination` already refuses while a row is booked, so it stays as is.

**On the app:** done. Edit destination and Add destination before are hidden under the same conditions
(`canEditDestination`, `canInsertBefore` in `model_dinas.dart`). Until the API refuses too, an old app version or a direct call can still change a booked destination.
