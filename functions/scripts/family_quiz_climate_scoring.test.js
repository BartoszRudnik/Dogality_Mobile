const test = require("node:test");
const assert = require("node:assert/strict");

const {
  familyQuizClimatePenalty,
  familyQuizClimateTargets,
} = require("../lib/family_quiz_climate");

test("prefers heat-tolerant breeds for mostly hot climates", () => {
  assert.deepEqual(familyQuizClimateTargets(1), {
    coldTolerance: 2,
    heatTolerance: 4,
  });

  const heatTolerantPenalty = familyQuizClimatePenalty({
    climate: 1,
    coldTolerance: 2,
    heatTolerance: 4,
  });
  const coldTolerantPenalty = familyQuizClimatePenalty({
    climate: 1,
    coldTolerance: 4,
    heatTolerance: 2,
  });

  assert.equal(heatTolerantPenalty, 0);
  assert.ok(heatTolerantPenalty < coldTolerantPenalty);
});

test("keeps climate preferences balanced for temperate conditions", () => {
  assert.deepEqual(familyQuizClimateTargets(3), {
    coldTolerance: 3,
    heatTolerance: 3,
  });
  assert.equal(
    familyQuizClimatePenalty({
      climate: 3,
      coldTolerance: 3,
      heatTolerance: 3,
    }),
    0,
  );
});

test("prefers cold-tolerant breeds for cold winters", () => {
  assert.deepEqual(familyQuizClimateTargets(5), {
    coldTolerance: 4,
    heatTolerance: 2,
  });

  const coldTolerantPenalty = familyQuizClimatePenalty({
    climate: 5,
    coldTolerance: 4,
    heatTolerance: 2,
  });
  const heatTolerantPenalty = familyQuizClimatePenalty({
    climate: 5,
    coldTolerance: 2,
    heatTolerance: 4,
  });

  assert.equal(coldTolerantPenalty, 0);
  assert.ok(coldTolerantPenalty < heatTolerantPenalty);
});
