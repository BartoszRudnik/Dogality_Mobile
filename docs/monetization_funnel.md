# Monetization funnel and unit economics

## Event contract

All funnel events are sent through `AnalyticsService`. `source` is the entry
point, `locale` is the currently selected app language, and `report_type` is
`breed`, `comparison`, `family_addendum`, or `premium` when the event concerns an offer. Product
IDs are RevenueCat store product IDs, not package display names. Error events
carry a stable `error_code`, never an exception message. Breed and plan IDs are
stable catalog IDs. Quiz answers, dog names, and generated report text are not
event parameters.

| Report funnel event | Trigger | Additional dimensions |
| --- | --- | --- |
| `quiz_started` | First answer in a solo quiz | `source=solo_quiz` |
| `quiz_completed` | Match ranking computed | `breed_id` (TOP 1) |
| `results_viewed` | Results screen opens | `breed_id`, `match_percentage` |
| `report_preview_viewed` | Ownership plan preview opens | `breed_id`, `match_percentage` |
| `paywall_viewed` | One-time credit offer opens | `report_type` |
| `purchase_completed` | RevenueCat confirms a store transaction | `product_id`, `price`, `currency`, hashed `transaction_id` |
| `credit_granted` | App observes a higher backend wallet balance | `product_id`, hashed `transaction_id` when available |
| `report_viewed` / `comparison_report_viewed` | Unlocked content opens | catalog IDs, `report_type` |
| `family_plan_unlocked` | Family addendum becomes available | `breed_id`, `report_type=family_addendum` |

The store transaction and usable wallet credit are separate milestones.
`purchase_completed` does not imply `credit_granted`. The same transaction is
emitted at most once per app installation and event type; BigQuery reporting
should additionally count distinct `transaction_id` values. A legacy pending
purchase without a transaction ID can still emit `credit_granted`, so historical
events should be segmented by release. Revenue and refund truth comes from
Apple Sales and Reports or deduplicated RevenueCat webhooks, not client events.

| Training funnel event | Trigger | Additional dimensions |
| --- | --- | --- |
| `dog_added` | New owned dog is saved | hashed `event_id` |
| `first_free_session_completed` | First free session earns XP | `plan_id`, `session_id`, hashed `event_id` |
| `premium_paywall_viewed` | Premium offer opens | `report_type=premium` |
| `premium_purchase_completed` | RevenueCat confirms the subscription transaction | `product_id`, `price`, `currency`, hashed `transaction_id` |
| `premium_session_completed` | Backend awards XP for a paid session | `plan_id`, `session_id`, hashed `event_id` |

Idempotent training retries with zero XP do not count as new completions.
Loading or restoring an existing Premium entitlement does not emit a new
purchase. Renewals are included in Apple proceeds, not in the client purchase
event. The backend remains the authority for Premium training access.

## Cost report

Functions emit structured Cloud Logging fields `metricEvent=ai_usage` for
Gemini calls and `metricEvent=report_unlock` for successful entitlements.
`reportType` separates breed reports, comparisons, and family addenda;
translations are charged to their corresponding content type. Usage includes
input, visible output, and thinking tokens. Cache reads have no generation
cost. Logs do not contain prompts, quiz answers, report text, or user IDs.

Export the relevant Cloud Logging entries as JSON or NDJSON to `ai.json`.
Export GA4 BigQuery events for the same period as JSON or NDJSON to
`analytics.json`, retaining `event_name` and `event_params`. Run from
`functions/`:

```sh
node scripts/report_unit_economics.js --logs ai.json --events analytics.json
```

For an estimated contribution margin, normalize Apple net proceeds into JSON
or NDJSON rows with `product_id`, `net_proceeds_usd`, `units` (default 1), and a
unique `row_id` or `transaction_id` when available. Then add
`--proceeds apple-proceeds.json`. This input requires Sales and Reports access;
an App Manager API key alone does not supply it. Do not commit exports or keys.

The report shows AI cost per generated call and per report open. A repeat open
counts again in the latter denominator. For Family addenda, the unlock event
is the available open proxy. Starter and Decision Pack proceeds are
allocated across consumed credits using average net proceeds per purchased
credit, because a credit can unlock either report type. This is an estimate:
credits may be bought and spent in different periods. `estimatedAiContributionUsd`
subtracts AI cost from allocated net proceeds; it excludes Firebase costs,
support, refunds not present in the proceeds input, and other operating costs.
Without Apple proceeds, revenue and contribution fields remain `null`.

Before using the numbers to change prices, compare the report with RevenueCat
webhook counts, test delayed credit fulfillment and restore in Sandbox, and
check the same date range and currency conversion in all three exports.
