/*
 * Idempotently add anonymous choice codes to completed Family Quiz conflicts.
 * No participant IDs or individual answer documents are copied to the public
 * result. Run without --apply first; only --apply writes to Firestore.
 *
 * node scripts/backfill_family_conflict_value_codes.js --project dogality-2c71d --use-firebase-cli-auth
 * node scripts/backfill_family_conflict_value_codes.js --project dogality-2c71d --use-gcloud-auth --apply
 */

const {execFileSync} = require("node:child_process");
const {createFirestoreClient} = require("./migrate_family_quiz_sessions_privacy");

function argumentsFor(argv) {
  const index = argv.indexOf("--project");
  const projectId = index < 0 ? "" : argv[index + 1];
  const useGcloudAuth = argv.includes("--use-gcloud-auth");
  if (!projectId || (!useGcloudAuth && !argv.includes("--use-firebase-cli-auth"))) {
    throw new Error("Pass --project <id> and an auth option.");
  }
  return {projectId, apply: argv.includes("--apply"), useGcloudAuth};
}

function gcloudAccessToken() {
  return () => ({
    access_token: execFileSync("gcloud", ["auth", "print-access-token"], {
      encoding: "utf8",
      stdio: ["ignore", "pipe", "ignore"],
    }).trim(),
  });
}

function stringValue(field) {
  if (typeof field?.stringValue === "string") return field.stringValue;
  if (typeof field?.integerValue === "string") return field.integerValue;
  if (typeof field?.doubleValue === "number") return String(field.doubleValue);
  if (typeof field?.booleanValue === "boolean") return String(field.booleanValue);
  return null;
}

function resultConflicts(document) {
  return document.fields?.result?.mapValue?.fields?.conflicts?.arrayValue?.values || [];
}

function answerCodes(participants, questionCode) {
  return [...new Set(participants.map((document) =>
    stringValue(document.fields?.answers?.mapValue?.fields?.[questionCode])
  ).filter(Boolean))].sort();
}

function operationFor(session, participants) {
  if (stringValue(session.fields?.status) !== "completed") return null;
  const conflicts = resultConflicts(session);
  if (conflicts.length === 0) return null;

  let updatedCount = 0;
  const updatedConflicts = conflicts.map((conflict) => {
    const fields = conflict.mapValue?.fields;
    if (!fields || fields.valueCodes?.arrayValue) return conflict;
    const code = stringValue(fields.code);
    if (!code) return conflict;
    const codes = answerCodes(participants, code);
    if (codes.length < 2) return conflict;
    updatedCount++;
    return {
      mapValue: {
        fields: {
          ...fields,
          valueCodes: {
            arrayValue: {values: codes.map((value) => ({stringValue: value}))},
          },
        },
      },
    };
  });

  if (updatedCount === 0) return null;
  return {
    conflictsUpdated: updatedCount,
    write: {
      update: {
        name: session.name,
        fields: {
          result: {
            mapValue: {
              fields: {
                conflicts: {arrayValue: {values: updatedConflicts}},
              },
            },
          },
        },
      },
      updateMask: {fieldPaths: ["result.conflicts"]},
      currentDocument: {updateTime: session.updateTime},
    },
  };
}

async function queryDocuments(firestore, path, collectionId) {
  const response = await firestore.request(path, {
    structuredQuery: {from: [{collectionId}]},
  });
  return response.map((entry) => entry.document).filter(Boolean);
}

async function main() {
  const {projectId, apply, useGcloudAuth} = argumentsFor(process.argv);
  const firestore = createFirestoreClient(
    projectId,
    useGcloudAuth ? gcloudAccessToken() : undefined
  );
  const sessions = await queryDocuments(
    firestore,
    ":runQuery",
    "family_quiz_sessions"
  );
  const writes = [];
  let conflictsUpdated = 0;
  let completedSessions = 0;
  let conflictsWithoutChoices = 0;

  for (const session of sessions) {
    if (stringValue(session.fields?.status) !== "completed") continue;
    completedSessions++;
    const sessionId = session.name.split("/").pop();
    const participants = await queryDocuments(
      firestore,
      `/family_quiz_sessions/${sessionId}:runQuery`,
      "private_participants"
    );
    const operation = operationFor(session, participants);
    if (operation) {
      writes.push(operation.write);
      conflictsUpdated += operation.conflictsUpdated;
    }
    conflictsWithoutChoices += resultConflicts(session).filter((conflict) =>
      !conflict.mapValue?.fields?.valueCodes?.arrayValue &&
      answerCodes(participants, stringValue(conflict.mapValue?.fields?.code)).length < 2
    ).length;
  }

  console.log(JSON.stringify({
    projectId,
    mode: apply ? "apply" : "dry-run",
    sessionsScanned: sessions.length,
    completedSessions,
    sessionsToUpdate: writes.length,
    conflictsToUpdate: conflictsUpdated,
    conflictsWithoutPrivateAnswers: conflictsWithoutChoices,
  }, null, 2));

  if (!apply) return;
  for (let index = 0; index < writes.length; index += 400) {
    await firestore.request(":commit", {writes: writes.slice(index, index + 400)});
  }
  console.log("Family conflict value-code backfill completed.");
}

if (require.main === module) {
  main().catch((error) => {
    console.error(error);
    process.exitCode = 1;
  });
}

module.exports = {answerCodes, operationFor};
