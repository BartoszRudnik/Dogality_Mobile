import * as crypto from "crypto";
import * as admin from "firebase-admin";
import * as logger from "firebase-functions/logger";
import {defineSecret} from "firebase-functions/params";
import {onCall, onRequest, HttpsError} from "firebase-functions/v2/https";
import {onSchedule} from "firebase-functions/v2/scheduler";
import {GoogleGenerativeAI} from "@google/generative-ai";
import breedsData from "./data/breeds_data.json";
import {familyQuizClimatePenalty} from "./family_quiz_climate";
import {
  canAccessFamilyAddendum,
  familyAddendumUnlockAction,
} from "./family_decision_addendum_access";
import {
  familyQuizExpectedQuestionIds,
  familyQuizHouseholdQuestionIds,
  familyQuizPreferenceQuestionIds,
  hasExpectedFamilyQuizAnswers,
} from "./family_quiz_question_sets";
import {
  familyQuizAnswersFromRequest,
  familyQuizProgressIndex,
  storedFamilyQuizProgressIndex,
} from "./family_quiz_progress";
import {familyQuizMutableStatus} from "./family_quiz_lifecycle";
import {
  parseSaveDogRequest,
  saveDogProfile as saveDogProfileForUser,
} from "./dog_profile_service";
import {approvedTrainingSession, hasConfirmedDogPremium} from "./training_catalog";
import {
  defaultContentLocale,
  firstAvailableMarkdown,
  localizedCacheId,
  localizedMarkdownFields,
  markdownForLocale,
  parseContentLocale,
  SupportedContentLocale,
} from "./localized_content";

admin.initializeApp();
const db = admin.firestore();
const bucket = admin.storage().bucket();

const geminiApiKey = defineSecret("GEMINI_API_KEY");
const rcWebhookSecret = defineSecret("RC_WEBHOOK_SECRET");

function thirtyDaysFromNow(): admin.firestore.Timestamp {
  const date = new Date();
  date.setDate(date.getDate() + 30);
  return admin.firestore.Timestamp.fromDate(date);
}

function creditsForProductId(productId: string): number {
  switch (productId) {
  case "com.rudnik.dogality.starter":
    return 1;
  case "com.rudnik.dogality.decision":
    return 5;
  default:
    return 0;
  }
}

function isMyDogsPremiumProduct(productId: string): boolean {
  return productId === "com.rudnik.dogality.subscription.premium.monthly" ||
    productId === "com.rudnik.dogality.subscription.premium.annually";
}

function trainingScoreKey(category: string): string | null {
  switch (category) {
  case "leash":
  case "walking":
    return "leash";
  case "recall":
    return "recall";
  case "focus":
  case "confidence":
    return "focus";
  case "calm":
  case "behavior":
  case "anxiety":
  case "barking":
    return "calm";
  case "obedience":
    return "impulse";
  default:
    return null;
  }
}

function utcDayKey(date: Date): string {
  return date.toISOString().slice(0, 10);
}

function dogLevelForXp(xp: number): number {
  if (xp < 50) return 0;
  if (xp < 150) return 1;
  if (xp < 350) return 2;
  if (xp < 700) return 3;
  if (xp < 1200) return 4;
  return 5;
}

export const saveMyDogProfile = onCall(
  {enforceAppCheck: true},
  async (request) => {
    const userId = request.auth?.uid;
    if (!userId) {
      throw new HttpsError("unauthenticated", "User must be logged in.");
    }
    return saveDogProfileForUser(db, userId, parseSaveDogRequest(request.data));
  },
);

export const completeDogTrainingSession = onCall(
  {enforceAppCheck: true},
  async (request) => {
    const userId = request.auth?.uid;
    const {dogId, sessionId, planCategory, planId} = request.data ?? {};

    if (!userId) {
      throw new HttpsError("unauthenticated", "User must be logged in.");
    }
    if (
      typeof dogId !== "string" ||
      typeof sessionId !== "string" ||
      typeof planCategory !== "string" ||
      dogId.length === 0 ||
      dogId.length > 128 ||
      sessionId.length === 0 ||
      sessionId.length > 128 ||
      (planId !== undefined &&
        (typeof planId !== "string" || planId.length === 0 || planId.length > 128))
    ) {
      throw new HttpsError("invalid-argument", "Invalid training session.");
    }

    // Older clients send only category. The approved catalog still determines
    // the actual plan, session membership, category, and Premium requirement.
    const approved = approvedTrainingSession(sessionId, planCategory, planId);
    const scoreKey = approved && trainingScoreKey(approved.category);
    if (!approved || !scoreKey) {
      throw new HttpsError("invalid-argument", "Unknown training session or plan.");
    }

    const dogRef = db.collection("users").doc(userId).collection("dogs").doc(dogId);

    return db.runTransaction(async (transaction) => {
      const dogSnapshot = await transaction.get(dogRef);
      if (!dogSnapshot.exists) {
        throw new HttpsError("not-found", "Dog profile was not found.");
      }

      const dog = dogSnapshot.data();
      if (!dog) {
        throw new HttpsError("data-loss", "Dog profile data is unavailable.");
      }
      if (dog.userId !== userId || dog.isConsidering === true) {
        throw new HttpsError("permission-denied", "Training is unavailable for this profile.");
      }
      const completedSessionIds = Array.isArray(dog.completedSessionIds) ?
        dog.completedSessionIds.filter((id): id is string => typeof id === "string") :
        [];
      const oldXp = Number(dog.xp || 0);
      const oldLevel = dogLevelForXp(oldXp);

      if (completedSessionIds.includes(sessionId)) {
        return {
          xpGained: 0,
          newStreak: Number(dog.currentStreak || 0),
          newXp: oldXp,
          leveledUp: false,
          scoreKey: null,
          newScore: null,
        };
      }

      if (!approved.isFree) {
        const premiumRef = db.collection("users").doc(userId)
          .collection("premium_status").doc("my_dogs");
        const premium = await transaction.get(premiumRef);
        if (!hasConfirmedDogPremium(premium.data(), Date.now())) {
          throw new HttpsError(
            "permission-denied",
            "An active Premium subscription is required for this session.",
            {reason: "premium_required"}
          );
        }
      }

      const today = utcDayKey(new Date());
      const yesterday = utcDayKey(new Date(Date.now() - 24 * 60 * 60 * 1000));
      const lastSessionDate = typeof dog.lastSessionDate === "string" ? dog.lastSessionDate : null;
      const currentStreak = Number(dog.currentStreak || 0);
      const newStreak =
        lastSessionDate === today ?
          currentStreak :
          lastSessionDate === yesterday ?
            currentStreak + 1 :
            1;
      const xpGained = 10 + (newStreak >= 3 ? 5 : 0);
      const newXp = oldXp + xpGained;
      const scores = dog.behaviorScores && typeof dog.behaviorScores === "object" ?
        dog.behaviorScores as Record<string, unknown> :
        {};
      const newScore = Math.min(100, Number(scores[scoreKey] || 0) + 8);
      const newLevel = dogLevelForXp(newXp);

      transaction.update(dogRef, {
        completedSessionIds: admin.firestore.FieldValue.arrayUnion(sessionId),
        currentStreak: newStreak,
        longestStreak: Math.max(Number(dog.longestStreak || 0), newStreak),
        lastSessionDate: today,
        xp: newXp,
        [`behaviorScores.${scoreKey}`]: newScore,
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      });

      return {
        xpGained,
        newStreak,
        newXp,
        leveledUp: newLevel !== oldLevel,
        scoreKey,
        newScore,
      };
    });
  },
);

async function deleteUserStorage(uid: string): Promise<void> {
  const prefix = `users/${uid}/`;

  try {
    await bucket.deleteFiles({prefix});
  } catch (error) {
    logger.error("Failed to delete user storage.", {uid, prefix, error});
    throw new HttpsError("internal", "Failed to delete user storage.");
  }
}

async function deleteProcessedWebhookEvents(uid: string): Promise<number> {
  const batchSize = 450;
  let deletedCount = 0;

  while (true) {
    const snapshot = await db
      .collection("processed_webhook_events")
      .where("userId", "==", uid)
      .limit(batchSize)
      .get();

    if (snapshot.empty) {
      return deletedCount;
    }

    const batch = db.batch();
    for (const doc of snapshot.docs) {
      batch.delete(doc.ref);
    }
    await batch.commit();
    deletedCount += snapshot.size;

    if (snapshot.size < batchSize) {
      return deletedCount;
    }
  }
}

async function scrubFamilyAddendumAttribution(uid: string): Promise<number> {
  let scrubbedCount = 0;

  const scrubField = async ({
    collectionGroup,
    field,
    extraUpdates = {},
  }: {
    collectionGroup: string;
    field: string;
    extraUpdates?: FirebaseFirestore.UpdateData;
  }): Promise<void> => {
    while (true) {
      const snapshot = await db
        .collectionGroup(collectionGroup)
        .where(field, "==", uid)
        .limit(400)
        .get();
      if (snapshot.empty) return;

      const batch = db.batch();
      for (const document of snapshot.docs) {
        batch.update(document.ref, {
          [field]: admin.firestore.FieldValue.delete(),
          ...extraUpdates,
        });
      }
      await batch.commit();
      scrubbedCount += snapshot.size;
    }
  };

  await scrubField({
    collectionGroup: "family_decision_addenda",
    field: "purchasedBy",
  });
  await scrubField({
    collectionGroup: "family_decision_addenda",
    field: "reservedBy",
    extraUpdates: {
      state: "failed",
      generationToken: admin.firestore.FieldValue.delete(),
      reservedAt: admin.firestore.FieldValue.delete(),
    },
  });
  await scrubField({
    collectionGroup: "unlocked_family_addenda",
    field: "grantedBy",
  });

  return scrubbedCount;
}

async function removeUserFromFamilyQuizSessions(
  uid: string,
  sessionIds: string[]
): Promise<number> {
  let updatedSessions = 0;

  for (const sessionId of sessionIds) {
    const sessionRef = db.collection("family_quiz_sessions").doc(sessionId);
    const transactionResult = await db.runTransaction(async (tx) => {
      const sessionSnap = await tx.get(sessionRef);
      if (!sessionSnap.exists) {
        return {kind: "unchanged" as const};
      }

      const data = sessionSnap.data() as FamilyQuizSessionDoc | undefined;
      const participants = Array.isArray(data?.participants) ?
        data.participants :
        [];
      const participantUids = data ? participantUidsForSession(data) : [];
      const departingIndex = participantUids.indexOf(uid);

      if (departingIndex < 0) {
        return {kind: "unchanged" as const};
      }
      if (!data) {
        return {kind: "unchanged" as const};
      }

      const remainingParticipants = participants.filter(
        (_, index) => index !== departingIndex
      );
      const remainingParticipantUids = participantUids.filter(
        (_, index) => index !== departingIndex
      );

      if (remainingParticipants.length === 0) {
        for (const participantUid of participantUids) {
          tx.delete(familyQuizPrivateParticipantRef(sessionRef, participantUid));
        }
        tx.delete(sessionRef);
        return {kind: "deleted" as const};
      }

      const now = admin.firestore.Timestamp.now();
      const previousHostParticipantId = data?.hostParticipantId;
      const hostParticipantId = previousHostParticipantId && remainingParticipants.some(
        (participant) => participant.id === previousHostParticipantId
      ) ?
        previousHostParticipantId :
        remainingParticipants[0].id;
      // A completed result is a historical snapshot. Re-scoring after account
      // deletion could recreate someone else's private preferences, and cannot
      // work when the departing host supplied the shared household facts.
      const result = data?.result ?? null;
      const updatedData: FamilyQuizSessionDoc = {
        ...data,
        hostParticipantId,
        participants: remainingParticipants,
        participantUids: remainingParticipantUids,
        participantCount: remainingParticipants.length,
        result,
        updatedAt: now,
      };

      tx.update(sessionRef, {
        hostParticipantId,
        participants: remainingParticipants,
        participantUids: remainingParticipantUids,
        participantCount: remainingParticipants.length,
        result,
        updatedAt: now,
      });
      tx.delete(familyQuizPrivateParticipantRef(sessionRef, uid));

      return {kind: "updated" as const, data: updatedData};
    });

    if (transactionResult.kind === "deleted") {
      await db.recursiveDelete(sessionRef);
      updatedSessions++;
    } else if (transactionResult.kind === "updated") {
      await syncFamilyQuizSessionLookups({
        sessionId,
        data: transactionResult.data,
      });
      updatedSessions++;
    }
  }

  return updatedSessions;
}

export const deleteUserAccount = onCall(
  {enforceAppCheck: true, timeoutSeconds: 120},
  async (request) => {
    const uid = request.auth?.uid;

    if (!uid) {
      throw new HttpsError("unauthenticated", "User must be logged in.");
    }

    const userRef = db.collection("users").doc(uid);
    const purchasesRef = db.collection("purchases").doc(uid);

    const familyQuizSessionsSnap = await userRef
      .collection("familyQuizSessions")
      .get();
    const familyQuizSessionIds = familyQuizSessionsSnap.docs.map((doc) => doc.id);

    await deleteUserStorage(uid);

    const scrubbedFamilyAddendumFields =
      await scrubFamilyAddendumAttribution(uid);

    const [updatedFamilySessions, deletedWebhookEvents] = await Promise.all([
      removeUserFromFamilyQuizSessions(uid, familyQuizSessionIds),
      deleteProcessedWebhookEvents(uid),
    ]);

    await Promise.all([
      db.recursiveDelete(userRef),
      db.recursiveDelete(purchasesRef),
    ]);
    await admin.auth().deleteUser(uid);

    logger.info("User account deleted successfully.", {
      uid,
      familyQuizSessions: updatedFamilySessions,
      webhookEvents: deletedWebhookEvents,
      familyAddendumFields: scrubbedFamilyAddendumFields,
    });

    return {deleted: true};
  }
);


function getGeminiModel(apiKey: string, maxOutputTokens = 3000) {
  const genAI = new GoogleGenerativeAI(apiKey);
  return genAI.getGenerativeModel({
    model: "gemini-3.1-flash-lite",
    generationConfig: {temperature: 0.7, maxOutputTokens},
  });
}

const AI_INPUT_COST_PER_MILLION_USD = 0.25;
const AI_OUTPUT_COST_PER_MILLION_USD = 1.5;

function languageName(locale: SupportedContentLocale): string {
  switch (locale) {
  case "es":
    return "Spanish";
  case "fr":
    return "French";
  case "de":
    return "German";
  case "pl":
    return "Polish";
  case "en":
  default:
    return "English";
  }
}

function requestedContentLocale(value: unknown): SupportedContentLocale {
  const locale = parseContentLocale(value);
  if (locale) return locale;
  throw new HttpsError("invalid-argument", "Unsupported content locale.", {
    reason: "unsupported_locale",
  });
}

function logAiUsage({
  operation,
  locale,
  response,
  sourceLocale,
  contentType,
  cacheHit = false,
  userCreditConsumed = false,
}: {
  operation: "breed_report" | "comparison" | "family_addendum" | "translation";
  locale: SupportedContentLocale;
  response: {usageMetadata?: unknown};
  sourceLocale?: SupportedContentLocale;
  contentType?: "breed report" | "breed comparison" | "family decision addendum";
  cacheHit?: boolean;
  userCreditConsumed?: boolean;
}): void {
  const usage = response.usageMetadata as {
    promptTokenCount?: number;
    candidatesTokenCount?: number;
    totalTokenCount?: number;
    thoughtsTokenCount?: number;
  } | undefined;
  const inputTokens = usage?.promptTokenCount ?? 0;
  const outputTokens = usage?.candidatesTokenCount ?? 0;
  const thinkingTokens = usage?.thoughtsTokenCount ?? 0;
  const estimatedCostUsd =
    (inputTokens / 1000000) * AI_INPUT_COST_PER_MILLION_USD +
    ((outputTokens + thinkingTokens) / 1000000) * AI_OUTPUT_COST_PER_MILLION_USD;
  const reportType = operation === "translation" ?
    contentType === "breed comparison" ? "comparison" :
      contentType === "family decision addendum" ? "family_addendum" : "breed" :
    operation === "breed_report" ? "breed" :
      operation === "family_addendum" ? "family_addendum" : "comparison";

  // Never log report text or user answers. These dimensions are enough to
  // watch the cost impact of each newly requested language.
  logger.info("AI content generated", {
    metricEvent: "ai_usage",
    operation,
    reportType,
    locale,
    sourceLocale: sourceLocale || locale,
    inputTokens,
    outputTokens,
    thinkingTokens,
    totalTokens: usage?.totalTokenCount ?? inputTokens + outputTokens + thinkingTokens,
    estimatedCostUsd: Number(estimatedCostUsd.toFixed(6)),
    cacheHit,
    userCreditConsumed,
  });
}

// Emits the same cost dimensions for a cache response without pretending an
// AI request took place. Report text and quiz answers deliberately never
// enter the log payload.
function logAiCacheHit({
  operation,
  locale,
  source,
}: {
  operation: "breed_report" | "comparison" | "family_addendum";
  locale: SupportedContentLocale;
  source: string;
}): void {
  logger.info("AI content cache hit", {
    operation,
    locale,
    sourceLocale: locale,
    source,
    inputTokens: 0,
    outputTokens: 0,
    totalTokens: 0,
    estimatedCostUsd: 0,
    cacheHit: true,
    userCreditConsumed: false,
  });
}

const LOCALIZED_CONTENT_RESERVATION_TTL_MS = 5 * 60 * 1000;

function hasActiveLocaleReservation({
  reservation,
}: {
  reservation: unknown;
}): boolean {
  if (typeof reservation !== "object" || reservation === null) return false;
  const reservedAt = (reservation as {reservedAt?: unknown}).reservedAt;
  return reservedAt instanceof admin.firestore.Timestamp &&
    reservedAt.toMillis() > Date.now() - LOCALIZED_CONTENT_RESERVATION_TTL_MS;
}

async function translateMarkdown({
  markdown,
  sourceLocale,
  targetLocale,
  apiKey,
  contentType,
  maxOutputTokens,
}: {
  markdown: string;
  sourceLocale: SupportedContentLocale;
  targetLocale: SupportedContentLocale;
  apiKey: string;
  contentType: "breed report" | "breed comparison" | "family decision addendum";
  maxOutputTokens: number;
}): Promise<string> {
  const model = getGeminiModel(apiKey, maxOutputTokens);
  const result = await model.generateContent(`
Translate this Dogality ${contentType} from ${languageName(sourceLocale)} to ${languageName(targetLocale)}.
Preserve Markdown structure, emojis, tables, numeric values, currencies, breed names, and every factual claim.
Do not add advice, remove sections, summarize, or change the meaning. Return only the translated Markdown.

${markdown}`);
  const translated = result.response.text();
  if (!translated?.trim()) {
    throw new HttpsError("internal", "AI translation returned no content.", {
      reason: "TRANSLATION_EMPTY",
    });
  }
  logAiUsage({
    operation: "translation",
    locale: targetLocale,
    sourceLocale,
    contentType,
    response: result.response,
  });
  return translated;
}

type ReportProfile = {
  version: number;
  answers: Record<string, boolean | number>;
  matchPercentage: number;
  matchReasons: string[];
  warnings: string[];
  decisionContext?: "family";
  participantCount?: number;
};

