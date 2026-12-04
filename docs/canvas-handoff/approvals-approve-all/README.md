# Canvas handoff: Approvals grouped + Approve all

For a chat signed in to an account that can **edit** the ESS Redesign canvas (https://claude.ai/artifact/9ym8nwBKDrkyKbp59166r2).
To start, say: **"add docs/canvas-handoff/approvals-approve-all/README.md to the canvas"**.

**Why this exists:** the boards were built on 2026-11-09 from an account with view-only access to the canvas, so they aren't on it yet.
Preview (separate artifact, same boards): https://claude.ai/artifact/ViR41nkUg4SiU1BZD7XdRL

**What was decided (UAT feedback, 2026-11-09):**
- The Approvals page groups requests by type: one caps-titled card per type (Leave, PTK, Candidate, Permission, Trip, Medical, Attendance) with "N requests"
  on the right, on a light grey page. Inside, one row per request (no box per request). The type chips stay on top.
  Chosen on 2026-11-09 from three options (plain rows, one card per type, folding groups).
- Approve / Reject on each request stays, as two round icon buttons (✕ / ✓) on the right of its row.
- **Unpaid leave, final approval** (leave with salary deduction, already approved by the leader, `approval_stage` = final) is a Leave row
  with an "Unpaid leave" label. It is already in the app's Approvals list; it just had no example on the board.
- **PTK** waiting for my approval moves into this page as its own card. Today the app shows it only on the MSS tab ("Pending approvals").
  ✕ is Cancel and ✓ opens the existing PTK approve confirm, the same as the PTK card on the MSS tab.
- **Candidate** (CV that HR sent me for review) also moves into this page as its own card. Today the app shows it only on the MSS tab.
  Tapping the row opens the review with the CV. ✕ asks for a reason (at least 5 characters, as today), ✓ approves.
  The first decision among the PTK users counts, so a candidate someone else already decided shows up as "not approved" in the result.
  The review screen itself isn't on the canvas; its design is in https://claude.ai/artifact/8DFJXSuZkWP9HUHgubYBdk.
- Approve all includes unpaid-leave final approvals, PTK and candidates (approving a candidate without opening the CV is allowed, by decision).
- **Approve all** is one button for the whole page: it approves every request that is waiting, whatever its type and whatever chip is selected.
  There is no Approve all per group.
- Before it runs, a confirm lists what will happen per type (leave cancellations and business trips named separately, medical with its total).
  While it runs, a progress dialog. After, a result: how many were approved and which were not, with the reason. Those stay in the list.

## What's here

- `boards/`: the 4 finished boards, in the canvas's own style. They link to each other and to existing canvas boards
  (`Mss`, `Approval`, `TripApproval`, `ApproveConfirm`, `RejectReason`).
- `boards.json`: each board's position, size and title on the FIX page (row 10, MSS).

## How to add them

Use the `ess-canvas` skill.

1. **Read the live canvas first** (`project/canvas.json` and `project/ApprovalList.dc.html`). These boards were built on version `1794214111-7791`.
   If `ApprovalList` changed since then, merge by hand: keep their change, add the grouping and the Approve all bar.
2. Copy `boards/*.dc.html` into the downloaded `project/` folder. `ApprovalList.dc.html` **replaces** the existing board (same name, so every link to it keeps working).
3. In `canvas.json`: set `ApprovalList.dc.html` `h` to 1680, and add the 3 new boards from `boards.json` to `boards` and to `order`.
4. **Check the space.** The new boards go at the end of row 10 (y=16587) from x=15577, 470 apart. If boards were added there since, move them to the next free x.
5. Run `canvas_kit.py popups` to check the links, then publish the 4 boards and `canvas.json`.

## The boards

| Board | Shows |
|---|---|
| `ApprovalList` | One card per type ("LEAVE · 3 requests", incl. an unpaid-leave final approval; a PTK card; a Candidate card), a row per request with ✕ / ✓, a leave cancellation labelled "Cancellation", and a fixed **Approve all 10** button at the bottom |
| `ApproveAllConfirm` | "Approve all 10 requests?" with a per-type summary: leave, unpaid leave final (days cut from salary), leave cancellation (balance returns), PTK, candidate, permission, business trip (Office Management books next), medical (Rp 1.250.000), attendance correction |
| `ApproveAllProgress` | "Approving 5 of 10…", progress bar, the request being processed; no close button while it runs |
| `ApproveAllResult` | "8 approved, 2 not approved" with names and reasons; the failed ones stay in the list |

**Sample data:** names, dates and amounts are made up, matching the rest of the canvas. The two failure reasons are real API messages
(leave balance not enough; salary for that month already posted, which blocks an attendance correction).

**Linked:** Approve all → confirm → progress → result → back to Approvals. The progress board has a small "Next: result" link only so the flow can be clicked through.
