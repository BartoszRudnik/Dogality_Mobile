const fs = require("node:fs");
const path = require("node:path");
const test = require("node:test");
const assert = require("node:assert/strict");

const {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} = require("@firebase/rules-unit-testing");
const {
  doc,
  collection,
  deleteDoc,
  getDoc,
  getDocs,
  query,
  orderBy,
  serverTimestamp,
  setDoc,
  updateDoc,
} = require("firebase/firestore");

const projectId = "demo-dogality-dog-rules";
const dogPath = "users/owner-a/dogs/dog-123456";
let environment;

test.before(async () => {
  const [host, port] = String(process.env.FIRESTORE_EMULATOR_HOST).split(":");
  environment = await initializeTestEnvironment({
    projectId,
    firestore: {
      host,
      port: Number(port),
      rules: fs.readFileSync(path.resolve(__dirname, "../../firestore.rules"), "utf8"),
    },
  });
});

test.after(async () => environment.cleanup());

test.beforeEach(async () => {
  await environment.clearFirestore();
  await environment.withSecurityRulesDisabled(async (context) => {
    await setDoc(doc(context.firestore(), dogPath), {
      userId: "owner-a",
      breedId: "breed-1",
      breedName: "Breed",
      name: "Luna",
      isConsidering: true,
      xp: 0,
      completedSessionIds: [],
      createdAt: new Date("2026-01-01T00:00:00Z"),
    });
  });
});

test("only the owner reads a dog profile", async () => {
  const owner = environment.authenticatedContext("owner-a").firestore();
  const outsider = environment.authenticatedContext("owner-b").firestore();
  await assertSucceeds(getDoc(doc(owner, dogPath)));
  await assertFails(getDoc(doc(outsider, dogPath)));
  await assertFails(getDoc(doc(environment.unauthenticatedContext().firestore(), dogPath)));
});

test("the 1.13 history/list query remains readable only by the owner", async () => {
  const owner = environment.authenticatedContext("owner-a").firestore();
  const outsider = environment.authenticatedContext("owner-b").firestore();
  const result = await assertSucceeds(getDocs(query(
    collection(owner, "users/owner-a/dogs"), orderBy("createdAt", "desc"),
  )));
  assert.equal(result.size, 1);
  await assertFails(getDocs(collection(outsider, "users/owner-a/dogs")));
});

test("a client cannot create a dog, even with zero XP", async () => {
  const owner = environment.authenticatedContext("owner-a").firestore();
  await assertFails(setDoc(doc(owner, "users/owner-a/dogs/second-dog"), {
    userId: "owner-a",
    breedId: "breed-1",
    name: "Max",
    isConsidering: false,
    xp: 0,
    completedSessionIds: [],
  }));
});

test("a client cannot convert Considering or forge training progress", async () => {
  const owner = environment.authenticatedContext("owner-a").firestore();
  await assertFails(updateDoc(doc(owner, dogPath), {isConsidering: false}));
  await assertFails(updateDoc(doc(owner, dogPath), {xp: 9999}));
  await assertFails(updateDoc(doc(owner, dogPath), {
    completedSessionIds: ["forged-session"],
  }));
  await assertFails(updateDoc(doc(owner, dogPath), {name: "Changed directly"}));
});

test("a client cannot grant Premium or forge profile request bookkeeping", async () => {
  const owner = environment.authenticatedContext("owner-a").firestore();
  await assertFails(setDoc(doc(owner, "users/owner-a/premium_status/my_dogs"), {
    isActive: true,
  }));
  await assertFails(setDoc(doc(owner, "users/owner-a/dog_profile_requests/request-123456"), {
    dogId: "dog-123456",
  }));
  await assertFails(setDoc(doc(owner, "users/owner-a/dog_profile_control/write_lock"), {
    version: 1,
  }));
});

test("an owner can delete their dog but another user cannot", async () => {
  const owner = environment.authenticatedContext("owner-a").firestore();
  const outsider = environment.authenticatedContext("owner-b").firestore();
  await assertFails(deleteDoc(doc(outsider, dogPath)));
  await assertSucceeds(deleteDoc(doc(owner, dogPath)));
});

test("owner may update only the expected profile photo metadata", async () => {
  const owner = environment.authenticatedContext("owner-a").firestore();
  const outsider = environment.authenticatedContext("owner-b").firestore();
  const photo = {
    photoUrl: "https://example.test/profile.jpg",
    photoPath: "users/owner-a/dogs/dog-123456/profile.jpg",
    updatedAt: serverTimestamp(),
  };
  await assertSucceeds(updateDoc(doc(owner, dogPath), photo));
  await assertFails(updateDoc(doc(outsider, dogPath), photo));
  await assertFails(updateDoc(doc(owner, dogPath), {
    photoUrl: "https://example.test/other.jpg",
    photoPath: "users/someone-else/dogs/dog-123456/profile.jpg",
    updatedAt: serverTimestamp(),
  }));
  await assertFails(updateDoc(doc(owner, dogPath), {...photo, xp: 999}));
  await assertFails(updateDoc(doc(owner, dogPath), {...photo, userId: "owner-b"}));
  await assertFails(updateDoc(doc(owner, dogPath), {...photo, photoUrl: 123}));
  await assertFails(updateDoc(doc(owner, dogPath), {...photo, photoUrl: "x".repeat(2049)}));
  await assertFails(updateDoc(doc(owner, dogPath), {...photo, updatedAt: new Date(0)}));
});
