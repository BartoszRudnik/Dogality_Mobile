# Paid report v2 rollout gate (PR #45)

## Order

App candidate: `1.0.13+1`, intended App Store version: `1.13`. The public `1.12`
release and its release notes remain unchanged.
The owner requested bundling #44 and #45 in that one app version. #44 is
integrated on this branch; it does not require an intermediate app release.

1. Release matchmaking 1.12 (code `1.0.12`) after the physical-device
   TestFlight checklist in `matchmaking-v2-rollout.md` passes. Preparing this
   branch does not publish it or change production rules.
2. Deploy only `generateBreedReport` and `getUnlockedBreedReport` from the
   reviewed report-v2 revision. Smoke-test the released client before deploying
   the report-cache rule change, then repeat its tests. Keep the current My Dogs
   rules; PR #41 is a separate rollout with a separate compatibility gate.
3. Validate an actual Gemini response in every supported language on test
   accounts, and Sandbox purchase/credit reconciliation on a real device.
4. Merge and roll out the report-v2 app only after the checks below pass.
   Do not put report-v2 features into the 1.12 What's New text: that release
   ships matchmaking, not this PR.

## Compatibility matrix

| Scenario | Expected result | Automated coverage | Device gate |
| --- | --- | --- | --- |
| Previously purchased v1 report, zero credits | Same report, no regeneration/charge | Callable + entitlement emulator tests | Released 1.11 and 1.12 |
| Older payload without locale/version/profile | English legacy markdown remains readable | Callable emulator test | Older client if still in use |
| Purchased v1 report, changed language | Reuse/translate v1 on demand, no charge | Callable cache/locale test | Released 1.11 and 1.12 |
| Shared v2 cache, different user | Access requires that user's own credit/entitlement | Callable, entitlement and rules tests | New report-v2 client |
| Purchase a new report | One credit consumed and canonical user/breed document becomes ready | Callable + entitlement tests | Sandbox + actual Gemini |
| Retry/reopen/change quiz context | No additional charge once the breed is unlocked | Callable + repository tests | All clients |
| AI/format failure | Reserved credit refunded once; retry possible | Entitlement + structured-content tests | Actual error path |
| Duplicate or expired request | One reservation; stale worker cannot overwrite replacement | Entitlement emulator tests | Slow/offline retry |
| Direct shared-cache read | Denied; existing clients use own unlocked document/callable | Rules test + released datasource audit | Released 1.11 and 1.12 |

The emulator fixtures deliberately avoid calling a paid model. They prove the
credit/access protocol, not Gemini availability, App Check on a real device,
RevenueCat webhook timing or store purchase fulfillment.

## Observability and rollback

- Preserve `metricEvent=ai_usage`, `metricEvent=report_unlock` and `reportType`
  for the existing unit-economics reader. New sample events carry the existing
  `source=quiz_results_preview`, `locale` and `report_type=breed` dimensions.
- Inspect permission, generation, refund and credit-reconciliation failures
  after each step. Never log report text or raw quiz answers.
- Roll back the affected functions/app rollout if errors rise. Preserve ready
  v2 user entitlements and their markdown: older clients can still render them.
  Never delete purchased documents, reset wallets, or bulk regenerate v1
  content as a rollback step.

## Verification record — 2026-10-01

- App Store Connect API confirms `1.12` is `READY_FOR_SALE`. The owner confirmed
  on a physical iPhone that a previously purchased report opens and a new report
  purchase grants its credit on the public build, before the v2 backend deploy.
- Integrated `main` through `7b293a8` (premium share posters); report branch
  integration commit: `f5962b2`. Flutter analysis is clean; all 125 tests pass.
- Functions build/lint pass. Structured reports/cost/locales: 14; unit economics:
  2; Family Quiz: 40; migrations: 10 tests pass.
- Demo emulator checks pass independently: credit entitlements/refunds/concurrency:
  7; report callables including legacy payloads: 7; Firestore rules/cache isolation:
  5. These checks do not contact production Firestore.
- Five actual Gemini requests (`gemini-3.1-flash-lite`, one per supported locale)
  using a synthetic Maltese profile passed the production v2 parser and renderer.
  Each rendered six first-month checklist items; total estimated text cost:
  USD 0.002377, using the current cost helper. This is a model smoke check, not a
  production callable, App Check or Sandbox purchase test. No customer answers,
  wallets or entitlements were read or written for these requests.

The next gate is a repeat of paid-report reads/purchase/credit checks on the
released 1.12 client **after** the limited Functions deployment. Only then apply
the report-cache rule and repeat the client checks. Do not deploy PR #41 rules,
publish a new app version or claim the new client has passed TestFlight here.

### Limited production deployment

- Deployed only `generateBreedReport` and `getUnlockedBreedReport` from source
  commit `f5962b2`; both are `ACTIVE` on Node.js 24 in `us-central1`, source hash
  `50ca3c1403c3da0507e2c65bcf32ab99093bbeda`.
- Compared all 23 Functions before/after: only those two hashes changed; no
  functions were added or removed. Training, Family Quiz and webhook revisions
  are unchanged.
- Firestore rules release remains dated `2026-08-13T10:46:34.798769Z`;
  no rules were deployed. Requests without auth/App Check were rejected (401).
- Cloud Logging returned zero report-function ERROR entries since the deploy
  at the immediate check. This short observation window is not proof of a
  successful authenticated purchase or webhook reconciliation.
- On 2026-10-02 the owner confirmed the public 1.12 post-Functions check:
  previously purchased report opens; another breed report consumes exactly one
  credit. This cleared the report-function deployment gate.
- Compared the live ruleset to `origin/main`: identical before the rule deploy.
  The candidate changes only `breed_reports` direct client access; own report,
  My Dogs and Family Quiz rules remain identical.
- Deployed `firestore:rules` only. API confirms the production content matches
  the candidate (SHA-256
  `a9aec364ae6cb85baf1125e928bc3a5598614922d76c2503b7e370cc0a37f98e`).
  Ruleset `c1e2b6e7-2eb0-4ea1-b99c-e01e736afbf8`, released
  `2026-10-02T14:57:03.641251Z`. Rule compilation and five emulator isolation
  tests passed again. No entitlement/wallet document was migrated or rewritten.
- On 2026-10-02 the owner confirmed purchased reports still open on public 1.12
  after the cache rule change. Together with the earlier one-credit unlock check,
  this clears the report merge gate. New-client TestFlight/Sandbox acceptance
  remains required before App Store submission. PR #41 is not part of 1.13.
