export type FamilyQuizMutableStatus =
  | "active"
  | "expired"
  | "closed";

/**
 * Classifies whether a Family Quiz session may still be mutated.
 *
 * @param options Persisted status, deadline, and current time.
 * @return Active, expired, or closed lifecycle state.
 */
export function familyQuizMutableStatus({
  status,
  expiresAtMillis,
  nowMillis,
}: {
  status: string;
  expiresAtMillis: number;
  nowMillis: number;
}): FamilyQuizMutableStatus {
  if (status === "expired" || expiresAtMillis <= nowMillis) return "expired";
  if (status === "lobby" || status === "in_progress") return "active";
  return "closed";
}