const numericProfileAnswerKeys = [
  "living_space",
  "dog_size",
  "activity_level",
  "experience",
  "time_commitment",
  "trainability_preference",
  "climate",
  "barking",
  "grooming",
  "budget",
  "dog_role",
];
const booleanProfileAnswerKeys = ["kids", "hypoallergenic"];

function sanitizeReportProfile(value: unknown): ReportProfile | undefined {
  if (!value || typeof value !== "object") return undefined;

  const rawProfile = value as Record<string, unknown>;
  const rawAnswers = rawProfile.answers;
  if (!rawAnswers || typeof rawAnswers !== "object") return undefined;

  const answers: Record<string, boolean | number> = {};
  const answerValues = rawAnswers as Record<string, unknown>;

  for (const key of numericProfileAnswerKeys) {
    const answer = answerValues[key];
    if (typeof answer === "number" && [1, 3, 5].includes(answer)) {
      answers[key] = answer;
    }
  }

  for (const key of booleanProfileAnswerKeys) {
    const answer = answerValues[key];
    if (typeof answer === "boolean") {
      answers[key] = answer;
    }
  }

  const matchPercentage = rawProfile.matchPercentage;
  const isFamilyDecision = rawProfile.decisionContext === "family";
  const participantCount = rawProfile.participantCount;
  if (
    rawProfile.version !== 1 ||
    Object.keys(answers).length === 0 ||
    typeof matchPercentage !== "number" ||
    !Number.isInteger(matchPercentage) ||
    matchPercentage < 0 ||
    matchPercentage > 100
  ) {
    return undefined;
  }

  const sanitizeInsights = (insights: unknown): string[] => {
    if (!Array.isArray(insights)) return [];

    return insights
      .filter((insight): insight is string => typeof insight === "string")
      .map((insight) => insight.replace(/[\r\n]/g, " ").trim().slice(0, 160))
      .filter(Boolean)
      .slice(0, 5);
  };

  const profile: ReportProfile = {
    version: 1,
    answers: Object.fromEntries(
      Object.entries(answers).sort(([left], [right]) =>
        left.localeCompare(right)
      )
    ),
    matchPercentage,
    matchReasons: sanitizeInsights(rawProfile.matchReasons),
    warnings: sanitizeInsights(rawProfile.warnings),
  };

  if (isFamilyDecision) {
    profile.decisionContext = "family";
  }

  if (
    isFamilyDecision &&
    typeof participantCount === "number" &&
    Number.isInteger(participantCount) &&
    participantCount >= 2 &&
    participantCount <= 12
  ) {
    profile.participantCount = participantCount;
  }

  return profile;
}

function reportProfileCacheKey(breedId: string, profile: ReportProfile): string {
  const profileHash = crypto
    .createHash("sha256")
    .update(JSON.stringify(profile))
    .digest("hex")
    .slice(0, 24);

  return `${breedId}_profile_v${profile.version}_${profileHash}`;
}

function reportProfileSummary(profile: ReportProfile): string {
  const answerLabels: Record<string, Record<string, string>> = {
    living_space: {
      "1": "cozy apartment",
      "3": "house with a small yard",
      "5": "house with a large garden or farm",
    },
    dog_size: {"1": "small dog", "3": "medium dog", "5": "large dog"},
    activity_level: {"1": "low activity", "3": "moderate activity", "5": "high activity"},
    experience: {"1": "first-time owner", "3": "previous dog owner", "5": "experienced owner"},
    time_commitment: {"1": "works from home", "3": "dog alone for 4-6 hours", "5": "dog alone for 8+ hours"},
    trainability_preference: {"1": "comfortable with an independent trainer", "5": "prefers easy training"},
    climate: {"1": "mostly hot climate", "3": "variable climate", "5": "cold winters"},
    barking: {"1": "quiet dog is important", "5": "noise is acceptable"},
    grooming: {"1": "minimal grooming time", "5": "can commit to frequent grooming"},
    budget: {"1": "budget-conscious", "5": "flexible budget"},
    dog_role: {"1": "companion role", "3": "family companion", "5": "active or guard role"},
    kids: {"true": "small children at home", "false": "no small children at home"},
    hypoallergenic: {"true": "low shedding is required", "false": "shedding is acceptable"},
  };

  const answers = Object.entries(profile.answers)
    .map(([key, value]) => answerLabels[key]?.[String(value)])
    .filter((label): label is string => Boolean(label));

  const decisionContext =
    profile.decisionContext === "family" ?
      `Decision context: shared household decision${
        profile.participantCount ?
          ` for ${profile.participantCount} people` :
          ""
      }. Address compromises and differing needs directly.` :
      "";

  return [
    `Quiz fit: ${profile.matchPercentage}% match.`,
    decisionContext,
    `Lifestyle: ${answers.join("; ")}.`,
    profile.matchReasons.length > 0 ?
      `Matching signals: ${profile.matchReasons.join("; ")}.` :
      "",
    profile.warnings.length > 0 ?
      `Known trade-offs: ${profile.warnings.join("; ")}.` :
      "",
  ]
    .filter(Boolean)
    .join("\n");
}

/**
 * Builds a report profile from a completed Family Quiz without returning its
 * raw answers to the client.
 * @param {Object} options Request identity and the requested match.
 * @return {Promise<ReportProfile>} A validated server-side report profile.
 */
async function familyReportProfileFromPrivateAnswers({
  userId,
  sessionId,
  breedId,
}: {
  userId: string;
  sessionId: string;
  breedId: string;
}): Promise<ReportProfile> {
  const sessionRef = db.collection("family_quiz_sessions").doc(sessionId);
  const sessionSnap = await sessionRef.get();
  const data = sessionSnap.data() as FamilyQuizSessionDoc | undefined;

  if (!sessionSnap.exists || !data) {
    throw new HttpsError("not-found", "Family Quiz session not found.");
  }

  const participantUids = participantUidsForSession(data);
  if (!participantUids.includes(userId)) {
    throw new HttpsError(
      "permission-denied",
      "You are not a participant in this Family Quiz session."
    );
  }

  if (data.status !== "completed" || !data.result) {
    throw new HttpsError(
      "failed-precondition",
      "Complete the Family Quiz before creating a decision plan."
    );
  }

  const match = data.result.matches.find((item) => item.breedId === breedId);
  if (!match) {
    throw new HttpsError(
      "failed-precondition",
      "This breed is not available in the Family Quiz results."
    );
  }

  const privateSnapshots = await Promise.all(
    participantUids.map((uid) =>
      familyQuizPrivateParticipantRef(sessionRef, uid).get()
    )
  );
  const privateParticipants = privateSnapshots.flatMap((snapshot) => {
    if (!snapshot.exists) return [];
    const participant = snapshot.data() as
      | FamilyQuizPrivateParticipant
      | undefined;
    return participant?.answers ? [participant] : [];
  });

  if (privateParticipants.length !== participantUids.length) {
    throw new HttpsError(
      "failed-precondition",
      "Family Quiz answers are not available yet."
    );
  }

  const completedAnswers = privateParticipants
    .map((participant) => participant.answers)
    .filter((answers): answers is FamilyQuizAnswers => answers !== null);
  const profile = sanitizeReportProfile({
    version: 1,
    answers: aggregateFamilyAnswers(completedAnswers),
    matchPercentage: match.score,
    matchReasons: [
      `${data.result.participantCount} family members considered`,
      ...match.reasons.slice(0, 3),
    ],
    warnings: [
      ...match.warnings.slice(0, 2),
      ...data.result.conflicts
        .map((conflict) => conflict.description)
        .slice(0, 3),
    ],
    decisionContext: "family",
    participantCount: data.result.participantCount,
  });

  if (!profile) {
    throw new HttpsError(
      "internal",
      "Could not create a Family Quiz profile."
    );
  }

  return profile;
}

/**
 * Resolves a trusted report profile from a direct or Family Quiz request.
 * @param {Object} options Request data, authenticated user, and requested
 * breed.
 * @return {Promise<ReportProfile|undefined>} A validated profile when present.
 */
async function resolveReportProfile({
  value,
  userId,
  breedId,
}: {
  value: unknown;
  userId: string;
  breedId: string;
}): Promise<ReportProfile | undefined> {
  if (!value || typeof value !== "object") return undefined;

  const rawProfile = value as Record<string, unknown>;
  const familySessionId = rawProfile.familySessionId;
  if (rawProfile.decisionContext === "family") {
    if (typeof familySessionId !== "string" || !familySessionId.trim()) {
      throw new HttpsError(
        "invalid-argument",
        "A Family Quiz report requires a valid session."
      );
    }

    return familyReportProfileFromPrivateAnswers({
      userId,
      sessionId: familySessionId.trim(),
      breedId,
    });
  }

  return sanitizeReportProfile(value);
}

export const loginWithRevenueCat = onCall(
  {enforceAppCheck: true},
  async (request) => {
    const rcUserId = request.data.rcUserId;

    if (
      !rcUserId ||
      typeof rcUserId !== "string" ||
      rcUserId.length < 10 ||
      rcUserId.length > 128
    ) {
      throw new HttpsError(
        "invalid-argument",
        "The function must be called with a valid 'rcUserId'."
      );
    }

    const userRef = db.collection("users").doc(rcUserId);
    const doc = await userRef.get();

    if (!doc.exists) {
      await userRef.set({
        created_at: admin.firestore.FieldValue.serverTimestamp(),
        is_anonymous: rcUserId.includes("RCAnonymousID"),
        wallet: {
          report_credits: 0,
          has_unlimited_comparisons: false,
        },
      });
    }

    const customToken = await admin.auth().createCustomToken(rcUserId);
    return {token: customToken};
  }
);

async function getFirebaseDownloadUrl(filePath: string): Promise<string> {
  const file = bucket.file(filePath);
  const [metadata] = await file.getMetadata();

  let downloadToken =
    typeof metadata.metadata?.firebaseStorageDownloadTokens === "string" ?
      metadata.metadata.firebaseStorageDownloadTokens :
      "";

  if (!downloadToken) {
    downloadToken = crypto.randomUUID();

    await file.setMetadata({
      metadata: {
        firebaseStorageDownloadTokens: downloadToken,
      },
    });
  }

  const encodedPath = encodeURIComponent(filePath);
  return `https://firebasestorage.googleapis.com/v0/b/${bucket.name}/o/${encodedPath}?alt=media&token=${downloadToken}`;
}

async function moveFileAndGetUrl({
  oldPath,
  newPath,
}: {
  oldPath: string;
  newPath: string;
}): Promise<string> {
  const oldFile = bucket.file(oldPath);
  const newFile = bucket.file(newPath);

  await oldFile.copy(newFile);
  await oldFile.delete();

  return getFirebaseDownloadUrl(newPath);
}

type DogDocData = FirebaseFirestore.DocumentData;

async function migrateDogDocument({
  dogId,
  dogData,
  fromUid,
  toUid,
}: {
  dogId: string;
  dogData: DogDocData;
  fromUid: string;
  toUid: string;
}): Promise<DogDocData> {
  const oldPrefix = `users/${fromUid}/dogs/`;
  const newPrefix = `users/${toUid}/dogs/`;

  let newPhotoPath = dogData.photoPath;
  let newPhotoUrl = dogData.photoUrl;

  if (
    typeof dogData.photoPath === "string" &&
    dogData.photoPath.startsWith(oldPrefix)
  ) {
    newPhotoPath = dogData.photoPath.replace(oldPrefix, newPrefix);

    try {
      newPhotoUrl = await moveFileAndGetUrl({
        oldPath: dogData.photoPath,
        newPath: newPhotoPath,
      });
    } catch (error) {
      logger.error("Failed to move dog photo in Storage.", {
        dogId,
        fromUid,
        toUid,
        oldPath: dogData.photoPath,
        newPath: newPhotoPath,
        error,
      });

      throw new HttpsError("internal", "Failed to migrate dog photo.");
    }
  } else if (
    typeof newPhotoPath === "string" &&
    newPhotoPath.startsWith(newPrefix)
  ) {
    newPhotoUrl = await getFirebaseDownloadUrl(newPhotoPath);
  }

  return {
    ...dogData,
    userId: toUid,
    ...(typeof newPhotoPath === "string" ? {photoPath: newPhotoPath} : {}),
    ...(typeof newPhotoUrl === "string" ? {photoUrl: newPhotoUrl} : {}),
  };
}

export const migrateUserData = onCall(
  {enforceAppCheck: true, timeoutSeconds: 120},
  async (request) => {
    const auth = request.auth;
    const fromUid = request.data?.fromUid as string | undefined;
    const toUid = request.data?.toUid as string | undefined;

    if (!auth?.uid) {
      throw new HttpsError("unauthenticated", "User must be logged in.");
    }

    if (!fromUid || !toUid) {
      throw new HttpsError(
        "invalid-argument",
        "Missing fromUid or toUid."
      );
    }

    if (auth.uid !== toUid) {
      throw new HttpsError(
        "permission-denied",
        "You can only migrate data into your own account."
      );
    }

    if (fromUid === toUid) {
      return {migrated: false, reason: "same_uid"};
    }

    const fromUserRef = db.collection("users").doc(fromUid);
    const toUserRef = db.collection("users").doc(toUid);

    const fromUserSnap = await fromUserRef.get();
    if (!fromUserSnap.exists) {
      return {migrated: false, reason: "source_not_found"};
    }

    const fromData = fromUserSnap.data() || {};
    const fromWallet = (fromData.wallet || {}) as {
      report_credits?: number;
      has_unlimited_comparisons?: boolean;
    };

    const oldCredits =
      typeof fromWallet.report_credits === "number" ?
        fromWallet.report_credits :
        0;

    const oldUnlimited = fromWallet.has_unlimited_comparisons === true;

    const [
      unlockedReportsSnap,
      unlockedComparisonsSnap,
      dogsSnap,
      toUserSnap,
    ] = await Promise.all([
      fromUserRef.collection("unlocked_reports").get(),
      fromUserRef.collection("unlocked_comparisons").get(),
      fromUserRef.collection("dogs").get(),
      toUserRef.get(),
    ]);

    const migratedDogs = await Promise.all(
      dogsSnap.docs.map(async (doc) => {
        const migratedData = await migrateDogDocument({
          dogId: doc.id,
          dogData: doc.data(),
          fromUid,
          toUid,
        });

        return {
          id: doc.id,
          migratedData,
        };
      })
    );

    const writeOps =
      (oldCredits > 0 ? 1 : 0) +
      (oldUnlimited ? 1 : 0) +
      unlockedReportsSnap.size +
      unlockedComparisonsSnap.size +
      migratedDogs.length +
      (toUserSnap.exists ? 0 : 1);

    const cleanupOps =
      unlockedReportsSnap.size +
      unlockedComparisonsSnap.size +
      dogsSnap.size +
      1;

    if (writeOps > 500 || cleanupOps > 500) {
      throw new HttpsError(
        "failed-precondition",
        "Too many documents to migrate in a single batch."
      );
    }

    const writeBatch = db.batch();

    if (!toUserSnap.exists) {
      writeBatch.set(
        toUserRef,
        {
          created_at: admin.firestore.FieldValue.serverTimestamp(),
          wallet: {
            report_credits: 0,
            has_unlimited_comparisons: false,
          },
        },
        {merge: true}
      );
    }

    if (oldCredits > 0) {
      writeBatch.set(
        toUserRef,
        {
          "wallet.report_credits": admin.firestore.FieldValue.increment(oldCredits),
        },
        {merge: true}
      );
    }

    if (oldUnlimited) {
      writeBatch.set(
        toUserRef,
        {
          "wallet.has_unlimited_comparisons": true,
        },
        {merge: true}
      );
    }

    for (const doc of unlockedReportsSnap.docs) {
      writeBatch.set(
        toUserRef.collection("unlocked_reports").doc(doc.id),
        doc.data(),
        {merge: true}
      );
    }

    for (const doc of unlockedComparisonsSnap.docs) {
      writeBatch.set(
        toUserRef.collection("unlocked_comparisons").doc(doc.id),
        doc.data(),
        {merge: true}
      );
    }

    for (const dog of migratedDogs) {
      writeBatch.set(
        toUserRef.collection("dogs").doc(dog.id),
        dog.migratedData,
        {merge: true}
      );
    }

    await writeBatch.commit();

    const cleanupBatch = db.batch();

    for (const doc of unlockedReportsSnap.docs) {
      cleanupBatch.delete(doc.ref);
    }

    for (const doc of unlockedComparisonsSnap.docs) {
      cleanupBatch.delete(doc.ref);
    }

    for (const doc of dogsSnap.docs) {
      cleanupBatch.delete(doc.ref);
    }

    cleanupBatch.delete(fromUserRef);

    await cleanupBatch.commit();

    logger.info("User data migrated successfully.", {
      fromUid,
      toUid,
      credits: oldCredits,
      unlimited: oldUnlimited,
      reports: unlockedReportsSnap.size,
      comparisons: unlockedComparisonsSnap.size,
      dogs: dogsSnap.size,
    });

    return {
      migrated: true,
      credits: oldCredits,
      unlimited: oldUnlimited,
      reports: unlockedReportsSnap.size,
      comparisons: unlockedComparisonsSnap.size,
      dogs: dogsSnap.size,
    };
  }
);

function breedReportCacheReference({
  reportId,
  isPersonalized,
  locale,
}: {
  reportId: string;
  isPersonalized: boolean;
  locale: SupportedContentLocale;
}): FirebaseFirestore.DocumentReference {
  const collection = isPersonalized ?
    "personalized_breed_reports" :
    "breed_reports";
  return db.collection(collection).doc(localizedCacheId(reportId, locale));
}

function reportWithLocalizedMarkdown({
  report,
  markdown,
}: {
  report: FirebaseFirestore.DocumentData | undefined;
  markdown: string;
}): FirebaseFirestore.DocumentData {
  return {...report, markdown};
}

