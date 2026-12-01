# LagosGo — Mutual Identity, After-Hours Photo and Pickup Verification Specification

**Status:** Proposed implementation baseline — not live, not applied to Supabase, and not approved for production.
**Target branch:** `feature/mutual-identity-pickup-safety`
**Product boundary:** LagosGo only.

## 1. Purpose

Reduce impersonation, wrong-person pickups, account sharing and opportunities for misconduct by establishing a verified identity hand-off before pickup and a trip-bound pickup confirmation at the vehicle.

This specification applies to the LagosGo passenger experience, driver experience, backend/API, Supabase database and private storage, administrative safety console, notifications, PWA and any future native Android/iOS clients.

## 2. End-to-end passenger and driver journey

1. Passenger requests a ride.
2. An eligible, approved driver is assigned.
3. LagosGo verifies that the driver has a current-day appearance photo and approved driver/vehicle records.
4. The passenger receives the assigned driver's current approved photo, display name, vehicle make/model/colour and registration number, plus the driver's verification state.
5. For trips whose scheduled/actual pickup start is at or after 20:00 Africa/Lagos, the passenger must submit a fresh in-app trip photo before pickup can be completed. The assigned driver receives the passenger's trip photo and the minimum identifying details needed to recognise the passenger.
6. The driver receives only the passenger information for that assigned trip. The passenger receives only the assigned driver's information. Neither party receives the other's NIN, raw identity documents, private contact details or unrelated trip history.
7. At the pickup point, the passenger confirms the driver and vehicle visually. The passenger provides the last four digits of the phone number verified on their LagosGo account. The driver enters the digits in the app.
8. The server validates the code against the assigned ride and passenger account, applies attempt limits and records the result. Only a successful server-side validation allows the trip-start transition.
9. The trip proceeds through the existing authorised ride lifecycle. Safety complaints and incidents can be reported against the ride.
10. Routine trip-photo retention expires seven days after trip completion, unless a specific, documented safety/legal preservation hold applies.

## 3. Identity verification

### 3.1 NIN verification — passenger and driver

- Integrate only with an authorised NIN verification provider with a documented lawful access route and approved contract.
- Verify identity server-side. Never trust a client-supplied `verified=true` value.
- Store the provider reference, verification status, minimum result fields and audit timestamps. Do not store raw NIN or identity-document images unless a documented legal/provider requirement makes it necessary and a separate security approval is recorded.
- Do not expose NIN, full NIN, provider credentials or identity-document contents to the other trip participant.
- Suggested state model: `not_started`, `pending`, `verified`, `failed`, `manual_review`, `expired`.
- Drivers must not be activated for trips until the required identity and vehicle checks have passed.
- Passenger verification policy, retry rules and legitimate manual-review exceptions must be confirmed before enforcement.
- Provider webhooks must be authenticated, replay-safe and idempotent. Provider failures must fail closed for driver activation and route passengers to a support/manual-review process rather than falsely marking them verified.

**Blocking dependency:** no NIN verification provider, approved credentials, legal access evidence or sandbox contract has yet been selected in this repository. Live NIN checks cannot be implemented or claimed until those are supplied and reviewed.

### 3.2 Daily driver appearance verification

- Before accepting the first ride of each Lagos calendar day, the driver must capture a fresh photo in the authenticated LagosGo app.
- Use the device camera capture flow; do not accept a previously uploaded gallery image as the daily capture unless an approved accessible alternative is explicitly designed.
- Require a clear, unfiltered, adequately lit face image. Provide accessibility and manual review alternatives.
- Compare with the approved driver identity/profile using an approved verification method. Do not silently introduce automated biometric identification or face-recognition processing. Any such method requires a separate privacy/legal assessment, impact assessment, accuracy and bias testing, provider review and explicit approval.
- Record capture timestamp, driver ID, verification outcome, reviewer/provider reference and workday. Do not record a continuous video or background camera feed.
- A failed or pending check prevents the driver from going online/accepting offers until resolved, with an appeal/manual review path.
- The latest approved daily photo is disclosed only to passengers assigned to that driver for the relevant trip.

### 3.3 Passenger trip photo after 20:00

