# Profile history loading repair — 2026-10-27

## Report and reproduced failures

The owner reported that the latest build displays an error in Profile → Quiz
history and an indefinite spinner in Profile → Breeds. The latest Xcode Cloud
run was verified through App Store Connect as successful build 109, source
`2d396f087447f9188fc686c88121c26af45d5307`. The installed build number and the
owner's database have not been inspected directly.

Two failures were reproduced against the pre-fix implementation using database
shapes present in repository history:

- Original v1, containing only `quiz_history` (`1da10f6`): the migration attempts
  to alter the absent `quiz_sessions` table. Opening the shared database fails,
  blocking both history readers.
- Original v2 (`2c6a9d0`), with nullable `quiz_matches.image_url`: a saved NULL
  image causes the current generated row mapper to throw. This schema also lacks
  the later answer and explanation columns despite having schema number 2.

`0189d66` subsequently reused schema number 1 with all three tables. Consequently,
the schema version alone cannot identify which legacy tables and columns exist.
The previous favorites Cubit had no stream-error handler, so a database error
could leave its initial loading state indefinitely. These are confirmed defects
consistent with the report; the owner's exact on-device exception is unverified.

## Change and data safety

- Schema version 4 upgrades legacy databases in a transaction, inspecting actual
  tables and adding only missing history tables and additive columns.
- Existing rows, IDs, dates, answers, scoring versions, explanations and stored
  percentages remain intact. Legacy NULL image strings become empty strings;
  history resolves the actual breed and image from the local localized catalogue.
- There is no database reset, row deletion, score recalculation or backend change.
- Both tabs show a localized error and Retry. Retry only replaces the read
  subscription; it does not repeat quiz completion, a save or a purchase.
- Concurrent retries are coalesced and closing a Cubit during cancellation cannot
  open another subscription.
- Updated the in-app 1.0.14 changelog in PL, EN, DE, ES and FR.

## Automated verification

- `flutter analyze --no-pub`: no issues.
- `flutter test --no-pub --reporter expanded`: **256 tests passed**.
- Migration regression cases cover original v1, both v2 shapes, current v3,
  a partially upgraded file, concurrent first readers and reopening a persisted
  database through `NativeDatabase.createInBackground`.
- Preservation assertions cover saved rows and IDs, fractional stored scores,
  dates, answers, explanations, scoring versions and subsequent writes.
- UI tests exercise stream errors, Retry, cancellation, closing while retrying,
  all five languages, 200% text and a 320 × 240 window.

## Native and release acceptance

The isolated iOS simulator probe uses synthetic local database files and real
history repositories and catalogue assets. It never opens the owner's database
or production Firebase data. Probe source and local test output are kept under
the ignored `build/profile-history-qa/` directory.

Native simulator verification: **PASS**, iPhone Duo simulator
`BE488CE1-D666-4E39-90C8-27278450BF3E`, iOS 27.1, debug build. Both repository
streams completed concurrently with the expected record counts for original v1
and v2 fixture databases. All four checks passed: v1 upgrade, v1 reopen, v2 upgrade
and v2 reopen. The probe used the real Polish breed catalogue, the current
`AppDatabase` migration and `NativeDatabase.createInBackground` on iOS.
The local probe screenshot is `build/profile-history-qa/native-probe.png`.

Final source review found no remaining blocking issue in the migration and retry
changes. This evidence is from synthetic simulator data, rather than the owner's
installed database or a signed TestFlight update.

Xcode Cloud remains responsible for the distribution build after merge. Updating
the existing TestFlight installation and opening both history tabs on the owner's
iPhone is still a separate acceptance check. Do not uninstall the app or clear its
data to test this fix: quiz history and saved breeds are stored locally.
