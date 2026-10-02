# Dogi: implementation and acceptance

Branch: `feat/dogi-match-companion`, based on the merged 1.13 candidate.
The feature retains version 1.0.13 for the combined App Store 1.13 candidate.
No production deployment or purchase-contract change is part of this feature.

## Scope and artwork

Implements the product brief's eleven MVP placements. Ask Dogi, seasonal content,
new personalized recommendations, notification campaigns and marketing videos
are explicitly later phases, not new paid promises in this release.

The owner supplied seven transparent PNGs and explicitly approved short Flutter
pose animations instead of a Rive rig. The artwork is preserved byte-for-byte.
Nine semantic moods exist behind a reusable renderer/controller API; thinking
uses the curious pose and match-found uses the celebration pose. See
`assets/mascot/README.md`. No generated replacement artwork or new dependency.

## MVP placements

| Requirement | Implementation | Invariant |
| --- | --- | --- |
| Welcome | Onboarding content; compact Home brand companion | Local assets, no forced introduction or extra step |
| Selected profiling questions | Quiz questions 1, 5 and 10 | Existing answer values and question IDs unchanged |
| Match generation | ScanningRadarPage in actual ResultsLoading | No minimum wait; local preference chips from real answers |
| Match result | One small Dogi message below TOP 1 photo | No negative judgement of a breed; photo remains primary |
| Match explanation | Free, scrollable evidence sheet | Reasons/warnings from existing engine, no AI request or charge |
| Favorites empty | SavedBreedsList | Existing Explore CTA remains available |
| Comparison selection | Stable instructions for zero, one and two selected breeds | Neutral guidance; no invented winner or moving breed cards |
| General empty | My Dogs and report history | No account/premium access changes |
| Recoverable error | Explore retry and results retry | Clear text/action; no jokes around payment/account errors |
| Premium discovery | Existing post-free-plan offer | Not shown to Premium users; never interrupts free training |
| Profile completeness | Quiz answered/total label | Actual answered questions, explicitly not match certainty |

## Motion and accessibility

Silent 900 ms tilt/breathe/hop transforms. Searching/thinking breathe while work
is active; no animation-completion callback controls a product action. Sleeping
is static. Below 75% the reaction is curious, never sad or disapproving. No
sound; a strong result may use one existing light haptic.

Reduce Motion and accessible navigation disable mascot transforms. Artwork is
excluded from semantics; meaningful text, progress and CTA remain accessible.
Hidden tabs use TickerMode and non-current routes stop mascot motion. Bounded
image decode sizes avoid loading all seven full-size assets simultaneously.

Quiz completion no longer sleeps for two seconds. Analytics cannot block answer
progress. Legacy persisted analyzing/completed checkpoints resume safely with
their answers, rather than getting stuck in a decorative loading screen.
The full question and its options scroll together. The previous-question action
also works immediately after restoring a quiz, without relying on swipe history.
Production placements derive mood from their feature state. `DogiCubit` is an
optional reusable controller API, not a central controller of the live journey.

## Measurement and privacy

- `mascot_impression`: screen, semantic state, context, locale. Recorded once per
  mounted context/state only when at least half the mascot is in the viewport.
  Hidden tabs and off-screen Premium cards do not count.
- `mascot_interaction`: tap + screen; no answers, UID, session code or PII.
- `match_generation_started/completed`: real calculation lifecycle, solo source.
- `match_explanation_opened`: free explanation action, distinct from report CTA.
- `profile_completion_changed`: answer count and question total, never values.
- `premium_mascot_prompt_seen/clicked`: existing completed-free-plan placement,
  with common source `free_plan_completed`, screen and plan ID. Exposure requires
  at least half the actual offer CTA to be visible; the artwork alone does not
  count. Analytics do not delay navigation to the offer.

Keep existing quiz, save, comparison, report and purchase funnels. Compare
completion, results engagement and the post-free-plan Premium funnel against
the prior release. No uplift is claimed from implementation/testing alone.
Do not emit `ask_dogi_opened` before that future product exists. An A/B experiment
and marketing expansion should be separate measured rollout decisions.

## Verification

- Asset transparency and seven source poses; semantic moods and thresholds.
- Five-language layouts, 320/430 px, enlarged text, light/dark and Reduce Motion.
- Whole welcome/matching/My Dogs views on 320 px with 1.6x text.
- Quiz completion despite pending/failing analytics; old loading checkpoint.
- Hidden-tab and below-fold impression suppression; first visibility and dedup.
- Localized free evidence sheet, real warning/reason text and reachable close.
- Real matching lifecycle, retry, concurrent-call suppression and safe disposal.
- All thirteen answers selected at 320×568/1.6× text in all five languages;
  returning to a previous question and restoring a quiz checkpoint.
- Comparison cards and scroll position stay stable through zero/one/two picks.
- Full Flutter tests, analysis and iOS simulator compilation.

Verified on 2026-10-02:

- All 193 Flutter tests pass after the audit fixes; `flutter analyze` reports no
  issues. This includes full-quiz reachability and comparison-position tests.
- iOS simulator debug build passes (iPhone 18 Pro, iOS 27.0).
- Installed/launched the app and visually reviewed the Home screen: Dogi is a
  compact brand companion, the real dog photo and primary CTA remain prominent.
- `git diff --check` passes. Source PNGs are unchanged; no backend, rules,
  purchase contracts or release version were modified.

Native visual review above covers Home only. The other placements are covered
by source review and widget/unit tests, not claimed as physical-device QA.

Before publication, manually review animation pacing on a physical iPhone and
Android device, dark mode and screen-reader announcements. This feature does
not submit an App Store release or prove new production conversion metrics.
