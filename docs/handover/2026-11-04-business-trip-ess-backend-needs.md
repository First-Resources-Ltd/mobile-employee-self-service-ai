Date: 2026-11-04 · Updated: 2026-11-06

# ESS business trip: backend needs

For: api-employee-self-service, api-hris and api-users-new teams · From: mobile ESS

The OM-only needs are in `web-hris/docs/2026-11-04-business-trip-backend-needs.md`.

| # | Need | Type | API | Priority |
|---|---|---|---|---|
| 1 | The manager can't open the trip they decide | New, from the later-approvals change | ESS, api-hris | **High** |
| 2 | The requester isn't told when a manager approves a trip | Improvement | ESS | Medium |
| 3 | The first approver loses the trip from their history | New, from the later-approvals change | ESS | Medium |
| 4 | Refund details on a whole-trip cancel | Mismatch | ESS, api-hris | Medium |
| 5 | Language and refusal codes | Not done | ESS | Low for now |
| 6 | Trip badges | Not done | ESS, api-hris | Medium |
| 7 | Phone alerts for trip events | Improvement | ESS, api-hris | After the items above |
| 8 | A traveller can approve their own trip | Bug | ESS, api-hris | **High** |

## 1. The manager can't open the trip they decide (ESS, api-hris)

**The decision (Excel, 2026-11-05):** on an Employee trip (A creates it for B), a cancellation and a reschedule go to A's superior. Ryuivan built this in PR #13.

**Backend today:** the request goes to A's superior, but the trip's `approver_nik` stays B's superior until a re-approval. `visible_trip` (`DinasRequestController.php:564`) only lets in these three people:

```php
in_array($user, [$trip->nik, $trip->created_by, $trip->approver_nik], true)
```

So `GET /dinas_request/detail` answers "Business trip not found" to A's superior. `api-hris` has the same check (`DinasEmployeeRequestController.php:565`). `DinasLaterApprovalsTest` doesn't open the trip, so the tests don't show it.

**What the manager sees:**

| Request | In the app |
|---|---|
| Cancellation | "Open full trip" shows, but the trip fails to load |
| Reschedule | The row shows a NIK instead of a name, no route, and no "Open full trip" |

Approve and Reject still work, so nothing gets stuck. The manager decides without seeing the trip.

**Needed:** also let in the person who holds an open or past request on that trip: `trn_dinas_cancellation.approver_nik` and `trn_dinas_reschedule_request.approver_nik`. `cancellation_history` already allows this for cancellations. The same check covers `/dinas_request/file` and `/dinas_request/booking/history`. Add a test that opens the trip as A's superior.

## 2. The requester isn't told when a manager approves a trip (ESS)

**The decision (Excel, 2026-11-07):** the requester should be told when a manager approves their trip.

**Backend today:** `DinasNotificationService::approved` records one inbox row, with audience `om` and the text "Book transport and hotel". The requester gets no row, email or push. On an Employee trip the traveller gets nothing either.

**Needed:** when the trip is finally approved, also record an inbox row for the requester (audience `person`, `recipient_nik` = `created_by`), and send the email and push, in the same style as `trip_canceled_unbooked`. Send them after the commit. On an Employee trip, tell the traveller too, because they can accept the booking. Skip anyone who approved it themselves. Use a new `kind` value, and tell mobile which one.

**Mobile needs no change.** The Notifications list shows any row from `/dinas_notification`, using the server's `change` and `next_action` text, and tapping it opens the trip.

**Closed, the rejection notices (2026-11-05 request):** these are now on `main`.

| Event | Code | Requester is told | Seen on mobile, 2026-11-07 |
|---|---|---|---|
| Manager rejects a cancellation | `trip_cancellation_rejected` | Yes | Yes |
| Manager approves a cancellation with nothing booked | `trip_canceled_unbooked` | Yes | Yes |
| Manager rejects a reschedule | `reschedule_rejected` | Yes | Yes |
| OM says a reschedule isn't available | `reschedule_unavailable` | Yes | Not tested |
| OM says a cancellation isn't available | `trip_cancellation_denied` | Yes | Not tested |
| OM finishes a cancellation | `trip_canceled` | Yes | Not tested |

**Handover correction:** `2026-11-06-dinas-inbox-mobile-frontend.md` lists the kinds mobile can receive, but leaves out `trip_cancel_denied` and `trip_canceled`. Both reach mobile. Please add them, with the new kinds from this section.

**Two smaller notice and detail gaps (2026-11-07):**

| Gap | Today | Needed |
|---|---|---|
| "A booking is ready" stays out of date | `booked` saves the text "Confirm or reject the offer" for both people. After one answers, the other's notice still says so | Use wording that stays true, such as "Open the trip to check it", or close the other person's row |
| The reason for a rejected reschedule isn't on the trip | Rows only send `after_issue_request`, from `active_reschedule`, so a rejected one sends nothing. The reason is only in the notice. Mobile shows a general note from the `Reschedule Rejected` badge | Send the rejected reschedule's reason and date on the row, so mobile can show them on that item |

**One person on two tickets at the same time (2026-11-07, ESS, api-hris).** Excel: this must be refused.

| Today | Needed |
|---|---|
| `DinasRuleService` compares tickets on different legs by date only (`departure < previous departure_date`), so `DNS/2026/11/00009` was accepted with Medan → Jakarta and Jakarta → Medan both on 25 Nov at 08:00 | Refuse a main ticket that doesn't depart after the same passenger's ticket on the previous leg, comparing date and time. Skip `is_extra` and canceled rows |

