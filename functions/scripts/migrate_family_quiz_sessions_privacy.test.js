const test = require("node:test");
const assert = require("node:assert/strict");

const {
  familySessionEntry,
  migrationOperation,
  writesFor,
} = require("./migrate_family_quiz_sessions_privacy");

test("moves UID and answers out of a public Family Quiz session", () => {
  const session = familySessionEntry({
    name: "projects/demo/databases/(default)/documents/family_quiz_sessions/session-1",
    fields: {
      code: { stringValue: "ABC123" },
      participants: {
        arrayValue: {
          values: [{
            mapValue: {
              fields: {
                id: { stringValue: "participant-1" },
                deviceId: { stringValue: "user-a" },
                displayName: { stringValue: "Anna" },
                answers: {
                  mapValue: {
                    fields: { kids: { booleanValue: true } },
                  },
                },
              },
            },
          }],
        },
      },
      result: {
        mapValue: {
          fields: {
            participantCount: { integerValue: "1" },
            aggregateProfile: {
              mapValue: {
                fields: { kids: { booleanValue: true } },
              },
            },
          },
        },
      },
    },
  });

  const operation = migrationOperation(session);
  const writes = writesFor(
    operation,
    "projects/demo/databases/(default)/documents",
  );
  const publicParticipant = writes[0].update.fields.participants
    .arrayValue.values[0].mapValue.fields;

  assert.equal(writes.length, 3);
  assert.equal(publicParticipant.deviceId, undefined);
  assert.equal(publicParticipant.answers, undefined);
  assert.equal(
    writes[0].update.fields.result.mapValue.fields.aggregateProfile,
    undefined,
  );
  assert.equal(
    writes[0].update.fields.participantUids.arrayValue.values[0].stringValue,
    "user-a",
  );
  assert.equal(
    writes[1].update.fields.answers.mapValue.fields.kids.booleanValue,
    true,
  );
  assert.equal(
    writes[1].update.fields.currentQuestionIndex.integerValue,
    "1",
  );
  assert.equal(
    writes[2].update.fields.participantId.stringValue,
    "participant-1",
  );
});

test("does not modify a session that is already private", () => {
  const session = familySessionEntry({
    name: "projects/demo/databases/(default)/documents/family_quiz_sessions/session-1",
    fields: { privacySchemaVersion: { integerValue: "2" } },
  });

  assert.equal(migrationOperation(session), null);
});
