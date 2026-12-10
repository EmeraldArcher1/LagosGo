# LagosGo — Mobile Store Release Plan

## Release route

1. **Now: responsive web/PWA pilot.** Validate customer demand, partner interest, landing-page conversion and mobile usability without claiming that live dispatch exists.
2. **Private operational pilot.** Complete authentication, approved driver/vehicle onboarding, live dispatch, ride lifecycle, payment reconciliation, support, safety operations, privacy and legal gates.
3. **Android closed testing.** Package the stable product using a maintained native wrapper or rebuild with a native framework after a technical decision. Test on real Android devices and low-bandwidth networks.
4. **iOS TestFlight.** Prepare the iOS build, privacy disclosures, permission prompts, account deletion, support URL and review notes; test on real iPhones.
5. **Public Google Play and Apple App Store release.** Submit only after the actual service is available in the launch area and the app accurately describes all live functionality.

## Mandatory store and product checks

- Registered legal entity and ownership of LagosGo brand, domain and app-store developer accounts.
- Accurate app description, screenshots and privacy labels; no invented live features or sample drivers presented as real.
- Privacy policy, terms, support contact, data retention/deletion and NDPA-compliant processing.
- Location permission purpose and foreground/background behaviour explained clearly; request only when needed.
- Account deletion path if users can create accounts.
- Secure authentication, role-based access and protected server secrets.
- Real ride booking, dispatch, trip status, cancellation, payments/refunds and driver payout reconciliation.
- Safety and support workflows that are staffed and tested; no decorative SOS button presented as active.
- Crash reporting, accessibility, device coverage, network recovery, abuse prevention and security testing.
- App-store review credentials and a reproducible demo path for reviewers, without fabricated operational data.

A PWA install is not the same as a native App Store or Google Play release. Store publication is a later release gate, not the first milestone.
