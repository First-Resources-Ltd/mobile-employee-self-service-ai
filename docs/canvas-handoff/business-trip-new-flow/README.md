# Canvas handoff: business trip new flow

For a chat signed in to the account that owns the ESS Redesign canvas (https://claude.ai/artifact/9ym8nwBKDrkyKbp59166r2).
To start, say: **"add docs/canvas-handoff/business-trip-new-flow/README.md to the canvas"**.

**Why this exists:** the boards were built on 2026-11-03 from an account with read-only access, so they aren't on the canvas yet.
**Decisions behind them:** `docs/2026-11-03-business-trip-todo.md`. Where a board and that file differ, the file wins.

## What's here

- `boards/`: the 21 finished `TripNF*.dc.html` boards. They use the canvas's existing style and link to each other.
- `boards.json`: each board's position, size and title, plus the row note.
- `preview.png`: the first 20 boards in one picture (drawn before `TripNFRentalCar` was added on 2026-11-09).

## How to add them

Use the `ess-canvas` skill.

1. **Read the live canvas first.** It changed after these boards were built (they used version `1793441168-3868`; a newer one exists), so merge into the live `project/canvas.json`. Don't replace it.
2. Copy `boards/*.dc.html` into the downloaded `project/` folder.
3. Add each entry from `boards.json` to `boards` and to `order`, and add the note to `notes` as `tripNewFlowTitle`.
   **Rental car:** the live canvas already has `TripV2RentalCar` (added 2026-11-09, parked at x=16987 so it doesn't sit in this row).
   `TripNFRentalCar` replaces it: point the Rental car row of `TripV2TypeSheet` at `TripNFRentalCar.dc.html`, then remove `TripV2RentalCar`
   (file, `boards` entry and `order`).
4. **Check the space.** The row is planned at the end of the v2 row: y=8574, starting at x=7117, 470 apart. If someone has moved or added boards there, ask Excel where to put them.
5. Run `canvas_kit.py popups` to check the links, then publish only the 21 boards, `TripV2TypeSheet` and `canvas.json`.
6. Tell Excel it's done, and tick nothing else: the code work is tracked separately in `docs/2026-11-03-business-trip-run.md`.

## The boards

| Board | Shows |
|---|---|
| `TripNFHistory` | List with "Needs your action", and a trip with two badges |
| `TripNFWho` | Who is this trip for: Myself or Guest (Employee is removed from the app, so remove it from this board). Opened from the + button |
| `TripNFMain` | Main form: employee by NIK, trip, route and request type on one page |
| `TripNFTransport` | International transport: biodata details, passport, departure time only |
| `TripNFRentalCar` | Rental car (2026-11-09): pickup date & time, dropoff date & time (when the car goes back to the agent), pickup location, "Return at the pickup location" checkbox, dropoff location (return). Replaces From / To. Opened from Rental car on the type sheet |
| `TripNFHotel` | Hotel: room quantity, smoking dropdown, no room type |
| `TripNFSmoking` | Smoking dropdown |
| `TripNFReview` | Summary: "Check before sending", with Edit on each card and Confirm & submit |
| `TripNFSubmit` | Submit confirm: "Send this trip request?", with Check again and Submit |
| `TripNFCheck` | Booking check: what's next, confirm or reject per item, Confirm all, Cancel trip |
| `TripNFRejectBooking` | Reject booking with reason chips |
| `TripNFDetail` | Issued trip: rooms, GL number, cancel one item, Change or cancel trip |
| `TripNFChange` | Change or cancel sheet |
| `TripNFReschedule` | Reschedule: choose items and new dates |
| `TripNFRequested` | Reschedule requested: "Your ticket is still valid" |
| `TripNFRescheduleRejected` | Badges `Trip Approved` and `Reschedule Rejected`; Cancel stays, Reschedule is gone |
| `TripNFCancelTrip` | Warning before cancelling the whole trip |
| `TripNFCancelItem` | Warning before cancelling one item |
| `TripNFMssList` | MSS list with New trip, Reschedule and Cancellation labels |
| `TripNFMssReschedule` | MSS reschedule approval, old and new dates side by side |
| `TripNFMssCancel` | MSS cancellation approval |

**Left unlinked on purpose:** nothing on the existing Menu or History boards opens `TripNFHistory` yet. Ask Excel whether the Menu's Business trip should open it.

**Sample data:** names, dates, prices, ticket and GL numbers are made up, matching the rest of the canvas.

**Guest trips** aren't drawn separately: same screens and the same approver lines, because the requester's superior approves them. **The row note on the canvas still says they skip the manager, so it needs updating.**

**Changed in the app after these boards were drawn, to carry over to the canvas:** passport sits in the Transport step, per person on an international flight, never on Domestic. On a multi trip each hotel starts with a Trip picker, only the To city's hotels are listed, and the trip home isn't offered. The descriptions under the form fields are gone (for example "From 1 to 50" on rooms).

**Removed on 2026-11-03: the confirm-by deadline.** `TripNFCheck`, `TripNFHistory`, `TripNFWho` and `preview.png` may still show it, for example "Confirm by Thu 15 Oct". Leave it out when applying them.

**Rental car, 2026-11-09 (Excel's request):** instead of From / To, a rental car asks for Pickup date & time, Dropoff date & time,
Pickup location, and Dropoff location (return) with a "Return at the pickup location" checkbox. Ticked, the pickup place is sent as the dropoff.
Same on "Add other transport" and Edit transport; the summary and detail show Pickup and Dropoff lines. The dropoff time is sent as `return_at`,
which the backend now accepts for a `RENTAL` row (it must be after the pickup and within the destination's dates).
