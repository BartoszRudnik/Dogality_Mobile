const test = require("node:test");
const assert = require("node:assert/strict");
const admin = require("firebase-admin");
const {initializeApp: initializeClientApp, deleteApp} = require("firebase/app");
const {getAuth, connectAuthEmulator, signInAnonymously} = require("firebase/auth");

const projectId = "demo-dogality-dog-callables";
admin.initializeApp({projectId});
const db = admin.firestore();
const client = initializeClientApp({projectId, apiKey: "demo-key", appId: "demo-app"});
const auth = getAuth(client);

const authHost = process.env.FIREBASE_AUTH_EMULATOR_HOST || "127.0.0.1:9099";
const functionsHost = process.env.FIREBASE_FUNCTIONS_EMULATOR_HOST || "127.0.0.1:5001";
connectAuthEmulator(auth, `http://${authHost}`, {disableWarnings: true});

let uid;
let firstDogId;
let consideringDogId;

test.before(async () => {
  const credential = await signInAnonymously(auth);
  uid = credential.user.uid;
  await db.collection("users").doc(uid).set({createdAt: admin.firestore.Timestamp.now()});
});

test.after(async () => {
  await deleteApp(client);
  await admin.app().delete();
});

function profile(isConsidering = false) {
  return {
    breedId: "breed-1", breedName: "Breed", name: "Luna",
    breedImageEndpointUrl: "", birthDateMs: null, approximateAge: null,
    matchPercent: null, quizSessionId: null, trainingFocus: "recall",
    isConsidering, ownerExperience: "some", dailyTrainingMinutes: 10,
    homeEnvironment: "apartment",
  };
}

async function expectCode(action, code) {
  await assert.rejects(action, (error) => error.code === code);
}

async function call(name, data) {
  const idToken = await auth.currentUser.getIdToken();
  // The Functions emulator decodes, but does not verify, this test-only App
  // Check token. Production verifies genuine App Check tokens separately.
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
        Authorization: `Bearer ${idToken}`,
        "X-Firebase-AppCheck": appCheck,
      },
      body: JSON.stringify({data}),
    }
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

test("callable saves first dog and replays the same request", async () => {
  const payload = {requestId: "callable_first_123", profile: profile()};
  const first = await call("saveMyDogProfile", payload);
  const retry = await call("saveMyDogProfile", payload);
  firstDogId = first.dogId;
  assert.equal(firstDogId, retry.dogId);
  assert.equal(retry.replayed, true);
});

test("callable rejects second dog, allows considering, blocks conversion", async () => {
  await expectCode(
    () => call("saveMyDogProfile", {requestId: "callable_second_123", profile: profile()}),
    "failed-precondition"
  );
  const considering = await call("saveMyDogProfile", {
    requestId: "callable_considering_123",
    profile: profile(true),
  });
  consideringDogId = considering.dogId;
  await expectCode(
    () => call("saveMyDogProfile", {
      requestId: "callable_conversion_123",
      dogId: considering.dogId,
      profile: profile(),
    }),
    "failed-precondition"
  );
});

test("confirmed Premium allows a second dog and Considering conversion", async () => {
  const premiumRef = db.collection("users").doc(uid).collection("premium_status")
    .doc("my_dogs");
  await premiumRef.set({
    isActive: true,
    expiresAt: admin.firestore.Timestamp.fromMillis(Date.now() + 60_000),
  });
  const second = await call("saveMyDogProfile", {
    requestId: "callable_second_123",
    profile: profile(),
  });
  assert.ok(second.dogId);
  const converted = await call("saveMyDogProfile", {
    requestId: "callable_conversion_123",
    dogId: consideringDogId,
    profile: profile(),
  });
  assert.equal(converted.dogId, consideringDogId);
  await premiumRef.set({
    isActive: true,
    expiresAt: admin.firestore.Timestamp.fromMillis(Date.now() - 60_000),
  });
  await expectCode(
    () => call("saveMyDogProfile", {
      requestId: "callable_third_123",
      profile: profile(),
    }),
    "failed-precondition"
  );
});

