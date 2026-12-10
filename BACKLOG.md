# LagosGo — Product Backlog and Super-App Roadmap

**Status legend:** **Planned** = not implemented; **Prototype** = interface/demo only; **In progress** = implementation underway; **Verified** = implemented and tested in the target environment. Roadmap inclusion is not a claim that a feature is live.

## P0 — Verify the existing product before extending it

- [ ] Confirm current Vercel deployment, deployed commit SHA, runtime logs, provider configuration, and real-device behaviour.
- [ ] Test driver/corporate lead submission end to end and confirm email delivery; add abuse controls and an operational response process.
- [ ] Test Google Maps configuration, route/landmark endpoints, input validation, quotas and API-key restrictions.
- [x] Add Node syntax/regression tests and a GitHub Actions workflow; confirm the first workflow run and add handler/integration tests.
- [ ] Record security, privacy, accessibility and release blockers with evidence and acceptance criteria.
- [x] Confirm Supabase project status and applied migrations; keep migration source under version control.\n- [ ] Verify the complete authenticated ride flow and runtime logs in the target deployment.

## P1 — Operational ride MVP (priority over optional features)

| Priority | Capability | Acceptance criteria | Status |
|---|---|---|---|
| P1 | Passenger/driver identity | Secure sign-up/sign-in, account recovery, role-based access and server-side authorization. | Supabase sign-up/sign-in UI connected; account recovery and end-to-end auth verification pending |
| P1 | Driver/vehicle eligibility | Secure onboarding, required document checks, vehicle eligibility and auditable approval/rejection. | Planned |
| P1 | Durable ride records | Persistent database; validated ride states; ownership checks; auditable transitions and safe retries. | Secure request/lifecycle RPCs applied; end-to-end tests pending |
| P1 | Driver availability | Authenticated availability/location updates; stale-location expiry; no overlapping assignments. | Presence RPC requires approved driver and vehicle; driver UI and matching remain pending |
| P1 | Fare and booking | Validated pickup/destination, transparent estimate, confirmed price rules and cancellation states. | Authenticated ride-request and bounded offer RPCs applied; UI not connected; route-based pricing pending |
| P1 | Dispatch | Eligible-driver filtering, road ETA, time-bounded offers and atomic assignment; no fabricated driver or ETA. | Fare acceptance is atomic in RPC; available-ride discovery, notification and road-ETA matching not implemented |
| P1 | Live trip lifecycle | Accepted → en route → arrived → in progress → completed, with recovery and passenger updates. | Server transition RPC applied; passenger/driver UI, realtime updates and recovery tests pending |
| P1 | Payment and earnings ledger | Append-only balanced ledger, idempotent settlement/refunds, versioned fare rules, driver statements, funded incentives and payout reconciliation. | Planned; see P1 specification |
| P1 | Fair fare and earnings policy | Itemised passenger/driver fare breakdown, validated public fee ceiling, route/traffic-aware pricing, disclosed demand pricing and no silent cross-driver subsidy. | Policy/specification proposed; commercial parameters require validation |
| P1 | Marketplace fairness instrumentation | Earnings per online hour, offer concentration, access distribution, ETA accuracy and cancellation metrics with defined data windows. | Planned; baseline required before thresholds |
| P1 | Mutual identity and pickup verification | NIN provider verification for passengers/drivers; daily driver appearance photo; after-20:00 passenger trip photo; private two-way trip information exchange; server-validated pickup code; incident evidence, legal holds, audit and seven-day photo deletion. | Specification added; implementation blocked on provider, privacy review, secure storage, backend APIs and approved pickup-code design |\n| P1 | Safety, support and disputes | Consent-based trip sharing, incident reporting, staffed escalation, case ownership, response targets, evidence handling, payment disputes and human appeals. | Safety incident schema added; secure APIs and staffed operations still planned |
| P1 | Verification and CI | Unit/integration/E2E tests, logs, monitoring, security checks and release gates. | Planned |

## P2 — First customer trust and loyalty release

Implement in this order **after the secure ride lifecycle and ledger foundations are in place**. This is the requested first feature tranche, not a reason to bypass core ride readiness.

