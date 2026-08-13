const test = require("node:test");
const assert = require("node:assert/strict");

const {cleanupWrite} = require("./migrate_family_addendum_attribution");

test("removes purchaser attribution from a completed addendum", () => {
  const write = cleanupWrite({
    name: "projects/demo/databases/(default)/documents/family_quiz_sessions/s1/family_decision_addenda/b1",
    fields: {
      state: {stringValue: "ready"},
      purchasedBy: {stringValue: "user-a"},
    },
  });

  assert.deepEqual(write.updateMask.fieldPaths, ["purchasedBy"]);
  assert.deepEqual(write.update.fields, {});
});

test("releases a legacy in-flight reservation without retaining a UID", () => {
  const write = cleanupWrite({
    name: "projects/demo/databases/(default)/documents/family_quiz_sessions/s1/family_decision_addenda/b1",
    fields: {
      state: {stringValue: "generating"},
      reservedBy: {stringValue: "user-a"},
      generationToken: {stringValue: "token"},
      reservedAt: {timestampValue: "2026-08-13T10:00:00Z"},
    },
  });

  assert.equal(write.update.fields.state.stringValue, "failed");
  assert.deepEqual(write.updateMask.fieldPaths, [
    "reservedBy",
    "generationToken",
    "reservedAt",
    "state",
  ]);
});

test("removes entitlement grant attribution", () => {
  const write = cleanupWrite({
    name: "projects/demo/databases/(default)/documents/users/user-a/unlocked_family_addenda/s1_b1",
    fields: {grantedBy: {stringValue: "user-b"}},
  });

  assert.deepEqual(write.updateMask.fieldPaths, ["grantedBy"]);
});

test("ignores documents that contain no user attribution", () => {
  assert.equal(cleanupWrite({
    name: "projects/demo/databases/(default)/documents/family_quiz_sessions/s1/family_decision_addenda/b1",
    fields: {state: {stringValue: "ready"}},
  }), null);
});
