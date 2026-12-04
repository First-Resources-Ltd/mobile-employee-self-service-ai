Date: 2026-11-11 10:28 (WIB)

# Trip list "Back on" date and typed provider on re-book (2026-11-11)

For: api-employee-self-service and api-hris teams (Ryu) · From: mobile ESS and web-hris

| # | Need | Type | API | Priority |
|---|---|---|---|---|
| 1 | Send `actual_return_date` on the trip list row | Change | api-ess, api-hris | Low |
| 2 | Re-book (`replace_dinas_transport_offer`) accepts `operator_text` | Change | api-hris | Medium |

## 1. `actual_return_date` on the list row

**Today:** `DinasTripFormatter` sends it only in the detail (line ~337). The canvas list card for a finished trip says
"Back on 18 Sep". The app shows the line as soon as the list sends the field.

**Needed:** add `actual_return_date` to the list row, next to `end_date_estimated`.

## 2. Typed provider on re-book

**Today:** web-hris books Bus, Train, Ship and Taxi with a typed provider (`operator_text`, as `book_dinas_transport` already
accepts). `DinasLifecycleController::replace_transport_offer` (line ~95) only reads `kode_operator`, so OM cannot change a
typed provider when re-booking; the web-hris Re-book dialog therefore hides the Provider field for these four types.

**Needed:** accept `operator_text` there too (same `DinasProviderService::final_values` as the book call). Then web-hris
shows the field on Re-book again.
