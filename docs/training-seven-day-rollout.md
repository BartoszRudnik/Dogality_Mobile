# Seven-day Premium training rollout (PR #44)

## Dependencies

Release order is #39 / 1.12, then #45, then #44, and finally #41.
This branch is prepared independently against release 1.12. Once #45 is
merged, integrate that revision and rerun Flutter/Functions tests before
deploying or merging #44. Do not deploy this branch's whole Functions bundle:
it does not yet contain the report-v2 changes from #45.

## Compatibility contract

- Every existing plan and session ID is preserved. Previously completed
  days and XP are never reset or bulk rewritten. The 15 Premium plans gain
  days four through seven; free plans retain their actual documented length.
- The backend and app catalogues agree (version 3; 25 plans, 155 sessions).
  `npm run test:dog-catalog` validates seven-day Premium length, contiguous
  days, unique IDs, preserved IDs and translations in all five languages.
- Already completed sessions return zero new XP before prerequisite checks.
  A legacy out-of-order record resumes at the first missing day, preserving
  later completions. Unknown/duplicate historical IDs do not inflate progress.
- Premium still requires webhook-confirmed status. A catalogue cache or
  client boolean is not authorization. The new backend rejects skipped days;
  released 1.11/1.12 clients already open the first unfinished session.
- Current My Dogs Firestore rules remain unchanged. The known direct-write
  bypass is not fixed by #44; stricter rules are exclusively the gated #41.

## Release checks

1. After #45, integrate main and repeat all tests. Deploy only the reviewed
   `completeDogTrainingSession` Function with the expanded approved catalogue.
2. On released 1.11/1.12 test accounts, complete a free session and a paid
   session, retry it, and resume an out-of-order history. Verify XP, streak and
   Premium checks. Observe permission/previous-day errors before proceeding.
3. In the new TestFlight client, resume a three-day Premium plan at day four,
   finish day seven and confirm prior IDs, XP and progress are preserved.
4. Test a new dog's free success without an automatic paywall interruption;
   then check the dog/goal-specific offer, Sandbox purchase and restore, and
   backend Premium confirmation. Check expired Premium and Considering.
5. Merge/release the app only after device checks. Leave strict rules paused
   until compatible clients are public and old-build usage is acceptable.

Rollback the affected function/app rollout without deleting new completed
session IDs or resetting XP. An old client ignores IDs absent from its own
catalogue; a later compatible client can show them again. Existing and newly
earned progress must remain intact.

Status: prepared and locally tested, **not deployed or merged**. Real-device
and Sandbox checks are still pending; emulator App Check is not production
attestation. No change to the 1.12 What's New text is appropriate for this PR.
