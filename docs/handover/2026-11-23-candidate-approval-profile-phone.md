Date: 2026-11-23 (WIB)

# MSS candidate approval: send the profile form phone number (2026-11-23)

For: api-portal-recruitment team · From: mobile ESS

**Done 2026-11-24** in api-portal-recruitment `bb32ba3`: the `candidate` object now also has `email`, `no_hp`, `tanggal_lahir`,
`pendidikan_terakhir` and `posisi_pengalaman`. Nothing left to do for this note.

The MSS candidate approval screen shows only the profile form data of the candidate (the application form data is hidden since
2026-11-20). The profile form fields are `nama_depan`, `nama_belakang`, `no_hp`, `kode_domisili`, `is_fresh_graduate`,
`tahun_pengalaman`, `kode_posisi` (`PortalProcessController::PROFILE_FIELDS`). The screen shows all of them except the phone number.

| # | Need | Type | API | Priority |
|---|---|---|---|---|
| 1 | Add `no_hp` and `email` to the `candidate` object of the screening review detail | Small change | api-portal-recruitment `GET /internal/screening-reviews/{id}` and `/mss/screening-reviews/{id}` (api-ess forwards it as is) | Medium |

## What is there now

`InternalScreeningReviewController::show` returns `candidate: {nama, jenis_kelamin, usia, domisili, is_fresh_graduate, tahun_pengalaman, has_cv}`.
There is no `no_hp`.

## What mobile does

Mobile already reads `candidate.no_hp` and `candidate.email` and shows them as **Phone** and **Email** in the Profile form card. It is left out while the value is empty,
so nothing breaks before the backend change.

## Also

`jenis_kelamin`, `usia`, `pendidikan`, `pengalaman_kerja` and `gaji` come from the application form. Mobile no longer shows them; they can
be dropped from this response when the portal team is ready (they were already announced as "will be removed from the API").
