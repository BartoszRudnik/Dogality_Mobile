# 1.13 device-feedback fixes — 2026-10-03

Branch: `fix/release-113-loading-report-depth`, based on main `bea408b`.
Code version remains `1.0.13+1`, App Store version `1.13`.

The owner reported that the remaining physical-device checks passed on build
105, but identified missing training-save feedback, ownership reports that were
too brief, a skipped matching loader, and dog deletion that never completed
after the advertised five-second Undo window. Build 105 is not a validation of
the fixes below.

## Changes

- Training completion immediately shows a spinner and localized saving text.
  Duplicate completion is blocked; analytics cannot delay confirmation or the
  first step. Errors permit retry, and late responses after leaving are safe.
- Matching paints Dogi during the results-route entrance, including the actual
  visible frame after Cupertino's offstage measurement. Cached calculations
  cannot skip the handoff. Following additional device feedback, the results
  flow now keeps feedback visible for at least two seconds while calculation
  runs concurrently; slower work remains visible until completion. Reduce
  Motion starts work after first visible paint. Leaving cancels the timer and
  deferred start. The UI still uses the existing matching engine, not an AI quiz
  claim.
- Profile deletion has its own five-second clock, independent of persistent
  action SnackBars. Undo cancels it. The dog menu shows deletion progress and
  the details route closes only after successful deletion, not an optimistic
  local Firestore snapshot. Failure retains the profile and gives feedback.
- New ownership reports use content version three, twenty-one detailed actions
  across ten sections, including daily routines, decision checks, practical
  reward-based training and a first-year checklist. Catalogue-backed fit and
  trade-off statements remain deterministic; no fabricated medical risks or
  price estimates are added. JSON schema, action lengths, count, duplication and
  overall completeness are validated before completing the credit reservation.
- Existing v1/v2 ownership and markdown remain unchanged. A user with an owned
  report does not pay again, receive a replacement, or lose access. This change
  enriches newly generated reports; it does not upgrade purchased reports in
  place. Any optional upgrade of owned content would be separate work.
- Versioned cache IDs preserve v2 and isolate new v3 content. User/breed ownership
  remains the access boundary; a shared compute cache never grants access.
  Translations are still requested on demand and cached, never generated for
  all languages at purchase. The model is unchanged. Generation is capped at
  4800 output tokens and a 45-second API request; v3 translation at 5200 tokens.
  Older-report translation limits remain unchanged.
- The eight 1.13 release-note points are updated consistently in all five
  changelogs. No version bump, product-ID change or #41 rules change is included.

## Verified locally

- `flutter analyze`: no issues. All 211 Flutter tests pass, including pending
  save, retry, duplicate calls, late responses, Undo, optimistic deletion,
  route entrance, Reduce Motion, five locales at 320 px with enlarged text,
  legacy report reads and v3 markdown compatibility.
- Functions lint/build pass. Report/usage/localization unit tests: twenty pass;
  callable compatibility tests: eight pass; atomic credit/entitlement/refund
  emulator tests: seven pass. Emulator data is disposable, not production data.
- `flutter build ios --release --no-codesign` passed for the physical-device
  target. This is compilation, not a signed TestFlight upload or device test.
- Actual generation using the final structured schema passed for EN/ES/FR/DE/PL
  with a synthetic profile and no personal data: ten sections each, roughly
  1200–1670 words, about eight to eleven seconds per request in this sample.
  Five calls total approximately USD 0.01497 using the repository's configured
  token-price estimator; this is a sample, not a billing guarantee or load test.
  Intermediate malformed responses were rejected during QA and prompted the
  API-enforced JSON schema. No production credits or owned reports were changed.

## Deployment and acceptance gate

1. Obtain approval for the production backend update and main merge. First
   deploy only `getUnlockedBreedReport`, then verify it is ACTIVE; next deploy
   only `generateBreedReport`. Updating the reader first avoids an old reader
   misclassifying a new v3 entitlement during a staggered deployment. Do not
   deploy all Functions or change Firestore rules; #41 remains excluded.
2. Verify existing v1/v2 reports and locale changes without another credit;
   unlock a new breed report with exactly one credit. Check error/refund/retry.
   No migration, wallet rewrite or bulk translation is required.
3. Merge the fixes through a PR and let Xcode Cloud create a build newer than
   105. Keep version 1.13 and select the new candidate only after validation;
   do not submit build 105 assuming it contains these fixes. Synchronize draft
   What's New with the five final changelog sections; do not edit live 1.12.
4. On that new build, retest training-save feedback, the last quiz answer,
   deletion from dog details with/without Undo and error/retry, and the newly
   generated report. The owner's other successful smoke checks remain recorded;
   repeat the changed report/credit boundary after deployment. Submit to review
   only after these checks, as a separate approved release step.

## Authorized deployment — 2026-10-03

The owner approved deployment of the two report Functions and merging PR #52.
`getUnlockedBreedReport` was deployed and verified first, followed by
`generateBreedReport`; both CLI deployments completed successfully. The final
production inventory in `dogality-2c71d` confirms both Functions are ACTIVE with
source hash `d4a0f01d1aefe5647f1a93534efe3790994df765`. Only those two Functions
changed; the other twenty-one Functions are unchanged. The deployed report
implementation is included in commit `7382d40` (functional change `cdd60a9`).

Draft App Store version 1.13 What's New was synchronized and read back against
the five changelogs across all ten configured locale records. Public 1.12 was
not edited. Build 105 remains the previous candidate and does not contain these
fixes; the new main merge must produce a newer build for the device acceptance
checks above. Do not wait for CI completion to hand off the merge.

No Firestore rules, #41 rollout or App Store Review submission was authorized
or performed. Device checks of the new build and the changed report/credit
boundary remain required before a separate release submission.

## Follow-up device feedback — minimum matching visibility

The owner subsequently confirmed the other reported fixes work and requested
a two-second minimum for the quiz-results loader, which still appeared as a
brief flash on a fast calculation. The follow-up runs the visibility clock
alongside matching, retains the loader for longer calculations, applies the
same minimum on retry, and cancels the clock when the results flow is closed.
Reduce Motion still disables motion but keeps the readable presentation time.
No Functions, scoring, credit or ownership changes are part of this follow-up.
`flutter analyze` is clean and all 216 Flutter tests pass, including fast
success, slow calculation, retry, Reduce Motion, and closing during the hold.
The adjusted duration needs a final visual check on the next client build;
the previous confirmations do not validate this newly changed presentation.
