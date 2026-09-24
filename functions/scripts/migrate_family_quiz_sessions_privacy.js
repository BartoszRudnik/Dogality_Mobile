/*
 * One-time production migration for Family Quiz privacy.
 *
 * Usage:
 *   FIREBASE_TOOLS_PATH=/path/to/firebase-tools node scripts/migrate_family_quiz_sessions_privacy.js --project dogality-2c71d --use-firebase-cli-auth
 *   FIREBASE_TOOLS_PATH=/path/to/firebase-tools node scripts/migrate_family_quiz_sessions_privacy.js --project dogality-2c71d --use-firebase-cli-auth --apply
 *
 * The dry run only reports affected sessions. With --apply, it moves each
 * participant's UID and answers to a server-only private_participants
 * subcollection, then removes those fields from the public session document.
 * Deploy Functions first, run this migration, then deploy the Firestore Rules.
 */

function parseArguments(argv) {
  const projectFlagIndex = argv.indexOf("--project");
  const projectId = projectFlagIndex >= 0
    ? argv[projectFlagIndex + 1]
    : process.env.GCLOUD_PROJECT;

  if (!projectId) throw new Error("Pass --project <project-id>.");
  if (!argv.includes("--use-firebase-cli-auth")) {
    throw new Error(
      "Pass --use-firebase-cli-auth to use the active Firebase CLI login.",
    );
  }

  return { projectId, apply: argv.includes("--apply") };
}

function firebaseCliAccessToken() {
  const firebaseToolsPath =
    process.env.FIREBASE_TOOLS_PATH ||
    "/opt/homebrew/lib/node_modules/firebase-tools";

  let auth;
  let configstore;
  try {
    auth = require(`${firebaseToolsPath}/lib/auth`);
    configstore = require(`${firebaseToolsPath}/lib/configstore`).configstore;
  } catch (error) {
    throw new Error(
      "Could not load Firebase CLI authentication. Set FIREBASE_TOOLS_PATH " +
        "to the firebase-tools installation.",
      { cause: error },
    );
  }

  const refreshToken = configstore.get("tokens")?.refresh_token;
  if (!refreshToken) {
    throw new Error("Firebase CLI is not logged in. Run `firebase login` first.");
  }

  return () => auth.getAccessToken(refreshToken, [
    "https://www.googleapis.com/auth/cloud-platform",
  ]);
}

function createFirestoreClient(projectId, tokenProvider = firebaseCliAccessToken()) {
  const getAccessToken = tokenProvider;
  const firestoreDocumentPath =
    `projects/${projectId}/databases/(default)/documents`;
  const firestoreApiUrl =
    `https://firestore.googleapis.com/v1/${firestoreDocumentPath}`;

  return {
    firestoreDocumentPath,
    async request(path, body) {
      const token = await getAccessToken();
      const response = await fetch(`${firestoreApiUrl}${path}`, {
        method: "POST",
        headers: {
          Authorization: `Bearer ${token.access_token}`,
          "Content-Type": "application/json",
        },
        body: JSON.stringify(body),
      });

      if (!response.ok) {
        throw new Error(
          `Firestore request failed (${response.status}): ${await response.text()}`,
        );
      }

      return response.json();
    },
  };
}

function familySessionEntry(document) {
  const path = document.name.split("/documents/")[1]?.split("/") || [];
  if (path.length !== 2 || path[0] !== "family_quiz_sessions") {
    return null;
  }

  const fields = document.fields || {};
  const participants = fields.participants?.arrayValue?.values || [];
  const alreadyPrivate = fields.privacySchemaVersion?.integerValue === "2";

  return {
    name: document.name,
    id: path[1],
    fields,
    participants,
    alreadyPrivate,
  };
}

function stringFieldValue(field) {
  return typeof field?.stringValue === "string" ? field.stringValue : null;
}

function answerProgressIndex(answerField) {
  const answers = answerField?.mapValue?.fields || {};
  return Math.min(13, Object.keys(answers).length);
}

function participantPrivacyEntry(participantField) {
  const fields = participantField?.mapValue?.fields || {};
  const uid = stringFieldValue(fields.deviceId);
  const participantId = stringFieldValue(fields.id);

  if (!uid || !participantId) return null;

  const publicFields = { ...fields };
  delete publicFields.deviceId;
  delete publicFields.answers;

  return {
    uid,
    participantId,
    publicField: { mapValue: { fields: publicFields } },
    privateFields: {
      uid: { stringValue: uid },
      participantId: { stringValue: participantId },
      answers: fields.answers || { nullValue: null },
      currentQuestionIndex: {
        integerValue: String(answerProgressIndex(fields.answers)),
      },
    },
  };
}