- Apply to trips with pickup start time at or after 20:00 in the `Africa/Lagos` time zone.
- Capture a fresh in-app photo for the specific trip, not a public profile image.
- The photo is visible only to the assigned driver and authorised safety personnel with a case-related need.
- The driver receives a verification indicator and photo for passenger recognition. Do not expose the passenger's NIN, full phone number, email or unrelated account data.
- Provide a safe manual-review/support route if the passenger cannot submit a photo or the camera is unavailable. Any exception must be recorded and must not be silently bypassed by the driver.
- The requirement applies to the actual pickup start time; if the pickup crosses the 20:00 threshold, the system must request the photo before pickup confirmation/trip start.

## 4. Pickup code

The requested initial rule is the last four digits of the passenger's verified account phone number.

Required controls:
- Validate the code only on the server against the assigned ride and passenger account; never accept a client-side success flag.
- Require an authenticated, assigned driver and a ride in the `arrived` state.
- Do not reveal the passenger's full phone number to the driver or store the code in logs, analytics, event payloads or plaintext database fields.
- Apply strict per-ride and per-account attempt limits, escalating delay/temporary lockout and a logged support override process.
- Bind validation to one ride, one passenger and one assigned driver; invalidate it on reassignment, cancellation or completion.
- Record successful/failed attempts without recording the digits.
- A secure alternative is required where the passenger cannot access or recall their verified number.

**Security warning:** the last four phone digits are predictable and are not a strong secret. A trip-specific, random, short-lived PIN delivered to the passenger is safer. The requested last-four approach should not be enabled for real trips until a threat assessment accepts the residual risk or the product owner approves the random trip-PIN alternative.

## 5. Two-way trip information exchange

### Passenger receives
- Current approved daily driver photo.
- Driver display name.
- Approved vehicle make, model, colour and registration.
- Driver identity/vehicle verification state.
- Ride reference and pickup details.

### Driver receives
- Passenger display name.
- Passenger's trip photo when the after-hours rule applies.
- Passenger verification state at the minimum level needed for trust.
- Ride reference and pickup details.

Both apps must display only the details for the currently assigned trip. Reassignment revokes the former participant's access and grants the new assigned participant access. No public image URLs are permitted; use authenticated access or short-lived signed URLs with server-enforced ownership.

## 6. Evidence, incidents and lawful authority requests

Maintain a controlled audit trail for:
- Identity-verification status changes and provider references.
- Driver daily-photo capture and review outcomes.
- Passenger trip-photo capture and deletion events.
- Trip participant assignment/reassignment and photo access.
- Pickup-code success/failure and trip-state transitions.
- Incident reports, case ownership, evidence access, disclosure approvals and preservation holds.

Authority access is not blanket or automatic. Disclose information only in response to a valid, documented legal request or other confirmed lawful basis. Record requester identity, legal authority, scope, approving reviewer, items disclosed, time and delivery channel. Restrict access by role and case. Notify affected users where legally permitted and appropriate.

## 7. Photo retention and deletion

- Passenger after-hours trip photo: delete from active storage and managed backups according to a documented deletion process seven days after trip completion.
- Driver daily appearance photo: retain for trip-identification purposes while it is the driver's current approved workday photo; delete no later than seven days after the last associated trip completes, unless a specific preservation hold applies.
- A cancellation/no-show with a captured photo must have a separately defined short retention expiry; it must not remain indefinitely.
- Keep minimal audit metadata after image deletion: user/driver IDs, ride reference, timestamps, verification result, object deletion confirmation, hold status/reason and audit history. Do not retain image bytes or face templates as “metadata”.
- A preservation hold must identify the specific incident/case, lawful basis, authorised approver, restricted custodians, review date and release/deletion condition. Remove the hold and delete the image when it is no longer necessary or lawfully required.
- Deletion must cover object storage, thumbnails/derivatives, caches and backup lifecycle. A database row marked deleted is not proof that the image bytes were deleted.
- Publish exact purposes, legal basis, recipients, retention periods, rights and complaint route in the privacy notice before collection.

## 8. Security and privacy requirements

- Complete a privacy impact assessment and security threat model before live collection.
- Apply data minimisation, purpose limitation, storage limitation, encryption in transit and at rest, private buckets, short-lived signed URLs, least privilege, row-level security and server-side authorization.
- No images or NIN data in client logs, analytics, error traces, public storage or notification payloads.
- Notifications should say that trip details are available in-app; do not include sensitive photos or identity data in lock-screen previews.
- Use authenticated upload URLs, file-size/type limits, malware/content validation where appropriate, upload quotas and rate limits.
- Admin access must be case-based, audited and periodically reviewed.
- Provide accessible camera permissions, failure recovery and manual review. Do not discriminate against users whose device/camera is unavailable.
- Confirm the Nigeria Data Protection Act 2023 and NDPC guidance obligations with qualified privacy counsel before production.

