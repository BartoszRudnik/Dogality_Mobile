const fs = require("node:fs");
const path = require("node:path");
const test = require("node:test");
const assert = require("node:assert/strict");

const {
  approvedTrainingSession,
  hasConfirmedDogPremium,
  TRAINING_CATALOG_VERSION,
} = require("../lib/training_catalog");

const appCatalog = JSON.parse(fs.readFileSync(
  path.resolve(__dirname, "../../assets/json/training_plans.json"),
  "utf8",
));
const backendCatalog = JSON.parse(fs.readFileSync(
  path.resolve(__dirname, "../src/data/training_catalog.json"),
  "utf8",
));

test("backend approves exactly the sessions in the shipped app catalog", () => {
  assert.equal(TRAINING_CATALOG_VERSION, appCatalog.version);
  assert.deepEqual(
    backendCatalog.plans.map((plan) => ({
      id: plan.id,
      category: plan.category,
      isFree: plan.isFree,
      sessions: plan.sessions,
    })),
    appCatalog.plans.map((plan) => ({
      id: plan.id,
      category: plan.category,
      isFree: plan.isFree,
      sessions: plan.sessions.map((session) => session.id),
    })),
  );
});

test("forged IDs and mismatched plans or categories cannot earn progress", () => {
  assert.equal(approvedTrainingSession("not_a_real_session", "recall", "recall_basic"), null);
  assert.equal(approvedTrainingSession("recall_001", "leash", "recall_basic"), null);
  assert.equal(approvedTrainingSession("recall_001", "recall"), null);
  assert.equal(approvedTrainingSession("recall_001", "recall", "focus_basic"), null);
  assert.deepEqual(approvedTrainingSession("recall_001", "recall", "recall_basic"), {
    planId: "recall_basic",
    category: "recall",
    isFree: true,
    sessionId: "recall_001",
  });
  assert.equal(approvedTrainingSession("greetings_001", "behavior", "calm_greetings")?.isFree, false);
});

test("only a webhook-confirmed and unexpired Premium status grants access", () => {
  const at = 2_000;
  const expiry = (time) => ({toMillis: () => time});
  assert.equal(hasConfirmedDogPremium(undefined, at), false);
  assert.equal(hasConfirmedDogPremium({isActive: false, expiresAt: expiry(3_000)}, at), false);
  assert.equal(hasConfirmedDogPremium({isActive: true, expiresAt: null}, at), false);
  assert.equal(hasConfirmedDogPremium({isActive: true, expiresAt: expiry(2_000)}, at), false);
  assert.equal(hasConfirmedDogPremium({isActive: true, expiresAt: expiry(3_000)}, at), true);
});
