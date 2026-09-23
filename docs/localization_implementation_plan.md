# Dogality — implementation plan for EN, ES, FR, DE and PL

## Product contract

- The app supports English, Spanish, French, German and Polish.
- The default is the device language when it is supported; otherwise English.
- A user's explicit choice is persisted locally and applied immediately.
- Store prices, products and receipts remain StoreKit/RevenueCat values. They are
  never translated, converted or hard-coded by the app.
- AI content is generated or translated only after a user opens an already
  entitled item in a new language. A language variant never consumes another
  report credit.

## Delivery order

1. **Foundation**
   - Configure `gen_l10n`, create five ARB catalogs and validate key parity.
   - Add `LocaleCubit` backed by Hydrated Storage, system fallback and Remote
     Config allow-list (`enabled_app_locales`).
   - Wire `MaterialApp` delegates, supported locales and a Settings language
     picker.
   - Localize iOS permission prompts and Android app labels.

2. **Core conversion journey**
   - Localize onboarding, individual quiz questions/options, quiz progress and
     recommendation state.
   - Localize results, ownership-plan preview, sign-in/account prompts,
     one-time-credit paywall and purchase/recovery states.
   - Localize PDF export UI and PDF metadata (footer, share text and filename).

3. **Feature surfaces**
   - Localize Explore, filters, sorting, comparison, Breed Details and report
     CTAs.
   - Localize Family Quiz, My Dogs, training, quiz history, profile, settings,
     authentication, empty/error/offline states and deletion flows.
   - Remove user-visible English literals from Dart widgets; display strings
     must come from the generated `AppLocalizations` API.

4. **Localized static content**
   - Move breed titles, descriptions, tags and searchable aliases to locale
     maps keyed by immutable `breed.id`.
   - Add `assets/i18n/breeds/{es,fr,de,pl}.json` maps and validate that all 86
     breed IDs and every required content field are present. English remains
     the immutable base catalog.
   - Keep numeric breed specifications unchanged; translate only presentation
     fields and aliases.
   - Move training plan/session/step copy to locale maps keyed by plan, session
     and step IDs. Preserve parity: 25 plans, 95 sessions and 498 steps.
   - Search indexes current-language names, aliases and tags, while all report
     and entitlement lookups continue to use `breedId`.

5. **AI content and entitlement model**
   - Every breed report, comparison and Family Decision Addendum callable
     accepts optional `locale`; missing locale means `en`, unsupported locale
     returns `invalid-argument` with `unsupported_locale`.
   - Store content as `markdownByLocale` and `availableLocales`; retain legacy
     `markdown` as the English reader contract.
   - Report entitlement remains only
     `users/{uid}/unlocked_reports/{breedId}`. Global caches improve reuse but
     never authorize access.
   - Use locale-aware cache IDs (`<id>` for English, `<id>__<locale>` for other
     languages) and per-locale reservation records with a five-minute TTL to
     deduplicate concurrent translations.
   - Family addenda remain scoped to `sessionId + breedId` and propagate only
     to that session's participants.
   - Cap output: ownership report 3000 tokens, comparison 2200, Family
     Addendum 1800. Log aggregate token/cost estimates only—never answers,
     report Markdown or identifiers that expose private preferences.

6. **Document export and native UX**
   - Render translated Markdown with bundled Unicode-capable fonts.
   - Verify Polish diacritics, German umlauts, French accents and Spanish
     punctuation in both a generated PDF and iOS share sheet.
   - Keep the app name `Dogality` unchanged; localize the descriptive text
     around it.

7. **Analytics and operations**
   - Set the non-sensitive `app_language` user property at startup and after a
     language change.
   - Record `language_changed`, localized-content cache source/miss and
     translation started/completed/failed with content type and locale only.
   - Add a Remote Config kill switch per locale. If disabled, retain English as
     a safe fallback and do not request localized AI content.

## Data migration and rollout

1. Deploy Functions and Firestore rules first; existing English documents are
   treated as `en` without a mass AI translation.
2. Do not run a mass migration or a batch translation. Legacy `markdown` is
   interpreted as English, and `markdownByLocale.en` is written lazily only
   when a localized variant needs to be stored. Existing entitlements and
   credit balances remain unchanged.