Mobile now checks this on Add return, Edit transport, Reschedule and New trip. The server still needs the rule, because older app versions and OM's edits skip the mobile check.

## 3. The first approver loses the trip from their history (ESS)

**Backend today:** on an Employee trip, a re-approval moves `approver_nik` from B's superior to A's. The approval list and history in `GeneralController` filter on it (`->where('approver_nik', $my_nik)`, lines 689 and 1070), so B's superior no longer sees a trip they approved, and "Open full trip" stops working for them too.

**Needed:** include trips where the person appears in the approval log (`trn_dinas_new_approval.created_by`), and let them open the trip as in section 1.

## 4. Refund details on a whole-trip cancel (ESS, api-hris)

**The decision (Excel, 2026-11-05):** OM enters the refund amount and refund option, then cancels and refunds with the cancellation file.

| Part | Backend today | Needed |
|---|---|---|
| Item with no ticket | `complete_booking_cancellation` requires the refund option and file on every item of a trip cancel. A booked item with no ticket has nothing to refund, but OM must still pick money or voucher | Require them only on an issued item |
| Refund amount | Not part of this step. `biaya_refund` is saved separately through the finance fields, and it's optional | Accept the amount here, and require it on an issued item, or confirm the separate step is enough |

**Note: Request cancellation on one item.** This is separate from cancelling the whole trip. It uses `request_booking_cancellation`, and it isn't decided yet:

| Item status | In the app | Backend today | Correction |
|---|---|---|---|
| Book (OM booked it, no ticket yet) | Request cancellation | Goes straight to OM, with no manager | None yet. The flow is not decided |
| Issued (ticket issued) | Request refund | Goes straight to OM, with no manager | None. This follows the 2026-11-04 decision. The diagrams show a manager step, so this is still to confirm |

Leave this path as it is until Excel decides.

## 5. Language and refusal codes (ESS)

**Not urgent (Excel, 2026-11-05):** this is wording only, and the logic is not affected. It stays as it is for now.

- 81 `DinasRefusal` messages in ESS are hard-coded English, so they stay English when the Language setting is Bahasa Indonesia. Some are OM-only. The largest groups are `DinasBookingRoundService` (25), `DinasBookingService` (19) and `DinasCancellationService` (15).
- Some plain text is hard-coded too, for example `cancel_refusal` ("Please ask Office Management to cancel all booked or issued transport and hotels first") and `denial_reason`. The first already has a translated key in `lang/`, and the code doesn't use it.
- Add them to both catalogs.
- `DinasRefusal` has no code. The Release B guide says to react to how a message starts, for example "Dinas revision is stale", but the localization doc says never to compare message text. Add a field such as `code` for the stale, frozen and blocked cases, so the app can reload or prompt in either language.

## 6. Trip badges (ESS, api-hris)

A trip can show two badges: `Trip Approved` and `Reschedule Rejected`. The server sends one `status`, and neither word exists in the backend. Row statuses are finished. How `Pending` and `Canceled` fit with the four row statuses is still to answer.

**Needed:** a way to send both trip badges.

## 7. Phone alerts for trip events (ESS, api-hris)

**Improvement (Excel, 2026-11-06):** not a blocker, but trip events should reach the phone. "A booking is ready" needs an answer from the user.

**Backend today:** `DinasNotificationService` sends an email, for most events, and writes `/dinas_notification`. It sends no push. "Ticket issued" is inbox only. The app shows these events in Notifications, but only when it refreshes.

**Needed:** send a push for each event addressed to a person, from both APIs, because OM's actions run on `api-hris`.

- Use `PushNotificationService::sendToNiks` directly, not `NotificationService::send`. `send` also writes a row to the `/notification` inbox, and the app already shows `/dinas_notification`, so each event would appear twice.
- Send `context` = `dinas_request` and `context_id` = the trip id in `data`, so the app can open the trip when the push is tapped.
- Send it after the commit, and don't let a failed push undo the action.

**Then on mobile:** tapping the push opens the trip. `_openFromPush` only handles `screening_review` today.

## 8. A traveller can approve their own trip (ESS, api-hris)

**The decision (Excel, 2026-11-07):** when a secretary requests a trip for Evan, Evan must not approve it. Evan's superior does.

**Seen on `DNS/2026/11/00008`:** DUMMY SEKRETARIS requested it for Evan, and Evan is the secretary's superior. ANTO TONI approved the new trip, which is correct. After the return was added, the re-approval went to Evan, and Evan approved the trip Evan is travelling on.

**Backend today:** a new trip uses the traveller's superior (`DinasApproverService::resolve_for_trip`). Everything after that uses the requester's superior (`requester_superior`), and nothing compares that person with the traveller:

| Path | Code | Check today |
|---|---|---|
| Re-approval | `DinasApprovalService::reset_for_reapproval` (line 44 in both APIs) | Only that the approver isn't `created_by` |
| Cancellation | `DinasCancellationService::cancellation_approver`, called from `DinasRequestController.php:630` | Only that the approver isn't the requester |
| Reschedule | `DinasRescheduleService` | To check. `decide_superior` compares the approver with `created_by` |

**Needed:** on all three paths, if the requester's superior is the traveller (`trip->nik`), use the traveller's superior instead, as `resolve` does, and skip the traveller there too. If nobody is left, refuse. This keeps the 2026-11-05 decision for every other trip. Add a test where the requester's superior is the traveller.

**Mobile needs no change.** MSS lists what the server sends. `00008` is already approved and stays as it is, unless Excel wants it redone.