| Order | Feature | Acceptance criteria | Status |
|---|---|---|---|
| 1 | Wallet gifting | Recipient identity confirmation, consent and limits; append-only/idempotent ledger; safe failure and reversal handling; no cash-out unless separately approved. | Planned |
| 2 | Pay for Me | Payer explicitly approves ride, amount and payment method; payment status verified server-side; driver sees a truthful guarantee state; cancellation/refunds auditable. | Planned |
| 3 | Ride Streak incentives | Explicit eligibility, expiry, campaign budget/funder, ledger trail and duplicate-claim/abuse prevention. Promotions must not silently reduce driver earnings. | Planned |
| 4 | I Arrived Safely | Voluntary check-in; optional trusted contact; escalation rules and failure states; minimised location exposure and clear consent. | Planned |
| 5 | Two-tap mutual ratings | One rating per eligible participant after a completed trip; structured feedback, abuse reporting, appeal and human review; no unexplained automatic deactivation. | Planned |

## P3 — Everyday mobility and services

| Feature | Scope / acceptance criteria | Status |
|---|---|---|
| Book for someone else | Booker specifies passenger and trip; passenger receives safe trip details; OTP/name check; payer and consent are clear. | Planned |
| Airport transfers | MMIA pickup/drop-off zones, luggage-friendly vehicle categories, scheduled and fixed-corridor pricing after cost validation. | Planned |
| Flight-aware pickup | Flight-number input, trustworthy flight-status provider, delay handling and clear limits; no claim of live flight integration until verified. | Planned |
| Airport queue and meet-and-greet | Driver queue rules, waiting charges, terminal instructions, name-board option and partner operations. | Planned |
| LagosGo Move deliveries | Parcel/errand booking, item restrictions, sender/receiver details, pickup evidence, tracking, delivery OTP/photo proof and receipts. | Market-zone UI, planning-only fare calculator and email-based pilot enquiry prototype added; dispatch and tracking still planned |
| High-value delivery protection | Explicit coverage terms, item value limits, claims workflow and partner/insurer agreement before selling insurance. | Research required |
| Explore Lagos | Categorised map discovery for fuel/CNG, hospitals, pharmacies, police/emergency resources, mechanics, markets, ATMs, hotels and landmarks. Verify sources, freshness and emergency details. | Planned |
| Corporate and fleet accounts | Roles, authorised bookers, spending limits, cost centres, receipts, reporting, invoicing and support SLAs. | Planned |
| Go Food / merchant marketplace | Verified merchant onboarding, real menus/availability, ordering, payment, courier assignment, refunds and settlements. | Prototype UI; backend planned |
| Referrals and other campaigns | Partner-funded referral, off-peak, birthday/homecoming and wallet bonus campaigns with budgets and fraud controls. | Planned |
| GoShare/shared rides | Only after solo dispatch is reliable; initial guardrails: 2–3 riders, same corridor, detour no more than 5–7 minutes and journey extension capped at 10–15%. | Planned |
| City expansion | Expand beyond Lagos only after zone-level service, driver supply, economics, support and legal requirements are validated. | Planned |

## Essential platform foundation

- [ ] Responsive yellow-and-black passenger and driver experiences.
- [ ] Pickup/destination selection, clear ride categories and fare estimate/itemised pricing.
- [ ] Typed ride lifecycle and server-enforced state transitions.
- [ ] Driver onboarding, document verification, vehicle eligibility and support.
- [ ] Driver availability and atomic offer/assignment locking.
- [ ] Road-ETA matching with fairness-aware ranking.
- [ ] Auditable driver earnings, fees, incentives, refunds and adjustments.
- [ ] Authentication, authorization, rate limiting, consent and privacy controls.
- [ ] CI checks and tests for ride states, matching, ledger integrity and abuse cases.

## Matching and reliability

