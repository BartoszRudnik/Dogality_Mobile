# Matchmaking v2 rollout (PR #39)

The public App Store version 1.11 is the production baseline. This rollout does
not change Firestore rules, report entitlements, purchases, or existing scores.

## Compatibility

- New Family Quiz results add `scoringVersion: 2`. Existing result fields and
  callable request/response shapes are unchanged. The 1.11 result parser ignores
  unknown fields and continues to read matches, scores, reasons, and warnings.
- Completed Family Quiz sessions are not rescored. Missing scoring versions
  default to v1 in the new client.
- The local quiz history database migrates from schema v1/v2 to v3 by adding a
  scoring version column with a default of 1. Stored scores and answers remain
  unchanged. Only newly completed solo quizzes are saved with scoring v2.
- Ties retain their percentages and use stable breed IDs for ordering rather
  than localized breed names. Percentages describe relative lifestyle fit, not
  a probability or a guarantee of suitability.

## Deployment order

1. Merge the latest main into the PR branch and run Flutter analysis, the full
   Flutter suite, Functions build/lint, Family Quiz tests, migration tests, and
   Firestore rules tests.
2. Deploy only the two functions that build new family results:

   ```sh
   firebase deploy --project dogality-2c71d --only functions:completeFamilyQuizParticipant,functions:generateFamilyQuizWithCompletedAnswers
   ```

   Do not deploy Firestore rules or unrelated functions as part of this stage.
3. Verify both functions are active and check deployment logs. Merge PR #39 only
   after the backend deployment succeeds, before distributing the new client.
4. On the public 1.11 client and the new TestFlight build, check old solo/family
   history, completing a new family quiz, host-generated results with completed
   answers, and tied matches. On the new build, also verify solo quiz scoring v2
   and language-independent tie order. Confirm that previously unlocked reports
   remain accessible without another credit.
5. Release the client only after the device checks pass. Keep PR #45, #44, and
   #41 separate; do not tighten My Dogs rules while older clients still use
   direct writes.

## Rollback

Redeploy these same two functions from the previously released main revision if
new-result generation regresses. Do not delete, rewrite, or recalculate stored
results. New clients accept unversioned v1 results and older clients accept the
additive v2 field. The local schema migration is additive; do not downgrade an
installed client's database in place.
