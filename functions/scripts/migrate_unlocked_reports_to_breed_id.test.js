const assert = require("node:assert/strict");
const test = require("node:test");

const {
  buildMigrationPlan,
  reportEntry,
  writesFor,
} = require("./migrate_unlocked_reports_to_breed_id");

const documentPath = "projects/dogality-2c71d/databases/(default)/documents";

function reportDocument({
  userId,
  documentId,
  breedId = "norwich-terrier",
  markdown = "# Report",
  personalized = false,
  unlockedAt = "2026-08-10T12:00:00.000Z",
}) {
  return {
    name: `${documentPath}/users/${userId}/unlocked_reports/${documentId}`,
    fields: {
      breedId: { stringValue: breedId },
      markdown: { stringValue: markdown },
      reportId: { stringValue: documentId },
      isPersonalized: { booleanValue: personalized },
      unlockedAt: { timestampValue: unlockedAt },
    },
  };
}

test("keeps report entitlements isolated by user during migration", () => {
  const reports = [
    reportEntry(reportDocument({ userId: "user-a", documentId: "legacy-a" })),
    reportEntry(reportDocument({ userId: "user-b", documentId: "legacy-b" })),
  ];

  const { operations } = buildMigrationPlan(reports);

  assert.equal(operations.length, 2);
  const writes = operations.flatMap((operation) =>
    writesFor(operation, documentPath),
  );
  const updates = writes.filter((write) => write.update);

  assert.deepEqual(
    updates.map((write) => write.update.name).sort(),
    [
      `${documentPath}/users/user-a/unlocked_reports/norwich-terrier`,
      `${documentPath}/users/user-b/unlocked_reports/norwich-terrier`,
    ],
  );
  assert.deepEqual(
    writes.filter((write) => write.delete).map((write) => write.delete).sort(),
    [
      `${documentPath}/users/user-a/unlocked_reports/legacy-a`,
      `${documentPath}/users/user-b/unlocked_reports/legacy-b`,
    ],
  );
});

test("prefers a personalized legacy report for the same user and breed", () => {
  const reports = [
    reportEntry(
      reportDocument({
        userId: "user-a",
        documentId: "norwich-terrier",
        markdown: "# Generic report",
      }),
    ),
    reportEntry(
      reportDocument({
        userId: "user-a",
        documentId: "legacy-personalized",
        markdown: "# Personalized report",
        personalized: true,
      }),
    ),
  ];

  const { operations } = buildMigrationPlan(reports);

  assert.equal(operations.length, 1);
  const operation = operations[0];
  assert.equal(operation.source.fields.markdown.stringValue, "# Personalized report");
  const writes = writesFor(operation, documentPath);
  assert.equal(writes[0].update.name, `${documentPath}/users/user-a/unlocked_reports/norwich-terrier`);
  assert.equal(writes[0].update.fields.sourceReportId.stringValue, "legacy-personalized");
  assert.equal(writes[1].delete, `${documentPath}/users/user-a/unlocked_reports/legacy-personalized`);
});