test("training callable rejects forged sessions and paid plan without Premium", async () => {
  const catalog = require("../lib/data/training_catalog.json");
  const free = catalog.plans.find((plan) => plan.isFree);
  assert.ok(free);
  await expectCode(
    () => call("completeDogTrainingSession", {
      dogId: firstDogId, sessionId: "forged_123", planCategory: "recall",
    }),
    "invalid-argument"
  );
  await expectCode(
    () => call("completeDogTrainingSession", {
      dogId: firstDogId, sessionId: free.sessions[0],
    }),
    "invalid-argument"
  );
  await expectCode(
    () => call("completeDogTrainingSession", {
      dogId: firstDogId,
      sessionId: free.sessions[0],
      planCategory: free.category,
    }),
    "invalid-argument"
  );
  await expectCode(
    () => call("completeDogTrainingSession", {
      dogId: firstDogId,
      sessionId: free.sessions[0],
      planCategory: free.category,
      planId: "another_plan",
    }),
    "invalid-argument"
  );
  const trainingConsidering = await call("saveMyDogProfile", {
    requestId: "callable_training_considering_123",
    profile: profile(true),
  });
  await expectCode(
    () => call("completeDogTrainingSession", {
      dogId: trainingConsidering.dogId,
      sessionId: free.sessions[0],
      planCategory: free.category,
      planId: free.id,
    }),
    "permission-denied"
  );
  const paid = catalog.plans.find((plan) => !plan.isFree);
  assert.ok(paid);
  await expectCode(
    () => call("completeDogTrainingSession", {
      dogId: firstDogId,
      sessionId: paid.sessions[0],
      planCategory: paid.category,
      planId: paid.id,
    }),
    "permission-denied"
  );
  await expectCode(
    () => call("completeDogTrainingSession", {
      dogId: firstDogId,
      sessionId: "greetings_004",
      planCategory: "behavior",
      planId: "calm_greetings",
    }),
    "permission-denied"
  );
});

test("Premium allows paid training, and retry earns no further XP", async () => {
  const catalog = require("../lib/data/training_catalog.json");
  const paid = catalog.plans.find((plan) => !plan.isFree);
  await db.collection("users").doc(uid).collection("premium_status")
    .doc("my_dogs").set({
      isActive: true,
      expiresAt: admin.firestore.Timestamp.fromMillis(Date.now() + 60_000),
    });
  const payload = {
    dogId: firstDogId,
    sessionId: paid.sessions[0],
    planCategory: paid.category,
    planId: paid.id,
  };
  const first = await call("completeDogTrainingSession", payload);
  const retry = await call("completeDogTrainingSession", payload);
  assert.ok(first.xpGained > 0);
  assert.equal(retry.xpGained, 0);
  assert.equal(retry.newXp, first.newXp);
});

test("simultaneous completion requests award XP only once", async () => {
  const catalog = require("../lib/data/training_catalog.json");
  const free = catalog.plans.find((plan) => plan.isFree);
  await call("completeDogTrainingSession", {
    dogId: firstDogId, sessionId: free.sessions[0],
    planCategory: free.category, planId: free.id,
  });
  const payload = {
    dogId: firstDogId,
    sessionId: free.sessions[1],
    planCategory: free.category,
    planId: free.id,
  };
  const results = await Promise.all([
    call("completeDogTrainingSession", payload),
    call("completeDogTrainingSession", payload),
  ]);
  assert.equal(results.filter((result) => result.xpGained > 0).length, 1);
  assert.equal(results.filter((result) => result.xpGained === 0).length, 1);
  const dog = await db.collection("users").doc(uid).collection("dogs")
    .doc(firstDogId).get();
  assert.equal(dog.data().completedSessionIds.filter((id) => id === payload.sessionId).length, 1);
});

test("new Premium days cannot skip earlier sessions", async () => {
  await db.collection("users").doc(uid).collection("premium_status")
    .doc("my_dogs").set({
      isActive: true,
      expiresAt: admin.firestore.Timestamp.fromMillis(Date.now() + 60_000),
    });
  const payload = (sessionId) => ({
    dogId: firstDogId,
    sessionId,
    planCategory: "behavior",
    planId: "calm_greetings",
  });
  await expectCode(
    () => call("completeDogTrainingSession", payload("greetings_004")),
    "failed-precondition"
  );
  for (const sessionId of ["greetings_001", "greetings_002", "greetings_003"]) {
    await call("completeDogTrainingSession", payload(sessionId));
  }
  const fourth = await call("completeDogTrainingSession", payload("greetings_004"));
  assert.ok(fourth.xpGained > 0);
});

test("legacy out-of-order completion keeps XP and allows the missing day", async () => {
  const dogRef = db.collection("users").doc(uid).collection("dogs").doc(firstDogId);
  const snapshot = (await dogRef.get()).data();
  const oldIds = [...snapshot.completedSessionIds, "separation_001", "separation_003"];
  // Emulate a previously saved production document, not a new client write.
  await dogRef.update({completedSessionIds: oldIds});
  const payload = (sessionId) => ({
    dogId: firstDogId, sessionId, planCategory: "anxiety",
    planId: "separation_anxiety_intro",
  });
  const replay = await call("completeDogTrainingSession", payload("separation_003"));
  assert.equal(replay.xpGained, 0);
  assert.equal(replay.newXp, snapshot.xp);
  const missing = await call("completeDogTrainingSession", payload("separation_002"));
  assert.ok(missing.xpGained > 0);
  const fourth = await call("completeDogTrainingSession", payload("separation_004"));
  assert.ok(fourth.xpGained > 0);
  const saved = (await dogRef.get()).data();
  for (const id of oldIds) assert.ok(saved.completedSessionIds.includes(id));
});
