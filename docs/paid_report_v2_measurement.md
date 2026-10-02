# Paid breed report v2: measurement

The free sample is recorded as `report_sample_viewed` only after at least
half of its card (or 120 logical pixels) is visible. It carries `breed_id`,
`match_percentage` and `sample_version=2`. The report button records
`report_sample_cta_tapped`. Existing purchase events carry
`source=quiz_results_preview`; compare distinct users with those events to
sample viewers, then check `credit_granted` and
`report_generation_completed`. A CTA tap is not itself a purchase.

Cloud Functions log `AI content generated` with operation, locale, source
locale, token counts (including billed thinking tokens), estimated USD cost,
cache hit and credit-consumed flags.
Breed report generations include `contentVersion=2`; on-demand translations
include `contentType=breed report` and the version. Cache hits log zero token
usage separately. The dollar figure is an estimate using the rates in
`functions/src/ai_usage_cost.ts`, checked against the
[official Gemini pricing](https://ai.google.dev/gemini-api/docs/pricing) on
2026-09-29. Review those rates when model pricing changes, and
do not interpret missing usage metadata as a measured zero-cost request.

No report text, raw quiz answers, names or session codes are analytics/log
dimensions. Shared cache hits reduce AI cost but never replace the
`users/{uid}/unlocked_reports/{breedId}` entitlement or its credit check.