- [ ] Filter ineligible drivers before scoring.
- [ ] Start at 2–3 km and expand to 5 km when candidate count is insufficient.
- [ ] Use road ETA/traffic from a selected routing provider; shortlist top 10–20 before expensive routing calls.
- [ ] Sequential driver offers with a 20-second acceptance window.
- [ ] Atomically lock driver and ride to prevent duplicate dispatch.
- [ ] Retry/expand for up to 60 seconds, then offer retry or scheduling.
- [ ] Monitor request-to-first-offer, request-to-acceptance, pickup ETA, cancellations, match radius, failed matches by zone/time, earnings per online hour and offer concentration.
- [ ] Keep the planned score explicit: 0.55 × ETA + 0.15 × Quality + 0.15 × Fairness + 0.10 × Reliability + 0.05 × Direction. Normalise components to the same scale; hard eligibility checks come first.

## Competitive feature adaptations — Bolt and inDrive references

These are original LagosGo implementations of common mobility patterns, not copies of third-party branding or proprietary UI.

| Priority | Feature | Acceptance criteria | Status |
|---|---|---|---|
| P1 | Fare choice | Upfront estimate by default; optional rider-suggested offer with bounds, expiry and clear accept/decline states. | Prototype UI |
| P1 | Informed driver choice | Show verified driver, vehicle, plate, pickup ETA and genuine ratings only when real candidate data exists. | Planned; placeholder UI |
| P1 | Trip safety centre | Trusted-contact sharing, arrival check-in, reporting and documented escalation; sharing opt-in and time-limited. | Prototype UI |
| P2 | In-app communication | Privacy-preserving chat/masked calling for matched users, with abuse reporting. | Planned |
| P2 | Payment methods | Cash and supported digital methods, clear pre-trip disclosure, server-verified settlement, idempotent ledger and refunds. | Planned |
| P2 | Safety evidence tools | Audio/evidence collection only after legal/privacy review, explicit consent, secure storage, retention limits and access controls. | Research required |

## Driver-first launch and corporate demand

- [ ] Run an invite-only Lagos pilot with verified independent drivers and fleets before public rider promotion.
- [ ] Publish fee breakdown and earnings-estimator assumptions before commercial terms; do not promise guaranteed rides, earnings or incentives without funded terms.
- [ ] Inspect vehicles for cleanliness, working A/C where required, seat belts, tyres/lights, roadworthiness and valid documents.
- [ ] Create driver support, incident reporting, appeal and payout-reconciliation procedures.
- [ ] Track driver activation, weekly active drivers, completed trips, cancellations, net earnings per online hour and 30/90-day retention.
- [ ] Recruit corporate pilots (employers, hotels, clinics, schools, event organisers and travel operators); define service zones, SLAs, cancellation/no-show rules, invoicing, spending limits, support and privacy.
- [ ] Validate repeat ride volume with 3–5 pilot organisations before scaling consumer acquisition.

## Mapping, PWA and release gates

- [ ] Restrict Google Maps browser/server keys and configure required APIs, billing and quotas before live route tests.
- [ ] Do not show driver pickup ETA until a real eligible driver is matched and current location/road route are available.
- [ ] Use real route/location data for live-trip progress; never substitute sample illustrations for a claimed live route.
- [ ] Test PWA install, iOS Safari home-screen flow, low bandwidth, permission denial, offline shell and accessibility.
- [ ] Push notifications require authenticated subscriptions, durable storage, VAPID secrets, delivery worker, retries and privacy-safe payloads.
- [ ] Before store submission: production authentication, dispatch, payments/receipts, cancellations/refunds, safety escalation, privacy/retention/deletion, driver vetting, monitoring, incident response, load/security tests and store disclosures.

## Release rule

A UI-only interaction is **Prototype**, not **Verified**. Wallet, payments, matching, identity and safety features require server-side enforcement, automated tests, audit logs, and explicit security/privacy review before being offered to real users. Any promotional reward must identify its funding source and must not be silently deducted from driver earnings.

## Existing setup and reference documents

- [SUPABASE_SETUP.md](./SUPABASE_SETUP.md) — project and migration setup.
- [LAUNCH_READINESS.md](./LAUNCH_READINESS.md) — Vercel configuration and pilot release gates.
- [INVESTOR_PROPOSAL.md](./INVESTOR_PROPOSAL.md) — launch strategy and illustrative financial scenarios.


