const test = require("node:test");
const assert = require("node:assert/strict");

const {
  familyQuizMutableStatus,
} = require("../lib/family_quiz_lifecycle");

test("allows a lobby or active quiz before its deadline", () => {
  assert.equal(
    familyQuizMutableStatus({
      status: "lobby",
      expiresAtMillis: 200,
      nowMillis: 100,
    }),
    "active",
  );
  assert.equal(
    familyQuizMutableStatus({
      status: "in_progress",
      expiresAtMillis: 200,
      nowMillis: 100,
    }),
    "active",
  );
});

test("rejects a session as soon as its deadline is reached", () => {
  assert.equal(
    familyQuizMutableStatus({
      status: "in_progress",
      expiresAtMillis: 100,
      nowMillis: 100,
    }),
    "expired",
  );
});

test("keeps completed sessions immutable", () => {
  assert.equal(
    familyQuizMutableStatus({
      status: "completed",
      expiresAtMillis: 200,
      nowMillis: 100,
    }),
    "closed",
  );
});
