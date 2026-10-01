import catalog from "./data/training_catalog.json";

export type ApprovedTrainingSession = {
  planId: string;
  category: string;
  isFree: boolean;
  sessionId: string;
  prerequisiteIds: string[];
};

export const TRAINING_CATALOG_VERSION = catalog.version;

const sessions = new Map<string, ApprovedTrainingSession>();
for (const plan of catalog.plans) {
  for (const [index, sessionId] of plan.sessions.entries()) {
    if (sessions.has(sessionId)) {
      throw new Error(`Duplicate training session ID: ${sessionId}`);
    }
    sessions.set(sessionId, {
      planId: plan.id,
      category: plan.category,
      isFree: plan.isFree,
      sessionId,
      prerequisiteIds: plan.sessions.slice(0, index),
    });
  }
}

/** Unknown IDs and mismatched plan/category claims never authorize progress. */
export function approvedTrainingSession(
  sessionId: string,
  planCategory: string,
  planId?: string
): ApprovedTrainingSession | null {
  const session = sessions.get(sessionId);
  if (!session || session.category !== planCategory) return null;
  if (planId !== undefined && session.planId !== planId) return null;
  return session;
}

/** Only RevenueCat-webhook-confirmed, unexpired subscriptions grant access. */
export function hasConfirmedDogPremium(
  status: {isActive?: unknown; expiresAt?: unknown} | undefined,
  nowMs: number
): boolean {
  if (status?.isActive !== true) return false;
  const expiry = status.expiresAt;
  if (!expiry || typeof expiry !== "object" || !("toMillis" in expiry)) {
    return false;
  }
  const toMillis = (expiry as {toMillis?: unknown}).toMillis;
  return typeof toMillis === "function" &&
    Number((toMillis as () => number).call(expiry)) > nowMs;
}