function publicResultField(resultField) {
  const fields = resultField?.mapValue?.fields;
  if (!fields) return resultField;

  const publicFields = { ...fields };
  delete publicFields.aggregateProfile;
  return { mapValue: { fields: publicFields } };
}

function migrationOperation(session) {
  if (session.alreadyPrivate) return null;

  const participants = session.participants
    .map(participantPrivacyEntry)
    .filter(Boolean);

  if (participants.length !== session.participants.length || participants.length === 0) {
    return {
      session,
      participants,
      skipped: true,
    };
  }

  return {
    session,
    participants,
    skipped: false,
  };
}

function writesFor(operation, firestoreDocumentPath) {
  if (operation.skipped) return [];

  const publicSessionFields = { ...operation.session.fields };
  if (publicSessionFields.result) {
    publicSessionFields.result = publicResultField(publicSessionFields.result);
  }

  const publicFields = {
    ...publicSessionFields,
    participants: {
      arrayValue: {
        values: operation.participants.map((participant) => participant.publicField),
      },
    },
    participantUids: {
      arrayValue: {
        values: operation.participants.map((participant) => ({
          stringValue: participant.uid,
        })),
      },
    },
    privacySchemaVersion: { integerValue: "2" },
  };

  const sessionName =
    `${firestoreDocumentPath}/family_quiz_sessions/${operation.session.id}`;
  const writes = [{ update: { name: sessionName, fields: publicFields } }];

  for (const participant of operation.participants) {
    writes.push({
      update: {
        name: `${sessionName}/private_participants/${participant.uid}`,
        fields: participant.privateFields,
      },
    });
    writes.push({
      update: {
        name:
          `${firestoreDocumentPath}/users/${participant.uid}/` +
          `familyQuizSessions/${operation.session.id}`,
        fields: {
          participantId: { stringValue: participant.participantId },
        },
      },
      updateMask: { fieldPaths: ["participantId"] },
    });
  }

  return writes;
}

async function main() {
  const { projectId, apply } = parseArguments(process.argv);
  const firestore = createFirestoreClient(projectId);
  const queryResult = await firestore.request(":runQuery", {
    structuredQuery: {
      from: [{ collectionId: "family_quiz_sessions" }],
    },
  });
  const sessions = queryResult
    .filter((result) => result.document)
    .map((result) => familySessionEntry(result.document))
    .filter(Boolean);
  const operations = sessions.map(migrationOperation).filter(Boolean);
  const migratable = operations.filter((operation) => !operation.skipped);
  const skipped = operations.filter((operation) => operation.skipped);

  console.log(JSON.stringify({
    projectId,
    mode: apply ? "apply" : "dry-run",
    sessionsScanned: sessions.length,
    alreadyPrivate: sessions.filter((session) => session.alreadyPrivate).length,
    sessionsToMigrate: migratable.length,
    sessionsSkipped: skipped.length,
    privateParticipantDocumentsToCreate: migratable.reduce(
      (count, operation) => count + operation.participants.length,
      0,
    ),
    userSessionLookupsToUpdate: migratable.reduce(
      (count, operation) => count + operation.participants.length,
      0,
    ),
  }, null, 2));

  if (skipped.length > 0) {
    console.warn(
      `Skipped malformed sessions: ${skipped.map((operation) => operation.session.id).join(", ")}`,
    );
  }
  if (!apply) return;

  let writes = [];
  for (const operation of migratable) {
    const operationWrites = writesFor(operation, firestore.firestoreDocumentPath);
    if (writes.length + operationWrites.length > 500) {
      await firestore.request(":commit", { writes });
      writes = [];
    }
    writes.push(...operationWrites);
  }
  if (writes.length > 0) {
    await firestore.request(":commit", { writes });
  }

  console.log("Family Quiz privacy migration completed.");
}

if (require.main === module) {
  main().catch((error) => {
    console.error(error);
    process.exitCode = 1;
  });
}

module.exports = {
  createFirestoreClient,
  familySessionEntry,
  migrationOperation,
  participantPrivacyEntry,
  answerProgressIndex,
  publicResultField,
  writesFor,
};
