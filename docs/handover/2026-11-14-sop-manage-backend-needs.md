Date: 2026-11-14 (WIB)

# SOP manage (create, edit, delete) in ESS: what mobile needs from backend (2026-11-14)

For: api-employee-self-service and api-users-new teams · From: mobile ESS

Mobile read `SopController`, `config/access_routes.php`, `docs/api/sop.md` and `docs/sql/2026-11-13-sop-keys-off-ess-super-admin.sql`
(api-employee-self-service, `main`). The endpoints exist. The app only lists and opens SOP today (`GET /sop`, `GET /sop_hr`), so
nothing is wired yet. These are the things we need before we build the manage screens.

| # | Need | Type | API | Priority |
|---|---|---|---|---|
| 1 | A way for the app to know if the user may create / edit / delete SOP | New | api-ess or api-users-new | High |
| 2 | Confirm `ACCESS_CHECK=enforce` and that the key SQL was run (who holds the keys) | Confirm | api-ess, api-users-new | High |
| 3 | Fix `docs/api/sop.md`: it says write access has no role limit | Doc fix | api-ess | Medium |
| 4 | File upload for a SOP, or confirm that a link (`file_url`) is the final design | Decision | api-ess | Medium |
| 5 | List of all SOP for managers, including `aktif = 0` (to bring a deleted one back) | New | api-ess | Low |

## 1. Who may manage SOP

**Today:** `POST /sop`, `PUT /sop/{kode}` and `DELETE /sop/{kode}` need the keys `ess_mobile.sop.sop.create`, `.edit` and `.delete`.
The app cannot read these keys. The only way to find out is to try a write and get a 403, which is a bad experience
(the user fills in a form and is refused at the end).

**Needed:** one of these, backend's choice:
- a flag on an endpoint the app already calls after login (for example `can_manage_sop`, or the three actions as `sop_actions: ["create","edit","delete"]`), or
- permission to call `GET {USERS_API_URL}/api/access/me` from the app and a note on its response shape.

The app will show the Add / Edit / Delete buttons only to users who hold the key. It still handles a 403 on a write (keys can be revoked while the screen is open; a revoke
takes up to 60 seconds to apply because of the cache).

## 2. Is it enforced

**Today:** `ACCESS_CHECK` defaults to `log`, which never blocks. Until it is `enforce`, any logged-in user can still call the three write endpoints.
`docs/sql/2026-11-13-sop-keys-off-ess-super-admin.sql` removes the keys from ESS Super Admin (44 accounts) and says nobody can write SOP until step 2 grants them to named NIKs.

**Please confirm, per environment (dev / staging / production):**
- the value of `ACCESS_CHECK`
- whether step 1 and step 2 of the SQL were run
- the NIKs that hold the three keys (Excel to decide who, mobile does not choose)

The app is tested against the `environment.dart` server, so we need the answer for that one first.

## 3. Doc mismatch

`docs/api/sop.md` says: "POST / PUT / DELETE can be used by any logged-in user (NIK from the bearer token, no role limit)".
`access_routes.php` says a key is needed, and the `SopController` comments say "super admin only". Three sources, three answers. Please make the doc match the key rule.

## 4. File upload

**Today:** create and edit take `file_url` (a link, max 500 characters). The app cannot upload a PDF, so a manager would have to host the file somewhere
and paste the link.

**Needed:** a decision. Either:
- a link is the final design: mobile adds a link field and checks it is a URL, or
- add an upload endpoint (multipart, PDF only, size limit) that returns the `file_url`, as other ESS uploads do.

Reading is unchanged: the app opens `file` as returned by `GET /sop`.

## 5. List including deleted

**Today:** `GET /sop` and `GET /sop/{kode}` return only `aktif = 1`. A deleted SOP can only be brought back with `PUT {aktif: 1}`, and the app cannot see which `kode` to send.
Create also answers 409 when the `kode` exists with `aktif = 0`, with no way for the app to see that row.

**Needed:** for users who hold the edit key, either `GET /sop?include_inactive=1` or a separate list, returning `kode`, `nama`, `file_url` and `aktif`.
Note that the public list returns `{nama_sop, file}` without `kode`, so the app also needs `kode` there (or on the manager list) to edit or delete a row.

## What mobile will do after the answers
- Add / Edit / Delete on the SOP screen, using the existing look (no new card style), shown only when item 1 says the user may.
- Show the API's own message on 400 / 403 / 404 / 409 (it is translated by `Accept-Language`).
- Decide from the HTTP status, not from the text.
