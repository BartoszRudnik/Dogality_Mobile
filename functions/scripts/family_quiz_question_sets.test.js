const test = require("node:test");
const assert = require("node:assert/strict");

const {
  familyQuizExpectedQuestionIds,
  hasExpectedFamilyQuizAnswers,
} = require("../lib/family_quiz_question_sets");

test("the host answers shared facts once before personal preferences", () => {
  const hostQuestions = familyQuizExpectedQuestionIds(true);
  const memberQuestions = familyQuizExpectedQuestionIds(false);

  assert.equal(hostQuestions.length, 13);
  assert.equal(memberQuestions.length, 9);
  assert.deepEqual(hostQuestions.slice(0, 4), [
    "living_space",
    "time_commitment",
    "kids",
    "climate",
  ]);
  assert.equal(memberQuestions.includes("living_space"), false);
});

test("completion requires the exact question set for each role", () => {
  const memberAnswers = Object.fromEntries(
    familyQuizExpectedQuestionIds(false).map((id) => [id, 3])
  );
  const hostAnswers = Object.fromEntries(
    familyQuizExpectedQuestionIds(true).map((id) => [id, 3])
  );

  assert.equal(hasExpectedFamilyQuizAnswers(memberAnswers, false), true);
  assert.equal(hasExpectedFamilyQuizAnswers(memberAnswers, true), false);
  assert.equal(hasExpectedFamilyQuizAnswers(hostAnswers, true), true);
});
