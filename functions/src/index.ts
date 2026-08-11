import * as crypto from "crypto";
import * as admin from "firebase-admin";
import * as logger from "firebase-functions/logger";
import { defineSecret } from "firebase-functions/params";
import { onCall, onRequest, HttpsError } from "firebase-functions/v2/https";
import { onSchedule } from "firebase-functions/v2/scheduler";
import { GoogleGenerativeAI } from "@google/generative-ai";
import breedsData from "./data/breeds_data.json";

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

export const completeDogTrainingSession = onCall(
  { enforceAppCheck: true },
  async (request) => {
    const userId = request.auth?.uid;
    const { dogId, sessionId, planCategory } = request.data ?? {};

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
      sessionId.length > 128
    ) {
      throw new HttpsError("invalid-argument", "Invalid training session.");
    }

    const scoreKey = trainingScoreKey(planCategory);
    if (!scoreKey) {
      throw new HttpsError("invalid-argument", "Unknown training category.");
    }

    const dogRef = db.collection("users").doc(userId).collection("dogs").doc(dogId);

    return db.runTransaction(async (transaction) => {
      const dogSnapshot = await transaction.get(dogRef);
      if (!dogSnapshot.exists) {
        throw new HttpsError("not-found", "Dog profile was not found.");
      }

      const dog = dogSnapshot.data()!;
      const completedSessionIds = Array.isArray(dog.completedSessionIds)
        ? dog.completedSessionIds.filter((id): id is string => typeof id === "string")
        : [];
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

      const today = utcDayKey(new Date());
      const yesterday = utcDayKey(new Date(Date.now() - 24 * 60 * 60 * 1000));
      const lastSessionDate = typeof dog.lastSessionDate === "string" ? dog.lastSessionDate : null;
      const currentStreak = Number(dog.currentStreak || 0);
      const newStreak =
        lastSessionDate === today
          ? currentStreak
          : lastSessionDate === yesterday
          ? currentStreak + 1
          : 1;
      const xpGained = 10 + (newStreak >= 3 ? 5 : 0);
      const newXp = oldXp + xpGained;
      const scores = dog.behaviorScores && typeof dog.behaviorScores === "object"
        ? dog.behaviorScores as Record<string, unknown>
        : {};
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
    await bucket.deleteFiles({ prefix });
  } catch (error) {
    logger.error("Failed to delete user storage.", { uid, prefix, error });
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
        return null;
      }

      const data = sessionSnap.data() as FamilyQuizSessionDoc | undefined;
      const participants = Array.isArray(data?.participants)
        ? data.participants
        : [];
      const remainingParticipants = participants.filter(
        (participant) => participant.deviceId !== uid
      );

      if (remainingParticipants.length === participants.length) {
        return null;
      }

      if (remainingParticipants.length === 0) {
        tx.delete(sessionRef);
        return null;
      }

      const now = admin.firestore.Timestamp.now();
      const previousHostParticipantId = data?.hostParticipantId;
      const hostParticipantId = previousHostParticipantId && remainingParticipants.some(
        (participant) => participant.id === previousHostParticipantId
      )
        ? previousHostParticipantId
        : remainingParticipants[0].id;
      const result = data?.status === "completed"
        ? buildFamilyQuizResult(remainingParticipants)
        : data?.result ?? null;
      const updatedData: FamilyQuizSessionDoc = {
        ...data!,
        hostParticipantId,
        participants: remainingParticipants,
        participantCount: remainingParticipants.length,
        result,
        updatedAt: now,
      };

      tx.update(sessionRef, {
        hostParticipantId,
        participants: remainingParticipants,
        participantCount: remainingParticipants.length,
        result,
        updatedAt: now,
      });

      return updatedData;
    });

    if (transactionResult) {
      await syncFamilyQuizSessionLookups({
        sessionId,
        data: transactionResult,
      });
      updatedSessions++;
    }
  }

  return updatedSessions;
}

