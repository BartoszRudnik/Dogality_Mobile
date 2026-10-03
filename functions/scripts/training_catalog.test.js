const fs = require("node:fs");
const path = require("node:path");
const test = require("node:test");
const assert = require("node:assert/strict");

const {
  approvedTrainingSession,
  hasConfirmedDogPremium,
  TRAINING_CATALOG_VERSION,
} = require("../lib/training_catalog");
const {validateTrainingCatalog} = require("./validate_training_catalog");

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

test("training plans and all five content languages pass the catalog validator", () => {
  assert.deepEqual(validateTrainingCatalog(), {
    plans: 25,
    premiumPlans: 15,
    sessions: 155,
  });
});

test("existing completed session IDs remain valid while new days require Premium", () => {
  assert.equal(approvedTrainingSession("greetings_003", "behavior", "calm_greetings")?.isFree, false);
  assert.equal(approvedTrainingSession("greetings_007", "behavior", "calm_greetings")?.isFree, false);
  assert.equal(approvedTrainingSession("barking_007", "barking", "barking_control")?.isFree, false);
  assert.equal(approvedTrainingSession("passing_007", "walking", "polite_passing")?.isFree, false);
  assert.equal(approvedTrainingSession("separation_007", "anxiety", "separation_anxiety_intro")?.isFree, false);
  assert.equal(approvedTrainingSession("care_007", "obedience", "cooperative_care_basics")?.isFree, false);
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
    prerequisiteIds: [],
  });
  assert.equal(approvedTrainingSession("greetings_001", "behavior", "calm_greetings")?.isFree, false);
});

test("new Premium days require the earlier session IDs in their plan", () => {
  assert.deepEqual(
    approvedTrainingSession("greetings_004", "behavior", "calm_greetings")?.prerequisiteIds,
    ["greetings_001", "greetings_002", "greetings_003"],
  );
  assert.deepEqual(
    approvedTrainingSession("separation_004", "anxiety", "separation_anxiety_intro")?.prerequisiteIds,
    ["separation_001", "separation_002", "separation_003"],
  );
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
