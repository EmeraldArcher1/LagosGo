# LagosGo — JARVIS & FRIDAY Safety Intelligence Operating Protocol

Status: governance and integration specification. This does not grant AI agents autonomous access to passenger location, emergency dispatch, production databases or external responders.

## Roles
- JARVIS (Justified Artificial Reasoning and Virtual Intelligence System): executive decision support, evidence synthesis, risk assessment, policy consistency and operational recommendations.
- FRIDAY: operational intelligence; monitors approved service-health, dispatch and safety metrics, detects anomalies, prepares incident summaries and tracks corrective actions.
- Human Safety Desk: accountable authority for passenger welfare, incident triage and dispatch.
- LagosGo platform: authoritative source for identity, trip state, consent, location events, partner coverage, case status and audit history.

## Principles
1. Passenger safety and preservation of life take precedence over revenue and trip completion.
2. Separate verified facts from assumptions; show uncertainty and data freshness.
3. Never fabricate a location, responder, ETA, dispatch acknowledgement, emergency-service connection or case closure.
4. Apply least privilege, purpose limitation, data minimisation and immutable audit records.
5. Require human authorisation for external dispatch, law-enforcement contact, trusted-contact disclosure, account sanctions and public statements.
6. AI does not replace emergency services, trained human operators or licensed professionals.

## Staged data access
Stage 0 — planning: synthetic scenarios, architecture documents and aggregate non-personal metrics only.
Stage 1 — internal pilot: read-only approved service health and anonymised aggregate safety metrics; no raw passenger GPS, identity documents, personal phone numbers or private message content.
Stage 2 — controlled case support: narrowly scoped, time-limited case context only when a human case owner authorises it, purpose is documented and access is logged. Raw coordinates remain in the safety platform by default; expose a case reference and minimum necessary derived facts.
Stage 3 — future automation: every recommendation/workflow requires security, privacy, legal, reliability and human-factors review. No autonomous emergency dispatch or emergency decisions.

## JARVIS responsibilities
- Assess incident context, trip timeline, location freshness and GPS accuracy.
- Present a concise risk summary and options to the human safety lead.
- Check proposed actions against policy, consent and escalation matrix.
- Prepare auditable incident reports and after-action reviews.
- Challenge unsupported claims and identify coverage gaps.

## FRIDAY responsibilities
- Monitor approved service availability, alert delivery, queue depth, acknowledgement delays, stale partner availability, location-capture failures and API abuse signals.
- Alert the human safety desk and correlate events without unnecessary personal data.
- Prepare health dashboards and incident timelines from authorised events.
- Recommend failover/recovery; do not contact responders or passengers independently.
- Track corrective/preventive actions and verify retests.

## Prohibited actions
- No AI-initiated calls/messages to marshals, police, ambulance, family or passengers.
- No autonomous dispatch, case closure, location disclosure, account suspension or public incident statement.
- No broad tracking of a passenger outside an active, authorised safety case.
- No model training on identifiable location/incident data without separate lawful basis and approvals.
- No AI substitute for a staffed safety desk.

## Integration event contract
AI-facing events must be minimised, pseudonymised where feasible and schema-versioned. Include event ID, case ID, event type, timestamp, source system, freshness, consent/legal-basis reference, access scope and audit correlation ID. Do not include raw coordinates by default.
- safety.case.created: case reference, incident category and priority.
- safety.location.status: available/unavailable, age band and accuracy band; no coordinates.
- safety.alert.delivery: sent/failed/acknowledged and elapsed time.
- safety.partner.coverage: aggregate coverage and available partner counts.
- safety.case.resolved: human-entered outcome category and review status.
- safety.platform.health: uptime, queue depth, API error rate and alert latency.

## Oversight and learning loop
For every incident/drill: facts vs assumptions → timeline → root cause → risk → lesson → corrective/preventive action → safe retest → acceptance criteria → verification. JARVIS challenges reasoning; FRIDAY tracks signals and follow-through. Report an issue as solved only after verification; unresolved material risks remain visible to the accountable human owner.

## Acceptance gates
- Access matrix and threat model approved.
- Default AI payloads contain no raw passenger location.
- Every AI data access is scoped, attributable and auditable.
- Simulated SOS drills produce accurate summaries and no external actions.
- Human operator retains explicit control of dispatch and disclosure.
- Privacy, security, legal and operations owners approve before production connection.
