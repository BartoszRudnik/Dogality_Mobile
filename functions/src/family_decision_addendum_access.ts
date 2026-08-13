/**
 * A shared session cache only avoids a repeated AI call. It never authorizes
 * access for another buyer: every buyer needs their own entitlement first.
 */
export function requiresFamilyAddendumPurchase({
  hasCallerEntitlement,
  hasSharedCache,
}: {
  hasCallerEntitlement: boolean;
  hasSharedCache: boolean;
}): boolean {
  // `hasSharedCache` is purposefully not used for authorization.
  void hasSharedCache;
  return !hasCallerEntitlement;
}

export function canAccessFamilyAddendum({
  isSessionParticipant,
  hasEntitlement,
}: {
  isSessionParticipant: boolean;
  hasEntitlement: boolean;
}): boolean {
  return isSessionParticipant && hasEntitlement;
}
