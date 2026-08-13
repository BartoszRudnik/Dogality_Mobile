/*
 * One-time migration removing user identifiers from Family Decision Addenda.
 *
 * Usage:
 *   node scripts/migrate_family_addendum_attribution.js --project dogality-2c71d --use-firebase-cli-auth
 *   node scripts/migrate_family_addendum_attribution.js --project dogality-2c71d --use-firebase-cli-auth --apply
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

  return {projectId, apply: argv.includes("--apply")};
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
      {cause: error},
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
  const documentRoot = `projects/${projectId}/databases/(default)/documents`;
  const apiUrl = `https://firestore.googleapis.com/v1/${documentRoot}`;

  return {
    async request(path, body) {
      const token = await getAccessToken();
      const response = await fetch(`${apiUrl}${path}`, {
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

function cleanupWrite(document) {
  const fields = document.fields || {};
  const collectionId = document.name.split("/").at(-2);

  if (collectionId === "family_decision_addenda") {
    const fieldPaths = [];
    const updateFields = {};
    if (fields.purchasedBy) fieldPaths.push("purchasedBy");
    if (fields.reservedBy) {
      fieldPaths.push("reservedBy", "generationToken", "reservedAt", "state");
      updateFields.state = {stringValue: "failed"};
    }
    if (fieldPaths.length === 0) return null;

    return {
      update: {name: document.name, fields: updateFields},
      updateMask: {fieldPaths},
    };
  }

  if (collectionId === "unlocked_family_addenda" && fields.grantedBy) {
    return {
      update: {name: document.name, fields: {}},
      updateMask: {fieldPaths: ["grantedBy"]},
    };
  }

  return null;
}

async function collectionGroupDocuments(firestore, collectionId) {
  const results = await firestore.request(":runQuery", {
    structuredQuery: {
      from: [{collectionId, allDescendants: true}],
    },
  });
  return results.filter((result) => result.document).map((result) => result.document);
}

async function main() {
  const {projectId, apply} = parseArguments(process.argv);
  const firestore = createFirestoreClient(projectId);
  const documents = [
    ...await collectionGroupDocuments(firestore, "family_decision_addenda"),
    ...await collectionGroupDocuments(firestore, "unlocked_family_addenda"),
  ];
  const writes = documents.map(cleanupWrite).filter(Boolean);

  console.log(JSON.stringify({
    projectId,
    mode: apply ? "apply" : "dry-run",
    documentsScanned: documents.length,
    documentsToScrub: writes.length,
  }, null, 2));

  if (!apply) return;
  for (let index = 0; index < writes.length; index += 500) {
    await firestore.request(":commit", {writes: writes.slice(index, index + 500)});
  }
  console.log("Family Addendum attribution migration completed.");
}

if (require.main === module) {
  main().catch((error) => {
    console.error(error);
    process.exitCode = 1;
  });
}

module.exports = {cleanupWrite};
