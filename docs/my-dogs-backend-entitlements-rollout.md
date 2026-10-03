# My Dogs backend entitlements rollout

This release deliberately separates Function deployment, the app release, and
Firestore rule tightening. The first two are compatible with existing builds.

1. Build and test Functions (`npm run build`, `npm run lint`,
   `npm run test:dog-catalog`, `npm run test:dog-service`,
   `npm run test:dog-callables`). Deploy only `saveMyDogProfile` and
   `completeDogTrainingSession` to `dogality-2c71d`. Keep the current rules.
2. Release the app build using `saveMyDogProfile` for create/edit/Considering
   conversion and sending `planId` for training completion. An older build can
   still save dogs directly while the rollout is in progress. The Function also
   accepts the older completion payload without `planId`, but resolves the
   session through the server-side catalog.
3. Monitor callable failure codes and purchase-webhook confirmation latency.
   Test first dog, second dog, Considering conversion, free/paid training,
   offline retry, and restore purchase on a physical device/TestFlight.
4. Only after old builds are no longer expected to add dogs (or a compatible
   mandatory update is in place), harden `firestore.rules` for `dogs/{dogId}`:
   deny client create; limit client update to `photoUrl`, `photoPath`, and
   `updatedAt`; keep owner read/delete. In the same gated stage, require
   `planId` in `completeDogTrainingSession` so the server verifies the session
   against the named plan. Add emulator tests that a client cannot create
   another dog, toggle `isConsidering`, alter progress, or complete a session
   without the correct plan, but can update its own photo. Deploy the strict
   Function before the rules, then verify both with production test accounts.

Do not deploy the tightened rules during step 1: old installed builds still use
direct Firestore profile writes, so that would abruptly break adding dogs.
Until step 4, the new callable enforces entitlements for the new app build, but
the old direct-write path remains a known bypass. Do not describe the backend
enforcement as complete before the rule deployment.

## PR #41 refresh — 2026-10-03

The owner confirmed that App Store version **1.13** (native version
**1.0.13**) is publicly available. The hardening branch is refreshed against
`main` at `3ee460a3f8e05315c8cec7d767b2c6656634ddfc`; it retains the seven-day
catalog, report v3, loading feedback, and deadline-based deletion fixes.
This preparation does **not** deploy Functions/rules, change Remote Config,
merge to `main`, or establish the adoption rate of older builds.

### Compatibility contract

| Client operation | Result after hardening |
| --- | --- |
| 1.13 create/edit/Considering conversion through `saveMyDogProfile` | Accepted subject to server quota/confirmed Premium; existing photo/progress retained |
| 1.13 completion with correct `planId`/session/category | Accepted subject to prerequisites/confirmed Premium; retry earns zero extra XP |
| Owner profile subscription/list query and direct deletion | Remain allowed |
| Owner photo update with `photoUrl`, exact `photoPath`, server `updatedAt` | Remains allowed, including the first upload on an older profile without photo fields |
| Legacy direct profile creation or editing | Denied, even for Premium users |
| Legacy completion without `planId` | `invalid-argument`, no progress mutation |
| Forged ownership/progress/Premium/internal request ledger | Denied |

No profile migration, renumbering of sessions, reset of XP, or repurchase is
needed for compatible clients. Old saved out-of-order session IDs remain
readable; replay does not add XP and the first missing day can be completed.
Do not confuse **1.13** in App Store Connect with **1.0.13** in version checks.

### Reproducible checks

From `functions/`, with Node and Java available:

```sh
npm run test:dog-hardening
npm run test:firestore-rules
npm run test:breed-report-entitlement
npm run test:breed-report-callables
```

`test:dog-hardening` runs lint, catalog validation, service transactions,
HTTP callables, and strict Firestore rules sequentially against isolated
`demo-dogality-*` projects. The callable suite includes an authenticated
client flow matching 1.13: mixed-breed profile with estimated age, retry,
photo metadata write, training/replay, profile edit preserving XP/photo,
and deletion, all under the actual strict rules. It also explicitly tests
incompatible old writes/payloads. App Check tokens are emulator-only fixtures;
these tests do not establish device attestation, Storage upload behavior,
Apple purchases, RevenueCat webhook delivery, or production adoption.

From the repository root:

```sh
flutter analyze
flutter test
```

`dog_remote_datasource_contract_test.dart` verifies the shipped Dart datasource
sends the callable payloads (including `planId` and stable request IDs), never
uses direct Firestore for profile save/completion, and decodes zero-XP replay.
The rest of the Flutter suite covers resume/progress and deletion/Undo behavior.

### Remaining production gate and rollout

1. Keep PR #41 draft until the older-client transition is approved. Publication
   of 1.13 alone does not prove adoption. Review available version usage data
   and agree how to handle incompatible installed builds, including Android.
   Remote Config minimum-version checks alone are not an absolute guarantee:
   `UpdateService.isUpdateRequired()` fails open on fetch/parsing errors.
2. Before any deployment, export the active production rules and retain the
   reviewed previous Function source. Revalidate the diff against the then-current
   `main` so other report/Family Quiz security changes are not rolled back.
3. With explicit deployment approval, deploy only
   `completeDogTrainingSession`, then test a production test account for free
   and Premium completion, retry, and no duplicate XP. Keep the existing rules
   during this first check. If this fails, restore the previous compatible
   version of that Function; do not proceed to rules.
4. Deploy Firestore rules separately. Check owner list/read, first/second dog,
   edit, Considering conversion, photo, training, retry, and deletion with
   authorized test accounts; verify forbidden direct writes remain denied.
5. Monitor callable error codes and Firestore permission failures. If a
   compatibility issue requires rollback, restore only the My Dogs rules block
   and the training Function as appropriate, preserving unrelated access rules.

Do not run a whole-project deployment or force a minimum app version as part
of this PR preparation. The branch is technically testable independently of
the decision to activate the stricter production contract.

## Activation approval — 2026-10-04

The owner approved the final transition for **iOS only** after public 1.13.
Production Remote Config template **7** sets `min_version_ios` to **1.0.11**
for all iOS clients; Android and other parameters remain unchanged. Compatible
1.0.11+ clients already use profile callables and include training `planId`.
This supersedes the draft gate above, not its warning about failed/offline
Remote Config fetches: incompatible clients that bypass the update check can
still receive permission/validation errors after activation.

Fresh predeployment checks passed: `flutter analyze`, **219 Flutter tests**,
**30 My Dogs hardening tests**, and **5 Family Quiz rules tests**. An isolated
production QA account also passed **16 assertions** covering callable profile
save/edit, free/Premium training, replay/concurrency, quota enforcement,
Considering conversion, photo metadata, and owner deletion. The temporary
account and all its Firestore documents were removed. The test used an existing
registered App Check debug provider and a short-lived server entitlement fixture;
it does not establish physical-device attestation, actual photo uploads, or
StoreKit purchase/restore behavior.

The active rules, all 23 Function configurations, Remote Config, and the previous
training Function source were exported before deployment. Activate only
`completeDogTrainingSession`, verify it with isolated production QA while retaining
the previous rules, then deploy Firestore rules separately and repeat QA. Record
deployment/readback evidence on PR #41. No report Function, Storage rules,
Android threshold, App Store submission, or new app version belongs to this step.
