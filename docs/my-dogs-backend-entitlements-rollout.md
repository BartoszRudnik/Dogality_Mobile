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
