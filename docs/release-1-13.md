# Release candidate 1.13

For the follow-up fixes reported on device build 105, report-v3 compatibility,
and the updated release gate, see [1.13 smoke-test fixes](release-1-13-smoke-fixes.md).

Code version: `1.0.13+1`. Intended App Store version: `1.13`.

## Bundle

- #45: useful free ownership-plan sample; structured report v2 with catalogue
  evidence, adoption questions, first-month actions and cautious cost/health
  planning. Existing user/breed entitlements are retained without another credit.
- #44: fifteen Premium paths expanded to seven progressive sessions, clear
  next-session/progress UI and a dog/next-goal-specific Premium offer. All 95
  pre-existing session IDs are preserved; no progress or XP migration is needed.
- Dogi: supplied mascot poses with short accessible animations, free match
  explanations and contextual guidance. Quiz answers are scrollable and quiz
  resume navigation is fixed; comparison instructions retain stable height.
- Both changes are integrated on `feat/paid-report-v2`, carried by PR #45. Do not
  merge #44 separately into main as another release; its commits are included in
  this candidate. No publication or App Store review submission has been made.
- #41 is intentionally excluded: strict My Dogs rules require a public compatible
  client and acceptable older-build usage. Do not deploy them with this bundle.

All five changelogs end with the same eight v1.0.13 release-note points, translated
for EN/ES/FR/DE/PL. Public 1.12 release notes remain unchanged. The new App Store
version and its What's New metadata should be prepared from this exact section
when the candidate advances to release; do not edit the live 1.12 metadata.

## Validation — 2026-10-01

- `flutter gen-l10n`, `flutter analyze`: successful; 138 Flutter tests pass on
  the combined branch, including language layouts, report compatibility,
  training start/resume/finish and sharing regressions.
- Functions build/lint pass. Unit suites: report v2/cost/locales (14), training
  catalogue (6), unit economics (2), Family Quiz (40), migrations (10).
- Catalogue validator: 25 plans, 155 sessions, 15 seven-session Premium plans;
  complete translated session content and preserved historical IDs.
- Emulator suites: report entitlement/refund/concurrency (7), report callables
  including old payloads (7), dog service (6), dog callables (7),
  Firestore rules (5). None use production data or bypass production App Check.
- Actual synthetic-profile Gemini generation passed for all five languages;
  five requests cost an estimated USD 0.002377 using the repo's cost helper.
- `flutter build ios --release --no-codesign` passed for the physical-device
  target. The built `Runner.app/Info.plist` confirms version `1.0.13`, build 1.
  This is local release compilation, not a device test or signed archive upload.
  Xcode Cloud will assign its own unique build number.

## Deployment/merge gate

1. Public 1.12 confirmed via App Store API; owner confirmed existing report and
   new purchase/credit checks before deployment.
2. Only `generateBreedReport` and `getUnlockedBreedReport` were deployed from
   `f5962b2`. Both are ACTIVE; other function hashes and Firestore rules unchanged.
3. On 2026-10-02 the owner confirmed both public 1.12 post-Functions scenarios:
   existing purchased report opens and a different breed consumes one credit.
4. Report-cache rules deployed after verifying that production matched main
   exactly and the diff changed only shared cache access. My Dogs rules are
   unchanged; the live ruleset matches the candidate. Deployed only
   `completeDogTrainingSession` from the reviewed combined revision `4bacb88`;
   API confirms ACTIVE and only this function hash changed. On 2026-10-02 the
   owner confirmed on public 1.12 that purchased reports still open, both free
   and Premium sessions complete, and replay does not award XP again. This
   clears the older-client merge gate. Legacy out-of-order progress is covered
   by automated tests; its device check remains part of TestFlight acceptance.
5. Advance the combined PR and TestFlight candidate. Test day four/day seven,
   free first success, expired Premium, Considering, Sandbox purchase/restore,
   webhook reconciliation, report retries and language changes on a device.
6. Submit one 1.13 app release only after those checks. Keep #41 deferred until
   its independent old-build compatibility gate is satisfied.

Do not reset XP, rewrite old reports, change wallets or bulk-generate translations
as part of this rollout. Shared caches save compute; they do not grant access.

Deployment evidence and exact rules/function hashes are recorded in
`paid-report-v2-rollout.md` and `training-seven-day-rollout.md`. On 2026-10-02,
rule compilation plus five emulator isolation tests and seven dog callable tests
passed again. Pre-merge analysis and all 138 Flutter tests, Functions build/lint
and report/catalogue/Family Quiz/migration suites passed again on 2026-10-02.
The candidate is cleared for main merge and TestFlight, not App Store submission.
No #41 deployment or new app submission has taken place.

## Dogi integration — 2026-10-02

#44 and #45 are already merged into main (`84f0fc7`). Dogi is prepared against
that combined candidate on `feat/dogi-match-companion`. Keep code version
1.0.13 and marketing version 1.13; select a new Xcode Cloud build containing the
Dogi merge, not build 104 (which predates Dogi). The same final v1.0.13 section
is the source for all five App Store What's New localizations.

The three Dogi audit findings are corrected in this branch: reachable quiz
answers with large text, offer exposure/click parameter consistency and stable
comparison selection. No Functions, Firestore rules, product identifiers,
credits or historical training IDs change. See `dogi-audit-and-release-plan-2026-10-02.md`.

Before App Store submission, test the exact new TestFlight build on a physical
device: quiz/back/resume, match explanation, comparison, Reduce Motion, language
changes, old/new purchased reports, credit count, resumed seven-day training,
replay XP, free first success and Premium purchase/restore/expiry. Earlier
public-1.12 confirmations establish old-client compatibility, not acceptance
of this new client. Keep #41 and minimum-version changes out of this rollout.