## 9. Platform implementation map

| Platform/component | Required work |
|---|---|
| Passenger PWA/web | Driver details/photo card; after-20:00 trip-photo capture; photo upload status; pickup-code display/instructions; incident report and accessible fallbacks |
| Driver PWA/web | Daily appearance capture and verification; assigned passenger details/photo; pickup-code entry; trip-start lock; incident reporting |
| Future native Android/iOS | Same APIs, permissions, upload constraints, notification minimisation and trip state rules; platform-specific camera and secure upload testing |
| Backend/API | Provider integration, authorization, photo upload grants, signed retrieval, daily verification, after-hours rule, pickup-code validation, rate limits, incident holds, deletion worker and audit events |
| Supabase/Postgres | Identity status/reference, daily driver verification, ride-scoped passenger photo metadata, pickup verification attempts, incident cases, legal holds and append-only audit events |
| Private object storage | Non-public photo objects, scoped access, lifecycle/deletion and backup expiry |
| Admin/safety console | Review queues, incident-linked evidence access, legal request workflow, preservation/release approvals and access audit |
| Notifications | Minimal push alerts that direct users to the authenticated app; no sensitive photo, NIN or pickup code in push payloads |

## 10. Acceptance criteria

- AC1: An unverified or not-currently-verified driver cannot go online or accept a ride.
- AC2: A driver must submit a fresh daily appearance photo before first online status each Lagos calendar day.
- AC3: Only the assigned passenger can view the assigned driver's current approved photo and vehicle information.
- AC4: A passenger photo is required for trips starting at/after 20:00 Africa/Lagos, subject to a logged manual-review exception.
- AC5: Only the assigned driver can access the relevant passenger trip photo and minimum identifying information.
- AC6: Reassignment revokes previous participant access immediately.
- AC7: A trip cannot transition from `arrived` to `in_progress` until server-side pickup verification succeeds.
- AC8: Pickup validation is bound to the ride, passenger and assigned driver, is rate-limited and records no plaintext code.
- AC9: The app never displays full NIN or full phone number to the other participant.
- AC10: Photos are private, encrypted, time-limited and inaccessible to unrelated users.
- AC11: Routine photos are deleted on schedule; deletion is verifiable across storage and derivatives.
- AC12: A case-specific preservation hold is authorised, audited, reviewed and released when no longer justified.
- AC13: Safety/admin evidence access and authority disclosures are scoped and fully audited.
- AC14: Passenger, driver, admin, reassignment, expiry, cancellation, failed upload, failed provider, retry, rate-limit and incident-hold scenarios pass automated tests.
- AC15: Privacy notice, consent/notice flow, DPIA, retention schedule, incident SOP and lawful-disclosure SOP are approved before production.
- AC16: PWA is tested on supported mobile browsers and future native clients pass equivalent platform acceptance tests before store submission.

## 11. Dependencies and release blockers

1. Select and contract an authorised NIN verification provider; obtain sandbox credentials and provider documentation.
2. Confirm the lawful basis, notices, DPIA and whether any biometric comparison is actually necessary.
3. Confirm secure object storage, bucket policies, backup lifecycle and deletion verification.
4. Decide whether to retain the requested last-four-phone-digits code despite its predictability, or approve a random trip-specific PIN.
5. Define cancellation/no-show image expiry and manual-review service levels.
6. Build and test passenger/driver/admin interfaces against real authenticated roles.
7. Add backend endpoints/RPCs and migrations; test RLS and storage policies with passenger, driver, unrelated user and admin accounts.
8. Configure scheduled deletion and alerting; prove deletion from active objects, derivatives and backups.
9. Complete cross-device tests, security review and incident-response rehearsal.

**Release rule:** This specification and any preview UI do not make ride bookings operational. Do not enable real pickup or safety enforcement until all blocking dependencies, automated tests, privacy/security reviews, operational procedures and release approvals are satisfied. Do not merge to `main`, apply database migrations to the connected Supabase project or deploy to production without explicit release approval.