3. Deploy the Flutter client only after the backend accepts every locale.
4. Enable `es`, `fr`, `de` and `pl` remotely in stages. Monitor function
   errors, translation volume, token cost and purchase completion by locale.
5. Roll back a locale through Remote Config; the app must continue in English
   without losing the user's report or credits.

## Verification matrix

- Flutter: ARB key parity, system locale fallback, persisted override, UI
  snapshots for each locale, number/date formatting and no overflow at largest
  accessibility text size.
- Static data: exact ID/count parity for breeds and all training entities,
  alias-search tests and missing-key failures.
- Functions: locale validation, English legacy compatibility, per-user access
  isolation, cache reuse, first translation, concurrent locale requests,
  reservation timeout/retry and no-credit translation behavior.
- Purchase: purchase one report in English, reopen it in all four additional
  languages, then confirm unchanged wallet credits. Repeat for comparison and
  Family Addendum.
- iOS: physical-device smoke test for EN/ES/FR/DE/PL, purchase/restore,
  permission dialogs, PDF glyphs, offline startup and App Store review flow.

## Manual TestFlight checklist

Run every item on a physical iPhone before enabling a locale in production:

1. Select `System Default`, then each of EN, ES, FR, DE and PL; restart the
   app after every selection and confirm the choice persists.
2. Complete onboarding, a solo quiz, Explore filtering/search, Family Quiz,
   My Dogs and a training session. Confirm no mixed-language UI appears.
3. Purchase or restore one ownership report in English. Reopen it in ES, FR,
   DE and PL and confirm each first translation keeps the wallet unchanged;
   reopen each language a second time and confirm no new generation occurs.
4. Repeat the prior check for a breed comparison and a Family Decision
   Addendum. In a second account confirm that another user's entitlement is
   never readable.
5. Export and share a PDF in Polish, German, French and Spanish. Verify the
   localized filename/footer, diacritics and emoji in the generated document.
6. Relaunch offline in the last selected locale, then reconnect and verify
   cached catalog content and report access recover normally.
7. Monitor `language_changed`, `localized_content_loaded`,
   `report_translation_*` and the Functions token/cost logs during the test.

## Firebase / Cloud Monitoring setup

Create these dashboards from structured Cloud Functions logs before gradually
enabling a new locale:

- **Localized AI usage:** group `AI content generated` by `operation`,
  `locale` and `sourceLocale`; chart `estimatedCostUsd`, `inputTokens` and
  `outputTokens`.
- **Cache efficiency:** group `AI content cache hit` by `operation` and
  `locale`; calculate cache hits divided by all generated-plus-cache events.
- **Translation reliability:** chart Flutter
  `report_translation_started`, `report_translation_completed` and
  `report_translation_failed` by `content_type` and `locale`.
- **Purchase safety:** compare `purchase_completed`, `credit_granted` and
  `userCreditConsumed` from Functions logs by locale; a translation must never
  increase the last metric.

Create alerts for a five-minute window when either condition is met:

- at least five `report_translation_failed` events and a failure rate above
  5%;
- a non-zero `userCreditConsumed` value for `operation=translation`;
- estimated localized AI cost rises above the agreed daily launch budget;
- `localized_content_missing` appears for a shipped locale.

The release-owner-approved rollout enables `en,es,fr,de,pl` together through
`enabled_app_locales`. If monitoring finds a problem, remove only the affected
locale from that list. The client falls back to English without changing the
saved language preference, entitlements or credits; re-enabling the locale
restores the user's choice. The five-language device and purchase smoke test
remains a release-acceptance task, not a prerequisite to publishing this
Remote Config allow-list.

## Release criteria

- `flutter analyze`, Flutter tests, Functions build/lint/tests and Firestore
  rules tests pass.
- Every supported locale has a complete, reviewed static catalog; no mixed
  English screen remains in the release checklist.
- All AI endpoints have been deployed before the localized client build.
- The release owner has completed TestFlight purchases/restores and a five-
  language device smoke test. Until then, do not market non-English support as
  complete.
