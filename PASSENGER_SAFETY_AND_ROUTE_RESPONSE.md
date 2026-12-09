# LagosGo Passenger Safety & Route Response System

Status: founder-approved product direction and architecture specification. This document does not claim the service is deployed or operational.

## Purpose
Passenger safety is a core LagosGo brand and operating promise. A passenger can request help during an active trip, transmit a location beacon and reach a staffed LagosGo safety desk. A vetted, trained route-response partner may be dispatched under documented protocols. This improves location awareness and coordinated response; it is not a guarantee of rescue.

## Product boundary
- The SOS control is available in the passenger application only, as directed by the founder. It is not exposed as a passenger-SOS control in the driver application.
- Drivers receive only the operational instructions needed to conduct the trip safely. A separate driver-welfare emergency workflow is a distinct future decision.
- The passenger SOS control belongs on the active-trip screen, accessible and clearly labelled, with accidental-trigger protection that does not create a dangerous delay.
- Never show a fake responder, fake live location, fabricated dispatch state or invented response-time promise.

## Passenger SOS workflow
1. Passenger activates SOS and confirms using an accessible interaction.
2. The app sends an authenticated, signed, idempotent emergency event to the LagosGo safety API.
3. Capture current device coordinates, accuracy radius, timestamp, event ID and trip ID. Heading/speed are optional and only when available and disclosed.
4. Tell the passenger what was shared and whether location capture and message delivery succeeded. If mobile data fails, offer the locally available emergency-call option; SMS fallback only after a provider and consented workflow are verified.
5. Alert the staffed safety desk and its on-duty safety lead.
6. A human operator acknowledges, assesses the trip context and decides whether to contact the passenger, a trusted contact, public emergency services or an assigned route-response partner.
7. Share only the minimum necessary case details with the assigned responder. Log every view, disclosure and dispatch action.
8. Close only with a recorded outcome, follow-up and incident review.

## Location beacon and limitations
- Primary source: device GPS/GNSS, with coordinates, accuracy, timestamp and freshness. Background updates depend on OS permissions, battery, connectivity and device behaviour.
- Secondary source: last known app location and verified vehicle telemetry, each labelled with source, timestamp and age. Never present stale coordinates as current.
- A mobile app cannot independently triangulate a handset through cellular towers. Network-derived location requires an authorised telecom/public-safety partner, lawful basis, formal agreements and provider cooperation.
- Do not promise a 20–40 km search radius or any guaranteed accuracy. Cellular location is provider-controlled and variable.
- If GPS is unavailable, display the last known point, its age and accuracy, plus route-corridor context where appropriate.
- Encrypt location in transit and at rest. Enforce least-privilege access, defined retention/deletion, and auditable access. Never expose an open map or broadcast passenger coordinates to every marshal.

## Route Safety Marshal / partner network
The founder's route-marshal concept is adopted as a controlled route safety partner network. “Route Safety Marshal” is a working label, not a claim of government authority.
- Recruit through documented due diligence, identity checks, references, training, insurance and signed code of conduct.
- Prefer established, licensed security or roadside-assistance providers and formal emergency-service coordination over informal individuals.
- Partners are not police and must not detain/search passengers, seize devices, enforce laws or use force on LagosGo's behalf.
- Maintain a controlled registry: verified identity/contact, coverage route or geofence, hours, capacity, training/insurance expiry, escalation contact and audit status.
- A staffed human desk assigns the nearest eligible on-duty partner based on verified coverage. Only the assigned partner receives case-scoped minimum information.
- Partner acknowledgement, ETA and arrival are separately time-stamped. An alert is not proof that help is coming.
- Public emergency contacts are maintained as a separately verified directory. Private partners do not replace police, ambulance or fire services.
- A corridor is not labelled covered until partner due diligence and field drills are complete.

## Security and abuse controls
- Authenticated passenger session, server-side trip ownership checks, request integrity, rate limits, replay protection and idempotency.
- Append-only, tamper-evident SOS events and role-based access with audited break-glass procedures.
- No passenger SOS control or safety-case dashboard in the driver app.
- No mass broadcast of passenger location. Dispatch uses scoped case assignment.
- Test against forged trip IDs, account takeover, location spoofing, enumeration, scraping and denial-of-service.
- Review false alarms with humans; do not automatically penalise a genuine emergency.
- Use synthetic accounts and simulated coordinates for testing. Never dispatch responders to a real passenger without explicit consent.

## Human response operations
- Staff a safety desk with named shift owner, backup, escalation matrix and tested phone channels before public SOS activation.
- Define severity tiers, acknowledgement process, partner call tree, public emergency handoff, trusted-contact consent, incident records and welfare follow-up.
- Publish only service levels supported by measured drills and actual staffing. Never guarantee rescue or response time.
- Drill GPS denied, poor network, phone offline, inaccurate/stale location, passenger unable to speak, false alarm, driver off-route and responder unavailable.

## Legal, privacy and insurance gates
Obtain Nigerian legal review of private security contracting, transport operations, emergency-service coordination, NDPA lawful basis and transparency, DPIA, location permissions, retention, data-subject rights, processor agreements, insurance/liability and customer terms. Provide clear in-app privacy explanations and a non-app fallback. Preserve incident evidence under a documented policy.

## Build sequence
P0: threat model, DPIA/legal review, human response model, partner due diligence, data schema and access matrix.
P1: passenger-only SOS UI, authenticated emergency event API, location capture and truthful state reporting, safety desk console and audit trail.
P2: scoped partner registry, geospatial coverage matching, human-approved dispatch/acknowledgement, verified emergency directory and opt-in trusted contacts.
P3: tabletop and field drills, corridor certification, monitored pilot and release gates.

## Release gates
- No public SOS until a staffed response desk and verified escalation path are operational.
- No route labelled covered until partners are vetted, insured, trained and drill-tested.
- No cellular triangulation claim without formal telecom/public-safety integration and legal approval.
- No driver access to passenger SOS controls or passenger live location through this feature.
- This specification alone is not a functioning emergency-response service.