export const deleteUserAccount = onCall(
  { enforceAppCheck: true, timeoutSeconds: 120 },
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
    });

    return { deleted: true };
  }
);


async function consumeCreditInTransaction(
  userRef: admin.firestore.DocumentReference
): Promise<boolean> {
  return db.runTransaction(async (tx) => {
    const snap = await tx.get(userRef);
    const wallet = snap.data()?.wallet || {};
    const hasUnlimited = wallet.has_unlimited_comparisons === true;
    const credits: number = wallet.report_credits || 0;

    if (!hasUnlimited && credits <= 0) {
      throw new HttpsError("resource-exhausted", "Insufficient credits.");
    }

    if (!hasUnlimited) {
      tx.update(userRef, {
        "wallet.report_credits": admin.firestore.FieldValue.increment(-1),
      });
    }

    return hasUnlimited;
  });
}

function getGeminiModel(apiKey: string) {
  const genAI = new GoogleGenerativeAI(apiKey);
  return genAI.getGenerativeModel({
    model: "gemini-3.1-flash-lite",
    generationConfig: { temperature: 0.7, maxOutputTokens: 4096 },
  });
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
    profile.decisionContext === "family"
      ? `Decision context: shared household decision${
          profile.participantCount
            ? ` for ${profile.participantCount} people`
            : ""
        }. Address compromises and differing needs directly.`
      : "";

  return [
    `Quiz fit: ${profile.matchPercentage}% match.`,
    decisionContext,
    `Lifestyle: ${answers.join("; ")}.`,
    profile.matchReasons.length > 0
      ? `Matching signals: ${profile.matchReasons.join("; ")}.`
      : "",
    profile.warnings.length > 0
      ? `Known trade-offs: ${profile.warnings.join("; ")}.`
      : "",
  ]
    .filter(Boolean)
    .join("\n");
}

export const loginWithRevenueCat = onCall(
  { enforceAppCheck: true },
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
    return { token: customToken };
  }
);

async function getFirebaseDownloadUrl(filePath: string): Promise<string> {
  const file = bucket.file(filePath);
  const [metadata] = await file.getMetadata();

  let downloadToken =
    typeof metadata.metadata?.firebaseStorageDownloadTokens === "string"
      ? metadata.metadata.firebaseStorageDownloadTokens
      : "";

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
    ...(typeof newPhotoPath === "string" ? { photoPath: newPhotoPath } : {}),
    ...(typeof newPhotoUrl === "string" ? { photoUrl: newPhotoUrl } : {}),
  };
}

