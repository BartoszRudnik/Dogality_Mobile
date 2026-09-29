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

test("every shipped plan has seven unique backend-approved sessions", () => {
  const allSessionIds = new Set();
  for (const plan of appCatalog.plans) {
    assert.equal(plan.sessions.length, 7, plan.id);
    assert.deepEqual(
      plan.sessions.map((session) => session.day),
      [1, 2, 3, 4, 5, 6, 7],
      plan.id,
    );
    for (const session of plan.sessions) {
      assert.equal(allSessionIds.has(session.id), false, session.id);
      allSessionIds.add(session.id);
      assert.equal(
        approvedTrainingSession(session.id, plan.category, plan.id)?.sessionId,
        session.id,
      );
    }
  }
});

test("forged IDs and mismatched plans or categories cannot earn progress", () => {
  assert.equal(approvedTrainingSession("not_a_real_session", "recall"), null);
  assert.equal(approvedTrainingSession("recall_001", "leash"), null);
  assert.equal(approvedTrainingSession("recall_001", "recall", "focus_basic"), null);
  assert.deepEqual(approvedTrainingSession("recall_001", "recall", "recall_basic"), {
    planId: "recall_basic",
    category: "recall",
    isFree: true,
    sessionId: "recall_001",
  });
  assert.equal(approvedTrainingSession("greetings_001", "behavior")?.isFree, false);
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
