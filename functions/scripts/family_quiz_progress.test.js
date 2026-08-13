const test = require("node:test");
const assert = require("node:assert/strict");

const {
  familyQuizAnswersFromRequest,
  familyQuizProgressIndex,
  storedFamilyQuizProgressIndex,
} = require("../lib/family_quiz_progress");

test("keeps a partial answer checkpoint private and resumable", () => {
  const answers = familyQuizAnswersFromRequest({
    living_space: 1,
    dog_size: 3,
    kids: true,
  });

  assert.deepEqual(answers, {
    living_space: 1,
    dog_size: 3,
    kids: true,
  });
  assert.equal(familyQuizProgressIndex(3), 3);
  assert.equal(
    storedFamilyQuizProgressIndex({
      participantId: "participant-1",
      uid: "user-1",
      answers,
      currentQuestionIndex: 3,
    }),
    3,
  );
});

test("rejects malformed checkpoints and derives a safe legacy fallback", () => {
  assert.throws(
    () => familyQuizAnswersFromRequest({unknown: 3}),
    /Unknown Family Quiz answer/,
  );
  assert.throws(() => familyQuizProgressIndex(14), /Invalid Family Quiz progress/);
  assert.equal(
    storedFamilyQuizProgressIndex({
      participantId: "participant-1",
      uid: "user-1",
      answers: {living_space: 1, dog_size: 3},
    }),
    2,
  );
});
