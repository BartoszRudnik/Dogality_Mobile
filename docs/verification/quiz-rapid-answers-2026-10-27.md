# Quiz rapid-answer repair — 2026-10-27

## Reproduction

Both failures were reproduced in real `QuizScreen` widget tests on main
`f00877e126472840304836a87c1bd757293c6c79` before the fix:

- Tap an answer, then tap the emerging next card 150 ms into the 200 ms swipe.
  The quiz advances twice but the swiper completes only one card transition.
- Tap an answer, then Previous question 100 ms into the swipe. The quiz goes back
  while the in-flight swipe still advances the visual card.

In either case, the existing stale-card guard subsequently rejects answers to
the visible card because its index differs from `QuizCubit.state.currentIndex`.
This reproduces the reported apparent freeze without a crash.

## Repair

Set a transition flag synchronously when accepting an answer, before awaiting
any work. It rejects already queued callbacks, while an `IgnorePointer` prevents
taps on the exposed background card. Previous question is unavailable during
the existing swipe animation. Input resumes after the swiper completion callback
and a rendered frame with the new front card. No additional timer or delay is
introduced. The selected answer is still saved immediately in the existing
HydratedCubit.

The in-app 1.0.14 changelog was updated in all five languages.

## Verification

- Five new real-widget regression cases: emerging-card taps, Previous question
  during a swipe, queued duplicates, resizing mid-transition, and rapid bursts
  through all thirteen questions with exactly one results calculation and all
  expected answers preserved.
- Existing five-language, large-text, restored-session, previous-question and
  adaptive-resize quiz tests pass.
- `flutter analyze --no-pub`: no issues.
- Full Flutter suite: **261 tests passed**.
- Native iOS debug callback probe: **PASS**, iPhone Duo simulator
  `BE488CE1-D666-4E39-90C8-27278450BF3E`, iOS 27.1. Four successive native card
  transitions accepted exactly one answer each despite queued duplicate calls
  and calls to emerging cards 150 ms into each transition. The next question
  remained responsive after every transition.
- Final source review: no remaining blocking findings.

The simulator probe uses the production quiz screen with local test storage and
analytics. It invokes actual widget answer callbacks during native animation;
the widget tests separately exercise pointer hit testing. Local evidence is
under ignored `build/quiz-qa/`.

Xcode Cloud provides the distribution build after merge. Fast answering on the
owner's physical iPhone in that new TestFlight build remains a separate check.