async function ensureUnlockedBreedReportLocale({
  unlockedRef,
  baseCacheRef,
  localizedCacheRef,
  locale,
  apiKey,
}: {
  unlockedRef: FirebaseFirestore.DocumentReference;
  baseCacheRef: FirebaseFirestore.DocumentReference;
  localizedCacheRef: FirebaseFirestore.DocumentReference;
  locale: SupportedContentLocale;
  apiKey: string;
}): Promise<{
  report: FirebaseFirestore.DocumentData;
  source: string;
  sourceLocale: SupportedContentLocale;
}> {
  const unlockedSnap = await unlockedRef.get();
  const unlocked = unlockedSnap.data();
  const unlockedMarkdown = markdownForLocale({data: unlocked, locale});
  if (unlockedMarkdown) {
    logAiCacheHit({
      operation: "breed_report",
      locale,
      source: "unlocked_cache",
    });
    return {
      report: reportWithLocalizedMarkdown({report: unlocked, markdown: unlockedMarkdown}),
      source: "unlocked_cache",
      sourceLocale: locale,
    };
  }

  if (!unlockedSnap.exists) {
    throw new HttpsError("permission-denied", "Report has not been unlocked.", {
      reason: "REPORT_NOT_UNLOCKED",
    });
  }

  if (unlocked?.status === "generating") {
    throw new HttpsError(
      "aborted",
      "Your report is being prepared. Please try again shortly.",
      {reason: "REPORT_IN_PROGRESS"}
    );
  }

  const localizedCacheSnap = await localizedCacheRef.get();
  const cachedMarkdown = markdownForLocale({
    data: localizedCacheSnap.data(),
    locale,
  });
  if (cachedMarkdown) {
    await unlockedRef.set({
      ...localizedMarkdownFields({
        existing: unlocked,
        locale,
        markdown: cachedMarkdown,
      }),
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    }, {merge: true});
    logAiCacheHit({
      operation: "breed_report",
      locale,
      source: "global_locale_cache",
    });
    return {
      report: reportWithLocalizedMarkdown({report: unlocked, markdown: cachedMarkdown}),
      source: "global_locale_cache",
      sourceLocale: locale,
    };
  }

  const baseCacheSnap = await baseCacheRef.get();
  const source = firstAvailableMarkdown(unlocked) ||
    firstAvailableMarkdown(baseCacheSnap.data());
  if (!source) {
    throw new HttpsError(
      "failed-precondition",
      "Your unlocked report source is unavailable.",
      {reason: "REPORT_SOURCE_MISSING"}
    );
  }

  const reservationId = crypto.randomUUID();
  const reservation = await db.runTransaction(async (tx) => {
    const snapshot = await tx.get(unlockedRef);
    const current = snapshot.data();
    const currentMarkdown = markdownForLocale({data: current, locale});
    if (currentMarkdown) return {kind: "cached" as const, markdown: currentMarkdown};

    const reservations = current?.localeReservations as
      | Record<string, unknown>
      | undefined;
    if (hasActiveLocaleReservation({reservation: reservations?.[locale]})) {
      return {kind: "generating" as const, markdown: ""};
    }

    tx.update(unlockedRef, {
      [`localeReservations.${locale}`]: {
        reservationId,
        reservedAt: admin.firestore.Timestamp.now(),
      },
    });
    return {kind: "reserved" as const, markdown: ""};
  });

  if (reservation.kind === "cached") {
    logAiCacheHit({
      operation: "breed_report",
      locale,
      source: "unlocked_cache",
    });
    return {
      report: reportWithLocalizedMarkdown({report: unlocked, markdown: reservation.markdown}),
      source: "unlocked_cache",
      sourceLocale: locale,
    };
  }
  if (reservation.kind === "generating") {
    throw new HttpsError(
      "aborted",
      "This language version is being prepared. Please try again shortly.",
      {reason: "LOCALIZED_CONTENT_IN_PROGRESS"}
    );
  }

  try {
    const markdown = await translateMarkdown({
      markdown: source.markdown,
      sourceLocale: source.locale,
      targetLocale: locale,
      apiKey,
      contentType: "breed report",
      maxOutputTokens: 3000,
    });
    const saved = await db.runTransaction(async (tx) => {
      const [currentUnlockSnap, currentCacheSnap] = await Promise.all([
        tx.get(unlockedRef),
        tx.get(localizedCacheRef),
      ]);
      const currentUnlock = currentUnlockSnap.data();
      const currentMarkdown = markdownForLocale({data: currentUnlock, locale});
      if (currentMarkdown) return currentMarkdown;

      const reservation = (currentUnlock?.localeReservations as
        | Record<string, unknown>
        | undefined)?.[locale] as {reservationId?: unknown} | undefined;
      if (reservation?.reservationId !== reservationId) {
        throw new HttpsError(
          "aborted",
          "The language request changed. Please try again.",
          {reason: "LOCALIZED_CONTENT_RESERVATION_CHANGED"}
        );
      }

      const metadata = {
        reportId: currentUnlock?.reportId,
        breedId: currentUnlock?.breedId,
        breedName: currentUnlock?.breedName,
        isPersonalized: currentUnlock?.isPersonalized === true,
        profileVersion: currentUnlock?.profileVersion ?? null,
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
      };
      tx.set(localizedCacheRef, {
        ...metadata,
        ...localizedMarkdownFields({
          existing: currentCacheSnap.data(),
          locale,
          markdown,
        }),
      }, {merge: true});
      tx.set(unlockedRef, {
        ...localizedMarkdownFields({
          existing: currentUnlock,
          locale,
          markdown,
        }),
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      }, {merge: true});
      tx.update(unlockedRef, {
        [`localeReservations.${locale}`]: admin.firestore.FieldValue.delete(),
      });
      return markdown;
    });

    const latestUnlock = await unlockedRef.get();
    return {
      report: reportWithLocalizedMarkdown({report: latestUnlock.data(), markdown: saved}),
      source: "translated",
      sourceLocale: source.locale,
    };
  } catch (error) {
    await db.runTransaction(async (tx) => {
      const snapshot = await tx.get(unlockedRef);
      const reservation = (snapshot.data()?.localeReservations as
        | Record<string, unknown>
        | undefined)?.[locale] as {reservationId?: unknown} | undefined;
      if (reservation?.reservationId === reservationId) {
        tx.update(unlockedRef, {
          [`localeReservations.${locale}`]: admin.firestore.FieldValue.delete(),
        });
      }
    });
    throw error;
  }
}

async function getUnlockedBreedReportForLocale({
  userId,
  breedId,
  locale,
  apiKey,
}: {
  userId: string;
  breedId: string;
  locale: SupportedContentLocale;
  apiKey: string;
}): Promise<{
  report: FirebaseFirestore.DocumentData;
  source: string;
  sourceLocale: SupportedContentLocale;
}> {
  const unlockedRef = db.collection("users").doc(userId)
    .collection("unlocked_reports").doc(breedId);
  const unlocked = (await unlockedRef.get()).data();
  if (!unlocked) {
    throw new HttpsError("permission-denied", "Report has not been unlocked.", {
      reason: "REPORT_NOT_UNLOCKED",
    });
  }
  const reportId = typeof unlocked.reportId === "string" ? unlocked.reportId : breedId;
  const isPersonalized = unlocked.isPersonalized === true;
  const baseCacheRef = breedReportCacheReference({
    reportId,
    isPersonalized,
    locale: defaultContentLocale,
  });
  const localizedCacheRef = breedReportCacheReference({
    reportId,
    isPersonalized,
    locale,
  });
  return ensureUnlockedBreedReportLocale({
    unlockedRef,
    baseCacheRef,
    localizedCacheRef,
    locale,
    apiKey,
  });
}

export const getUnlockedBreedReport = onCall(
  {secrets: [geminiApiKey], timeoutSeconds: 60, enforceAppCheck: true},
  async (request) => {
    const userId = request.auth?.uid;
    const breedId = String(request.data?.breedId || "").trim();
    if (!userId) throw new HttpsError("unauthenticated", "User must be logged in.");
    if (!breedId) {
      throw new HttpsError("invalid-argument", "breedId is required.", {
        reason: "BREED_ID_REQUIRED",
      });
    }
    const locale = requestedContentLocale(request.data?.locale);
    const localized = await getUnlockedBreedReportForLocale({
      userId,
      breedId,
      locale,
      apiKey: geminiApiKey.value(),
    });
    return {status: "success", ...localized};
  }
);

export const generateBreedReport = onCall(
  {secrets: [geminiApiKey], timeoutSeconds: 60, enforceAppCheck: true},
  async (request) => {
    const {data, auth} = request;
    if (!auth) throw new HttpsError("unauthenticated", "User must be logged in.");

    const userId = auth.uid;
    const breedName = typeof data?.breedName === "string" ? data.breedName.trim() : "";
    const breedId = typeof data?.breedId === "string" ? data.breedId.trim() : "";
    if (!breedName || !breedId) {
      throw new HttpsError("invalid-argument", "Missing breedName or breedId.", {
        reason: "BREED_DETAILS_REQUIRED",
      });
    }
    const locale = requestedContentLocale(data?.locale);

    const profile = await resolveReportProfile({
      value: data.profile,
      userId,
      breedId,
    });
    if (data.profile && !profile) {
      throw new HttpsError("invalid-argument", "Invalid report profile.", {
        reason: "INVALID_REPORT_PROFILE",
      });
    }

    const userRef = db.collection("users").doc(userId);
    const reportId = profile ? reportProfileCacheKey(breedId, profile) : breedId;
    const isPersonalized = Boolean(profile);
    // A report entitlement belongs to a user and breed. Shared documents may
    // only reduce generation work; they never authorize another user.
    const unlockedRef = userRef.collection("unlocked_reports").doc(breedId);
    const existingUnlock = await unlockedRef.get();
    if (existingUnlock.exists) {
      const localized = await getUnlockedBreedReportForLocale({
        userId,
        breedId,
        locale,
        apiKey: geminiApiKey.value(),
      });
      return {status: "success", ...localized};
    }

    const localizedCacheRef = breedReportCacheReference({
      reportId,
      isPersonalized,
      locale,
    });
    const generationToken = crypto.randomUUID();
    const reservation = await db.runTransaction(async (tx) => {
      const [currentUnlockSnap, userSnap] = await Promise.all([
        tx.get(unlockedRef),
        tx.get(userRef),
      ]);
      const currentUnlock = currentUnlockSnap.data();
      const currentMarkdown = markdownForLocale({data: currentUnlock, locale});
      if (currentMarkdown) {
        return {kind: "cached" as const, markdown: currentMarkdown, charged: false};
      }
      if (currentUnlockSnap.exists) {
        return {kind: "existing" as const, markdown: "", charged: false};
      }
      if (!userSnap.exists) {
        throw new HttpsError("failed-precondition", "User account is not ready.", {
          reason: "USER_WALLET_MISSING",
        });
      }
      const wallet = userSnap.data()?.wallet || {};
      const hasUnlimited = wallet.has_unlimited_comparisons === true;
      const credits = Number(wallet.report_credits || 0);
      if (!hasUnlimited && credits <= 0) {
        throw new HttpsError("resource-exhausted", "Insufficient credits.", {
          reason: "INSUFFICIENT_CREDITS",
        });
      }
      if (!hasUnlimited) {
        tx.update(userRef, {
          "wallet.report_credits": admin.firestore.FieldValue.increment(-1),
        });
      }
      tx.set(unlockedRef, {
        status: "generating",
        generationToken,
        creditReserved: !hasUnlimited,
        reservedAt: admin.firestore.FieldValue.serverTimestamp(),
        reportId,
        sourceReportId: reportId,
        breedId,
        breedName,
        isPersonalized,
        profileVersion: profile?.version ?? null,
      });
      return {kind: "reserved" as const, markdown: "", charged: !hasUnlimited};
    });

    if (reservation.kind === "cached") {
      return {
        status: "success",
        report: reportWithLocalizedMarkdown({
          report: (await unlockedRef.get()).data(),
          markdown: reservation.markdown,
        }),
        source: "unlocked_cache",
        sourceLocale: locale,
      };
    }
    if (reservation.kind === "existing") {
      const localized = await getUnlockedBreedReportForLocale({
        userId,
        breedId,
        locale,
        apiKey: geminiApiKey.value(),
      });
      return {status: "success", ...localized};
    }

    try {
      let reportData = (await localizedCacheRef.get()).data();
      let markdown = markdownForLocale({data: reportData, locale});
      let source = "cache";

      if (!markdown) {
        logger.info("Breed report locale cache miss", {breedId, locale});
        const model = getGeminiModel(geminiApiKey.value(), 3000);
        const personalizationContext = profile ?
          `\nUse this structured quiz profile. It contains no personal data. Give practical, specific advice for this profile and do not invent missing facts:\n${reportProfileSummary(profile)}\n` :
          "";
        const reportSections = profile ?
          "At a glance; Why this fits you; Deal breakers to consider; Temperament and training; Living with this breed; Health and grooming; Cost estimates; First-year checklist; Fun fact; Name ideas" :
          "At a glance; Temperament and training; Living with this breed; Health and grooming; Cost estimates; Fun fact; Name ideas";
        const result = await model.generateContent(`
You are an expert cynologist for Dogality. Respond only in ${languageName(locale)}.
Generate a detailed ownership report for ${breedName}.${personalizationContext}
Format the entire response in Markdown and use emojis sparingly. Keep every section to 3–5 sentences maximum.
Use these concepts in this exact order, translating the headings naturally into ${languageName(locale)}: ${reportSections}.
Provide exactly five creative name suggestions as a bullet list. Start directly with the first Markdown heading.`).catch((error) => {
          logger.error("Breed report generation failed", {breedId, locale, error});
          throw new HttpsError("internal", "AI generation failed.", {
            reason: "BREED_REPORT_GENERATION_FAILED",
          });
        });
        markdown = result.response.text();
        if (!markdown?.trim()) {
          throw new HttpsError("internal", "No content from AI.", {
            reason: "BREED_REPORT_EMPTY",
          });
        }
        logAiUsage({
          operation: "breed_report",
          locale,
          response: result.response,
          userCreditConsumed: reservation.charged,
        });
        reportData = {
          ...reportData,
          reportId,
          breedId,
          breedName,
          isPersonalized,
          profileVersion: profile?.version ?? null,
          ...localizedMarkdownFields({existing: reportData, locale, markdown}),
          createdAt: admin.firestore.FieldValue.serverTimestamp(),
        };
        await localizedCacheRef.set(reportData);
        source = "gemini";
      }

      const unlockedData = {
        unlockedAt: admin.firestore.FieldValue.serverTimestamp(),
        reportId,
        sourceReportId: reportId,
        breedId,
        breedName,
        isPersonalized,
        profileVersion: profile?.version ?? null,
        ...localizedMarkdownFields({existing: undefined, locale, markdown}),
        status: "ready",
        generationToken: admin.firestore.FieldValue.delete(),
        creditReserved: admin.firestore.FieldValue.delete(),
        reservedAt: admin.firestore.FieldValue.delete(),
      };
      await db.runTransaction(async (tx) => {
        const currentUnlockSnap = await tx.get(unlockedRef);
        if (currentUnlockSnap.data()?.generationToken !== generationToken) {
          throw new HttpsError(
            "aborted",
            "The report request changed. Please try again.",
            {reason: "REPORT_RESERVATION_CHANGED"}
          );
        }
        tx.set(unlockedRef, unlockedData, {merge: true});
      });

      logger.info("Breed report unlocked", {
        metricEvent: "report_unlock",
        reportType: "breed",
        breedId,
        locale,
        charged: reservation.charged,
        source,
      });
      return {
        status: "success",
        report: reportWithLocalizedMarkdown({report: reportData, markdown}),
        source,
        sourceLocale: locale,
      };
    } catch (error) {
      await db.runTransaction(async (tx) => {
        const currentUnlockSnap = await tx.get(unlockedRef);
        const current = currentUnlockSnap.data();
        if (current?.generationToken !== generationToken) return;
        if (current.creditReserved === true) {
          tx.update(userRef, {
            "wallet.report_credits": admin.firestore.FieldValue.increment(1),
          });
        }
        tx.delete(unlockedRef);
      });
      throw error;
    }
  }
);

function familyDecisionAddendumId(sessionId: string, breedId: string): string {
  return `${sessionId}_${breedId}`;
}

async function familyDecisionAddendumContext({
  userId,
  sessionId,
  breedId,
}: {
  userId: string;
  sessionId: string;
  breedId: string;
}): Promise<{
  sessionRef: FirebaseFirestore.DocumentReference;
  session: FamilyQuizSessionDoc;
  profile: ReportProfile;
  breedName: string;
}> {
  const sessionRef = db.collection("family_quiz_sessions").doc(sessionId);
  const sessionSnap = await sessionRef.get();
  const session = sessionSnap.data() as FamilyQuizSessionDoc | undefined;
  if (!sessionSnap.exists || !session) {
    throw new HttpsError("not-found", "Family Quiz session not found.");
  }
  if (!participantUidsForSession(session).includes(userId)) {
    throw new HttpsError("permission-denied", "You are not in this Family Quiz.");
  }
  if (session.status !== "completed" || !session.result) {
    throw new HttpsError("failed-precondition", "Family Quiz results are not ready.");
  }
  const match = session.result.matches.find((item) => item.breedId === breedId);
  if (!match) {
    throw new HttpsError("failed-precondition", "This breed is not in the family results.");
  }
  const profile = await familyReportProfileFromPrivateAnswers({
    userId,
    sessionId,
    breedId,
  });
  return {sessionRef, session, profile, breedName: match.breedName};
}

function familyAddendumEntitlementRef({
  userId,
  sessionId,
  breedId,
}: {
  userId: string;
  sessionId: string;
  breedId: string;
}): FirebaseFirestore.DocumentReference {
  return db.collection("users").doc(userId).collection("unlocked_family_addenda")
    .doc(familyDecisionAddendumId(sessionId, breedId));
}

const FAMILY_ADDENDUM_RESERVATION_TTL_MS = 2 * 60 * 1000;

function hasFamilyAddendumMarkdown(value: unknown): value is string {
  return typeof value === "string" && value.trim().length > 0;
}

function hasFamilyAddendumContent(
  data: FirebaseFirestore.DocumentData | undefined
): boolean {
  return firstAvailableMarkdown(data) != null;
}

function familyAddendumEntitlementData({
  addendum,
}: {
  addendum: FirebaseFirestore.DocumentData;
}): FirebaseFirestore.DocumentData {
  const englishMarkdown = markdownForLocale({
    data: addendum,
    locale: defaultContentLocale,
  });
  return {
    sessionId: addendum.sessionId,
    breedId: addendum.breedId,
    breedName: addendum.breedName,
    ...(englishMarkdown == null ? {} : localizedMarkdownFields({
      existing: undefined,
      locale: defaultContentLocale,
      markdown: englishMarkdown,
    })),
    markdownByLocale: addendum.markdownByLocale || {},
    availableLocales: addendum.availableLocales || [],
    participantCount: addendum.participantCount,
    createdAt: addendum.createdAt,
    grantedAt: admin.firestore.FieldValue.serverTimestamp(),
    grantedBy: admin.firestore.FieldValue.delete(),
  };
}

async function clearFamilyAddendumReservation({
  addendumRef,
  generationToken,
}: {
  addendumRef: FirebaseFirestore.DocumentReference;
  generationToken: string;
}): Promise<void> {
  await db.runTransaction(async (tx) => {
    const snapshot = await tx.get(addendumRef);
    if (snapshot.data()?.generationToken !== generationToken) return;

    tx.set(
      addendumRef,
      {
        state: "failed",
        generationToken: admin.firestore.FieldValue.delete(),
        reservedBy: admin.firestore.FieldValue.delete(),
        reservedAt: admin.firestore.FieldValue.delete(),
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      },
      {merge: true}
    );
  });
}

