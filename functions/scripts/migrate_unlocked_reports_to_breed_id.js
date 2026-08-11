/*
 * One-time production migration for report entitlements.
 *
 * Usage:
 *   FIREBASE_TOOLS_PATH=/path/to/firebase-tools node scripts/migrate_unlocked_reports_to_breed_id.js --project dogality-2c71d --use-firebase-cli-auth
 *   FIREBASE_TOOLS_PATH=/path/to/firebase-tools node scripts/migrate_unlocked_reports_to_breed_id.js --project dogality-2c71d --use-firebase-cli-auth --apply
 *
 * The first command is a read-only dry run. `--apply` copies each user's best
 * legacy report for a breed to users/{uid}/unlocked_reports/{breedId} and then
 * removes the legacy hash-keyed documents. It never reads or grants data across
 * different users.
 */

function parseArguments(argv) {
  const projectFlagIndex = argv.indexOf("--project");
  const projectId = projectFlagIndex >= 0
    ? argv[projectFlagIndex + 1]
    : process.env.GCLOUD_PROJECT;

  if (!projectId) {
    throw new Error("Pass --project <project-id>.");
  }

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

function createFirestoreClient(projectId) {
  const getAccessToken = firebaseCliAccessToken();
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

function reportEntry(document) {
  const path = document.name.split("/documents/")[1]?.split("/") || [];
  if (
    path.length !== 4 ||
    path[0] !== "users" ||
    path[2] !== "unlocked_reports"
  ) {
    return null;
  }

  const fields = document.fields || {};
  const breedId = fields.breedId?.stringValue;
  const markdown = fields.markdown?.stringValue;
  if (!breedId || !markdown) return null;

  return {
    name: document.name,
    userPath: `users/${path[1]}`,
    id: path[3],
    breedId,
    fields,
  };
}

function timestampMillis(entry) {
  const value = entry.fields.unlockedAt?.timestampValue;
  const millis = value ? Date.parse(value) : 0;
  return Number.isNaN(millis) ? 0 : millis;
}

function isBetterCandidate(candidate, current) {
  const candidatePersonalized =
    candidate.fields.isPersonalized?.booleanValue === true ? 1 : 0;
  const currentPersonalized =
    current.fields.isPersonalized?.booleanValue === true ? 1 : 0;

  if (candidatePersonalized !== currentPersonalized) {
    return candidatePersonalized > currentPersonalized;
  }

  return timestampMillis(candidate) > timestampMillis(current);
}

function sourceReportId(entry) {
  return (
    entry.fields.sourceReportId?.stringValue ||
    entry.fields.reportId?.stringValue ||
    entry.id
  );
}

function canonicalName(operation, firestoreDocumentPath) {
  return `${firestoreDocumentPath}/${operation.userPath}/unlocked_reports/` +
    operation.breedId;
}

function writesFor(operation, firestoreDocumentPath) {
  const writes = [];
  const targetName = canonicalName(operation, firestoreDocumentPath);

  if (operation.source.name !== targetName) {
    writes.push({
      update: {
        name: targetName,
        fields: {
          ...operation.source.fields,
          sourceReportId: { stringValue: sourceReportId(operation.source) },
        },
      },
      updateTransforms: [
        { fieldPath: "migratedAt", setToServerValue: "REQUEST_TIME" },
      ],
    });
  }

  for (const legacyReport of operation.legacy) {
    writes.push({ delete: legacyReport.name });
  }

  return writes;
}

function buildMigrationPlan(reports) {
  const groups = new Map();

  for (const report of reports) {
    const key = `${report.userPath}/${report.breedId}`;
    const group = groups.get(key) || {
      userPath: report.userPath,
      breedId: report.breedId,
      canonical: null,
      legacy: [],
    };

    if (report.id === report.breedId) {
      group.canonical = report;
    } else {
      group.legacy.push(report);
    }
    groups.set(key, group);
  }

  const operations = [];
  let canonicalReportsAlreadyPresent = 0;

  for (const group of groups.values()) {
    if (group.legacy.length === 0) {
      canonicalReportsAlreadyPresent++;
      continue;
    }

    let source = group.canonical;
    for (const candidate of group.legacy) {
      if (!source || isBetterCandidate(candidate, source)) {
        source = candidate;
      }
    }
    operations.push({ ...group, source });
  }

  return { operations, canonicalReportsAlreadyPresent };
}

async function main() {
  const { projectId, apply } = parseArguments(process.argv);
  const firestore = createFirestoreClient(projectId);
  const queryResult = await firestore.request(":runQuery", {
    structuredQuery: {
      from: [{ collectionId: "unlocked_reports", allDescendants: true }],
    },
  });
  const reports = queryResult
    .filter((result) => result.document)
    .map((result) => reportEntry(result.document))
    .filter(Boolean);
  const { operations, canonicalReportsAlreadyPresent } =
    buildMigrationPlan(reports);

  console.log(JSON.stringify({
    projectId,
    mode: apply ? "apply" : "dry-run",
    reportDocumentsScanned: reports.length,
    canonicalReportsAlreadyPresent,
    userBreedEntitlementsToMigrate: operations.length,
    legacyDocumentsToDelete: operations.reduce(
      (count, operation) => count + operation.legacy.length,
      0,
    ),
  }, null, 2));

  if (!apply) return;

  let writes = [];
  for (const operation of operations) {
    const operationWrites = writesFor(
      operation,
      firestore.firestoreDocumentPath,
    );
    if (operationWrites.length > 500) {
      throw new Error(
        `Too many legacy reports for ${operation.userPath}/${operation.breedId}.`,
      );
    }
    if (writes.length + operationWrites.length > 500) {
      await firestore.request(":commit", { writes });
      writes = [];
    }
    writes.push(...operationWrites);
  }
  if (writes.length > 0) {
    await firestore.request(":commit", { writes });
  }

  console.log("Migration completed.");
}

if (require.main === module) {
  main().catch((error) => {
    console.error(error);
    process.exitCode = 1;
  });
}

module.exports = {
  buildMigrationPlan,
  reportEntry,
  writesFor,
};
