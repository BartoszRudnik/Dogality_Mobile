export type FamilyAddendumUnlockAction =
  | "return_entitlement"
  | "grant_completed_purchase"
  | "wait_for_generation"
  | "reserve_purchase";

/**
 * Chooses the only allowed next step for a Family Addendum unlock.
 *
 * A cached AI response is deliberately absent from this decision. Content is
 * not proof of purchase. Only a caller entitlement or a completed, session-
 * level purchase can grant access without consuming another credit.
 *
 * @param options Current entitlement and session purchase state.
 * @return The atomic action the backend should perform next.
 */
export function familyAddendumUnlockAction({
  hasCallerEntitlement,
  hasCompletedPurchase,
  hasActiveReservation,
}: {
  hasCallerEntitlement: boolean;
  hasCompletedPurchase: boolean;
  hasActiveReservation: boolean;
}): FamilyAddendumUnlockAction {
  if (hasCallerEntitlement) return "return_entitlement";
  if (hasCompletedPurchase) return "grant_completed_purchase";
  if (hasActiveReservation) return "wait_for_generation";
  return "reserve_purchase";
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
