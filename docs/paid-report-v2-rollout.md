# Paid report v2 rollout gate (PR #45)

## Order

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

Status: prepared and locally verified, **not deployed or merged**. Real-device,
Sandbox and model smoke checks remain release gates, not assumed successes.
