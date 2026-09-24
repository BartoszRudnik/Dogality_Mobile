const assert = require("node:assert/strict");
const test = require("node:test");
const {answerCodes, operationFor} = require(
  "./backfill_family_conflict_value_codes"
);

const session = {
  name: "projects/demo/databases/(default)/documents/family_quiz_sessions/one",
  updateTime: "2026-09-23T10:00:00Z",
  fields: {
    status: {stringValue: "completed"},
    result: {mapValue: {fields: {conflicts: {arrayValue: {values: [
      {mapValue: {fields: {
        code: {stringValue: "budget"},
        title: {stringValue: "Budget expectations differ"},
        description: {stringValue: "Legacy description"},
      }}},
    ]}}}}},
  },
};

const participants = [
  {fields: {uid: {stringValue: "secret-a"}, answers: {mapValue: {fields: {
    budget: {integerValue: "1"},
  }}}}},
  {fields: {uid: {stringValue: "secret-b"}, answers: {mapValue: {fields: {
    budget: {integerValue: "5"},
  }}}}},
];

test("backfill adds only distinct, anonymous choice codes", () => {
  assert.deepEqual(answerCodes(participants, "budget"), ["1", "5"]);
  const operation = operationFor(session, participants);
  assert.equal(operation.conflictsUpdated, 1);
  assert.deepEqual(operation.write.updateMask.fieldPaths, ["result.conflicts"]);
  assert.equal(operation.write.currentDocument.updateTime, session.updateTime);
  const serialized = JSON.stringify(operation.write);
  assert.equal(serialized.includes("secret-a"), false);
  assert.equal(serialized.includes("secret-b"), false);
  assert.equal(serialized.includes('"stringValue":"1"'), true);
  assert.equal(serialized.includes('"stringValue":"5"'), true);
  assert.equal(serialized.includes("Legacy description"), true);
});

test("backfill skips sessions with no private answers or existing codes", () => {
  assert.equal(operationFor(session, []), null);
  const existing = structuredClone(session);
  existing.fields.result.mapValue.fields.conflicts.arrayValue.values[0]
    .mapValue.fields.valueCodes = {arrayValue: {values: [
      {stringValue: "1"}, {stringValue: "5"},
    ]}};
  assert.equal(operationFor(existing, participants), null);
});
