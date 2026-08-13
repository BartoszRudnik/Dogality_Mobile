const test = require("node:test");
const assert = require("node:assert/strict");

const {
  canAccessFamilyAddendum,
  familyAddendumUnlockAction,
} = require("../lib/family_decision_addendum_access");

test("a cache without a completed purchase still requires a reservation", () => {
  assert.equal(
    familyAddendumUnlockAction({
      hasCallerEntitlement: false,
      hasCompletedPurchase: false,
      hasActiveReservation: false,
    }),
    "reserve_purchase",
  );
});

test("a person outside the session cannot access an addendum", () => {
  assert.equal(
    canAccessFamilyAddendum({
      isSessionParticipant: false,
      hasEntitlement: true,
    }),
    false,
  );
});

test("an already entitled participant is never charged again", () => {
  assert.equal(
    familyAddendumUnlockAction({
      hasCallerEntitlement: true,
      hasCompletedPurchase: true,
      hasActiveReservation: false,
    }),
    "return_entitlement",
  );
});

test("a completed family purchase grants another participant for free", () => {
  assert.equal(
    familyAddendumUnlockAction({
      hasCallerEntitlement: false,
      hasCompletedPurchase: true,
      hasActiveReservation: false,
    }),
    "grant_completed_purchase",
  );
});

test("a concurrent unlock waits instead of consuming a second credit", () => {
  assert.equal(
    familyAddendumUnlockAction({
      hasCallerEntitlement: false,
      hasCompletedPurchase: false,
      hasActiveReservation: true,
    }),
    "wait_for_generation",
  );
});
