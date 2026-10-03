const test = require("node:test");
const assert = require("node:assert/strict");
const crypto = require("node:crypto");
const admin = require("firebase-admin");
const {initializeApp, deleteApp} = require("firebase/app");
const {getAuth, connectAuthEmulator, signInAnonymously} = require("firebase/auth");

const projectId = "demo-dogality-breed-report-callables";
admin.initializeApp({projectId});
const db = admin.firestore();
const clients = [];
const authHost = process.env.FIREBASE_AUTH_EMULATOR_HOST || "127.0.0.1:9099";
const functionsHost = process.env.FIREBASE_FUNCTIONS_EMULATOR_HOST || "127.0.0.1:5001";

test.after(async () => {
  await Promise.all(clients.map(deleteApp));
  await admin.app().delete();
});

async function createUser(credits) {
  const client = initializeApp(
    {projectId, apiKey: "demo-key", appId: "demo-app"},
    `report-test-${clients.length}`,
  );
  clients.push(client);
  const auth = getAuth(client);
  connectAuthEmulator(auth, `http://${authHost}`, {disableWarnings: true});
  const {user} = await signInAnonymously(auth);
  const userRef = db.collection("users").doc(user.uid);
  await userRef.set({wallet: {report_credits: credits}});
  return {token: await user.getIdToken(), userRef};
}

async function call(name, data, token) {
  const appCheck = [
    Buffer.from(JSON.stringify({alg: "none", typ: "JWT"})).toString("base64url"),
    Buffer.from(JSON.stringify({sub: "demo-app"})).toString("base64url"),
    "signature",
  ].join(".");
  const response = await fetch(
    `http://${functionsHost}/${projectId}/us-central1/${name}`,
    {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        Authorization: `Bearer ${token}`,
        "X-Firebase-AppCheck": appCheck,
      },
      body: JSON.stringify({data}),
    },
  );
  const body = await response.json();
  if (!response.ok) {
    const error = new Error(body.error?.message || `HTTP ${response.status}`);
    error.code = String(body.error?.status || "UNKNOWN").toLowerCase()
      .replaceAll("_", "-");
    throw error;
  }
  return body.result;
}

test("shared v3 cache saves AI cost but never grants another user access", async () => {
  await db.collection("breed_reports").doc("maltese__v3").set({
    contentVersion: 3,
    markdown: "## Verified cached report",
    markdownByLocale: {en: "## Verified cached report"},
  });
  const owner = await createUser(1);
  const other = await createUser(0);
  const request = {breedId: "maltese", breedName: "Maltese", locale: "en"};

  const unlocked = await call("generateBreedReport", request, owner.token);
  assert.equal(unlocked.source, "cache");
  assert.equal(unlocked.report.contentVersion, 3);
  assert.equal((await owner.userRef.get()).data().wallet.report_credits, 0);
  for (const locale of ["es", "fr", "de", "pl"]) {
    assert.equal(
      (await db.collection("breed_reports")
        .doc(`maltese__v3__${locale}`).get()).exists,
      false,
      `purchase should not eagerly create ${locale} content`,
    );
  }

  await assert.rejects(
    () => call("generateBreedReport", request, other.token),
    (error) => error.code === "resource-exhausted",
  );
  assert.equal((await other.userRef.collection("unlocked_reports")
    .doc("maltese").get()).exists, false);

  const replay = await call("generateBreedReport", {
    ...request,
    profile: {invalid: true},
  }, owner.token);
  assert.equal(replay.source, "unlocked_cache");
  assert.equal((await owner.userRef.get()).data().wallet.report_credits, 0);

  await db.collection("breed_reports").doc("maltese__v3__es").set({
    contentVersion: 3,
    markdownByLocale: {es: "## Informe existente"},
  });
  const spanish = await call("getUnlockedBreedReport", {
    breedId: "maltese", locale: "es",
  }, owner.token);
  assert.equal(spanish.source, "global_locale_cache");
  assert.equal(spanish.report.markdown, "## Informe existente");
  assert.equal((await owner.userRef.get()).data().wallet.report_credits, 0);
});

test("localized insight wording does not fragment the structured profile cache", async () => {
  const identity = {
    version: 1,
    answers: {activity_level: 3},
    matchPercentage: 90,
    decisionContext: null,
    participantCount: null,
  };
  const hash = crypto.createHash("sha256")
    .update(JSON.stringify(identity)).digest("hex").slice(0, 24);
  const reportId = `maltese_profile_v1_${hash}`;
  await db.collection("personalized_breed_reports")
    .doc(`${reportId}__v3`).set({
      contentVersion: 3,
      markdown: "## Shared structured report",
      markdownByLocale: {en: "## Shared structured report"},
    });
  const first = await createUser(1);
  const second = await createUser(1);
  const request = {breedId: "maltese", locale: "en", profile: {
    version: 1,
    answers: {activity_level: 3},
    matchPercentage: 90,
    matchReasons: ["English match wording"],
    warnings: ["English caution"],
  }};
  const firstResult = await call("generateBreedReport", request, first.token);
  const secondResult = await call("generateBreedReport", {
    ...request,
    profile: {
      ...request.profile,
      matchReasons: ["Inne słowa po polsku"],
      warnings: ["Inny opis"],
    },
  }, second.token);
  assert.equal(firstResult.source, "cache");
  assert.equal(secondResult.source, "cache");
  assert.equal(
    (await first.userRef.collection("unlocked_reports").doc("maltese").get())
      .data().reportId,
    reportId,
  );
  assert.equal(
    (await second.userRef.collection("unlocked_reports").doc("maltese").get())
      .data().reportId,
    reportId,
  );
  assert.equal((await first.userRef.get()).data().wallet.report_credits, 0);
  assert.equal((await second.userRef.get()).data().wallet.report_credits, 0);
});