export const migrateUserData = onCall(
  { enforceAppCheck: true, timeoutSeconds: 120 },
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
      return { migrated: false, reason: "same_uid" };
    }

    const fromUserRef = db.collection("users").doc(fromUid);
    const toUserRef = db.collection("users").doc(toUid);

    const fromUserSnap = await fromUserRef.get();
    if (!fromUserSnap.exists) {
      return { migrated: false, reason: "source_not_found" };
    }

    const fromData = fromUserSnap.data() || {};
    const fromWallet = (fromData.wallet || {}) as {
      report_credits?: number;
      has_unlimited_comparisons?: boolean;
    };

    const oldCredits =
      typeof fromWallet.report_credits === "number"
        ? fromWallet.report_credits
        : 0;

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
        { merge: true }
      );
    }

    if (oldCredits > 0) {
      writeBatch.set(
        toUserRef,
        {
          "wallet.report_credits": admin.firestore.FieldValue.increment(oldCredits),
        },
        { merge: true }
      );
    }

    if (oldUnlimited) {
      writeBatch.set(
        toUserRef,
        {
          "wallet.has_unlimited_comparisons": true,
        },
        { merge: true }
      );
    }

    for (const doc of unlockedReportsSnap.docs) {
      writeBatch.set(
        toUserRef.collection("unlocked_reports").doc(doc.id),
        doc.data(),
        { merge: true }
      );
    }

    for (const doc of unlockedComparisonsSnap.docs) {
      writeBatch.set(
        toUserRef.collection("unlocked_comparisons").doc(doc.id),
        doc.data(),
        { merge: true }
      );
    }

    for (const dog of migratedDogs) {
      writeBatch.set(
        toUserRef.collection("dogs").doc(dog.id),
        dog.migratedData,
        { merge: true }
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

export const generateBreedReport = onCall(
  { secrets: [geminiApiKey], timeoutSeconds: 60, enforceAppCheck: true },
  async (request) => {
    const { data, auth } = request;

    if (!auth) throw new HttpsError("unauthenticated", "User must be logged in.");

    const userId = auth.uid;
    const { breedName, breedId } = data;
    const profile = sanitizeReportProfile(data.profile);

    if (!breedName || !breedId) {
      throw new HttpsError("invalid-argument", "Missing breedName or breedId.");
    }

    if (data.profile && !profile) {
      throw new HttpsError("invalid-argument", "Invalid report profile.");
    }

    const userRef = db.collection("users").doc(userId);
    const reportId = profile ? reportProfileCacheKey(breedId, profile) : breedId;
    // A report entitlement belongs to a user and a breed, never to a shared
    // AI-cache entry or a particular set of quiz answers.
    const unlockedRef = userRef.collection("unlocked_reports").doc(breedId);
    const globalCacheRef = profile
      ? db.collection("personalized_breed_reports").doc(reportId)
      : db.collection("breed_reports").doc(breedId);

    const unlockedSnap = await unlockedRef.get();
    if (unlockedSnap.exists) {
      const unlockedReport = unlockedSnap.data();
      if (typeof unlockedReport?.markdown === "string") {
        logger.info(`Returning unlocked report for user ${userId}`);
        return { status: "success", report: unlockedReport, source: "unlocked_cache" };
      }

      const globalSnap = await globalCacheRef.get();
      if (globalSnap.exists) {
        logger.info(`Returning unlocked cached report for user ${userId}`);
        return { status: "success", report: globalSnap.data(), source: "unlocked_cache" };
      }
    }

    const hasUnlimited = await consumeCreditInTransaction(userRef);

    let reportData = (await globalCacheRef.get()).data();
    let source = "cache";

    if (!reportData) {
      logger.info(`Cache miss for breed ${breedId}. Calling Gemini...`);

      const model = getGeminiModel(geminiApiKey.value());

      const personalizationContext = profile
        ? `\nUse this structured quiz profile. It contains no personal data. Give practical, specific advice for this profile and do not invent missing facts:\n${reportProfileSummary(profile)}\n`
        : "";
      const reportSections = profile
        ? `
        ## 🏆 At a Glance
        ## 🎯 Why This Fits You
        ## ⚠️ Deal Breakers to Consider
        ## 🧠 Temperament & Training
        ## 🏠 Living with a ${breedName}
        ## 🩺 Health & Grooming
        ## 💰 Cost Estimates
        ## ✅ First-Year Checklist
        ## 💡 Fun Fact
        ## 🏷️ Name Ideas`
        : `
        ## 🏆 At a Glance
        ## 🧠 Temperament & Training
        ## 🏠 Living with a ${breedName}
        ## 🩺 Health & Grooming
        ## 💰 Cost Estimates
        ## 💡 Fun Fact
        ## 🏷️ Name Ideas`;

      const prompt = `
        You are an expert cynologist for the 'Dogality' app. Respond in English only.
        Generate a detailed breed profile for: ${breedName}.
        ${personalizationContext}
        Format the entire response in Markdown. Use emojis to make it engaging.
        Keep each section to 3–5 sentences maximum.
        Use exactly these sections in this order:
        ${reportSections}
        (Provide exactly 5 creative name suggestions as a bullet list)

        Start directly with the first Markdown heading.
      `;

      const result = await model.generateContent(prompt).catch((error) => {
        logger.error("Gemini error:", error);
        throw new HttpsError("internal", "AI generation failed.");
      });

      const markdownContent = result.response.text();
      if (!markdownContent) throw new HttpsError("internal", "No content from AI.");

      reportData = {
        reportId,
        breedId,
        breedName,
        markdown: markdownContent,
        isPersonalized: Boolean(profile),
        profileVersion: profile?.version ?? null,
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
      };
      await globalCacheRef.set(reportData);
      source = "gemini";
    }

    await unlockedRef.set({
      unlockedAt: admin.firestore.FieldValue.serverTimestamp(),
      reportId,
      sourceReportId: reportId,
      breedId,
      breedName,
      markdown: reportData.markdown,
      isPersonalized: Boolean(profile),
      profileVersion: profile?.version ?? null,
    });

    logger.info(
      hasUnlimited
        ? `Unlimited user ${userId} accessed report: ${breedId}`
        : `Consumed 1 credit for breed report: ${breedId}`
    );

    return { status: "success", report: reportData, source };
  }
);

function comparisonDocId(breed1: string, breed2: string): string {
  return [breed1, breed2]
    .sort()
    .join("_vs_")
    .toLowerCase()
    .replace(/\s+/g, "_");
}

function resolveComparisonBreeds(breed1: unknown, breed2: unknown): {
  sortedBreeds: [BackendBreed, BackendBreed];
  docId: string;
} {
  if (typeof breed1 !== "string" || typeof breed2 !== "string") {
    throw new HttpsError("invalid-argument", "Missing breeds to compare.");
  }

  const requestedBreeds = [breed1.trim(), breed2.trim()].sort();
  if (!requestedBreeds[0] || !requestedBreeds[1] || requestedBreeds[0] === requestedBreeds[1]) {
    throw new HttpsError("invalid-argument", "Select two different breeds.");
  }

  const resolvedBreeds = requestedBreeds.map((name) =>
    backendBreeds.find((breed) => breed.name === name)
  );

  if (!resolvedBreeds[0] || !resolvedBreeds[1]) {
    throw new HttpsError("invalid-argument", "Unknown breed requested.");
  }

  return {
    sortedBreeds: [resolvedBreeds[0], resolvedBreeds[1]],
    docId: comparisonDocId(resolvedBreeds[0].name, resolvedBreeds[1].name),
  };
}

function comparisonBreedFacts(breed: BackendBreed): string {
  return `${breed.name}: size ${breed.specs.size}/5, energy ${breed.specs.energyLevel}/5, trainability ${breed.specs.trainability}/5, grooming ${breed.specs.groomingNeeds}/5, child friendliness ${breed.specs.kidsFriendly}/5, barking ${breed.specs.barkingLevel}/5.`;
}

async function returnUnlockedComparison({
  userId,
  breed1,
  breed2,
}: {
  userId: string;
  breed1: string;
  breed2: string;
}): Promise<{ markdown: string; source: string }> {
  const docId = comparisonDocId(breed1, breed2);
  const unlockedRef = db
    .collection("users")
    .doc(userId)
    .collection("unlocked_comparisons")
    .doc(docId);
  const unlockedSnap = await unlockedRef.get();
  const unlockedMarkdown = unlockedSnap.data()?.markdown;

  if (typeof unlockedMarkdown === "string" && unlockedMarkdown.trim()) {
    return { markdown: unlockedMarkdown, source: "unlocked_cache" };
  }

  if (!unlockedSnap.exists) {
    throw new HttpsError("permission-denied", "Comparison has not been unlocked.");
  }

  const comparisonRef = db.collection("breed_comparisons").doc(docId);
  const comparisonSnap = await comparisonRef.get();
  const markdown = comparisonSnap.data()?.markdown;

  if (typeof markdown !== "string" || !markdown.trim()) {
    throw new HttpsError("not-found", "Unlocked comparison is unavailable.");
  }

  await unlockedRef.set({ markdown }, { merge: true });
  return { markdown, source: "unlocked_cache" };
}

export const getUnlockedComparison = onCall(
  { enforceAppCheck: true },
  async (request) => {
    const userId = request.auth?.uid;
    if (!userId) {
      throw new HttpsError("unauthenticated", "User must be logged in.");
    }

    const { sortedBreeds } = resolveComparisonBreeds(
      request.data?.breed1,
      request.data?.breed2
    );

    return returnUnlockedComparison({
      userId,
      breed1: sortedBreeds[0].name,
      breed2: sortedBreeds[1].name,
    });
  }
);

export const compareBreeds = onCall(
  { secrets: [geminiApiKey], timeoutSeconds: 60, enforceAppCheck: true },
  async (request) => {
    const userId = request.auth?.uid;
    if (!userId) throw new HttpsError("unauthenticated", "User must be logged in.");

    const { sortedBreeds, docId } = resolveComparisonBreeds(
      request.data?.breed1,
      request.data?.breed2
    );
    const [breedA, breedB] = sortedBreeds;
    const userRef = db.collection("users").doc(userId);
    const unlockedRef = userRef.collection("unlocked_comparisons").doc(docId);
    const comparisonRef = db.collection("breed_comparisons").doc(docId);

    const existingUnlock = await unlockedRef.get();
    if (existingUnlock.exists) {
      try {
        return await returnUnlockedComparison({
          userId,
          breed1: breedA.name,
          breed2: breedB.name,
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
    const cachedMarkdown = cachedComparison.data()?.markdown;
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

        const existingMarkdown = unlockedSnap.data()?.markdown;
        if (typeof existingMarkdown === "string" && existingMarkdown.trim()) {
          return { markdown: existingMarkdown, source: "unlocked_cache" };
        }

        if (!userSnap.exists) {
          throw new HttpsError("failed-precondition", "User account is not ready.");
        }

        const wallet = userSnap.data()?.wallet || {};
        const hasUnlimited = wallet.has_unlimited_comparisons === true;
        const credits = typeof wallet.report_credits === "number"
          ? wallet.report_credits
          : 0;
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
          markdown: cachedMarkdown,
        });

        return { markdown: cachedMarkdown, source: "cache" };
      });

      return cachedUnlock;
    }

    const reservationId = crypto.randomUUID();
    const reservation = await db.runTransaction(async (tx) => {
      const [userSnap, unlockedSnap] = await Promise.all([
        tx.get(userRef),
        tx.get(unlockedRef),
      ]);

      const existingMarkdown = unlockedSnap.data()?.markdown;
      if (typeof existingMarkdown === "string" && existingMarkdown.trim()) {
        return { alreadyUnlocked: true, markdown: existingMarkdown };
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
      const credits = typeof wallet.report_credits === "number"
        ? wallet.report_credits
        : 0;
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
      });

      return { alreadyUnlocked: false, creditReserved: !hasUnlimited };
    });

    if (reservation.alreadyUnlocked) {
      return { markdown: reservation.markdown, source: "unlocked_cache" };
    }

    try {
      logger.info(`Cache miss for ${docId}. Calling Gemini...`);
      const model = getGeminiModel(geminiApiKey.value());
      const prompt = `
        You are an expert cynologist for the 'Dogality' app. Respond in English only.
        Compare these two dog breeds using only the verified data below. Do not invent facts that conflict with it.
        ${comparisonBreedFacts(breedA)}
        ${comparisonBreedFacts(breedB)}

        Format the entire response in Markdown. Use emojis to make it engaging.
        Keep each section to 3–5 sentences maximum.
        Use exactly these sections in this order:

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

      const markdown = await db.runTransaction(async (tx) => {
        const currentComparison = await tx.get(comparisonRef);
        const currentMarkdown = currentComparison.data()?.markdown;
        if (typeof currentMarkdown === "string" && currentMarkdown.trim()) {
          return currentMarkdown;
        }

        tx.set(comparisonRef, {
          breed1: breedA.name,
          breed2: breedB.name,
          markdown: generatedMarkdown,
          createdAt: admin.firestore.FieldValue.serverTimestamp(),
        });
        return generatedMarkdown;
      });

      await unlockedRef.set({
        unlockedAt: admin.firestore.FieldValue.serverTimestamp(),
        breed1: breedA.name,
        breed2: breedB.name,
        markdown,
      });

      logger.info(
        reservation.creditReserved
          ? `Consumed 1 credit for comparison: ${docId}`
          : `Unlimited user ${userId} accessed comparison: ${docId}`
      );

      return { markdown, source: markdown == generatedMarkdown ? "gemini" : "cache" };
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
  { secrets: [rcWebhookSecret] },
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
      logger.warn("Missing required event fields", { eventId, type, userId });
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
      const expiresAt = Number.isFinite(expirationAtMs)
        ? admin.firestore.Timestamp.fromMillis(expirationAtMs)
        : null;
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
          { wallet: { report_credits: admin.firestore.FieldValue.increment(credits) } },
          { merge: true }
        );

        tx.set(
          purchasesRef,
          {
            total_credits_purchased: admin.firestore.FieldValue.increment(credits),
            last_purchase_at: admin.firestore.FieldValue.serverTimestamp(),
            last_product_id: productId ?? null,
          },
          { merge: true }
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
  deviceId: string;
  displayName: string;
  status: FamilyQuizParticipantStatus;
  joinedAt: admin.firestore.Timestamp | admin.firestore.FieldValue;
  startedAt: admin.firestore.Timestamp | null;
  completedAt: admin.firestore.Timestamp | null;
  answers: FamilyQuizAnswers | null;
};

type FamilyQuizConflictSeverity = "low" | "medium" | "high";

type FamilyQuizConflict = {
  code: string;
  title: string;
  description: string;
  severity: FamilyQuizConflictSeverity;
};

type FamilyQuizBreedMatch = {
  breedId: string;
  breedName: string;
  score: number;
  reasons: string[];
  warnings: string[];
};

type FamilyQuizResult = {
  participantCount: number;
  aggregateProfile: Record<string, unknown>;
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
  createdAt: admin.firestore.Timestamp | admin.firestore.FieldValue;
  updatedAt: admin.firestore.Timestamp | admin.firestore.FieldValue;
  expiresAt: admin.firestore.Timestamp;
  participantCount: number;
  participants: FamilyQuizParticipant[];
  result: FamilyQuizResult | null;
};

type FamilyQuizLookupRole = "host" | "member";

type FamilyQuizSessionLookupDoc = {
  sessionId: string;
  code: string;
  status: FamilyQuizSessionStatus;
  role: FamilyQuizLookupRole;
  participantCount: number;
  updatedAt: admin.firestore.Timestamp | admin.firestore.FieldValue;
  expiresAt: admin.firestore.Timestamp;
};

async function upsertFamilyQuizSessionLookup({
  uid,
  sessionId,
  code,
  status,
  role,
  participantCount,
  updatedAt,
  expiresAt,
}: {
  uid: string;
  sessionId: string;
  code: string;
  status: FamilyQuizSessionStatus;
  role: FamilyQuizLookupRole;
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
    participantCount,
    updatedAt,
    expiresAt,
  };

  await lookupRef.set(lookupData, { merge: true });
}

async function syncFamilyQuizSessionLookups({
  sessionId,
  data,
}: {
  sessionId: string;
  data: FamilyQuizSessionDoc;
}): Promise<void> {
  const participants = Array.isArray(data.participants) ? data.participants : [];
  const writes: Promise<void>[] = [];

  for (const participant of participants) {
    const uid = participant.deviceId;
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
const MATCHING_MAX_RESULTS = 20;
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

function toSerializableRecord(
  input: Record<string, unknown>
): Record<string, string | number | boolean> {
  const output: Record<string, string | number | boolean> = {};

  for (const [key, value] of Object.entries(input)) {
    if (
      typeof value === "string" ||
      typeof value === "number" ||
      typeof value === "boolean"
    ) {
      output[key] = value;
    } else {
      output[key] = toSerializableValue(value);
    }
  }

  return output;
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
    description: metadata.description,
    severity: metadata.severity,
  };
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

  const preferredColdTolerance = climate <= 2 ? 4 : 2;
  const preferredHeatTolerance = climate >= 4 ? 4 : 2;
  const climatePenalty =
    Math.abs(preferredColdTolerance - specs.coldTolerance) +
    Math.abs(preferredHeatTolerance - specs.heatTolerance);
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
    strongMatches.length > 0
      ? strongMatches
      : scored.slice(0, MATCHING_MAX_RESULTS);

  return source.map((item) => ({
    breedId: item.breed.id,
    breedName: item.breed.name,
    score: item.matchPercentage,
    reasons: item.matchReasons,
    warnings: item.warnings,
  }));
}

function buildFamilyQuizResult(
  participants: FamilyQuizParticipant[]
): FamilyQuizResult {
  const normalizedAnswers = participants
    .map((p: FamilyQuizParticipant) => p.answers || {})
    .filter((a: FamilyQuizAnswers) => Object.keys(a).length > 0);

  const aggregateProfile = aggregateFamilyAnswers(normalizedAnswers);
  const matches = scoreBreedsForFamily(aggregateProfile);
  const conflicts = detectFamilyConflicts(normalizedAnswers);

  return {
    participantCount: participants.length,
    aggregateProfile: toSerializableRecord(aggregateProfile),
    matches,
    conflicts,
  };
}

export const completeFamilyQuizParticipant = onCall(
  { enforceAppCheck: true, timeoutSeconds: 60 },
  async (request) => {
    const sessionId = String(request.data?.sessionId || "").trim();
    const participantId = String(request.data?.participantId || "").trim();
    const answers = request.data?.answers;
    const rawDeviceId = String(request.data?.deviceId || "").trim();
    const deviceId = request.auth?.uid || rawDeviceId;

    if (!sessionId || !participantId || !deviceId) {
      throw new HttpsError(
        "invalid-argument",
        "sessionId, participantId and deviceId are required."
      );
    }

    if (!answers || typeof answers !== "object" || Array.isArray(answers)) {
      throw new HttpsError("invalid-argument", "answers object is required.");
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
      )
        ? data.participants
        : [];

      const participantIndex = participants.findIndex(
        (p: FamilyQuizParticipant) => p.id === participantId
      );

      if (participantIndex === -1) {
        throw new HttpsError("not-found", "Participant not found.");
      }

      const participant = participants[participantIndex];

      if (participant.deviceId !== deviceId) {
        throw new HttpsError(
          "permission-denied",
          "Participant does not belong to this device."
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

      const now = admin.firestore.Timestamp.now();

      participants[participantIndex] = {
        ...participant,
        status: "completed",
        startedAt: participant.startedAt || now,
        completedAt: now,
        answers: answers as FamilyQuizAnswers,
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
        result = buildFamilyQuizResult(participants);
      } catch (error) {
        logger.error("Family quiz result build failed", {
          sessionId,
          participantId,
          error,
        });
        throw new HttpsError("internal", "Failed to build family quiz result.");
      }

      try {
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

function generateSessionCode(): string {
  const alphabet = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
  let out = "";

  for (let i = 0; i < 6; i++) {
    out += alphabet[Math.floor(Math.random() * alphabet.length)];
  }

  return out;
}

export const createFamilyQuizSession = onCall(
  { enforceAppCheck: true, timeoutSeconds: 30 },
  async (request) => {
    const displayName = String(request.data?.displayName || "").trim();
    const rawDeviceId = String(request.data?.deviceId || "").trim();
    const deviceId = request.auth?.uid || rawDeviceId;

    if (!displayName || displayName.length < 2 || displayName.length > 30) {
      throw new HttpsError(
        "invalid-argument",
        "Valid displayName is required."
      );
    }

    if (!deviceId || deviceId.length < 3 || deviceId.length > 128) {
      throw new HttpsError("invalid-argument", "Valid deviceId is required.");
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
      createdAt: now,
      updatedAt: now,
      expiresAt,
      participantCount: 1,
      participants: [
        {
          id: participantId,
          deviceId,
          displayName,
          status: "joined",
          joinedAt: now,
          startedAt: null,
          completedAt: null,
          answers: null,
        },
      ],
      result: null,
    };

    await sessionRef.set(sessionData);

    if (request.auth?.uid) {
      await upsertFamilyQuizSessionLookup({
        uid: request.auth.uid,
        sessionId: sessionRef.id,
        code,
        status: sessionData.status,
        role: "host",
        participantCount: sessionData.participantCount,
        updatedAt: sessionData.updatedAt,
        expiresAt: sessionData.expiresAt,
      });
    }

    return {
      sessionId: sessionRef.id,
      code,
      participantId,
      role: "host",
    };
  }
);

export const joinFamilyQuizSession = onCall(
  { enforceAppCheck: true, timeoutSeconds: 30 },
  async (request) => {
    const code = String(request.data?.sessionCode || "")
      .trim()
      .toUpperCase();
    const displayName = String(request.data?.displayName || "").trim();
    const rawDeviceId = String(request.data?.deviceId || "").trim();
    const deviceId = request.auth?.uid || rawDeviceId;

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

    if (!deviceId || deviceId.length < 3 || deviceId.length > 128) {
      throw new HttpsError("invalid-argument", "Valid deviceId is required.");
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
      )
        ? data.participants
        : [];

      const existing = participants.find(
        (p: FamilyQuizParticipant) => p.deviceId === deviceId
      );

      if (existing) {
        return {
          sessionId: snap.id,
          code: data.code,
          participantId: existing.id,
          role: existing.id === data.hostParticipantId ? "host" : "member",
          reused: true,
        };
      }

      if (participants.length >= 8) {
        throw new HttpsError("resource-exhausted", "Session is full.");
      }

      const now = admin.firestore.Timestamp.now();
      const participantId = `p_${db.collection("_").doc().id}`;

      const newParticipant: FamilyQuizParticipant = {
        id: participantId,
        deviceId,
        displayName,
        status: "joined",
        joinedAt: now,
        startedAt: null,
        completedAt: null,
        answers: null,
      };

      tx.update(sessionRef, {
        participants: [...participants, newParticipant],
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
        const participants = Array.isArray(sessionData.participants)
          ? sessionData.participants
          : [];
        const participant = participants.find((p) => p.deviceId === request.auth?.uid);
        const role = participant?.id === sessionData.hostParticipantId ? "host" : "member";

        await upsertFamilyQuizSessionLookup({
          uid: request.auth.uid,
          sessionId: sessionRef.id,
          code: sessionData.code,
          status: sessionData.status,
          role,
          participantCount: participants.length,
          updatedAt: sessionData.updatedAt,
          expiresAt: sessionData.expiresAt,
        });
      }
    }

    return result;
  }
);

export const expireFamilyQuizSessions = onSchedule(
  { schedule: "every 5 minutes", timeoutSeconds: 540, memory: "256MiB" },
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

        const participants: FamilyQuizParticipant[] = Array.isArray(data.participants)
          ? data.participants
          : [];

        const uidsToSync = [...new Set(
          participants
            .map((p) => p.deviceId)
            .filter((id) => id && id.length > 0)
        )];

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
            { merge: true }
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