## Standalone product boundary\n\n- [x] Keep customer-facing branding, navigation, source integrations and service operations exclusively LagosGo.\n- [x] Keep the application database and deployment scoped to LagosGo; no cross-business customer or trip data sharing.\n- [ ] Add automated release checks for cross-business promotional names, URLs, logos and calls to action.\n\n## Competitive adaptation tranche — schema foundation added

- [x] Add database structures for rider/driver fare offers and counter-offers, with expiry and participant-only reads.
- [x] Add service-type and payment-method fields to ride records (cash, bank transfer, card, wallet are schema options, not proof of configured payment processing).
- [x] Add fleet account, membership/roles and vehicle-assignment tables with row-level security and server-only write boundary.
- [x] Add private safety incident records with reporter-only read policy.
- [ ] Implement authenticated, rate-limited server endpoints/RPCs for offers, counters, atomic acceptance, fleet membership, safety reports and audit events.
- [ ] Build rider/driver offer screens showing verified vehicle/driver information and genuine road ETA/rating data only when available.
- [ ] Validate suggested-fare guardrails against Lagos operating costs; configure payment providers and reconciliation before showing digital methods as enabled.
- [ ] Complete security tests for passenger, driver, fleet member and support/admin roles; verify Vercel deployment and end-to-end flows before pilot use.

Detailed design and release gates: [NEGOTIATED_FARES_AND_FLEETS.md](./NEGOTIATED_FARES_AND_FLEETS.md).


## Market-to-door delivery pilot — implementation tranche

- [x] Add ten proposed Lagos market zones and landmark-aware pickup/destination enquiry fields.
- [x] Add Express, Smart batch and Economy/pickup-point service modes.
- [x] Add transparent fare-planning calculator with editable distance, package size, wait, traffic and batch inputs.
- [x] Route market-pilot enquiries through the existing server-side email intake when configured.
- [ ] Validate actual market entrances, loading bays, pickup points, route costs and package limits in the field.
- [ ] Build durable order records, customer/trader/rider roles, dispatch, batch assignment, tracking and delivery proof.
- [ ] Add rate limiting/abuse protection, operations dashboard, support escalation, payment reconciliation and end-to-end delivery tests before live booking.

**Release boundary:** the calculator is illustrative, and the form is an interest/enquiry submission only. No delivery is booked and no rider is assigned.


## P1 — Driver/passenger identity, photo exchange and pickup verification (2026-12-01)

| Requirement | Required behaviour | Implementation status |
|---|---|---|
| NIN verification | Driver and passenger verification through an authorised provider; store provider reference and outcome, not raw NIN by default. | Schema foundation added; provider selection, credentials, consent flow and live API integration outstanding |
| Daily driver appearance | Driver submits a fresh in-app photo each Lagos working day; approved current-day photo required before driver can go online. | Database foundation and online-state guard added; capture, review/admin approval UI and secure Storage upload outstanding |
| Driver-to-passenger exchange | Passenger receives assigned driver's current approved daily photo, name and approved vehicle details before pickup. | Participant summary view added; app screens and safe object delivery outstanding |
| Passenger-to-driver exchange | Assigned driver receives passenger identity/photo for the trip; after 8pm photo is mandatory. | Photo metadata schema and Lagos-local after-hours flag added; capture, upload and exchange UI outstanding |
| Pickup access code | Driver enters the last four digits of the passenger's registered phone number at pickup; trip-bound verification; trip cannot start until successful. | Server RPC and trip-start database guard added; driver UI, retry UX and end-to-end tests outstanding |
| Safety evidence | Preserve trip-linked audit metadata; routine trip photos expire seven days after trip completion; incident/legal holds are restricted and reviewable. | Photo metadata/hold schema added; Storage bucket, deletion worker, hold/release admin workflow and audit access UI outstanding |
| Authority disclosure | Provide relevant records only through documented lawful request handling, with scoped access and disclosure logs. | Operational process and admin tooling outstanding |

**Release boundary:** Migration `20261201170000_lagosgo_identity_photo_pickup_safety.sql` is committed to the feature branch only. It has not been applied to Supabase. No NIN provider is configured, no private Storage bucket or deletion worker has been verified, and the web UI has not yet been wired to these RPCs. Do not represent these controls as live until migration, storage policies, client flows, admin workflows, automated tests and preview verification pass.
