const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");

const root = path.resolve(__dirname, "../..");
const readJson = (file) => JSON.parse(fs.readFileSync(path.join(root, file), "utf8"));
const legacyPremiumPrefixes = {
  calm_greetings: "greetings",
  separation_anxiety_intro: "separation",
  barking_control: "barking",
  impulse_control_basic: "impulse",
  door_manners: "door",
  confidence_builder: "confidence",
  polite_passing: "passing",
  place_command_basic: "place",
  crate_home_alone_routine: "crate",
  settle_in_public: "publicsettle",
  loose_leash_around_triggers: "triggerleash",
  jumping_up_basics: "fourpaws",
  car_ride_confidence: "carride",
  cooperative_care_basics: "care",
  post_walk_settle: "postwalk",
};

function validateTrainingCatalog() {
  const app = readJson("assets/json/training_plans.json");
  const backend = readJson("functions/src/data/training_catalog.json");
  const plans = app.plans;
  const planIds = new Set();
  const sessionIds = new Set();

  assert.equal(app.version, backend.version, "catalog versions must agree");
  assert.equal(plans.filter((plan) => !plan.isFree).length, 15, "expected 15 Premium plans");
  assert.deepEqual(
    new Set(plans.filter((plan) => !plan.isFree).map((plan) => plan.id)),
    new Set(Object.keys(legacyPremiumPrefixes)),
    "Premium plan IDs must stay stable",
  );
  assert.deepEqual(
    new Set(plans.filter((plan) => !plan.isFree && plan.sessions.length === 7)
      .map((plan) => plan.id)),
    new Set(["calm_greetings", "barking_control", "polite_passing"]),
    "flagship Premium paths must contain all seven days",
  );

  for (const plan of plans) {
    assert.equal(typeof plan.id, "string");
    assert.ok(!planIds.has(plan.id), `duplicate plan ID: ${plan.id}`);
    planIds.add(plan.id);
    const sessions = plan.sessions;
    assert.ok([3, 7].includes(sessions.length), `${plan.id}: only honest 3- or 7-day paths`);
    assert.deepEqual(
      sessions.map((session) => session.day),
      Array.from({length: sessions.length}, (_, index) => index + 1),
      `${plan.id}: days must be contiguous`,
    );
    const prefix = legacyPremiumPrefixes[plan.id];
    if (prefix) {
      assert.deepEqual(
        sessions.slice(0, 3).map((session) => session.id),
        [1, 2, 3].map((day) => `${prefix}_00${day}`),
        `${plan.id}: preserve completed session IDs`,
      );
    }
    for (const session of sessions) {
      assert.equal(typeof session.id, "string");
      assert.ok(!sessionIds.has(session.id), `duplicate session ID: ${session.id}`);
      sessionIds.add(session.id);
      assert.ok(session.title?.trim(), `${session.id}: missing title`);
      assert.ok(session.tip?.trim(), `${session.id}: missing tip`);
      assert.ok(session.steps?.length >= 3, `${session.id}: too few steps`);
      for (const step of session.steps) assert.ok(step.trim(), `${session.id}: blank step`);
    }
  }

  assert.deepEqual(
    backend.plans.map((plan) => ({
      id: plan.id,
      category: plan.category,
      isFree: plan.isFree,
      sessions: plan.sessions,
    })),
    plans.map((plan) => ({
      id: plan.id,
      category: plan.category,
      isFree: plan.isFree,
      sessions: plan.sessions.map((session) => session.id),
    })),
    "backend authorization must match shipped content",
  );

  for (const locale of ["es", "fr", "de", "pl"]) {
    const localized = readJson(`assets/i18n/training/${locale}.json`);
    assert.deepEqual(new Set(Object.keys(localized)), planIds, `${locale}: plan IDs`);
    for (const plan of plans) {
      const translated = localized[plan.id];
      assert.ok(translated.title?.trim(), `${locale}:${plan.id} title`);
      assert.ok(translated.description?.trim(), `${locale}:${plan.id} description`);
      const sourceIds = new Set(plan.sessions.map((session) => session.id));
      assert.deepEqual(
        new Set(Object.keys(translated.sessions ?? {})),
        sourceIds,
        `${locale}:${plan.id} session IDs`,
      );
      for (const session of plan.sessions) {
        const content = translated.sessions[session.id];
        assert.ok(content.title?.trim(), `${locale}:${session.id} title`);
        assert.ok(content.tip?.trim(), `${locale}:${session.id} tip`);
        assert.equal(content.steps?.length, session.steps.length, `${locale}:${session.id} step count`);
        for (const step of content.steps) {
          assert.ok(step.trim(), `${locale}:${session.id} blank step`);
        }
      }
    }
  }

  return {plans: plans.length, premiumPlans: 15, sessions: sessionIds.size};
}

if (require.main === module) {
  process.stdout.write(`${JSON.stringify(validateTrainingCatalog())}\n`);
}

module.exports = {validateTrainingCatalog};
