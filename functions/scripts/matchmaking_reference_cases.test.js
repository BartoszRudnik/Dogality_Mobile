const test = require("node:test");
const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const {
  FAMILY_SCORING_VERSION,
  scoreSingleBreedForFamily,
  scoreBreedsForFamily,
} = require("../lib/family_quiz_scoring");

const fixture = JSON.parse(fs.readFileSync(
  path.join(__dirname, "../../test/fixtures/matchmaking_reference_cases.json"),
  "utf8"
));

function makeBreed(id, overrides = {}) {
  const raw = {...fixture.baseSpecs, ...overrides};
  return {
    id,
    name: id,
    apiBreedKey: id,
    description: "",
    tags: [],
    imageUrlEndpoint: "",
    specs: {
      energyLevel: raw.energy_level,
      size: raw.size,
      trainability: raw.trainability,
      barkingLevel: raw.barking_level,
      groomingNeeds: raw.grooming_needs,
      coldTolerance: raw.cold_tolerance,
      heatTolerance: raw.heat_tolerance,
      kidsFriendly: raw.kids_friendly,
      independenceLevel: raw.independence_level,
      protectiveness: raw.protectiveness,
      hypoallergenic: raw.hypoallergenic,
    },
  };
}

test("new family results declare their scoring version", () => {
  assert.equal(FAMILY_SCORING_VERSION, 2);
});

for (const scenario of fixture.cases.filter((item) => item.engines.includes("family"))) {
  test(`family reference: ${scenario.id}`, () => {
    const answers = {...fixture.baseAnswers, ...scenario.answers};
    const preferred = makeBreed("a-preferred", scenario.preferred);
    const lessSuitable = makeBreed("z-less-suitable", scenario.lessSuitable);
    const preferredScore = scoreSingleBreedForFamily(preferred, answers);
    const lessSuitableScore = scoreSingleBreedForFamily(lessSuitable, answers);

    assert.ok(preferredScore, "preferred breed should not be excluded");
    if (scenario.excluded) {
      assert.equal(lessSuitableScore, null);
    } else if (scenario.notWorse) {
      assert.ok(preferredScore.matchPercentage >= lessSuitableScore.matchPercentage);
      assert.equal(preferredScore.penalty, lessSuitableScore.penalty);
    } else {
      assert.ok(
        preferredScore.matchPercentage > lessSuitableScore.matchPercentage,
        `${preferredScore.matchPercentage} should exceed ${lessSuitableScore.matchPercentage}`
      );
    }

    const ordered = scoreBreedsForFamily([lessSuitable, preferred], answers);
    assert.equal(ordered[0].breedId, preferred.id);
    if (scenario.excluded) {
      assert.deepEqual(ordered.map((item) => item.breedId), [preferred.id]);
    }
  });
}

test("equal scores have deterministic ordering without invented score differences", () => {
  const answers = fixture.baseAnswers;
  const first = makeBreed("a-first");
  const second = makeBreed("b-second");
  const ordered = scoreBreedsForFamily([second, first], answers);

  assert.deepEqual(ordered.map((item) => item.breedId), ["a-first", "b-second"]);
  assert.equal(ordered[0].score, ordered[1].score);
  assert.equal(ordered[0].score, 100);
});

test("family ties do not change with localized breed names or catalog order", () => {
  const first = makeBreed("a-first");
  const second = makeBreed("b-second");
  const english = scoreBreedsForFamily([
    {...first, name: "Zulu"},
    {...second, name: "Alpha"},
  ], fixture.baseAnswers);
  const localized = scoreBreedsForFamily([
    {...second, name: "Zulu"},
    {...first, name: "Alpha"},
  ], fixture.baseAnswers);

  assert.deepEqual(
    english.map(({breedId, score}) => ({breedId, score})),
    localized.map(({breedId, score}) => ({breedId, score}))
  );
});

test("scoring leaves input profiles and catalog records unchanged", () => {
  const breed = makeBreed("breed");
  Object.freeze(breed.specs);
  Object.freeze(breed);
  const answers = Object.freeze({...fixture.baseAnswers});
  const catalog = Object.freeze([breed]);
  const before = JSON.stringify({catalog, answers});

  scoreBreedsForFamily(catalog, answers);
  scoreBreedsForFamily(catalog, answers);

  assert.equal(JSON.stringify({catalog, answers}), before);
});

test("balanced family role does not reward independence or guarding", () => {
  const answers = {...fixture.baseAnswers, dog_role: 3};
  const neutral = scoreSingleBreedForFamily(makeBreed("neutral"), answers);
  const independent = scoreSingleBreedForFamily(
    makeBreed("independent", {independence_level: 5}), answers
  );
  const guardian = scoreSingleBreedForFamily(
    makeBreed("guardian", {protectiveness: 5}), answers
  );

  for (const scored of [independent, guardian]) {
    assert.equal(scored.matchPercentage, neutral.matchPercentage);
    assert.equal(scored.exactMatches, neutral.exactMatches);
    assert.equal(scored.softMatches, neutral.softMatches);
    assert.equal(scored.penalty, neutral.penalty);
    assert.deepEqual(scored.matchReasons, neutral.matchReasons);
  }
});

test("aggregated role values retain companion and guardian meaning", () => {
  for (const [role, preferredProtectiveness, otherProtectiveness] of [
    [2, 1, 5],
    [4, 5, 1],
  ]) {
    const answers = {...fixture.baseAnswers, dog_role: role};
    const preferred = scoreSingleBreedForFamily(
      makeBreed("preferred", {protectiveness: preferredProtectiveness}), answers
    );
    const other = scoreSingleBreedForFamily(
      makeBreed("other", {protectiveness: otherProtectiveness}), answers
    );

    assert.ok(preferred.matchPercentage > other.matchPercentage);
  }
});
