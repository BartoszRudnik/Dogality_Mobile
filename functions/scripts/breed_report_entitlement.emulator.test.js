const test = require("node:test");
const assert = require("node:assert/strict");
const crypto = require("node:crypto");
const admin = require("firebase-admin");
const {
  completeBreedReportReservation,
  finishReservedBreedReport,
  refundBreedReportReservation,
  reserveBreedReportCredit,
} = require("../lib/breed_report_entitlement");

const projectId = "demo-dogality-breed-report-entitlement";
admin.initializeApp({projectId});
const db = admin.firestore();

test.after(async () => admin.app().delete());

async function subject(credits) {
  const uid = crypto.randomUUID();
  const userRef = db.collection("users").doc(uid);
  await userRef.set({wallet: {report_credits: credits}});
  const unlockedRef = userRef.collection("unlocked_reports").doc("maltese");
  return {
    userRef,
    unlockedRef,
    request: {
      db, userRef, unlockedRef, breedId: "maltese", breedName: "Maltese",
      reportId: "maltese", isPersonalized: false,
      profileVersion: null, locale: "en",
    },
  };
}

test("v2 cache never gives another user a free entitlement", async () => {
  await db.collection("breed_reports").doc("maltese__v2").set({
    contentVersion: 2, markdown: "## Cached paid content",
  });
  const first = await subject(1);
  const second = await subject(0);

  const reserved = await reserveBreedReportCredit(first.request);
  assert.equal(reserved.kind, "reserved");
  await completeBreedReportReservation({
    db, unlockedRef: first.unlockedRef,
    generationToken: reserved.generationToken,
    data: {status: "ready", contentVersion: 2, markdown: "## Cached paid content"},
  });
  assert.equal((await first.userRef.get()).data().wallet.report_credits, 0);
  assert.equal((await first.unlockedRef.get()).exists, true);
  await assert.rejects(
    () => reserveBreedReportCredit(second.request),
    (error) => error.code === "resource-exhausted",
  );
  assert.equal((await second.unlockedRef.get()).exists, false);

  const again = await reserveBreedReportCredit(first.request);
  assert.equal(again.kind, "cached");
  assert.equal((await first.userRef.get()).data().wallet.report_credits, 0);
});

test("legacy entitlement is returned without consuming another credit", async () => {
  const owner = await subject(0);
  await owner.unlockedRef.set({markdown: "# Older report", breedId: "maltese"});
  const cached = await reserveBreedReportCredit(owner.request);
  assert.equal(cached.kind, "cached");
  assert.equal(cached.markdown, "# Older report");

  const translated = await reserveBreedReportCredit({...owner.request, locale: "pl"});
  assert.equal(translated.kind, "existing");
  assert.equal((await owner.userRef.get()).data().wallet.report_credits, 0);
});

test("AI failure refunds a reserved credit once and removes placeholder", async () => {
  const owner = await subject(1);
  const reserved = await reserveBreedReportCredit(owner.request);
  assert.equal(reserved.kind, "reserved");
  assert.equal((await owner.userRef.get()).data().wallet.report_credits, 0);
  assert.equal((await owner.unlockedRef.get()).data().status, "generating");

  await assert.rejects(
    () => finishReservedBreedReport({
      db, userRef: owner.userRef, unlockedRef: owner.unlockedRef,
      generationToken: reserved.generationToken,
      action: async () => {
        throw new Error("AI unavailable");
      },
    }),
    /AI unavailable/,
  );
  await refundBreedReportReservation({
    db, userRef: owner.userRef, unlockedRef: owner.unlockedRef,
    generationToken: reserved.generationToken,
  });
  assert.equal((await owner.userRef.get()).data().wallet.report_credits, 1);
  assert.equal((await owner.unlockedRef.get()).exists, false);
});

test("successful cache reuse completes the entitlement without another AI call", async () => {
  const owner = await subject(1);
  const reserved = await reserveBreedReportCredit(owner.request);
  let calls = 0;
  const result = await finishReservedBreedReport({
    db, userRef: owner.userRef, unlockedRef: owner.unlockedRef,
    generationToken: reserved.generationToken,
    action: async () => {
      calls++;
      return {
        data: {status: "ready", contentVersion: 2, markdown: "## Paid"},
        result: {source: "cache"},
      };
    },
  });
  assert.deepEqual(result, {source: "cache"});
  assert.equal(calls, 1);
  assert.equal((await owner.userRef.get()).data().wallet.report_credits, 0);
  const repeated = await reserveBreedReportCredit(owner.request);
  assert.equal(repeated.kind, "cached");
  assert.equal(calls, 1);
  assert.equal((await owner.userRef.get()).data().wallet.report_credits, 0);
});

test("simultaneous requests reserve at most one credit", async () => {
  const owner = await subject(1);
  const outcomes = await Promise.all([
    reserveBreedReportCredit(owner.request),
    reserveBreedReportCredit(owner.request),
  ]);
  assert.deepEqual(outcomes.map((item) => item.kind).sort(), ["existing", "reserved"]);
  assert.equal((await owner.userRef.get()).data().wallet.report_credits, 0);
  const reserved = outcomes.find((item) => item.kind === "reserved");
  await refundBreedReportReservation({
    db, userRef: owner.userRef, unlockedRef: owner.unlockedRef,
    generationToken: reserved.generationToken,
  });
});

test("a generating placeholder cannot be read as a completed entitlement", async () => {
  const owner = await subject(1);
  const first = await reserveBreedReportCredit(owner.request);
  assert.equal(first.kind, "reserved");
  await owner.unlockedRef.update({markdown: "## Incomplete cache copy"});
  const retry = await reserveBreedReportCredit(owner.request);
  assert.equal(retry.kind, "existing");
  assert.equal((await owner.userRef.get()).data().wallet.report_credits, 0);
  await refundBreedReportReservation({
    db, userRef: owner.userRef, unlockedRef: owner.unlockedRef,
    generationToken: first.generationToken,
  });
});

test("a timed-out generation can be retried without losing a second credit", async () => {
  const owner = await subject(1);
  const first = await reserveBreedReportCredit(owner.request);
  assert.equal(first.kind, "reserved");
  await owner.unlockedRef.update({
    reservedAt: admin.firestore.Timestamp.fromMillis(Date.now() - 180_000),
  });

  const retry = await reserveBreedReportCredit(owner.request);
  assert.equal(retry.kind, "reserved");
  assert.notEqual(retry.generationToken, first.generationToken);
  assert.equal((await owner.userRef.get()).data().wallet.report_credits, 0);
  await assert.rejects(
    () => completeBreedReportReservation({
      db, unlockedRef: owner.unlockedRef,
      generationToken: first.generationToken,
      data: {status: "ready", markdown: "Outdated"},
    }),
    (error) => error.code === "aborted",
  );
  await refundBreedReportReservation({
    db, userRef: owner.userRef, unlockedRef: owner.unlockedRef,
    generationToken: retry.generationToken,
  });
  assert.equal((await owner.userRef.get()).data().wallet.report_credits, 1);
});
