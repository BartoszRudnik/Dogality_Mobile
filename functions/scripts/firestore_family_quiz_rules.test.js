const fs = require("node:fs");
const path = require("node:path");
const test = require("node:test");

const {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} = require("@firebase/rules-unit-testing");
const {doc, getDoc, setDoc} = require("firebase/firestore");

const projectId = "demo-dogality-family-quiz-rules";
let environment;

test.before(async () => {
  const [host, port] = String(process.env.FIRESTORE_EMULATOR_HOST).split(":");
  environment = await initializeTestEnvironment({
    projectId,
    firestore: {
      host,
      port: Number(port),
      rules: fs.readFileSync(
        path.resolve(__dirname, "../../firestore.rules"),
        "utf8",
      ),
    },
  });
});

test.after(async () => {
  await environment.cleanup();
});

test.beforeEach(async () => {
  await environment.clearFirestore();
  await environment.withSecurityRulesDisabled(async (context) => {
    const firestore = context.firestore();
    await setDoc(doc(firestore, "family_quiz_sessions/session-1"), {
      participantUids: ["member-a", "member-b"],
      status: "in_progress",
    });
    await setDoc(
      doc(
        firestore,
        "family_quiz_sessions/session-1/private_participants/member-a",
      ),
      {uid: "member-a", answers: {kids: true}},
    );
    await setDoc(
      doc(
        firestore,
        "users/member-a/unlocked_family_addenda/session-1_breed-1",
      ),
      {markdown: "private family plan"},
    );
    await setDoc(doc(firestore, "breed_reports/maltese__v2"), {
      contentVersion: 2,
      markdown: "shared cached report",
    });
    await setDoc(doc(firestore, "users/member-a/unlocked_reports/maltese"), {
      contentVersion: 2,
      markdown: "member-a report",
    });
  });
});

test("only a session participant can read the public Family Quiz", async () => {
  const member = environment.authenticatedContext("member-a").firestore();
  const outsider = environment.authenticatedContext("outsider").firestore();

  await assertSucceeds(
    getDoc(doc(member, "family_quiz_sessions/session-1")),
  );
  await assertFails(
    getDoc(doc(outsider, "family_quiz_sessions/session-1")),
  );
});

test("raw participant answers remain server-only", async () => {
  const member = environment.authenticatedContext("member-a").firestore();

  await assertFails(
    getDoc(
      doc(
        member,
        "family_quiz_sessions/session-1/private_participants/member-a",
      ),
    ),
  );
});

test("a Family Addendum entitlement is readable only by its owner", async () => {
  const owner = environment.authenticatedContext("member-a").firestore();
  const otherMember = environment.authenticatedContext("member-b").firestore();
  const entitlementPath =
    "users/member-a/unlocked_family_addenda/session-1_breed-1";

  await assertSucceeds(getDoc(doc(owner, entitlementPath)));
  await assertFails(getDoc(doc(otherMember, entitlementPath)));
});

test("clients cannot mint Family Addendum entitlements", async () => {
  const owner = environment.authenticatedContext("member-a").firestore();

  await assertFails(
    setDoc(
      doc(
        owner,
        "users/member-a/unlocked_family_addenda/session-1_breed-2",
      ),
      {markdown: "forged"},
    ),
  );
});

test("shared breed-report cache never grants a paid report", async () => {
  const owner = environment.authenticatedContext("member-a").firestore();
  const outsider = environment.authenticatedContext("member-b").firestore();

  await assertFails(getDoc(doc(owner, "breed_reports/maltese__v2")));
  await assertFails(getDoc(doc(outsider, "breed_reports/maltese__v2")));
  await assertSucceeds(getDoc(doc(owner, "users/member-a/unlocked_reports/maltese")));
  await assertFails(getDoc(doc(outsider, "users/member-a/unlocked_reports/maltese")));
});