async function getFamilyAddendumForLocale({
  userId,
  sessionRef,
  session,
  sessionId,
  breedId,
  locale,
  apiKey,
}: {
  userId: string;
  sessionRef: FirebaseFirestore.DocumentReference;
  session: FamilyQuizSessionDoc;
  sessionId: string;
  breedId: string;
  locale: SupportedContentLocale;
  apiKey: string;
}): Promise<{addendum: FirebaseFirestore.DocumentData; source: string}> {
  const entitlementRef = familyAddendumEntitlementRef({userId, sessionId, breedId});
  const addendumRef = sessionRef.collection("family_decision_addenda").doc(breedId);
  const participantUids = participantUidsForSession(session);
  const [entitlementSnap, addendumSnap] = await Promise.all([
    entitlementRef.get(),
    addendumRef.get(),
  ]);
  const entitlement = entitlementSnap.data();
  const addendum = addendumSnap.data();
  const localizedMarkdown = markdownForLocale({data: entitlement, locale});
  if (localizedMarkdown) {
    logAiCacheHit({
      operation: "family_addendum",
      locale,
      source: "entitlement",
    });
    return {
      addendum: {...entitlement, markdown: localizedMarkdown, locale},
      source: "entitlement",
    };
  }

  const source = firstAvailableMarkdown(entitlement) || firstAvailableMarkdown(addendum);
  if (!canAccessFamilyAddendum({
    isSessionParticipant: participantUids.includes(userId),
    hasEntitlement: source != null,
  })) {
    throw new HttpsError("permission-denied", "Family decision addendum is not unlocked.");
  }

  const reservationId = crypto.randomUUID();
  const reservation = await db.runTransaction(async (tx) => {
    const [currentAddendumSnap, currentEntitlementSnap] = await Promise.all([
      tx.get(addendumRef),
      tx.get(entitlementRef),
    ]);
    const currentAddendum = currentAddendumSnap.data();
    const currentEntitlement = currentEntitlementSnap.data();
    const currentMarkdown = markdownForLocale({data: currentEntitlement, locale});
    if (currentMarkdown) return {kind: "entitlement" as const, markdown: currentMarkdown};

    const cachedMarkdown = markdownForLocale({data: currentAddendum, locale});
    if (cachedMarkdown) {
      tx.set(entitlementRef, {
        ...localizedMarkdownFields({
          existing: currentEntitlement,
          locale,
          markdown: cachedMarkdown,
        }),
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      }, {merge: true});
      return {kind: "shared_cache" as const, markdown: cachedMarkdown};
    }

    const reservations = currentAddendum?.localeReservations as
      | Record<string, unknown>
      | undefined;
    if (hasActiveLocaleReservation({reservation: reservations?.[locale]})) {
      return {kind: "generating" as const, markdown: ""};
    }
    tx.set(addendumRef, {
      [`localeReservations.${locale}`]: {
        reservationId,
        reservedAt: admin.firestore.Timestamp.now(),
      },
    }, {merge: true});
    return {kind: "reserved" as const, markdown: ""};
  });

  if (reservation.kind === "entitlement" || reservation.kind === "shared_cache") {
    const latest = (await entitlementRef.get()).data() || entitlement;
    const cacheSource = reservation.kind === "entitlement" ? "entitlement" : "shared_locale_cache";
    logAiCacheHit({
      operation: "family_addendum",
      locale,
      source: cacheSource,
    });
    return {
      addendum: {...latest, markdown: reservation.markdown, locale},
      source: cacheSource,
    };
  }
  if (reservation.kind === "generating") {
    throw new HttpsError(
      "aborted",
      "This language version is being prepared. Please try again shortly.",
      {reason: "LOCALIZED_CONTENT_IN_PROGRESS"}
    );
  }

  if (!source) {
    throw new HttpsError("failed-precondition", "Family plan source is unavailable.", {
      reason: "FAMILY_ADDENDUM_SOURCE_MISSING",
    });
  }

  try {
    const translated = await translateMarkdown({
      markdown: source.markdown,
      sourceLocale: source.locale,
      targetLocale: locale,
      apiKey,
      contentType: "family decision addendum",
      maxOutputTokens: 1800,
    });
    const saved = await db.runTransaction(async (tx) => {
      const [currentAddendumSnap, ...entitlementSnaps] = await Promise.all([
        tx.get(addendumRef),
        ...participantUids.map((participantUid) => tx.get(
          familyAddendumEntitlementRef({userId: participantUid, sessionId, breedId})
        )),
      ]);
      const currentAddendum = currentAddendumSnap.data();
      const currentMarkdown = markdownForLocale({data: currentAddendum, locale});
      if (currentMarkdown) return currentMarkdown;
      const activeReservation = (currentAddendum?.localeReservations as
        | Record<string, unknown>
        | undefined)?.[locale] as {reservationId?: unknown} | undefined;
      if (activeReservation?.reservationId !== reservationId) {
        throw new HttpsError(
          "aborted",
          "The language request changed. Please try again.",
          {reason: "LOCALIZED_CONTENT_RESERVATION_CHANGED"}
        );
      }
      tx.set(addendumRef, {
        ...localizedMarkdownFields({
          existing: currentAddendum,
          locale,
          markdown: translated,
        }),
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
        [`localeReservations.${locale}`]: admin.firestore.FieldValue.delete(),
      }, {merge: true});
      for (let index = 0; index < participantUids.length; index++) {
        tx.set(
          familyAddendumEntitlementRef({
            userId: participantUids[index],
            sessionId,
            breedId,
          }),
          {
            ...localizedMarkdownFields({
              existing: entitlementSnaps[index].data(),
              locale,
              markdown: translated,
            }),
            updatedAt: admin.firestore.FieldValue.serverTimestamp(),
          },
          {merge: true}
        );
      }
      return translated;
    });
    const latest = (await entitlementRef.get()).data() || entitlement;
    return {
      addendum: {...latest, markdown: saved, locale},
      source: "translated",
    };
  } catch (error) {
    await db.runTransaction(async (tx) => {
      const current = await tx.get(addendumRef);
      const activeReservation = (current.data()?.localeReservations as
        | Record<string, unknown>
        | undefined)?.[locale] as {reservationId?: unknown} | undefined;
      if (activeReservation?.reservationId === reservationId) {
        tx.update(addendumRef, {
          [`localeReservations.${locale}`]: admin.firestore.FieldValue.delete(),
        });
      }
    });
    throw error;
  }
}

export const getFamilyDecisionAddendum = onCall(
  {secrets: [geminiApiKey], enforceAppCheck: true, timeoutSeconds: 60},
  async (request) => {
    const userId = request.auth?.uid;
    const sessionId = String(request.data?.sessionId || "").trim();
    const breedId = String(request.data?.breedId || "").trim();
    const locale = requestedContentLocale(request.data?.locale);
    if (!userId) throw new HttpsError("unauthenticated", "User must be logged in.");
    if (!sessionId || !breedId) {
      throw new HttpsError("invalid-argument", "sessionId and breedId are required.");
    }
    const {sessionRef, session} = await familyDecisionAddendumContext({
      userId,
      sessionId,
      breedId,
    });
    const result = await getFamilyAddendumForLocale({
      userId,
      sessionRef,
      session,
      sessionId,
      breedId,
      locale,
      apiKey: geminiApiKey.value(),
    });
    return {
      status: "success",
      addendum: result.addendum,
      source: result.source,
    };
  }
);

export const generateFamilyDecisionAddendum = onCall(
  {secrets: [geminiApiKey], timeoutSeconds: 60, enforceAppCheck: true},
  async (request) => {
    const userId = request.auth?.uid;
    const sessionId = String(request.data?.sessionId || "").trim();
    const breedId = String(request.data?.breedId || "").trim();
    const locale = requestedContentLocale(request.data?.locale);
    if (!userId) throw new HttpsError("unauthenticated", "User must be logged in.");
    if (!sessionId || !breedId) {
      throw new HttpsError("invalid-argument", "sessionId and breedId are required.");
    }

    const {sessionRef, session, profile, breedName} =
      await familyDecisionAddendumContext({userId, sessionId, breedId});
    const addendumRef = sessionRef.collection("family_decision_addenda").doc(breedId);
    const participantUids = participantUidsForSession(session);
    const entitlementRefs = participantUids.map((participantUid) =>
      familyAddendumEntitlementRef({
        userId: participantUid,
        sessionId,
        breedId,
      })
    );
    const callerEntitlementRef = familyAddendumEntitlementRef({
      userId,
      sessionId,
      breedId,
    });
    const generationToken = crypto.randomUUID();

    const reservation = await db.runTransaction(async (tx) => {
      const userRef = db.collection("users").doc(userId);
      const [freshSessionSnap, addendumSnap, userSnap, ...entitlementSnaps] =
        await Promise.all([
          tx.get(sessionRef),
          tx.get(addendumRef),
          tx.get(userRef),
          ...entitlementRefs.map((ref) => tx.get(ref)),
        ]);
      const freshSession = freshSessionSnap.data() as
        | FamilyQuizSessionDoc
        | undefined;
      if (
        !freshSessionSnap.exists ||
        !freshSession ||
        freshSession.status !== "completed" ||
        !participantUidsForSession(freshSession).includes(userId)
      ) {
        throw new HttpsError(
          "failed-precondition",
          "This Family Quiz is no longer available."
        );
      }

      const addendum = addendumSnap.data() || {};
      const callerIndex = participantUids.indexOf(userId);
      const callerEntitlement = entitlementSnaps[callerIndex]?.data();
      const hasCallerEntitlement = hasFamilyAddendumContent(callerEntitlement);
      const hasCompletedPurchase =
        hasFamilyAddendumContent(addendum) &&
        (addendum.purchaseCompletedAt != null ||
          entitlementSnaps.some((snapshot) =>
            hasFamilyAddendumContent(snapshot.data())
          ));
      const reservedAt = addendum.reservedAt as
        | admin.firestore.Timestamp
        | undefined;
      const hasActiveReservation =
        addendum.state === "generating" &&
        reservedAt instanceof admin.firestore.Timestamp &&
        reservedAt.toMillis() >
          Date.now() - FAMILY_ADDENDUM_RESERVATION_TTL_MS;
      const action = familyAddendumUnlockAction({
        hasCallerEntitlement,
        hasCompletedPurchase,
        hasActiveReservation,
      });

      if (action === "return_entitlement") {
        return {
          kind: "entitlement" as const,
          addendum: callerEntitlement,
          cachedMarkdown: null,
        };
      }

      if (action === "grant_completed_purchase") {
        const completedAddendum = {
          ...addendum,
          state: "ready",
          purchaseCompletedAt:
            addendum.purchaseCompletedAt ||
            admin.firestore.FieldValue.serverTimestamp(),
          generationToken: admin.firestore.FieldValue.delete(),
          reservedBy: admin.firestore.FieldValue.delete(),
          reservedAt: admin.firestore.FieldValue.delete(),
          purchasedBy: admin.firestore.FieldValue.delete(),
        };
        tx.set(addendumRef, completedAddendum, {merge: true});
        for (const entitlementRef of entitlementRefs) {
          tx.set(
            entitlementRef,
            familyAddendumEntitlementData({
              addendum,
            }),
            {merge: true}
          );
        }
        return {
          kind: "completed_purchase" as const,
          addendum,
          cachedMarkdown: null,
        };
      }

      if (action === "wait_for_generation") {
        return {
          kind: "generating" as const,
          addendum: null,
          cachedMarkdown: null,
        };
      }

      const wallet = userSnap.data()?.wallet || {};
      const hasUnlimited = wallet.has_unlimited_comparisons === true;
      const credits = Number(wallet.report_credits || 0);
      if (!hasUnlimited && credits <= 0) {
        throw new HttpsError("resource-exhausted", "Insufficient credits.");
      }

      tx.set(
        addendumRef,
        {
          sessionId,
          breedId,
          breedName,
          participantCount: session.result?.participantCount ?? 0,
          state: "generating",
          generationToken,
          reservedBy: userId,
          reservedAt: admin.firestore.Timestamp.now(),
          updatedAt: admin.firestore.FieldValue.serverTimestamp(),
        },
        {merge: true}
      );
      return {
        kind: "reserved" as const,
        addendum: null,
        cachedMarkdown: markdownForLocale({data: addendum, locale}) || null,
      };
    });

    if (reservation.kind === "entitlement" ||
        reservation.kind === "completed_purchase") {
      const localized = await getFamilyAddendumForLocale({
        userId,
        sessionRef,
        session,
        sessionId,
        breedId,
        locale,
        apiKey: geminiApiKey.value(),
      });
      return {
        status: "success",
        addendum: localized.addendum,
        source: localized.source,
      };
    }
    if (reservation.kind === "generating") {
      throw new HttpsError(
        "aborted",
        "Your family plan is already being prepared. Please try again shortly."
      );
    }

    let markdown = reservation.cachedMarkdown;
    let source = markdown == null ? "gemini" : "session_cache";

    try {
      if (markdown == null) {
        const model = getGeminiModel(geminiApiKey.value(), 1800);
        const prompt = `
You are an expert dog ownership mediator for Dogality. Respond only in ${languageName(locale)}.
Create a concise Family Decision Addendum for ${breedName}. This is an add-on to an existing ownership report, not a breed profile.
Use the trusted family profile below. Do not invent personal facts or restate generic breed advice.
${reportProfileSummary(profile)}
Write Markdown with these concepts in this exact order, translating headings naturally into ${languageName(locale)}:
## Shared verdict
## Family deal-breakers
## Trade-offs to agree on
## Suggested division of care
## First 30 days together
Keep every section practical and concise. Start directly with the first heading.`;
        const result = await model.generateContent(prompt);
        markdown = result.response.text();
        if (!hasFamilyAddendumMarkdown(markdown)) {
          throw new HttpsError("internal", "No content from AI.");
        }
        logAiUsage({operation: "family_addendum", locale, response: result.response});
      }
      const resolvedMarkdown = markdown;

      const purchase = await db.runTransaction(async (tx) => {
        const userRef = db.collection("users").doc(userId);
        const [freshSessionSnap, addendumSnap, userSnap] = await Promise.all([
          tx.get(sessionRef),
          tx.get(addendumRef),
          tx.get(userRef),
        ]);
        const freshSession = freshSessionSnap.data() as
          | FamilyQuizSessionDoc
          | undefined;
        if (
          !freshSessionSnap.exists ||
          !freshSession ||
          freshSession.status !== "completed" ||
          !participantUidsForSession(freshSession).includes(userId)
        ) {
          throw new HttpsError(
            "failed-precondition",
            "This Family Quiz is no longer available."
          );
        }
        if (addendumSnap.data()?.generationToken !== generationToken) {
          throw new HttpsError(
            "aborted",
            "The family plan reservation changed. Please try again."
          );
        }

        const wallet = userSnap.data()?.wallet || {};
        const hasUnlimited = wallet.has_unlimited_comparisons === true;
        const credits = Number(wallet.report_credits || 0);
        if (!hasUnlimited && credits <= 0) {
          throw new HttpsError("resource-exhausted", "Insufficient credits.");
        }
        if (!hasUnlimited) {
          tx.update(userRef, {
            "wallet.report_credits": admin.firestore.FieldValue.increment(-1),
          });
        }

        const readyAddendum = {
          sessionId,
          breedId,
          breedName,
          ...localizedMarkdownFields({
            existing: addendumSnap.data(),
            locale,
            markdown: resolvedMarkdown,
          }),
          participantCount: freshSession.result?.participantCount ?? 0,
          state: "ready",
          createdAt: admin.firestore.FieldValue.serverTimestamp(),
          updatedAt: admin.firestore.FieldValue.serverTimestamp(),
          purchaseCompletedAt: admin.firestore.FieldValue.serverTimestamp(),
          purchasedBy: admin.firestore.FieldValue.delete(),
          generationToken: admin.firestore.FieldValue.delete(),
          reservedBy: admin.firestore.FieldValue.delete(),
          reservedAt: admin.firestore.FieldValue.delete(),
        };
        tx.set(addendumRef, readyAddendum, {merge: true});
        for (const participantUid of participantUidsForSession(freshSession)) {
          tx.set(
            familyAddendumEntitlementRef({
              userId: participantUid,
              sessionId,
              breedId,
            }),
            familyAddendumEntitlementData({
              addendum: readyAddendum,
            })
          );
        }
        return {hasUnlimited};
      });

      const currentEntitlement = await callerEntitlementRef.get();
      if (purchase.hasUnlimited) source = "unlimited";
      logger.info("Family addendum unlocked", {
        metricEvent: "report_unlock",
        reportType: "family_addendum",
        locale,
        charged: !purchase.hasUnlimited,
        source,
      });
      return {
        status: "success",
        addendum: currentEntitlement.data(),
        source,
      };
    } catch (error) {
      await clearFamilyAddendumReservation({addendumRef, generationToken});
      logger.error("Family addendum unlock failed", {
        sessionId,
        breedId,
        userId,
        error,
      });
      if (error instanceof HttpsError) throw error;
      throw new HttpsError("internal", "Family plan generation failed.");
    }
  }
);

function comparisonDocId(breed1: string, breed2: string): string {
  return [breed1, breed2]
    .sort()
    .join("_vs_")
    .toLowerCase()
    .replace(/\s+/g, "_");
}

function resolveComparisonBreeds({
  breed1Id,
  breed2Id,
  breed1,
  breed2,
}: {
  breed1Id?: unknown;
  breed2Id?: unknown;
  breed1?: unknown;
  breed2?: unknown;
}): {
  sortedBreeds: [BackendBreed, BackendBreed];
  docId: string;
} {
  const requestedIds = [breed1Id, breed2Id];
  const hasIds = requestedIds.every((value) => typeof value === "string");
  const requestedBreeds = hasIds ?
    (requestedIds as string[]).map((id) => id.trim()).sort() :
    [breed1, breed2].map((value) =>
      typeof value === "string" ? value.trim() : ""
    ).sort();

  if (!requestedBreeds[0] || !requestedBreeds[1]) {
    throw new HttpsError("invalid-argument", "Missing breeds to compare.", {
      reason: "COMPARISON_BREEDS_REQUIRED",
    });
  }
  if (requestedBreeds[0] === requestedBreeds[1]) {
    throw new HttpsError("invalid-argument", "Select two different breeds.", {
      reason: "COMPARISON_BREEDS_DUPLICATE",
    });
  }

  const resolvedBreeds = requestedBreeds.map((value) =>
    hasIds ?
      backendBreeds.find((breed) => breed.id === value) :
      backendBreeds.find((breed) => breed.name === value)
  );

  if (!resolvedBreeds[0] || !resolvedBreeds[1]) {
    throw new HttpsError("invalid-argument", "Unknown breed requested.", {
      reason: "COMPARISON_BREED_UNKNOWN",
    });
  }

  return {
    sortedBreeds: [resolvedBreeds[0], resolvedBreeds[1]],
    docId: comparisonDocId(resolvedBreeds[0].name, resolvedBreeds[1].name),
  };
}

function comparisonCacheReference({
  docId,
  locale,
}: {
  docId: string;
  locale: SupportedContentLocale;
}): FirebaseFirestore.DocumentReference {
  return db.collection("breed_comparisons").doc(localizedCacheId(docId, locale));
}

function comparisonBreedFacts(breed: BackendBreed): string {
  return `${breed.name}: size ${breed.specs.size}/5, energy ${breed.specs.energyLevel}/5, trainability ${breed.specs.trainability}/5, grooming ${breed.specs.groomingNeeds}/5, child friendliness ${breed.specs.kidsFriendly}/5, barking ${breed.specs.barkingLevel}/5.`;
}

