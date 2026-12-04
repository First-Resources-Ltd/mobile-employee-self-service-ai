Date: 2026-11-06

# Dinas: FE sign-off answers

For: api-employee-self-service, api-hris · From: mobile ESS and web-hris

This answers `2026-11-06-dinas-fe-signoff-refusal-codes`. We checked it against `feat/dinas-push-alerts`.

**Style OK.** Keep flat `snake_case` codes with no prefix.

| Topic | Answer |
|---|---|
| Refusal codes | Style OK, with the two fixes below first |
| Language | ESS only for now. `web-hris` sends no `Accept-Language` and stays that way |
| Badges | Matches what we asked for. Nothing to change |
| 4b refund amounts | OK. `biaya_refund` keeps your meaning: the fee the agent keeps |
| Unbooked reminder push | Removed, thanks. Nothing else needed |

## Needed from backend

### 1. Merge to `main`

The doc says "live today", but all of this is still on `feat/dinas-push-alerts`. We can't test it or finish our side until it's on `main` and deployed to dev. When will that be?

The `api-hris` branch also carries salary, salary adjustment, violation and access commits. Please confirm those are meant to merge with it.

### 2. Fix two codes before adding the rest

A code should have one meaning, but these two have two each:

| Code | Covers | Needed |
|---|---|---|
| `cancellation_reason_required` | The trip is closed, or the reason is empty | Use `trip_cannot_be_canceled` for a closed trip |
| `booking_and_reason_required` | No active booking, or no reason | Split into two codes |

### 3. Correct the 4b note

`2026-11-06-dinas-4b-fe-note-refund-amounts.md` shows `details` in the request. `decide_booking_cancellation` reads `reason`, which is what the OM screen sends. Please change the note, not the code.

### 4. Add a code to the stale cancel

"Expected cancellation round is stale" in `DinasLifecycleController` has no code yet. Please include it in the next batch, so the OM screen can reload instead of matching the message.

## What we'll build after the merge

- **Mobile:** show `badges` on the trip list and detail, and reload the trip on `trip_revision_stale`.
- **OM screen:** add one required refund fee per issued passenger to the cancel dialog, including a removed passenger who still holds a ticket. 0 is allowed, and a saved fee is filled in. Send them as `refund_amounts`.
