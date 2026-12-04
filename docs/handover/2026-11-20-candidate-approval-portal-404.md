Date: 2026-11-20 (WIB)

# MSS candidate approval (CV) does not show: api-ess gets a 404 from the recruitment portal (2026-11-20)

For: api-employee-self-service and api-portal-recruitment teams (server / deploy) · From: mobile ESS

The CV approval works in the code (mobile, api-ess `main` 0b681727, api-portal-recruitment `main` 5377e91, all from 4–5 Nov).
On the dev server it fails, so no PTK user sees a CV waiting for them in MSS.

| # | Need | Type | API | Priority |
|---|---|---|---|---|
| 1 | Make `INTERNAL_API_KEY` the same on the api-ess and api-portal-recruitment servers | Server setting | api-ess, api-portal-recruitment | High |
| 2 | Check `PORTAL_RECRUITMENT_URL` on the api-ess server | Server setting | api-ess | High |
| 3 | Optional: log the portal's 404 instead of turning it into "CV not found" | Small change | api-ess | Low |

## What we saw

- PTK **PTK2026110053** (General Audit Assistant Manager × 1), created by **2099300003** (DUMMY GENERAL AUDIT MANAGER), approved by
  **2021030141** (EVAN CRISTIAN SEMBIRING).
- Candidates Christopher Sugianto and Budianto Chandra are at Screening. web-hris shows the User approval as **Waiting for user**:
  "The CV was sent on 20 Nov 2026, 09:02 by DUMMY RECRUITER", sent to 2099300003 (PTK creator) and 2021030141 (PTK approver).
- In the mobile app (emulator and a phone), logged in as 2099300003: MSS shows the PTK tile but no badge, Pending approvals says
  "Nothing waiting for you", and the candidate rows in the PTK have no "Waiting your decision".

## The failing call

Called on 2026-11-20 as 2099300003, the same call the app makes:

```
GET https://api.fr-hrm.com/api-employee-self-service/public/api/screening_review?status=pending&page=1&limit=50
GET https://api.fr-hrm.com/api-employee-self-service/public/api/screening_review?status=decided&page=1&limit=50

HTTP 404
{"success":false,"message":"CV kandidat tidak ditemukan."}
```

The list call returns "CV not found" even though it never touches a CV. That message comes from
`ScreeningReviewController::portal()` (api-ess, line 125): any 404 from the portal becomes `candidate_cv_not_found`.

## Why it is a 404

- api-ess forwards to `{PORTAL_RECRUITMENT_URL}/internal/screening-reviews` with the header `X-Internal-Key: {INTERNAL_API_KEY}`
  (`app/Http/Controllers/ScreeningReviewController.php`, `config/services.php` `portal_recruitment`).
- The portal's `InternalKey` middleware answers **404** when its `INTERNAL_API_KEY` (`config/recruitment.php` `internal_api_key`) is empty
  or not equal to the header (`app/Http/Middleware/InternalKey.php` line 18). This is on purpose (it looks like an unknown route).
- Both settings are set on api-ess (if either were empty, api-ess would answer **503** "not available right now", not 404).
- The review exists in the portal (web-hris shows it), so the portal has this feature deployed.

So the likely cause is one of these:

1. **Key mismatch (most likely):** `INTERNAL_API_KEY` on the api-portal-recruitment server is empty or a different value from the one on the api-ess server.
2. **Wrong address:** `PORTAL_RECRUITMENT_URL` on the api-ess server does not point to the portal API. It should be the same base web-hris uses:
   `https://api.fr-hrm.com/api-portal-recruitment/public/api` (no trailing slash; api-ess adds `/internal/screening-reviews`).

Mobile cannot see the server `.env` files, so we cannot tell which one.

## What to do

1. Set the same `INTERNAL_API_KEY` value in both servers' `.env`.
2. Check `PORTAL_RECRUITMENT_URL` on api-ess.
3. Run `php artisan config:clear` (or `config:cache`) on both.
4. Check: as 2099300003, `GET /screening_review?status=pending` should return the two candidates of PTK2026110053 with `counts.pending` > 0.
   The app needs no change; the candidates then show in MSS Pending approvals, Approvals and the PTK detail.

## 3. Optional: clearer error in api-ess

A 404 without a `reason` from `/internal/*` means "key or route", not "CV not found". Logging it (like the other non-2xx answers at line 127)
and answering "not available right now" would have made this visible. Backend's call.

## Note for mobile (not changed)

`ControllerScreeningReview.load()` (`lib/redesign/modules/ptk/controller/controller_screening_review.dart` line 40) ignores errors, so a failing
list shows as "Nothing waiting for you". Showing an error there is a separate decision for Excel.