async function returnUnlockedComparison({
  userId,
  breed1,
  breed2,
  locale,
  apiKey,
}: {
  userId: string;
  breed1: string;
  breed2: string;
  locale: SupportedContentLocale;
  apiKey: string;
}): Promise<{
  markdown: string;
  source: string;
  sourceLocale: SupportedContentLocale;
}> {
  const docId = comparisonDocId(breed1, breed2);
  const unlockedRef = db
    .collection("users")
    .doc(userId)
    .collection("unlocked_comparisons")
    .doc(docId);
  const unlockedSnap = await unlockedRef.get();
  const unlocked = unlockedSnap.data();
  const unlockedMarkdown = markdownForLocale({data: unlocked, locale});

  if (unlockedMarkdown) {
    logAiCacheHit({
      operation: "comparison",
      locale,
      source: "unlocked_cache",
    });
    return {markdown: unlockedMarkdown, source: "unlocked_cache", sourceLocale: locale};
  }

  if (!unlockedSnap.exists) {
    throw new HttpsError("permission-denied", "Comparison has not been unlocked.", {
      reason: "COMPARISON_NOT_UNLOCKED",
    });
  }

  const localizedCacheRef = comparisonCacheReference({docId, locale});
  const localizedCacheSnap = await localizedCacheRef.get();
  const localizedMarkdown = markdownForLocale({
    data: localizedCacheSnap.data(),
    locale,
  });
  if (localizedMarkdown) {
    await unlockedRef.set({
      ...localizedMarkdownFields({
        existing: unlocked,
        locale,
        markdown: localizedMarkdown,
      }),
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    }, {merge: true});
    logAiCacheHit({
      operation: "comparison",
      locale,
      source: "global_locale_cache",
    });
    return {
      markdown: localizedMarkdown,
      source: "global_locale_cache",
      sourceLocale: locale,
    };
  }

  const baseCacheRef = comparisonCacheReference({
    docId,
    locale: defaultContentLocale,
  });
  const source = firstAvailableMarkdown(unlocked) ||
    firstAvailableMarkdown((await baseCacheRef.get()).data());
  if (!source) {
    throw new HttpsError("not-found", "Unlocked comparison is unavailable.", {
      reason: "COMPARISON_SOURCE_MISSING",
    });
  }

  const reservationId = crypto.randomUUID();
  const reservation = await db.runTransaction(async (tx) => {
    const currentSnap = await tx.get(unlockedRef);
    const current = currentSnap.data();
    const currentMarkdown = markdownForLocale({data: current, locale});
    if (currentMarkdown) return {kind: "cached" as const, markdown: currentMarkdown};
    const activeReservation = (current?.localeReservations as
      | Record<string, unknown>
      | undefined)?.[locale];
    if (hasActiveLocaleReservation({reservation: activeReservation})) {
      return {kind: "generating" as const, markdown: ""};
    }
    tx.update(unlockedRef, {
      [`localeReservations.${locale}`]: {
        reservationId,
        reservedAt: admin.firestore.Timestamp.now(),
      },
    });
    return {kind: "reserved" as const, markdown: ""};
  });
  if (reservation.kind === "cached") {
    logAiCacheHit({
      operation: "comparison",
      locale,
      source: "unlocked_cache",
    });
    return {
      markdown: reservation.markdown,
      source: "unlocked_cache",
      sourceLocale: locale,
    };
  }
  if (reservation.kind === "generating") {
    throw new HttpsError(
      "aborted",
      "This language version is being prepared. Please try again shortly.",
      {reason: "LOCALIZED_CONTENT_IN_PROGRESS"}
    );
  }

  try {
    const markdown = await translateMarkdown({
      markdown: source.markdown,
      sourceLocale: source.locale,
      targetLocale: locale,
      apiKey,
      contentType: "breed comparison",
      maxOutputTokens: 2200,
    });
    await db.runTransaction(async (tx) => {
      const [currentUnlockSnap, currentCacheSnap] = await Promise.all([
        tx.get(unlockedRef),
        tx.get(localizedCacheRef),
      ]);
      const current = currentUnlockSnap.data();
      if (markdownForLocale({data: current, locale})) return;
      const activeReservation = (current?.localeReservations as
        | Record<string, unknown>
        | undefined)?.[locale] as {reservationId?: unknown} | undefined;
      if (activeReservation?.reservationId !== reservationId) {
        throw new HttpsError("aborted", "The language request changed. Please try again.", {
          reason: "LOCALIZED_CONTENT_RESERVATION_CHANGED",
        });
      }
      tx.set(localizedCacheRef, {
        breed1,
        breed2,
        ...localizedMarkdownFields({
          existing: currentCacheSnap.data(),
          locale,
          markdown,
        }),
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
      }, {merge: true});
      tx.set(unlockedRef, {
        ...localizedMarkdownFields({existing: current, locale, markdown}),
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      }, {merge: true});
      tx.update(unlockedRef, {
        [`localeReservations.${locale}`]: admin.firestore.FieldValue.delete(),
      });
    });
    return {markdown, source: "translated", sourceLocale: source.locale};
  } catch (error) {
    await db.runTransaction(async (tx) => {
      const current = (await tx.get(unlockedRef)).data();
      const activeReservation = (current?.localeReservations as
        | Record<string, unknown>
        | undefined)?.[locale] as {reservationId?: unknown} | undefined;
      if (activeReservation?.reservationId === reservationId) {
        tx.update(unlockedRef, {
          [`localeReservations.${locale}`]: admin.firestore.FieldValue.delete(),
        });
      }
    });
    throw error;
  }
}

export const getUnlockedComparison = onCall(
  {secrets: [geminiApiKey], timeoutSeconds: 60, enforceAppCheck: true},
  async (request) => {
    const userId = request.auth?.uid;
    if (!userId) {
      throw new HttpsError("unauthenticated", "User must be logged in.");
    }

    const {sortedBreeds} = resolveComparisonBreeds({
      breed1Id: request.data?.breed1Id,
      breed2Id: request.data?.breed2Id,
      breed1: request.data?.breed1,
      breed2: request.data?.breed2,
    });

    return returnUnlockedComparison({
      userId,
      breed1: sortedBreeds[0].name,
      breed2: sortedBreeds[1].name,
      locale: requestedContentLocale(request.data?.locale),
      apiKey: geminiApiKey.value(),
    });
  }
);

export const compareBreeds = onCall(
  {secrets: [geminiApiKey], timeoutSeconds: 60, enforceAppCheck: true},
  async (request) => {
    const userId = request.auth?.uid;
    if (!userId) throw new HttpsError("unauthenticated", "User must be logged in.");

    const {sortedBreeds, docId} = resolveComparisonBreeds({
      breed1Id: request.data?.breed1Id,
      breed2Id: request.data?.breed2Id,
      breed1: request.data?.breed1,
      breed2: request.data?.breed2,
    });
    const [breedA, breedB] = sortedBreeds;
    const locale = requestedContentLocale(request.data?.locale);
    const userRef = db.collection("users").doc(userId);
    const unlockedRef = userRef.collection("unlocked_comparisons").doc(docId);
    const comparisonRef = comparisonCacheReference({docId, locale});

    const existingUnlock = await unlockedRef.get();
    if (existingUnlock.exists) {
      try {
        return await returnUnlockedComparison({
          userId,
          breed1: breedA.name,
          breed2: breedB.name,
          locale,
          apiKey: geminiApiKey.value(),
        });
      } catch (error) {
        if (!(error instanceof HttpsError) || error.code !== "not-found") {
          throw error;
        }
      }

      throw new HttpsError(
        "failed-precondition",
        "Your comparison is still being prepared. Try again shortly."
      );
    }

    const cachedComparison = await comparisonRef.get();
    const cachedMarkdown = markdownForLocale({
      data: cachedComparison.data(),
      locale,
    });
    if (cachedComparison.exists &&
        (typeof cachedMarkdown !== "string" || !cachedMarkdown.trim())) {
      throw new HttpsError("data-loss", "Cached comparison is invalid.");
    }

    if (typeof cachedMarkdown === "string") {
      const cachedUnlock = await db.runTransaction(async (tx) => {
        const [userSnap, unlockedSnap] = await Promise.all([
          tx.get(userRef),
          tx.get(unlockedRef),
        ]);

        const existingMarkdown = markdownForLocale({
          data: unlockedSnap.data(),
          locale,
        });
        if (existingMarkdown) {
          return {
            markdown: existingMarkdown,
            source: "unlocked_cache",
            sourceLocale: locale,
          };
        }

        if (!userSnap.exists) {
          throw new HttpsError("failed-precondition", "User account is not ready.");
        }

        const wallet = userSnap.data()?.wallet || {};
        const hasUnlimited = wallet.has_unlimited_comparisons === true;
        const credits = typeof wallet.report_credits === "number" ?
          wallet.report_credits :
          0;
        if (!hasUnlimited && credits <= 0) {
          throw new HttpsError("resource-exhausted", "Insufficient credits.");
        }

        if (!hasUnlimited) {
          tx.update(userRef, {
            "wallet.report_credits": admin.firestore.FieldValue.increment(-1),
          });
        }

        tx.set(unlockedRef, {
          unlockedAt: admin.firestore.FieldValue.serverTimestamp(),
          breed1: breedA.name,
          breed2: breedB.name,
          breed1Id: breedA.id,
          breed2Id: breedB.id,
          ...localizedMarkdownFields({
            existing: unlockedSnap.data(),
            locale,
            markdown: cachedMarkdown,
          }),
        });

        return {markdown: cachedMarkdown, source: "cache", sourceLocale: locale};
      });

      return cachedUnlock;
    }

    const reservationId = crypto.randomUUID();
    const reservation = await db.runTransaction(async (tx) => {
      const [userSnap, unlockedSnap] = await Promise.all([
        tx.get(userRef),
        tx.get(unlockedRef),
      ]);

      const existingMarkdown = markdownForLocale({
        data: unlockedSnap.data(),
        locale,
      });
      if (existingMarkdown) {
        return {alreadyUnlocked: true, markdown: existingMarkdown};
      }

      if (unlockedSnap.exists) {
        throw new HttpsError(
          "failed-precondition",
          "Your comparison is already being prepared. Try again shortly."
        );
      }

      if (!userSnap.exists) {
        throw new HttpsError("failed-precondition", "User account is not ready.");
      }

      const wallet = userSnap.data()?.wallet || {};
      const hasUnlimited = wallet.has_unlimited_comparisons === true;
      const credits = typeof wallet.report_credits === "number" ?
        wallet.report_credits :
        0;
      if (!hasUnlimited && credits <= 0) {
        throw new HttpsError("resource-exhausted", "Insufficient credits.");
      }

      if (!hasUnlimited) {
        tx.update(userRef, {
          "wallet.report_credits": admin.firestore.FieldValue.increment(-1),
        });
      }

      tx.set(unlockedRef, {
        status: "generating",
        reservationId,
        creditReserved: !hasUnlimited,
        reservedAt: admin.firestore.FieldValue.serverTimestamp(),
        breed1: breedA.name,
        breed2: breedB.name,
        breed1Id: breedA.id,
        breed2Id: breedB.id,
      });

      return {alreadyUnlocked: false, creditReserved: !hasUnlimited};
    });

    if (reservation.alreadyUnlocked) {
      return {
        markdown: reservation.markdown,
        source: "unlocked_cache",
        sourceLocale: locale,
      };
    }

    try {
      logger.info(`Cache miss for ${docId}. Calling Gemini...`);
      const model = getGeminiModel(geminiApiKey.value(), 2200);
      const prompt = `
        You are an expert cynologist for the 'Dogality' app. Respond only in ${languageName(locale)}.
        Compare these two dog breeds using only the verified data below. Do not invent facts that conflict with it.
        ${comparisonBreedFacts(breedA)}
        ${comparisonBreedFacts(breedB)}

        Format the entire response in Markdown. Use emojis to make it engaging.
        Keep each section to 3–5 sentences maximum.
        Use exactly these sections in this order:

        Translate every section heading naturally into ${languageName(locale)} while preserving this order:
        ## 🏆 Quick Comparison
        (A Markdown table with rows: Size, Energy Level, Grooming Needs, Trainability, Good with Kids, Best for)
        ## 🏠 Living Conditions
        ## ⚡ Energy & Activity
        ## 🧠 Trainability
        ## 🛁 Grooming & Health
        ## 💡 Final Verdict
        (Clearly recommend which breed suits which type of owner)
        Start directly with the first Markdown heading.
      `;
      const result = await model.generateContent(prompt).catch((error) => {
        logger.error("Gemini error:", error);
        throw new HttpsError("internal", "Failed to generate comparison.");
      });
      const generatedMarkdown = result.response.text();
      if (!generatedMarkdown?.trim()) {
        throw new HttpsError("internal", "Comparison generation returned no content.");
      }
      logAiUsage({
        operation: "comparison",
        locale,
        response: result.response,
        userCreditConsumed: reservation.creditReserved,
      });

      const markdown = await db.runTransaction(async (tx) => {
        const currentComparison = await tx.get(comparisonRef);
        const currentMarkdown = currentComparison.data()?.markdown;
        if (typeof currentMarkdown === "string" && currentMarkdown.trim()) {
          return currentMarkdown;
        }

        tx.set(comparisonRef, {
          breed1: breedA.name,
          breed2: breedB.name,
          breed1Id: breedA.id,
          breed2Id: breedB.id,
          ...localizedMarkdownFields({
            existing: currentComparison.data(),
            locale,
            markdown: generatedMarkdown,
          }),
          createdAt: admin.firestore.FieldValue.serverTimestamp(),
        });
        return generatedMarkdown;
      });

      await unlockedRef.set({
        unlockedAt: admin.firestore.FieldValue.serverTimestamp(),
        breed1: breedA.name,
        breed2: breedB.name,
        breed1Id: breedA.id,
        breed2Id: breedB.id,
        ...localizedMarkdownFields({
          existing: undefined,
          locale,
          markdown,
        }),
      });

      logger.info("Comparison report unlocked", {
        metricEvent: "report_unlock",
        reportType: "comparison",
        locale,
        charged: reservation.creditReserved,
        source: markdown == generatedMarkdown ? "gemini" : "cache",
      });

      return {
        markdown,
        source: markdown == generatedMarkdown ? "gemini" : "cache",
        sourceLocale: locale,
      };
    } catch (error) {
      await db.runTransaction(async (tx) => {
        const reservationSnap = await tx.get(unlockedRef);
        const reservationData = reservationSnap.data();
        if (reservationData?.reservationId !== reservationId) return;

        if (reservationData.creditReserved === true) {
          tx.update(userRef, {
            "wallet.report_credits": admin.firestore.FieldValue.increment(1),
          });
        }
        tx.delete(unlockedRef);
      });
      throw error;
    }
  }
);

export const onRevenueCatEvent = onRequest(
  {secrets: [rcWebhookSecret]},
  async (req, res) => {
    const authHeader = req.headers.authorization;
    if (!authHeader || authHeader !== `Bearer ${rcWebhookSecret.value()}`) {
      logger.warn("Unauthorized webhook call");
      res.status(401).send("Unauthorized");
      return;
    }

    if (req.method !== "POST") {
      res.status(405).send("Method Not Allowed");
      return;
    }

    const event = req.body?.event;
    if (!event) {
      res.status(400).send("Invalid event: missing event");
      return;
    }

    const eventId: string | undefined = event.id;
    const type: string | undefined = event.type;
    const userId: string | undefined = event.app_user_id;
    const originalAppUserId: string = event.original_app_user_id || userId;
    const productId: string | undefined = event.product_id;

    if (!eventId || !type || !userId) {
      logger.warn("Missing required event fields", {eventId, type, userId});
      res.status(400).send("Invalid event: missing fields");
      return;
    }

    if (isMyDogsPremiumProduct(productId ?? "")) {
      const premiumEventTypes = [
        "INITIAL_PURCHASE",
        "RENEWAL",
        "PRODUCT_CHANGE",
        "UNCANCELLATION",
        "EXPIRATION",
      ];
      if (!premiumEventTypes.includes(type)) {
        logger.info(`Ignored premium event type: ${type}`);
        res.status(200).send("Ignored event type");
        return;
      }

      const eventRef = db.collection("processed_webhook_events").doc(eventId);
      const userRef = db.collection("users").doc(userId);
      const premiumRef = userRef.collection("premium_status").doc("my_dogs");
      const expirationAtMs = Number(event.expiration_at_ms);
      const expiresAt = Number.isFinite(expirationAtMs) ?
        admin.firestore.Timestamp.fromMillis(expirationAtMs) :
        null;
      const isActive = type !== "EXPIRATION";

      try {
        await db.runTransaction(async (tx) => {
          const [eventDoc, userDoc] = await Promise.all([
            tx.get(eventRef),
            tx.get(userRef),
          ]);
          if (eventDoc.exists) return;

          if (!userDoc.exists) {
            tx.set(eventRef, {
              processedAt: admin.firestore.FieldValue.serverTimestamp(),
              expireAt: thirtyDaysFromNow(),
              userId,
              eventType: type,
              productId,
              premiumUpdated: false,
              error: "user_not_found",
            });
            return;
          }

          tx.set(premiumRef, {
            isActive,
            productId,
            expiresAt,
            updatedAt: admin.firestore.FieldValue.serverTimestamp(),
          });
          tx.set(eventRef, {
            processedAt: admin.firestore.FieldValue.serverTimestamp(),
            expireAt: thirtyDaysFromNow(),
            userId,
            eventType: type,
            productId,
            premiumUpdated: true,
          });
        });
        logger.info(`Processed ${type} for My Dogs Premium: ${userId}`);
        res.status(200).send("OK");
      } catch (error) {
        logger.error("Error processing My Dogs Premium event:", error);
        res.status(500).send("Internal Server Error");
      }
      return;
    }

    const allowedTypes = ["INITIAL_PURCHASE", "NON_RENEWING_PURCHASE"];
    if (!allowedTypes.includes(type)) {
      logger.info(`Ignored event type: ${type}`);
      res.status(200).send("Ignored event type");
      return;
    }

    const credits = creditsForProductId(productId ?? "");
    if (credits === 0) {
      logger.warn(`Unknown productId: ${productId}, eventId: ${eventId}`);
      res.status(200).send("Unknown product, ignored");
      return;
    }

    const eventRef = db.collection("processed_webhook_events").doc(eventId);
    const userRef = db.collection("users").doc(userId);
    const purchasesRef = db.collection("purchases").doc(originalAppUserId);

    try {
      await db.runTransaction(async (tx) => {
        const eventDoc = await tx.get(eventRef);

        if (eventDoc.exists) {
          logger.info(`Duplicate webhook event ignored: ${eventId}`);
          return;
        }

        const userDoc = await tx.get(userRef);

        if (!userDoc.exists) {
          logger.warn(`User not found for webhook: ${userId}, eventId: ${eventId}`);
          tx.set(eventRef, {
            processedAt: admin.firestore.FieldValue.serverTimestamp(),
            expireAt: thirtyDaysFromNow(),
            userId,
            eventType: type,
            productId: productId ?? null,
            creditsAdded: 0,
            error: "user_not_found",
          });
          return;
        }

        tx.set(
          userRef,
          {wallet: {report_credits: admin.firestore.FieldValue.increment(credits)}},
          {merge: true}
        );

        tx.set(
          purchasesRef,
          {
            total_credits_purchased: admin.firestore.FieldValue.increment(credits),
            last_purchase_at: admin.firestore.FieldValue.serverTimestamp(),
            last_product_id: productId ?? null,
          },
          {merge: true}
        );

        tx.set(eventRef, {
          processedAt: admin.firestore.FieldValue.serverTimestamp(),
          expireAt: thirtyDaysFromNow(),
          userId,
          eventType: type,
          productId: productId ?? null,
          creditsAdded: credits,
        });
      });

      logger.info(`Processed ${type} for ${userId}: +${credits} credits (eventId: ${eventId})`);
      res.status(200).send("OK");
    } catch (error) {
      logger.error("Error processing RevenueCat event:", error);
      res.status(500).send("Internal Server Error");
    }
  }
);

type FamilyQuizAnswers = Record<string, unknown>;

type FamilyQuizParticipantStatus = "joined" | "started" | "completed";

type FamilyQuizParticipant = {
  id: string;
  displayName: string;
  status: FamilyQuizParticipantStatus;
  joinedAt: admin.firestore.Timestamp | admin.firestore.FieldValue;
  startedAt: admin.firestore.Timestamp | null;
  completedAt: admin.firestore.Timestamp | null;
};

