const test = require("node:test");
const assert = require("node:assert/strict");
const admin = require("firebase-admin");
const {
  parseSaveDogRequest,
  saveDogProfile,
} = require("../lib/dog_profile_service");

const projectId = "demo-dogality-dog-access";
admin.initializeApp({projectId});
const db = admin.firestore();
let nextUser = 0;

test.after(async () => admin.app().delete());

async function user() {
  const uid = `dog-access-user-${++nextUser}`;
  await db.collection("users").doc(uid).set({createdAt: admin.firestore.Timestamp.now()});
  return uid;
}

function request(requestId, isConsidering = false, dogId = null, overrides = {}) {
  return parseSaveDogRequest({
    requestId,
    dogId,
    profile: {
      breedId: "breed-1",
      breedName: "Breed",
      name: "Luna",
      breedImageEndpointUrl: "",
      birthDateMs: null,
      approximateAge: null,
      matchPercent: null,
      quizSessionId: null,
      trainingFocus: "recall",
      isConsidering,
      ownerExperience: "some",
      dailyTrainingMinutes: 10,
      homeEnvironment: "apartment",
      ...overrides,
    },
  });
}

async function expectPremiumRequired(action) {
  await assert.rejects(action, (error) =>
    String(error.code).includes("failed-precondition")
  );
}

test("first owned dog is free; retry after lost response does not create another", async () => {
  const uid = await user();
  const payload = request("first_dog_12345");
  const first = await saveDogProfile(db, uid, payload);
  const retry = await saveDogProfile(db, uid, payload);
  const docs = await db.collection("users").doc(uid).collection("dogs").get();
  assert.equal(first.dogId, retry.dogId);
  assert.equal(retry.replayed, true);
  assert.equal(docs.size, 1);
  assert.equal(docs.docs[0].data().xp, 0);
});

test("second owned dog and considering conversion require confirmed Premium", async () => {
  const uid = await user();
  await saveDogProfile(db, uid, request("owned_first_123"));
  await expectPremiumRequired(() =>
    saveDogProfile(db, uid, request("owned_second_123"))
  );
  const considering = await saveDogProfile(
    db, uid, request("considering_123", true)
  );
  await expectPremiumRequired(() =>
    saveDogProfile(db, uid, request("convert_12345", false, considering.dogId))
  );
  const profile = await db.collection("users").doc(uid)
    .collection("dogs").doc(considering.dogId).get();
  assert.equal(profile.data().isConsidering, true);
});

test("active Premium permits another dog, expired Premium does not", async () => {
  const uid = await user();
  await saveDogProfile(db, uid, request("owned_first_456"));
  const premiumRef = db.collection("users").doc(uid)
    .collection("premium_status").doc("my_dogs");
  await premiumRef.set({
    isActive: true,
    expiresAt: admin.firestore.Timestamp.fromMillis(Date.now() + 60_000),
  });
  await saveDogProfile(db, uid, request("owned_second_456"));
  await premiumRef.set({
    isActive: true,
    expiresAt: admin.firestore.Timestamp.fromMillis(Date.now() - 60_000),
  });
  await expectPremiumRequired(() =>
    saveDogProfile(db, uid, request("owned_third_456"))
  );
});

test("two concurrent requests cannot both claim the free dog slot", async () => {
  const uid = await user();
  const results = await Promise.allSettled([
    saveDogProfile(db, uid, request("concurrent_dog_a")),
    saveDogProfile(db, uid, request("concurrent_dog_b")),
  ]);
  assert.equal(results.filter((item) => item.status === "fulfilled").length, 1);
  assert.equal(results.filter((item) => item.status === "rejected").length, 1);
  const docs = await db.collection("users").doc(uid).collection("dogs").get();
  assert.equal(docs.size, 1);
});

test("two concurrent retries with one request ID create only one dog", async () => {
  const uid = await user();
  const payload = request("same_request_parallel_123");
  const results = await Promise.all([
    saveDogProfile(db, uid, payload),
    saveDogProfile(db, uid, payload),
  ]);
  assert.equal(results[0].dogId, results[1].dogId);
  assert.equal(results.filter((result) => result.replayed).length, 1);
  const dogs = await db.collection("users").doc(uid).collection("dogs").get();
  assert.equal(dogs.size, 1);
});

test("editing an owned profile preserves backend progress without Premium", async () => {
  const uid = await user();
  const first = await saveDogProfile(db, uid, request("edit_first_1234"));
  const dogRef = db.collection("users").doc(uid).collection("dogs").doc(first.dogId);
  await dogRef.update({xp: 50, completedSessionIds: ["recall_001"]});
  await saveDogProfile(
    db, uid, request("edit_second_123", false, first.dogId, {name: "Luna II"})
  );
  const edited = (await dogRef.get()).data();
  assert.equal(edited.name, "Luna II");
  assert.equal(edited.xp, 50);
  assert.deepEqual(edited.completedSessionIds, ["recall_001"]);
});

test("caller cannot submit ownership or progress fields", () => {
  const valid = request("invalid_extra_123");
  assert.equal(valid.profile.isConsidering, false);
  assert.throws(() => parseSaveDogRequest({
    requestId: "invalid_extra_123",
    profile: {isConsidering: false, userId: "someone-else", xp: 9999},
  }));
});