test("a legacy paid report remains readable through generateBreedReport", async () => {
  const owner = await createUser(0);
  await owner.userRef.collection("unlocked_reports").doc("maltese").set({
    breedId: "maltese",
    reportId: "maltese",
    markdown: "# My original report",
  });
  const response = await call("generateBreedReport", {
    breedId: "maltese", breedName: "Maltese", locale: "en",
  }, owner.token);
  assert.equal(response.report.contentVersion, 1);
  assert.equal(response.report.markdown, "# My original report");
  assert.equal((await owner.userRef.get()).data().wallet.report_credits, 0);
});

test("owned v2 stays intact and uses its v2 locale cache without a new charge", async () => {
  const owner = await createUser(0);
  await owner.userRef.collection("unlocked_reports").doc("maltese").set({
    breedId: "maltese", reportId: "maltese", contentVersion: 2,
    markdown: "## My original v2 plan", markdownByLocale: {en: "## My original v2 plan"},
  });
  await db.collection("breed_reports").doc("maltese__v2__pl").set({
    contentVersion: 2, markdownByLocale: {pl: "## Mój istniejący plan"},
  });
  const opened = await call("generateBreedReport", {breedId: "maltese", locale: "en"}, owner.token);
  assert.equal(opened.report.contentVersion, 2);
  assert.equal(opened.report.markdown, "## My original v2 plan");
  const translated = await call("getUnlockedBreedReport", {breedId: "maltese", locale: "pl"}, owner.token);
  assert.equal(translated.report.contentVersion, 2);
  assert.equal(translated.report.markdown, "## Mój istniejący plan");
  assert.equal((await owner.userRef.get()).data().wallet.report_credits, 0);
});

test("pre-localization clients can open their paid report without new fields", async () => {
  const owner = await createUser(0);
  await owner.userRef.collection("unlocked_reports").doc("maltese").set({
    breedId: "maltese", reportId: "maltese", markdown: "# Legacy plan",
  });
  // The older payload has no locale, contentVersion or new profile fields.
  const response = await call("generateBreedReport", {
    breedId: "maltese", breedName: "Maltese",
  }, owner.token);
  assert.equal(response.report.markdown, "# Legacy plan");
  assert.equal(response.report.contentVersion, 1);
  const fetched = await call("getUnlockedBreedReport", {
    breedId: "maltese",
  }, owner.token);
  assert.equal(fetched.report.markdown, "# Legacy plan");
  assert.equal((await owner.userRef.get()).data().wallet.report_credits, 0);
});

test("a report still generating is not exposed through either callable", async () => {
  const owner = await createUser(0);
  await owner.userRef.collection("unlocked_reports").doc("maltese").set({
    breedId: "maltese",
    status: "generating",
    generationToken: "pending-generation",
    creditReserved: true,
    reservedAt: admin.firestore.Timestamp.now(),
    markdown: "## Not ready yet",
  });
  await assert.rejects(
    () => call("getUnlockedBreedReport", {
      breedId: "maltese", locale: "en",
    }, owner.token),
    (error) => error.code === "aborted",
  );
  await assert.rejects(
    () => call("generateBreedReport", {
      breedId: "maltese", locale: "en",
    }, owner.token),
    (error) => error.code === "aborted",
  );
  assert.equal((await owner.userRef.get()).data().wallet.report_credits, 0);
});

test("a paid legacy report remains readable after its breed leaves the catalogue", async () => {
  const owner = await createUser(0);
  await owner.userRef.collection("unlocked_reports").doc("retired-breed").set({
    breedId: "retired-breed",
    reportId: "retired-breed",
    markdown: "# Saved ownership plan",
  });
  const response = await call("generateBreedReport", {
    breedId: "retired-breed", locale: "en",
  }, owner.token);
  assert.equal(response.report.contentVersion, 1);
  assert.equal(response.report.markdown, "# Saved ownership plan");
  assert.equal((await owner.userRef.get()).data().wallet.report_credits, 0);
});

test("an older entitlement gains a requested language without another charge", async () => {
  const owner = await createUser(0);
  await owner.userRef.collection("unlocked_reports").doc("maltese").set({
    breedId: "maltese",
    reportId: "maltese",
    markdown: "# Original English report",
  });
  await db.collection("breed_reports").doc("maltese__pl").set({
    markdownByLocale: {pl: "# Przetłumaczony raport"},
  });

  const response = await call("generateBreedReport", {
    breedId: "maltese", breedName: "Maltese", locale: "pl",
  }, owner.token);
  assert.equal(response.source, "global_locale_cache");
  assert.equal(response.report.contentVersion, 1);
  assert.equal(response.report.markdown, "# Przetłumaczony raport");
  assert.equal((await owner.userRef.get()).data().wallet.report_credits, 0);
});
