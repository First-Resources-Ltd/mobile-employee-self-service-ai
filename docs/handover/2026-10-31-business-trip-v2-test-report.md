# Business trip v2: test report

For: ESS mobile team · Date: 2026-10-31 · Branch: `feat/business-trip-v2`

Business trip v2 is the team's own flow: first choose **Employee / Myself / Guest**, then Main → Transport → Hotel →
Summary. Transport and Hotel are part of the trip; their old menus are hidden (commented out, not deleted). The backend
does not have this flow yet, so v2 runs on **sample data kept in memory on the phone**: trips disappear when the app
restarts. What the backend still has to add is in `2026-10-31-business-trip-backend-notes.md`.

## How it was tested

- Android emulator (sdk gphone64 x86_64, 1080 × 2400), debug build of the app, every step done by tapping through
  the real screens.
- Logged in as EVAN CRISTIAN SEMBIRING (NIK 2021030141, PT. Arinda Trisejahtera). Approver from the API: ANTO TONI
  (Management Associate). Team members for "Employee" are sample data: Andi Pratama (20210815, Staff HR) and Dewi
  Safitri (20200302, Staff Finance).
- `flutter analyze lib/redesign/modules/trip`: no issues.

## Results

All cases below **passed** after the fixes listed further down.

### 1. Myself · single trip · transport and hotel

| Step | What was checked | Result |
|---|---|---|
| Choose | "Who is this trip for?" sheet shows Employee, Myself, Guest | Pass |
| Main, empty | Next marks Purpose, Trip start/end, Destination and Estimated return in red; toast "Check the highlighted fields" | Pass |
| Main | Trip 4–7 Nov; departure fills in with the trip start; **Estimated return date is the last field**, after the destination | Pass |
| Main | Info note shows approver and company | Pass |
| Transport | Traveller row (name, NIK); Jakarta → Medan ticket: Airplane, Garuda Indonesia, CGK → KNO, 08:00 | Pass |
| Hotel | Check-in/out filled with the trip dates, "Medan · 3 nights"; partner hotels of Medan in the list | Pass |
| Summary | All values match what was entered, including Est. return 9 Nov | Pass |
| Submit | Confirm dialog names the approver; trip shows in history as **Pending · Waiting leader** | Pass |
| Detail | Opens with the same summary and a "Sample data" note | Pass |
| Cancel | Reason is required ("Cancel reason is required"); after a reason and a second confirm the trip shows **Canceled · Plans changed** | Pass |

### 2. Guest · round trip · 2 guests

| Step | What was checked | Result |
|---|---|---|
| Main, empty | "Add at least one guest", company required | Pass |
| Guests | Only the name is required; KTP NIK (16 digits max), phone, passport optional. Saved guests show a masked KTP (1271 •••• 0001) and an Edit link | Pass |
| Company | Picker lists all group companies (Head Office Jakarta, Estate Medan, …) | Pass |
| Main | Round trip asks for Departure and Return on the destination | Pass |
| Transport | Both guests listed; ticket asks for Depart and Return time; "On this ticket" chips (only on guest trips with more than one guest) | Pass |
| Hotel | Guest chips per hotel; 2 nights | Pass |
| Summary | For Guest, guest names, "Requested by … (you)", company Estate Medan, return leg KNO → CGK | Pass |
| Submit | History shows **Pending**, route shown with the round-trip arrow | Pass |

### 3. Employee · multi trip (3 legs) · moving hotel

| Step | What was checked | Result |
|---|---|---|
| Main, empty | "Pick the employee who travels" | Pass |
| Employee picker | Shows only the team (Andi, Dewi); **the user is not in the list** | Pass |
| Main | Info note: "You approve right away as Andi Pratama's superior." | Pass |
| Multi trip | With one leg: "A multi trip needs at least two destinations". **Add** creates a new leg that starts from the previous leg's city | Pass |
| Legs | Jakarta → Medan (16 Nov), Medan → Pekanbaru (18 Nov), Pekanbaru → Jakarta (20 Nov) | Pass |
| Transport | One ticket per leg. Transport is chosen **per leg**: leg 2 set to Car hides Airline and turns the fields into pick-up points | Pass |
| Hotel | Pre-filled **one hotel per city**: Medan 16–18, Pekanbaru 18–20. No hotel for the leg back home (Jakarta) | Pass |
| Other hotel | Switching to "Other hotel" asks for a typed hotel name | Pass |
| Add hotel (moving) | Hotel 2 shortened to 18–19, **Add hotel** starts the new hotel on 19 Nov in Pekanbaru (where hotel 2 ends) until 20 Nov | Pass |
| Remove | Remove deletes that hotel | Pass |
| Checks | Hotel with no name: "Pick or type the hotel". Hotel with 0 nights: "Check-out must be after check-in". **Overlapping hotels: "These nights overlap with hotel 1"** | Pass |
| Summary | 3 destinations, 3 tickets (Airplane, Car, Airplane), 3 hotels with their nights | Pass |
| Submit | Confirm dialog: "You are Andi Pratama's superior, so your approval is given right away." History shows **Waiting final approval**, route Jakarta → Medan → Pekanbaru → Jakarta | Pass |

## Bugs found and fixed during testing

| # | Bug | Fix |
|---|---|---|
| 1 | "Enter the purpose" stayed red after typing a purpose | Error clears as soon as text is typed |
| 2 | A stray dot after the NIK when the person has no phone number ("NIK 2021030141 ·") | Empty parts are left out of captions |
| 3 | After closing any picker the page jumped back up to Purpose (the text field kept the keyboard focus) | Keyboard focus is dropped before a picker or sheet opens |
| 4 | Info note said "as Andi Pratama superior" | Now "Andi Pratama's superior" |
| 5 | On a multi trip every hotel used the **last** city, and the first hotel covered the whole trip | Each hotel takes the city the traveller is in on its check-in date; multi trip pre-fills one hotel per city |
| 6 | Two hotels could cover the same nights | New check: "These nights overlap with hotel N" |

Fixes 1, 3, 4, 5 and 6 were checked again on the emulator after the change. Fix 2 was checked only in code and with the analyzer.

## Not fixed yet (small, for the team to decide)

- **Airport hints** always show "CGK" / "KNO", also on legs that are not Jakarta → Medan. Real airports per city need a
  list from the backend (`/dinas_request/locations`).
- Other errors (destination, guests, company) stay red until Next is tapped again; only Purpose clears while typing.
- "Type of transport" on Main is one value for the whole trip, while each leg can still change it on Transport. The
  summary shows the Main value. Decide whether Main should keep this field or only set the default for every leg.
- When the last hotel already ends on the trip end, **Add hotel** creates a 0-night hotel that the user must fix or
  remove. The check catches it, but the user has to change the dates first.

## Not covered by this test

- Real backend: nothing is sent to api-ess; all trips are sample data on the phone.
- Request type "Transport only" and "Hotel only" (step list changes; not tapped through in this round).
- International trips (passport required for guests).
- Editing a submitted trip, approval by the superior in MSS, Office Management steps (web only).
- The Requests tab entry of v2 trips (opened only from the Business trip history).
