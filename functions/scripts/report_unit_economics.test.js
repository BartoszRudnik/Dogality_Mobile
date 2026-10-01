const assert = require("node:assert/strict");
const test = require("node:test");

const {summarizeUnitEconomics} = require("./report_unit_economics");

test("allocates translation cost and proceeds without double-counting purchases", () => {
  const result = summarizeUnitEconomics({
    logs: [
      {jsonPayload: {
        metricEvent: "ai_usage", reportType: "breed",
        operation: "breed_report", estimatedCostUsd: 0.08,
      }},
      {jsonPayload: {
        metricEvent: "ai_usage", reportType: "breed",
        operation: "translation", estimatedCostUsd: 0.02,
      }},
      {jsonPayload: {
        metricEvent: "report_unlock", reportType: "breed", charged: true,
      }},
      {jsonPayload: {
        metricEvent: "report_unlock", reportType: "comparison", charged: true,
      }},
      {jsonPayload: {
        metricEvent: "ai_usage", reportType: "comparison",
        operation: "comparison", estimatedCostUsd: 0.05,
      }},
      {jsonPayload: {
        metricEvent: "ai_usage", reportType: "family_addendum",
        operation: "family_addendum", estimatedCostUsd: 0.04,
      }},
      {jsonPayload: {
        metricEvent: "report_unlock", reportType: "family_addendum",
        charged: true,
      }},
    ],
    events: [
      {event_name: "report_viewed", event_params: [
        {key: "report_type", value: {string_value: "breed"}},
      ]},
      {name: "report_viewed", parameters: {report_type: "breed"}},
      {name: "comparison_report_viewed", parameters: {}},
      {name: "family_plan_unlocked", parameters: {}},
      {name: "purchase_completed", parameters: {
        report_type: "breed", transaction_id: "same-purchase",
      }},
      {name: "purchase_completed", parameters: {
        report_type: "breed", transaction_id: "same-purchase",
      }},
      {name: "premium_purchase_completed", parameters: {
        report_type: "premium", transaction_id: "subscription-purchase",
      }},
    ],
    proceeds: [
      {product_id: "com.rudnik.dogality.decision",
        transaction_id: "pack-1", net_proceeds_usd: 3.50},
      {product_id: "com.rudnik.dogality.decision",
        transaction_id: "pack-1", net_proceeds_usd: 3.50},
      {product_id: "com.rudnik.dogality.subscription.premium.monthly",
        transaction_id: "sub-1", net_proceeds_usd: 4.00},
    ],
  });

  assert.equal(result.purchasedCredits, 5);
  assert.equal(result.rows.breed.generated, 1);
  assert.equal(result.rows.breed.opened, 2);
  assert.equal(result.rows.breed.aiCostUsd, 0.1);
  assert.equal(result.rows.breed.aiCostPerOpenedUsd, 0.05);
  assert.equal(result.rows.breed.storePurchases, 1);
  assert.equal(result.rows.breed.netProceedsUsd, 0.7);
  assert.equal(result.rows.breed.estimatedAiContributionUsd, 0.6);
  assert.equal(result.rows.comparison.netProceedsUsd, 0.7);
  assert.equal(result.rows.family_addendum.netProceedsUsd, 0.7);
  assert.equal(result.rows.family_addendum.generated, 1);
  assert.equal(result.rows.family_addendum.aiCostPerGeneratedUsd, 0.04);
  assert.equal(result.rows.family_addendum.aiCostPerOpenedUsd, 0.04);
  assert.equal(result.rows.premium.storePurchases, 1);
  assert.equal(result.rows.premium.netProceedsUsd, 4);
});

test("does not claim a margin without net proceeds", () => {
  const result = summarizeUnitEconomics({logs: [], events: []});
  assert.equal(result.rows.breed.aiCostPerGeneratedUsd, null);
  assert.equal(result.rows.breed.netProceedsUsd, null);
  assert.equal(result.rows.premium.estimatedAiContributionUsd, null);
});