// Private participant records are deliberately kept in a server-only
// subcollection. The session document is read by every family member, so it
// must never contain answer payloads. participantUids exists only to enforce
// membership in Firestore rules and is never used as client-supplied identity.
type FamilyQuizPrivateParticipant = {
  participantId: string;
  uid: string;
  answers: FamilyQuizAnswers | null;
  currentQuestionIndex?: number;
};


type FamilyQuizConflictSeverity = "low" | "medium" | "high";

type FamilyQuizConflict = {
  code: string;
  title: string;
  description: string;
  severity: FamilyQuizConflictSeverity;
  // Distinct household choices only, never participant IDs or raw answers.
  valueCodes?: string[];
};

type FamilyQuizBreedMatch = {
  breedId: string;
  breedName: string;
  score: number;
  reasons: string[];
  warnings: string[];
};

type FamilyQuizResult = {
  sessionId: string;
  generatedAt: string;
  participantCount: number;
  matches: FamilyQuizBreedMatch[];
  conflicts: FamilyQuizConflict[];
};

type FamilyQuizSessionStatus =
  | "lobby"
  | "in_progress"
  | "completed"
  | "expired";

type FamilyQuizSessionDoc = {
  code: string;
  status: FamilyQuizSessionStatus;
  hostParticipantId: string;
  participantUids: string[];
  createdAt: admin.firestore.Timestamp | admin.firestore.FieldValue;
  updatedAt: admin.firestore.Timestamp | admin.firestore.FieldValue;
  expiresAt: admin.firestore.Timestamp;
  participantCount: number;
  joiningClosed?: boolean;
  participants: FamilyQuizParticipant[];
  result: FamilyQuizResult | null;
};

type FamilyQuizLookupRole = "host" | "member";

type FamilyQuizSessionLookupDoc = {
  sessionId: string;
  code: string;
  status: FamilyQuizSessionStatus;
  role: FamilyQuizLookupRole;
  participantId: string;
  participantCount: number;
  updatedAt: admin.firestore.Timestamp | admin.firestore.FieldValue;
  expiresAt: admin.firestore.Timestamp;
};

/** Returns the server-only participant record for one authenticated user. */
function familyQuizPrivateParticipantRef(
  sessionRef: FirebaseFirestore.DocumentReference,
  uid: string
): FirebaseFirestore.DocumentReference {
  return sessionRef.collection("private_participants").doc(uid);
}

/** Extracts validated participant UIDs from a privacy-schema session. */
function participantUidsForSession(data: FamilyQuizSessionDoc): string[] {
  return Array.isArray(data.participantUids) ?
    data.participantUids.filter(
      (uid): uid is string => typeof uid === "string"
    ) :
    [];
}

/** Reads answer records which are intentionally unavailable to Flutter. */
async function readFamilyQuizPrivateParticipants(
  tx: FirebaseFirestore.Transaction,
  sessionRef: FirebaseFirestore.DocumentReference,
  participantUids: string[]
): Promise<FamilyQuizPrivateParticipant[]> {
  const snapshots = await Promise.all(
    participantUids.map((uid) =>
      tx.get(familyQuizPrivateParticipantRef(sessionRef, uid))
    )
  );

  return snapshots.flatMap((snapshot) => {
    if (!snapshot.exists) return [];

    const data = snapshot.data() as FamilyQuizPrivateParticipant | undefined;
    if (
      !data ||
      typeof data.uid !== "string" ||
      typeof data.participantId !== "string"
    ) {
      return [];
    }

    return [data];
  });
}

async function upsertFamilyQuizSessionLookup({
  uid,
  sessionId,
  code,
  status,
  role,
  participantId,
  participantCount,
  updatedAt,
  expiresAt,
}: {
  uid: string;
  sessionId: string;
  code: string;
  status: FamilyQuizSessionStatus;
  role: FamilyQuizLookupRole;
  participantId: string;
  participantCount: number;
  updatedAt: admin.firestore.Timestamp | admin.firestore.FieldValue;
  expiresAt: admin.firestore.Timestamp;
}): Promise<void> {
  const lookupRef = db
    .collection("users")
    .doc(uid)
    .collection("familyQuizSessions")
    .doc(sessionId);

  const lookupData: FamilyQuizSessionLookupDoc = {
    sessionId,
    code,
    status,
    role,
    participantId,
    participantCount,
    updatedAt,
    expiresAt,
  };

  await lookupRef.set(lookupData, {merge: true});
}

async function syncFamilyQuizSessionLookups({
  sessionId,
  data,
}: {
  sessionId: string;
  data: FamilyQuizSessionDoc;
}): Promise<void> {
  const participants = Array.isArray(data.participants) ? data.participants : [];
  const participantUids = Array.isArray(data.participantUids) ?
    data.participantUids :
    [];
  const writes: Promise<void>[] = [];

  for (let index = 0; index < participants.length; index++) {
    const participant = participants[index];
    const uid = participantUids[index];
    if (!uid || uid.length < 3) {
      continue;
    }

    const role: FamilyQuizLookupRole =
      participant.id === data.hostParticipantId ? "host" : "member";

    writes.push(
      upsertFamilyQuizSessionLookup({
        uid,
        sessionId,
        code: data.code,
        status: data.status,
        role,
        participantId: participant.id,
        participantCount: participants.length,
        updatedAt: data.updatedAt,
        expiresAt: data.expiresAt,
      })
    );
  }

  await Promise.all(writes);
}

type RawBreed = {
  id: string;
  name: string;
  api_breed_key: string;
  specs?: {
    energy_level?: number;
    size?: number;
    trainability?: number;
    barking_level?: number;
    grooming_needs?: number;
    cold_tolerance?: number;
    heat_tolerance?: number;
    kids_friendly?: number;
    independence_level?: number;
    protectiveness?: number;
    hypoallergenic?: boolean;
  };
  description?: string;
  tags?: string[];
  image_url_endpoint?: string;
};

type BackendBreedSpecs = {
  energyLevel: number;
  size: number;
  trainability: number;
  barkingLevel: number;
  groomingNeeds: number;
  coldTolerance: number;
  heatTolerance: number;
  kidsFriendly: number;
  independenceLevel: number;
  protectiveness: number;
  hypoallergenic: boolean;
};

type BackendBreed = {
  id: string;
  name: string;
  apiBreedKey: string;
  specs: BackendBreedSpecs;
  description: string;
  tags: string[];
  imageUrlEndpoint: string;
};

type BackendScoredBreed = {
  breed: BackendBreed;
  matchPercentage: number;
  matchReasons: string[];
  warnings: string[];
  exactMatches: number;
  softMatches: number;
  penalty: number;
  perfectCoreMatch: boolean;
};

type NumericBreedSpecKey =
  | "energyLevel"
  | "size"
  | "trainability"
  | "barkingLevel"
  | "groomingNeeds"
  | "coldTolerance"
  | "heatTolerance"
  | "kidsFriendly"
  | "independenceLevel"
  | "protectiveness";

const MATCHING_MIN_SCORE = 10;
const MATCHING_MAX_SCORE = 100;
const MATCHING_NON_PERFECT_CAP = 95;
const MATCHING_MAX_RESULTS = 5;
const MATCHING_SOFT_MATCH_THRESHOLD = 40;

const backendBreeds: BackendBreed[] = (
  Array.isArray(breedsData) ? breedsData : []
).map(mapRawBreedToBackendBreed);

function mapRawBreedToBackendBreed(raw: RawBreed): BackendBreed {
  const specs = raw.specs || {};

  return {
    id: raw.id,
    name: raw.name,
    apiBreedKey: raw.api_breed_key,
    specs: {
      energyLevel: asInt(specs.energy_level, 3),
      size: asInt(specs.size, 3),
      trainability: asInt(specs.trainability, 3),
      barkingLevel: asInt(specs.barking_level, 3),
      groomingNeeds: asInt(specs.grooming_needs, 3),
      coldTolerance: asInt(specs.cold_tolerance, 3),
      heatTolerance: asInt(specs.heat_tolerance, 3),
      kidsFriendly: asInt(specs.kids_friendly, 3),
      independenceLevel: asInt(specs.independence_level, 3),
      protectiveness: asInt(specs.protectiveness, 3),
      hypoallergenic: specs.hypoallergenic === true,
    },
    description: raw.description || "",
    tags: Array.isArray(raw.tags) ? raw.tags : [],
    imageUrlEndpoint: raw.image_url_endpoint || "",
  };
}

function asBool(value: unknown): boolean {
  return value === true || value === 1;
}

function asInt(value: unknown, fallback: number): number {
  return typeof value === "number" && Number.isFinite(value) ? value : fallback;
}

function addUniqueString(target: string[], value: string): void {
  if (!target.includes(value)) {
    target.push(value);
  }
}

function toSerializableValue(value: unknown): string {
  if (value === null || value === undefined) {
    return "unknown";
  }

  if (
    typeof value === "string" ||
    typeof value === "number" ||
    typeof value === "boolean"
  ) {
    return String(value);
  }

  try {
    return JSON.stringify(value);
  } catch (_) {
    return String(value);
  }
}

function aggregateFamilyAnswers(
  answersList: FamilyQuizAnswers[]
): Record<string, unknown> {
  const result: Record<string, unknown> = {};
  const allKeys = new Set(
    answersList.flatMap((answers) => Object.keys(answers))
  );

  for (const key of allKeys) {
    const values = answersList
      .map((answers) => answers[key])
      .filter((value) => value !== undefined && value !== null);

    if (values.length === 0) {
      continue;
    }

    if (key === "hypoallergenic" || key === "kids") {
      result[key] = values.some((value) => value === true);
      continue;
    }

    if (key === "living_space" || key === "budget") {
      const numericValues = values.filter(
        (value): value is number => typeof value === "number"
      );

      if (numericValues.length > 0) {
        result[key] = Math.min(...numericValues);
        continue;
      }
    }

    if (key === "experience") {
      const numericValues = values.filter(
        (value): value is number => typeof value === "number"
      );

      if (numericValues.length > 0) {
        const average =
          numericValues.reduce((sum, value) => sum + value, 0) /
          numericValues.length;
        result[key] = Math.max(1, Math.min(5, Math.floor(average)));
        continue;
      }
    }

    if (
      key === "activity_level" ||
      key === "grooming" ||
      key === "trainability_preference" ||
      key === "dog_size"
    ) {
      const numericValues = values.filter(
        (value): value is number => typeof value === "number"
      );

      if (numericValues.length > 0) {
        result[key] = Math.round(
          numericValues.reduce((sum, value) => sum + value, 0) /
          numericValues.length
        );
        continue;
      }
    }

    const first = values[0];

    if (typeof first === "boolean") {
      result[key] = values.some((value) => value === true);
      continue;
    }

    if (typeof first === "number") {
      const numericValues = values.filter(
        (value): value is number => typeof value === "number"
      );

      if (numericValues.length > 0) {
        result[key] = Math.round(
          numericValues.reduce((sum, value) => sum + value, 0) /
          numericValues.length
        );
        continue;
      }
    }

    const normalizedValues = values.map(toSerializableValue);
    const counts = new Map<string, number>();

    for (const value of normalizedValues) {
      counts.set(value, (counts.get(value) ?? 0) + 1);
    }

    result[key] = [...counts.entries()].sort((a, b) => b[1] - a[1])[0][0];
  }

  return result;
}

function formatFamilyConflictValues(
  questionKey: string,
  values: string[]
): string[] {
  const labelsByQuestion: Record<string, Record<string, string>> = {
    living_space: {
      "1": "a cozy apartment",
      "3": "a house with a small yard",
      "5": "a house with a large garden or farm",
    },
    dog_size: {
      "1": "a small dog",
      "3": "a medium dog",
      "5": "a large or giant dog",
    },
    activity_level: {
      "1": "low activity weekends",
      "3": "casual walks and moderate activity",
      "5": "hiking, running, and high activity",
    },
    experience: {
      "1": "a first-time owner friendly dog",
      "3": "a dog suited to someone with past dog experience",
      "5": "a dog for an experienced owner or trainer",
    },
    time_commitment: {
      "1": "a dog that is almost never alone",
      "3": "a dog that can stay alone for a few hours",
      "5": "a dog that can handle a full work day alone",
    },
    trainability_preference: {
      "1": "an independent dog with more training challenge",
      "5": "an eager-to-please dog that is easier to train",
    },
    kids: {
      "true": "a dog suited to a home with small children",
      "false": "a dog choice without small-child constraints",
    },
    climate: {
      "1": "a dog suited to a hot climate",
      "3": "a dog suited to mixed weather",
      "5": "a dog suited to cold winters",
    },
    barking: {
      "1": "a quiet dog",
      "5": "a dog where barking is okay",
    },
    grooming: {
      "1": "minimal grooming",
      "5": "daily brushing or regular groomer visits",
    },
    hypoallergenic: {
      "true": "a hypoallergenic or low-shedding dog",
      "false": "a dog where shedding is fine",
    },
    budget: {
      "1": "a budget-friendly dog",
      "5": "a dog with a flexible or high budget",
    },
    dog_role: {
      "1": "a companion or cuddler",
      "3": "a balanced family dog and active companion",
      "5": "an active partner or guard dog",
    },
  };

  return values
    .map((value) => String(value).trim())
    .filter((value) => value.length > 0)
    .map((value) => labelsByQuestion[questionKey]?.[value] ?? value);
}

function joinFamilyConflictValues(values: string[]): string {
  if (values.length == 0) {
    return "different things";
  }

  if (values.length == 1) {
    return values[0];
  }

  if (values.length == 2) {
    return `${values[0]} and ${values[1]}`;
  }

  return `${values.slice(0, -1).join(", ")}, and ${values[values.length - 1]}`;
}

function buildFamilyConflictMetadata(
  questionKey: string,
  values: string[]
): FamilyQuizConflict {
  const formattedValues = formatFamilyConflictValues(questionKey, values);
  const readableValues = joinFamilyConflictValues(formattedValues);

  const conflictMap: Record<string, Omit<FamilyQuizConflict, "code">> = {
    living_space: {
      title: "Living space preferences differ",
      description: `Family members imagine ${readableValues}.`,
      severity: "medium",
    },
    activity_level: {
      title: "Activity expectations differ",
      description: `Family members expect ${readableValues}.`,
      severity: "medium",
    },
    experience: {
      title: "Dog experience levels differ",
      description: `Family members feel more comfortable with ${readableValues}.`,
      severity: "medium",
    },
    time_commitment: {
      title: "Daily time commitment differs",
      description: `Family members disagree between ${readableValues}.`,
      severity: "high",
    },
    kids: {
      title: "Family needs around kids differ",
      description: `Family members need ${readableValues}.`,
      severity: "high",
    },
    climate: {
      title: "Climate preferences differ",
      description: `Family members are picturing ${readableValues}.`,
      severity: "low",
    },
    barking: {
      title: "Noise tolerance differs",
      description: `Family members disagree between ${readableValues}.`,
      severity: "medium",
    },
    grooming: {
      title: "Grooming expectations differ",
      description: `Family members are split between ${readableValues}.`,
      severity: "medium",
    },
    trainability_preference: {
      title: "Training expectations differ",
      description: `Family members want ${readableValues}.`,
      severity: "medium",
    },
    dog_size: {
      title: "Preferred dog size differs",
      description: `Family members are choosing between ${readableValues}.`,
      severity: "medium",
    },
    dog_role: {
      title: "The dog's role differs between family members",
      description: `Family members picture ${readableValues}.`,
      severity: "medium",
    },
    budget: {
      title: "Budget expectations differ",
      description: `Family members are split between ${readableValues}.`,
      severity: "high",
    },
    hypoallergenic: {
      title: "Coat and allergy needs differ",
      description: `Family members need ${readableValues}.`,
      severity: "high",
    },
  };

  const metadata = conflictMap[questionKey] || {
    title: "Family preferences differ",
    description: `Family members want ${readableValues}.`,
    severity: "medium" as FamilyQuizConflictSeverity,
  };

  return {
    code: questionKey,
    title: metadata.title,
    description: `${metadata.description} ${familyQuizConflictDiscussionPrompt(questionKey)}`,
    severity: metadata.severity,
    valueCodes: [...new Set(values)].sort(),
  };
}

function familyQuizConflictDiscussionPrompt(questionKey: string): string {
  const prompts: Record<string, string> = {
    budget: "Discuss the monthly amount everyone can comfortably commit to.",
    hypoallergenic: "Confirm whether an allergy-safe coat is a non-negotiable need.",
    kids: "Agree on the ages and day-to-day contact the dog will have with children.",
    time_commitment: "Agree who will cover walks and care on the longest days.",
  };
  return prompts[questionKey] ?? "Talk through which trade-off matters most before deciding.";
}

function detectFamilyConflicts(
  answersList: FamilyQuizAnswers[]
): FamilyQuizConflict[] {
  const conflicts: FamilyQuizConflict[] = [];
  const allKeys = new Set(
    answersList.flatMap((answers) => Object.keys(answers))
  );

  for (const key of allKeys) {
    const normalizedValues = answersList
      .map((answers) => answers[key])
      .filter((value) => value !== undefined && value !== null)
      .map(toSerializableValue)
      .map((value) => String(value).trim())
      .filter((value) => value.length > 0);

    const uniqueValues = [...new Set(normalizedValues)];

    if (uniqueValues.length > 1) {
      conflicts.push(buildFamilyConflictMetadata(key, uniqueValues));
    }
  }

  return conflicts;
}

