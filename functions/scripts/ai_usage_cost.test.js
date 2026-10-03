const test = require("node:test");
const assert = require("node:assert/strict");
const {geminiTextUsageCost} = require("../lib/ai_usage_cost");

test("Gemini cost includes thinking tokens as billed output", () => {
  const usage = geminiTextUsageCost({
    promptTokenCount: 1_000_000,
    candidatesTokenCount: 100_000,
    thoughtsTokenCount: 200_000,
    totalTokenCount: 1_300_000,
  });
  assert.equal(usage.inputTokens, 1_000_000);
  assert.equal(usage.outputTokens, 100_000);
  assert.equal(usage.thinkingTokens, 200_000);
  assert.equal(usage.billedOutputTokens, 300_000);
  assert.equal(usage.estimatedCostUsd, 0.7);
});

test("missing usage metadata is distinguishable from a measured cache hit", () => {
  const usage = geminiTextUsageCost(undefined);
  assert.equal(usage.usageMetadataAvailable, false);
  assert.equal(usage.estimatedCostUsd, 0);
  assert.equal(usage.totalTokens, 0);
});
