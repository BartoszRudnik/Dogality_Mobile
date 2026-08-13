const test = require("node:test");
const assert = require("node:assert/strict");

const {
  canAccessFamilyAddendum,
  requiresFamilyAddendumPurchase,
} = require("../lib/family_decision_addendum_access");

test("a shared family addendum cache never authorizes a buyer", () => {
  assert.equal(
    requiresFamilyAddendumPurchase({
      hasCallerEntitlement: false,
      hasSharedCache: true,
    }),
    true,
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
    requiresFamilyAddendumPurchase({
      hasCallerEntitlement: true,
      hasSharedCache: true,
    }),
    false,
  );
});