function scoreSingleBreedForFamily(
  breed: BackendBreed,
  answers: Record<string, unknown>
): BackendScoredBreed | null {
  const specs = breed.specs;

  const livingSpace = asInt(answers["living_space"], 3);
  const activityLevel = asInt(answers["activity_level"], 3);
  const experience = asInt(answers["experience"], 3);
  const timeCommitment = asInt(answers["time_commitment"], 3);
  const hasKids = asBool(answers["kids"]);
  const climate = asInt(answers["climate"], 3);
  const noiseTolerance = asInt(answers["barking"], 3);
  const groomingTime = asInt(answers["grooming"], 3);
  const trainingPreference = asInt(answers["trainability_preference"], 5);
  const preferredSize = asInt(answers["dog_size"], 3);
  const dogRole = asInt(answers["dog_role"], 3);
  const budget = asInt(answers["budget"], 3);
  const needsHypoallergenic = asBool(answers["hypoallergenic"]);

  const reasons: string[] = [];
  const warnings: string[] = [];

  let penalty = 0.0;
  let bonus = 0.0;
  let exactMatches = 0;
  let softMatches = 0;

  if (needsHypoallergenic && !specs.hypoallergenic) {
    return null;
  }

  if (hasKids && specs.kidsFriendly <= 2) {
    return null;
  }

  const energyDiff = Math.abs(activityLevel - specs.energyLevel);
  penalty += energyDiff * 3.0;
  if (energyDiff === 0) {
    exactMatches++;
    addUniqueString(reasons, "Perfect energy match");
  } else if (energyDiff === 1) {
    softMatches++;
  } else if (energyDiff >= 2) {
    addUniqueString(warnings, "Activity level mismatch");
  }

  if (livingSpace === 1 && specs.energyLevel >= 5) {
    penalty += 12.0;
    addUniqueString(warnings, "Needs a lot of daily exercise");
  }

  const sizeDiff = Math.abs(preferredSize - specs.size);
  penalty += sizeDiff * 4.0;
  if (sizeDiff === 0) {
    exactMatches++;
    addUniqueString(reasons, "Ideal size");
  } else if (sizeDiff === 1) {
    softMatches++;
  } else if (sizeDiff >= 2) {
    if (preferredSize <= 2 && specs.size >= 4) {
      addUniqueString(warnings, "Large breed for apartment living");
    }
  }

  const trainabilityDiff = Math.abs(trainingPreference - specs.trainability);
  penalty += trainabilityDiff * 2.5;
  if (trainabilityDiff === 0) {
    exactMatches++;
    addUniqueString(reasons, "Training style aligns well");
  } else if (trainabilityDiff === 1) {
    softMatches++;
  }

  if (experience <= 2 && specs.trainability <= 2) {
    penalty += 10.0;
    addUniqueString(warnings, "Very challenging for first-time owners");
  }

  const independencePenalty = Math.max(
    0,
    timeCommitment - specs.independenceLevel
  );
  penalty += independencePenalty * 2.0;
  if (timeCommitment <= 2 && specs.independenceLevel <= 2) {
    addUniqueString(warnings, "Separation anxiety risk");
  }

  const barkingDiff = Math.abs(noiseTolerance - specs.barkingLevel);
  penalty += barkingDiff * 1.8;
  if (barkingDiff === 0) {
    softMatches++;
  } else if (barkingDiff >= 2) {
    addUniqueString(warnings, "Barking tolerance mismatch");
  }

  const groomingDiff = Math.abs(groomingTime - specs.groomingNeeds);
  penalty += groomingDiff * 1.6;
  if (groomingDiff === 0) {
    softMatches++;
  } else if (groomingDiff >= 2) {
    addUniqueString(warnings, "Grooming needs may feel high");
  }

  const climatePenalty = familyQuizClimatePenalty({
    climate,
    coldTolerance: specs.coldTolerance,
    heatTolerance: specs.heatTolerance,
  });
  penalty += climatePenalty * 1.3;
  if (climatePenalty <= 1) {
    softMatches++;
  }

  const roleTargetMap: Partial<Record<number, NumericBreedSpecKey>> = {
    1: "protectiveness",
    2: "trainability",
    3: "independenceLevel",
    4: "energyLevel",
    5: "kidsFriendly",
  };

  const preferredRoleSpec = roleTargetMap[dogRole];
  if (preferredRoleSpec) {
    const roleValue = specs[preferredRoleSpec];
    if (roleValue >= 4) {
      exactMatches++;
      bonus += 4.0;
      addUniqueString(reasons, "Strong fit for preferred dog role");
    } else if (roleValue >= 3) {
      softMatches++;
    } else {
      penalty += 4.0;
    }
  }

  if (budget <= 2 && specs.groomingNeeds >= 4) {
    penalty += 6.0;
    addUniqueString(warnings, "Grooming upkeep may stretch budget");
  }

  let rawScore = MATCHING_MAX_SCORE - penalty + bonus;

  if (exactMatches >= 4) {
    rawScore += 4;
  }

  const perfectCoreMatch = exactMatches >= 5 && warnings.length === 0;
  if (!perfectCoreMatch) {
    rawScore = Math.min(rawScore, MATCHING_NON_PERFECT_CAP);
  }

  const matchPercentage = Math.max(
    MATCHING_MIN_SCORE,
    Math.min(MATCHING_MAX_SCORE, Math.round(rawScore))
  );

  return {
    breed,
    matchPercentage,
    matchReasons: reasons,
    warnings,
    exactMatches,
    softMatches,
    penalty,
    perfectCoreMatch,
  };
}

function compareBackendScoredBreeds(
  a: BackendScoredBreed,
  b: BackendScoredBreed
): number {
  const byScore = b.matchPercentage - a.matchPercentage;
  if (byScore !== 0) {
    return byScore;
  }

  const byExactMatches = b.exactMatches - a.exactMatches;
  if (byExactMatches !== 0) {
    return byExactMatches;
  }

  const bySoftMatches = b.softMatches - a.softMatches;
  if (bySoftMatches !== 0) {
    return bySoftMatches;
  }

  const byPenalty = a.penalty - b.penalty;
  if (byPenalty !== 0) {
    return byPenalty;
  }

  return a.breed.name.localeCompare(b.breed.name);
}

function scoreBreedsForFamily(
  aggregateProfile: Record<string, unknown>
): FamilyQuizBreedMatch[] {
  const scored: BackendScoredBreed[] = [];

  for (const breed of backendBreeds) {
    const result = scoreSingleBreedForFamily(breed, aggregateProfile);
    if (result) {
      scored.push(result);
    }
  }

  scored.sort(compareBackendScoredBreeds);

  const strongMatches = scored
    .filter((item) => item.matchPercentage >= MATCHING_SOFT_MATCH_THRESHOLD)
    .slice(0, MATCHING_MAX_RESULTS);

  const source =
    strongMatches.length > 0 ?
      strongMatches :
      scored.slice(0, MATCHING_MAX_RESULTS);

  return source.map((item) => ({
    breedId: item.breed.id,
    breedName: item.breed.name,
    score: item.matchPercentage,
    reasons: item.matchReasons,
    warnings: item.warnings,
  }));
}

function buildFamilyQuizResult(
  sessionId: string,
  participants: FamilyQuizPrivateParticipant[],
  hostParticipantId: string,
  generatedAt: string
): FamilyQuizResult {
  const host = participants.find(
    (participant) => participant.participantId === hostParticipantId
  );
  if (!host?.answers) {
    throw new Error("Host household answers are missing.");
  }

  const householdAnswers = Object.fromEntries(
    familyQuizHouseholdQuestionIds
      .filter((key) => host.answers?.[key] !== undefined)
      .map((key) => [key, host.answers?.[key]])
  ) as FamilyQuizAnswers;
  const preferenceAnswers = participants
    .map((participant) => {
      const answers = participant.answers || {};
      return Object.fromEntries(
        familyQuizPreferenceQuestionIds
          .filter((key) => answers[key] !== undefined)
          .map((key) => [key, answers[key]])
      ) as FamilyQuizAnswers;
    })
    .filter((answers) => Object.keys(answers).length > 0);
  const normalizedAnswers = preferenceAnswers.map((answers) => ({
    ...householdAnswers,
    ...answers,
  }));

  const aggregateProfile = aggregateFamilyAnswers(normalizedAnswers);
  const matches = scoreBreedsForFamily(aggregateProfile);
  const conflicts = detectFamilyConflicts(preferenceAnswers).sort(
    (a, b) => conflictPriority(a) - conflictPriority(b)
  );

  return {
    sessionId,
    generatedAt,
    participantCount: participants.length,
    matches,
    conflicts,
  };
}

function conflictPriority(conflict: FamilyQuizConflict): number {
  const critical = ["budget", "hypoallergenic", "time_commitment"];
  if (critical.includes(conflict.code)) return 0;
  if (conflict.severity === "high") return 1;
  if (conflict.severity === "medium") return 2;
  return 3;
}

export const startFamilyQuizParticipant = onCall(
  {enforceAppCheck: true, timeoutSeconds: 30},
  async (request) => {
    const sessionId = String(request.data?.sessionId || "").trim();
    const participantId = String(request.data?.participantId || "").trim();
    const uid = request.auth?.uid;

    if (!uid) {
      throw new HttpsError("unauthenticated", "User must be logged in.");
    }
    if (!sessionId || !participantId) {
      throw new HttpsError(
        "invalid-argument",
        "sessionId and participantId are required."
      );
    }

    const sessionRef = db.collection("family_quiz_sessions").doc(sessionId);
    const sessionData = await db.runTransaction(async (tx) => {
      const sessionSnap = await tx.get(sessionRef);
      if (!sessionSnap.exists) {
        throw new HttpsError("not-found", "Session not found.");
      }

      const data = sessionSnap.data() as FamilyQuizSessionDoc | undefined;
      if (!data) throw new HttpsError("not-found", "Session not found.");
      assertFamilyQuizSessionActive(data);

      const participantUids = participantUidsForSession(data);
      const participants = Array.isArray(data.participants) ?
        data.participants :
        [];
      const participantIndex = participants.findIndex(
        (participant) => participant.id === participantId
      );
      if (participantIndex < 0 || participantUids[participantIndex] !== uid) {
        throw new HttpsError(
          "permission-denied",
          "Participant does not belong to this user."
        );
      }

      const privateRef = familyQuizPrivateParticipantRef(sessionRef, uid);
      const privateSnap = await tx.get(privateRef);
      const privateParticipant = privateSnap.data() as
        | FamilyQuizPrivateParticipant
        | undefined;
      if (
        !privateSnap.exists ||
        privateParticipant?.participantId !== participantId ||
        privateParticipant.uid !== uid
      ) {
        throw new HttpsError(
          "permission-denied",
          "Participant does not belong to this user."
        );
      }

      const now = admin.firestore.Timestamp.now();
      participants[participantIndex] = {
        ...participants[participantIndex],
        status: "started",
        startedAt: participants[participantIndex].startedAt || now,
      };
      const nextData: FamilyQuizSessionDoc = {
        ...data,
        participants,
        participantCount: participants.length,
        status: "in_progress",
        updatedAt: now,
      };

      tx.set(
        privateRef,
        {
          ...privateParticipant,
          answers: privateParticipant.answers || {},
          currentQuestionIndex: storedFamilyQuizProgressIndex(
            privateParticipant
          ),
        },
        {merge: true}
      );
      tx.update(sessionRef, {
        participants,
        participantCount: participants.length,
        status: "in_progress",
        updatedAt: now,
      });

      return nextData;
    });

    await syncFamilyQuizSessionLookups({sessionId, data: sessionData});
    return {status: "started"};
  }
);

export const getFamilyQuizParticipantProgress = onCall(
  {enforceAppCheck: true, timeoutSeconds: 30},
  async (request) => {
    const sessionId = String(request.data?.sessionId || "").trim();
    const participantId = String(request.data?.participantId || "").trim();
    const uid = request.auth?.uid;

    if (!uid) {
      throw new HttpsError("unauthenticated", "User must be logged in.");
    }
    if (!sessionId || !participantId) {
      throw new HttpsError(
        "invalid-argument",
        "sessionId and participantId are required."
      );
    }

    const sessionRef = db.collection("family_quiz_sessions").doc(sessionId);
    const [sessionSnap, privateSnap] = await Promise.all([
      sessionRef.get(),
      familyQuizPrivateParticipantRef(sessionRef, uid).get(),
    ]);
    const data = sessionSnap.data() as FamilyQuizSessionDoc | undefined;
    const privateParticipant = privateSnap.data() as
      | FamilyQuizPrivateParticipant
      | undefined;
    if (!sessionSnap.exists || !data) {
      throw new HttpsError("not-found", "Session not found.");
    }
    assertFamilyQuizSessionActive(data);

    const participantUids = participantUidsForSession(data);
    const participantIndex = participantUids.indexOf(uid);
    const participant = data.participants[participantIndex];
    if (
      participantIndex < 0 ||
      participant?.id !== participantId ||
      !privateSnap.exists ||
      privateParticipant?.participantId !== participantId ||
      privateParticipant.uid !== uid
    ) {
      throw new HttpsError(
        "permission-denied",
        "Participant does not belong to this user."
      );
    }

    return {
      currentQuestionIndex: storedFamilyQuizProgressIndex(privateParticipant),
      answers: privateParticipant.answers || {},
      role: participantId === data.hostParticipantId ? "host" : "member",
    };
  }
);

export const saveFamilyQuizProgress = onCall(
  {enforceAppCheck: true, timeoutSeconds: 30},
  async (request) => {
    const sessionId = String(request.data?.sessionId || "").trim();
    const participantId = String(request.data?.participantId || "").trim();
    const uid = request.auth?.uid;
    let answers: FamilyQuizAnswers;
    let currentQuestionIndex: number;
    try {
      answers = familyQuizAnswersFromRequest(request.data?.answers);
      currentQuestionIndex = familyQuizProgressIndex(
        request.data?.currentQuestionIndex
      );
    } catch (error) {
      throw new HttpsError("invalid-argument", String(error));
    }

    if (!uid) {
      throw new HttpsError("unauthenticated", "User must be logged in.");
    }
    if (!sessionId || !participantId) {
      throw new HttpsError(
        "invalid-argument",
        "sessionId and participantId are required."
      );
    }
    const sessionRef = db.collection("family_quiz_sessions").doc(sessionId);
    await db.runTransaction(async (tx) => {
      const sessionSnap = await tx.get(sessionRef);
      if (!sessionSnap.exists) {
        throw new HttpsError("not-found", "Session not found.");
      }

      const data = sessionSnap.data() as FamilyQuizSessionDoc | undefined;
      if (!data) throw new HttpsError("not-found", "Session not found.");
      assertFamilyQuizSessionActive(data);

      const participantUids = participantUidsForSession(data);
      const participantIndex = data.participants.findIndex(
        (participant) => participant.id === participantId
      );
      if (participantIndex < 0 || participantUids[participantIndex] !== uid) {
        throw new HttpsError(
          "permission-denied",
          "Participant does not belong to this user."
        );
      }

      const expectedQuestionCount = familyQuizExpectedQuestionIds(
        participantId === data.hostParticipantId
      ).length;
      if (currentQuestionIndex >= expectedQuestionCount) {
        throw new HttpsError(
          "invalid-argument",
          "Use the completion endpoint for the final Family Quiz answer."
        );
      }

      const privateRef = familyQuizPrivateParticipantRef(sessionRef, uid);
      const privateSnap = await tx.get(privateRef);
      const privateParticipant = privateSnap.data() as
        | FamilyQuizPrivateParticipant
        | undefined;
      if (
        !privateSnap.exists ||
        privateParticipant?.participantId !== participantId ||
        privateParticipant.uid !== uid
      ) {
        throw new HttpsError(
          "permission-denied",
          "Participant does not belong to this user."
        );
      }

      tx.set(
        privateRef,
        {
          ...privateParticipant,
          answers,
          currentQuestionIndex,
        },
        {merge: true}
      );
    });

    return {status: "saved", currentQuestionIndex};
  }
);

export const completeFamilyQuizParticipant = onCall(
  {enforceAppCheck: true, timeoutSeconds: 60},
  async (request) => {
    const sessionId = String(request.data?.sessionId || "").trim();
    const participantId = String(request.data?.participantId || "").trim();
    const uid = request.auth?.uid;

    if (!uid) {
      throw new HttpsError("unauthenticated", "User must be logged in.");
    }

    if (!sessionId || !participantId) {
      throw new HttpsError(
        "invalid-argument",
        "sessionId and participantId are required."
      );
    }

    let answers: FamilyQuizAnswers;
    let currentQuestionIndex: number;
    try {
      answers = familyQuizAnswersFromRequest(request.data?.answers);
      currentQuestionIndex = familyQuizProgressIndex(
        request.data?.currentQuestionIndex
      );
    } catch (error) {
      throw new HttpsError("invalid-argument", String(error));
    }
    const sessionRef = db.collection("family_quiz_sessions").doc(sessionId);

    const transactionResult = await db.runTransaction(async (tx) => {
      const snap = await tx.get(sessionRef);

      if (!snap.exists) {
        throw new HttpsError("not-found", "Session not found.");
      }

      const data = snap.data() as FamilyQuizSessionDoc | undefined;

      if (!data) {
        throw new HttpsError("internal", "Session data missing.");
      }

      const participants: FamilyQuizParticipant[] = Array.isArray(
        data.participants
      ) ?
        data.participants :
        [];
      const participantUids = participantUidsForSession(data);

      const participantIndex = participants.findIndex(
        (p: FamilyQuizParticipant) => p.id === participantId
      );

      if (participantIndex === -1) {
        throw new HttpsError("not-found", "Participant not found.");
      }

      if (participantUids[participantIndex] !== uid) {
        throw new HttpsError(
          "permission-denied",
          "Participant does not belong to this user."
        );
      }

      if (data.status === "completed") {
        return {
          response: {
            status: "completed",
            result: data.result || null,
          },
          lookupData: data,
        };
      }
      assertFamilyQuizSessionActive(data);

      const isHost = participantId === data.hostParticipantId;
      const expectedQuestionCount = familyQuizExpectedQuestionIds(isHost).length;
      if (currentQuestionIndex !== expectedQuestionCount ||
          !hasExpectedFamilyQuizAnswers(answers, isHost)) {
        throw new HttpsError(
          "failed-precondition",
          "Family Quiz answers are incomplete."
        );
      }

      const currentParticipantRef = familyQuizPrivateParticipantRef(
        sessionRef,
        uid
      );
      const currentPrivateSnap = await tx.get(currentParticipantRef);
      const currentPrivateParticipant = currentPrivateSnap.data() as
        | FamilyQuizPrivateParticipant
        | undefined;

      if (
        !currentPrivateSnap.exists ||
        currentPrivateParticipant?.participantId !== participantId ||
        currentPrivateParticipant.uid !== uid
      ) {
        throw new HttpsError(
          "permission-denied",
          "Participant does not belong to this user."
        );
      }

      const now = admin.firestore.Timestamp.now();

      participants[participantIndex] = {
        ...participants[participantIndex],
        status: "completed",
        startedAt: participants[participantIndex].startedAt || now,
        completedAt: now,
      };

      const completedCount = participants.filter(
        (p: FamilyQuizParticipant) => p.status === "completed"
      ).length;

      const everyoneCompleted =
        participants.length > 0 && completedCount === participants.length;

      if (!everyoneCompleted) {
        const nextSessionData: FamilyQuizSessionDoc = {
          ...data,
          participants,
          participantCount: participants.length,
          status: "in_progress",
          updatedAt: now,
          result: data.result,
        };

        tx.set(currentParticipantRef, {
          ...currentPrivateParticipant,
          answers,
          currentQuestionIndex,
        });
        tx.update(sessionRef, {
          participants,
          participantCount: participants.length,
          status: "in_progress",
          updatedAt: now,
        });

        return {
          response: {
            status: "waiting_for_others",
            completedCount,
            participantCount: participants.length,
          },
          lookupData: nextSessionData,
        };
      }

      let result: FamilyQuizResult;

      try {
        const privateParticipants = await readFamilyQuizPrivateParticipants(
          tx,
          sessionRef,
          participantUids
        );
        const completedPrivateParticipants = privateParticipants.map(
          (privateParticipant) =>
            privateParticipant.uid === uid ?
              {
                ...privateParticipant,
                answers,
                currentQuestionIndex,
              } :
              privateParticipant
        );

        if (completedPrivateParticipants.length !== participants.length) {
          throw new HttpsError(
            "failed-precondition",
            "Session participant data is incomplete."
          );
        }

        result = buildFamilyQuizResult(
          sessionId,
          completedPrivateParticipants,
          data.hostParticipantId,
          now.toDate().toISOString()
        );
      } catch (error) {
        logger.error("Family quiz result build failed", {
          sessionId,
          participantId,
          error,
        });
        throw new HttpsError("internal", "Failed to build family quiz result.");
      }

      try {
        tx.set(currentParticipantRef, {
          ...currentPrivateParticipant,
          answers,
          currentQuestionIndex,
        });
        tx.update(sessionRef, {
          participants,
          participantCount: participants.length,
          status: "completed",
          result,
          updatedAt: now,
        });
      } catch (error) {
        logger.error("Family quiz result write failed", {
          sessionId,
          participantId,
          result,
          error,
        });
        throw new HttpsError("internal", "Failed to write family quiz result.");
      }

      const nextSessionData: FamilyQuizSessionDoc = {
        ...data,
        participants,
        participantCount: participants.length,
        status: "completed",
        updatedAt: now,
        result,
      };

      return {
        response: {
          status: "completed",
          result,
        },
        lookupData: nextSessionData,
      };
    });

    await syncFamilyQuizSessionLookups({
      sessionId,
      data: transactionResult.lookupData,
    });

    return transactionResult.response;
  }
);

function isTimestamp(value: unknown): value is admin.firestore.Timestamp {
  return value instanceof admin.firestore.Timestamp;
}

function assertFamilyQuizSessionActive(data: FamilyQuizSessionDoc): void {
  const mutableStatus = familyQuizMutableStatus({
    status: data.status,
    expiresAtMillis: isTimestamp(data.expiresAt) ?
      data.expiresAt.toMillis() :
      0,
    nowMillis: Date.now(),
  });
  if (mutableStatus === "expired") {
    throw new HttpsError("deadline-exceeded", "Family Quiz session expired.");
  }
  if (mutableStatus === "closed") {
    throw new HttpsError(
      "failed-precondition",
      "Family Quiz session is no longer active."
    );
  }
}

function generateSessionCode(): string {
  const alphabet = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
  let out = "";

  for (let i = 0; i < 6; i++) {
    out += alphabet[Math.floor(Math.random() * alphabet.length)];
  }

  return out;
}

export const createFamilyQuizSession = onCall(
  {enforceAppCheck: true, timeoutSeconds: 30},
  async (request) => {
    const displayName = String(request.data?.displayName || "").trim();
    const uid = request.auth?.uid;

    if (!uid) {
      throw new HttpsError("unauthenticated", "User must be logged in.");
    }

    if (!displayName || displayName.length < 2 || displayName.length > 30) {
      throw new HttpsError(
        "invalid-argument",
        "Valid displayName is required."
      );
    }

    const now = admin.firestore.Timestamp.now();
    const expiresAt = admin.firestore.Timestamp.fromDate(
      new Date(Date.now() + 1000 * 60 * 60 * 12)
    );

    const sessionRef = db.collection("family_quiz_sessions").doc();
    const participantId = `p_${db.collection("_").doc().id}`;

    let code = "";

    for (let i = 0; i < 5; i++) {
      const candidate = generateSessionCode();
      const existing = await db
        .collection("family_quiz_sessions")
        .where("code", "==", candidate)
        .where("status", "in", ["lobby", "in_progress"])
        .limit(1)
        .get();

      if (existing.empty) {
        code = candidate;
        break;
      }
    }

    if (!code) {
      throw new HttpsError(
        "resource-exhausted",
        "Could not allocate session code."
      );
    }

    const sessionData: FamilyQuizSessionDoc = {
      code,
      status: "lobby",
      hostParticipantId: participantId,
      participantUids: [uid],
      createdAt: now,
      updatedAt: now,
      expiresAt,
      participantCount: 1,
      joiningClosed: false,
      participants: [
        {
          id: participantId,
          displayName,
          status: "joined",
          joinedAt: now,
          startedAt: null,
          completedAt: null,
        },
      ],
      result: null,
    };

    const privateParticipant: FamilyQuizPrivateParticipant = {
      participantId,
      uid,
      answers: {},
      currentQuestionIndex: 0,
    };
    const batch = db.batch();
    batch.set(sessionRef, sessionData);
    batch.set(
      familyQuizPrivateParticipantRef(sessionRef, uid),
      privateParticipant
    );

    if (request.auth?.uid) {
      batch.set(
        db
          .collection("users")
          .doc(request.auth.uid)
          .collection("familyQuizSessions")
          .doc(sessionRef.id),
        {
          sessionId: sessionRef.id,
          code,
          status: sessionData.status,
          role: "host",
          participantId,
          participantCount: sessionData.participantCount,
          updatedAt: sessionData.updatedAt,
          expiresAt: sessionData.expiresAt,
        } satisfies FamilyQuizSessionLookupDoc
      );
    }

    await batch.commit();

    return {
      sessionId: sessionRef.id,
      code,
      participantId,
      role: "host",
    };
  }
);

export const joinFamilyQuizSession = onCall(
  {enforceAppCheck: true, timeoutSeconds: 30},
  async (request) => {
    const code = String(request.data?.sessionCode || "")
      .trim()
      .toUpperCase();
    const displayName = String(request.data?.displayName || "").trim();
    const uid = request.auth?.uid;

    if (!uid) {
      throw new HttpsError("unauthenticated", "User must be logged in.");
    }

    if (!code || code.length < 4 || code.length > 8) {
      throw new HttpsError(
        "invalid-argument",
        "Valid session code is required."
      );
    }

    if (!displayName || displayName.length < 2 || displayName.length > 30) {
      throw new HttpsError(
        "invalid-argument",
        "Valid displayName is required."
      );
    }

    const querySnap = await db
      .collection("family_quiz_sessions")
      .where("code", "==", code)
      .limit(1)
      .get();

    if (querySnap.empty) {
      throw new HttpsError("not-found", "Session not found.");
    }

    const sessionRef = querySnap.docs[0].ref;

    const result = await db.runTransaction(async (tx) => {
      const snap = await tx.get(sessionRef);

      if (!snap.exists) {
        throw new HttpsError("not-found", "Session not found.");
      }

      const data = snap.data() as FamilyQuizSessionDoc | undefined;

      if (!data) {
        throw new HttpsError("internal", "Session data missing.");
      }

      const status = data.status;
      const expiresAt = data.expiresAt;

      if (isTimestamp(expiresAt) && expiresAt.toMillis() < Date.now()) {
        tx.update(sessionRef, {
          status: "expired",
          updatedAt: admin.firestore.FieldValue.serverTimestamp(),
        });

        throw new HttpsError("failed-precondition", "Session expired.");
      }

      if (status === "completed" || status === "expired") {
        throw new HttpsError(
          "failed-precondition",
          "Session is no longer active."
        );
      }

      const participants: FamilyQuizParticipant[] = Array.isArray(
        data.participants
      ) ?
        data.participants :
        [];
      const participantUids = participantUidsForSession(data);

      const existingIndex = participantUids.indexOf(uid);
      const existing = existingIndex >= 0 ? participants[existingIndex] : null;

      if (existing) {
        return {
          sessionId: snap.id,
          code: data.code,
          participantId: existing.id,
          role: existing.id === data.hostParticipantId ? "host" : "member",
          reused: true,
        };
      }

      if (data.joiningClosed === true) {
        throw new HttpsError(
          "failed-precondition",
          "The host has closed joining for this session."
        );
      }

      if (participants.length >= 8) {
        throw new HttpsError("resource-exhausted", "Session is full.");
      }

      const now = admin.firestore.Timestamp.now();
      const participantId = `p_${db.collection("_").doc().id}`;

      const newParticipant: FamilyQuizParticipant = {
        id: participantId,
        displayName,
        status: "joined",
        joinedAt: now,
        startedAt: null,
        completedAt: null,
      };

      tx.set(familyQuizPrivateParticipantRef(sessionRef, uid), {
        participantId,
        uid,
        answers: {},
        currentQuestionIndex: 0,
      } satisfies FamilyQuizPrivateParticipant);
      tx.update(sessionRef, {
        participants: [...participants, newParticipant],
        participantUids: [...participantUids, uid],
        participantCount: participants.length + 1,
        updatedAt: now,
      });

      return {
        sessionId: snap.id,
        code: data.code,
        participantId,
        role: "member",
        reused: false,
      };
    });

    if (request.auth?.uid) {
      const sessionSnap = await sessionRef.get();
      const sessionData = sessionSnap.data() as FamilyQuizSessionDoc | undefined;

      if (sessionSnap.exists && sessionData) {
        const participants = Array.isArray(sessionData.participants) ?
          sessionData.participants :
          [];
        const participantUids = participantUidsForSession(sessionData);
        const participantIndex = participantUids.indexOf(request.auth.uid);
        const participant = participantIndex >= 0 ? participants[participantIndex] : null;
        const role = participant?.id === sessionData.hostParticipantId ? "host" : "member";

        await upsertFamilyQuizSessionLookup({
          uid: request.auth.uid,
          sessionId: sessionRef.id,
          code: sessionData.code,
          status: sessionData.status,
          role,
          participantId: participant?.id ?? "",
          participantCount: participants.length,
          updatedAt: sessionData.updatedAt,
          expiresAt: sessionData.expiresAt,
        });
      }
    }

    return result;
  }
);

export const closeFamilyQuizJoining = onCall(
  {enforceAppCheck: true, timeoutSeconds: 30},
  async (request) => {
    const sessionId = String(request.data?.sessionId || "").trim();
    const uid = request.auth?.uid;
    if (!uid) {
      throw new HttpsError("unauthenticated", "User must be logged in.");
    }
    if (!sessionId) {
      throw new HttpsError("invalid-argument", "sessionId is required.");
    }

    const sessionRef = db.collection("family_quiz_sessions").doc(sessionId);
    const data = await db.runTransaction(async (tx) => {
      const snapshot = await tx.get(sessionRef);
      const current = snapshot.data() as FamilyQuizSessionDoc | undefined;
      if (!snapshot.exists || !current) {
        throw new HttpsError("not-found", "Session not found.");
      }
      const hostIndex = current.participants.findIndex(
        (participant) => participant.id === current.hostParticipantId
      );
      if (hostIndex < 0 || participantUidsForSession(current)[hostIndex] !== uid) {
        throw new HttpsError("permission-denied", "Only the host can close joining.");
      }
      assertFamilyQuizSessionActive(current);
      const updatedAt = admin.firestore.Timestamp.now();
      tx.update(sessionRef, {joiningClosed: true, updatedAt});
      return {...current, joiningClosed: true, updatedAt};
    });

    await syncFamilyQuizSessionLookups({sessionId, data});
    return {joiningClosed: true};
  }
);

export const reopenFamilyQuizJoining = onCall(
  {enforceAppCheck: true, timeoutSeconds: 30},
  async (request) => {
    const sessionId = String(request.data?.sessionId || "").trim();
    const uid = request.auth?.uid;
    if (!uid) {
      throw new HttpsError("unauthenticated", "User must be logged in.");
    }
    if (!sessionId) {
      throw new HttpsError("invalid-argument", "sessionId is required.");
    }

    const sessionRef = db.collection("family_quiz_sessions").doc(sessionId);
    const data = await db.runTransaction(async (tx) => {
      const snapshot = await tx.get(sessionRef);
      const current = snapshot.data() as FamilyQuizSessionDoc | undefined;
      if (!snapshot.exists || !current) {
        throw new HttpsError("not-found", "Session not found.");
      }
      const hostIndex = current.participants.findIndex(
        (participant) => participant.id === current.hostParticipantId
      );
      if (hostIndex < 0 || participantUidsForSession(current)[hostIndex] !== uid) {
        throw new HttpsError("permission-denied", "Only the host can reopen joining.");
      }
      assertFamilyQuizSessionActive(current);
      const updatedAt = admin.firestore.Timestamp.now();
      tx.update(sessionRef, {joiningClosed: false, updatedAt});
      return {...current, joiningClosed: false, updatedAt};
    });

    await syncFamilyQuizSessionLookups({sessionId, data});
    return {joiningClosed: false};
  }
);

export const removeFamilyQuizParticipant = onCall(
  {enforceAppCheck: true, timeoutSeconds: 30},
  async (request) => {
    const sessionId = String(request.data?.sessionId || "").trim();
    const participantId = String(request.data?.participantId || "").trim();
    const uid = request.auth?.uid;
    if (!uid) {
      throw new HttpsError("unauthenticated", "User must be logged in.");
    }
    if (!sessionId || !participantId) {
      throw new HttpsError("invalid-argument", "sessionId and participantId are required.");
    }

    const sessionRef = db.collection("family_quiz_sessions").doc(sessionId);
    let removedUid = "";
    const data = await db.runTransaction(async (tx) => {
      const snapshot = await tx.get(sessionRef);
      const current = snapshot.data() as FamilyQuizSessionDoc | undefined;
      if (!snapshot.exists || !current) {
        throw new HttpsError("not-found", "Session not found.");
      }
      const participantUids = participantUidsForSession(current);
      const hostIndex = current.participants.findIndex(
        (participant) => participant.id === current.hostParticipantId
      );
      if (hostIndex < 0 || participantUids[hostIndex] !== uid) {
        throw new HttpsError("permission-denied", "Only the host can remove participants.");
      }
      assertFamilyQuizSessionActive(current);
      if (participantId === current.hostParticipantId) {
        throw new HttpsError("failed-precondition", "The host cannot be removed.");
      }
      const participantIndex = current.participants.findIndex(
        (participant) => participant.id === participantId
      );
      if (participantIndex < 0) {
        throw new HttpsError("not-found", "Participant not found.");
      }
      removedUid = participantUids[participantIndex] || "";
      if (!removedUid) {
        throw new HttpsError("internal", "Participant identity is missing.");
      }
      const participants = [...current.participants];
      participants.splice(participantIndex, 1);
      const nextParticipantUids = [...participantUids];
      nextParticipantUids.splice(participantIndex, 1);
      const updatedAt = admin.firestore.Timestamp.now();
      tx.delete(familyQuizPrivateParticipantRef(sessionRef, removedUid));
      tx.update(sessionRef, {
        participants,
        participantUids: nextParticipantUids,
        participantCount: participants.length,
        updatedAt,
      });
      return {
        ...current,
        participants,
        participantUids: nextParticipantUids,
        participantCount: participants.length,
        updatedAt,
      };
    });

    await Promise.all([
      syncFamilyQuizSessionLookups({sessionId, data}),
      db.collection("users").doc(removedUid).collection("familyQuizSessions").doc(sessionId).delete(),
    ]);
    return {status: "removed"};
  }
);

export const generateFamilyQuizWithCompletedAnswers = onCall(
  {enforceAppCheck: true, timeoutSeconds: 60},
  async (request) => {
    const sessionId = String(request.data?.sessionId || "").trim();
    const uid = request.auth?.uid;
    if (!uid) {
      throw new HttpsError("unauthenticated", "User must be logged in.");
    }
    if (!sessionId) {
      throw new HttpsError("invalid-argument", "sessionId is required.");
    }

    const sessionRef = db.collection("family_quiz_sessions").doc(sessionId);
    const removedUids: string[] = [];
    const data = await db.runTransaction(async (tx) => {
      const snapshot = await tx.get(sessionRef);
      const current = snapshot.data() as FamilyQuizSessionDoc | undefined;
      if (!snapshot.exists || !current) {
        throw new HttpsError("not-found", "Session not found.");
      }
      const participantUids = participantUidsForSession(current);
      const hostIndex = current.participants.findIndex(
        (participant) => participant.id === current.hostParticipantId
      );
      if (hostIndex < 0 || participantUids[hostIndex] !== uid) {
        throw new HttpsError("permission-denied", "Only the host can generate results.");
      }
      assertFamilyQuizSessionActive(current);
      const completedIndexes = current.participants
        .map((participant, index) => participant.status === "completed" ? index : -1)
        .filter((index) => index >= 0);
      if (!completedIndexes.includes(hostIndex)) {
        throw new HttpsError(
          "failed-precondition",
          "Complete your own answers before generating a shared result."
        );
      }
      if (completedIndexes.length === 0) {
        throw new HttpsError("failed-precondition", "No completed answers are available.");
      }
      const completedUids = completedIndexes.map((index) => participantUids[index]);
      const privateParticipants = await readFamilyQuizPrivateParticipants(
        tx,
        sessionRef,
        completedUids
      );
      if (privateParticipants.length !== completedIndexes.length) {
        throw new HttpsError("failed-precondition", "Completed answers are unavailable.");
      }
      const updatedAt = admin.firestore.Timestamp.now();
      const result = buildFamilyQuizResult(
        sessionId,
        privateParticipants,
        current.hostParticipantId,
        updatedAt.toDate().toISOString()
      );
      const participants = completedIndexes.map((index) => current.participants[index]);
      for (let index = 0; index < participantUids.length; index++) {
        if (!completedIndexes.includes(index)) {
          const removedUid = participantUids[index];
          removedUids.push(removedUid);
          tx.delete(familyQuizPrivateParticipantRef(sessionRef, removedUid));
        }
      }
      tx.update(sessionRef, {
        participants,
        participantUids: completedUids,
        participantCount: participants.length,
        joiningClosed: true,
        status: "completed",
        result,
        updatedAt,
      });
      return {
        ...current,
        participants,
        participantUids: completedUids,
        participantCount: participants.length,
        joiningClosed: true,
        status: "completed" as const,
        result,
        updatedAt,
      };
    });

    await Promise.all([
      syncFamilyQuizSessionLookups({sessionId, data}),
      ...removedUids.map((removedUid) =>
        db.collection("users").doc(removedUid).collection("familyQuizSessions").doc(sessionId).delete()
      ),
    ]);
    return {status: "completed", result: data.result};
  }
);

export const expireFamilyQuizSessions = onSchedule(
  {schedule: "every 5 minutes", timeoutSeconds: 540, memory: "256MiB"},
  async () => {
    const now = admin.firestore.Timestamp.now();
    const PAGE_SIZE = 200;
    const BATCH_SIZE = 400;

    let totalExpired = 0;
    let lastDoc: FirebaseFirestore.QueryDocumentSnapshot | undefined;

    while (true) {
      let query: FirebaseFirestore.Query<FirebaseFirestore.DocumentData> = db
        .collection("family_quiz_sessions")
        .where("status", "in", ["lobby", "in_progress", "analyzing"])
        .where("expiresAt", "<", now)
        .orderBy("expiresAt")
        .limit(PAGE_SIZE);

      if (lastDoc) {
        query = query.startAfter(lastDoc);
      }

      const expiredSnap = await query.get();

      if (expiredSnap.empty) {
        if (totalExpired === 0) {
          logger.info("expireFamilyQuizSessions: nothing to expire");
        }
        break;
      }

      logger.info(`expireFamilyQuizSessions: expiring page of ${expiredSnap.size} sessions`);

      let batch = db.batch();
      let opCount = 0;

      const flushBatch = async () => {
        if (opCount > 0) {
          await batch.commit();
          batch = db.batch();
          opCount = 0;
        }
      };

      for (const sessionDoc of expiredSnap.docs) {
        const sessionId = sessionDoc.id;
        const data = sessionDoc.data() as FamilyQuizSessionDoc;

        batch.update(sessionDoc.ref, {
          status: "expired",
          updatedAt: now,
        });
        opCount++;

        if (opCount >= BATCH_SIZE) await flushBatch();

        const uidsToSync = [...new Set(participantUidsForSession(data))];

        for (const uid of uidsToSync) {
          const lookupRef = db
            .collection("users")
            .doc(uid)
            .collection("familyQuizSessions")
            .doc(sessionId);

          batch.set(
            lookupRef,
            {
              status: "expired",
              updatedAt: now,
              expiresAt: data.expiresAt,
            },
            {merge: true}
          );
          opCount++;

          if (opCount >= BATCH_SIZE) await flushBatch();
        }
      }

      await flushBatch();

      totalExpired += expiredSnap.size;
      lastDoc = expiredSnap.docs[expiredSnap.docs.length - 1];

      if (expiredSnap.size < PAGE_SIZE) {
        break;
      }
    }

    logger.info(`expireFamilyQuizSessions: done — ${totalExpired} sessions expired`);
  }
);
