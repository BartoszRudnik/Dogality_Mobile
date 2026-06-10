import * as crypto from "crypto";
import * as admin from "firebase-admin";
import * as logger from "firebase-functions/logger";
import { defineSecret } from "firebase-functions/params";
import { onCall, onRequest, HttpsError } from "firebase-functions/v2/https";
import { GoogleGenerativeAI } from "@google/generative-ai";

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

async function deleteUserStorage(uid: string): Promise<void> {
  const prefix = `users/${uid}/`;

  try {
    await bucket.deleteFiles({ prefix });
  } catch (error) {
    logger.error("Failed to delete user storage.", { uid, prefix, error });
    throw new HttpsError("internal", "Failed to delete user storage.");
  }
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

    const [
      unlockedReportsSnap,
      unlockedComparisonsSnap,
      dogsSnap,
    ] = await Promise.all([
      userRef.collection("unlocked_reports").get(),
      userRef.collection("unlocked_comparisons").get(),
      userRef.collection("dogs").get(),
    ]);

    const deleteOps =
      unlockedReportsSnap.size +
      unlockedComparisonsSnap.size +
      dogsSnap.size +
      2;

    if (deleteOps > 500) {
      throw new HttpsError(
        "failed-precondition",
        "Too many documents to delete in a single batch."
      );
    }

    const batch = db.batch();

    for (const doc of unlockedReportsSnap.docs) {
      batch.delete(doc.ref);
    }

    for (const doc of unlockedComparisonsSnap.docs) {
      batch.delete(doc.ref);
    }

    for (const doc of dogsSnap.docs) {
      batch.delete(doc.ref);
    }

    batch.delete(userRef);
    batch.delete(purchasesRef);

    await deleteUserStorage(uid);
    await batch.commit();
    await admin.auth().deleteUser(uid);

    logger.info("User account deleted successfully.", {
      uid,
      reports: unlockedReportsSnap.size,
      comparisons: unlockedComparisonsSnap.size,
      dogs: dogsSnap.size,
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

    if (!breedName || !breedId) {
      throw new HttpsError("invalid-argument", "Missing breedName or breedId.");
    }

    const userRef = db.collection("users").doc(userId);
    const unlockedRef = userRef.collection("unlocked_reports").doc(breedId);
    const globalCacheRef = db.collection("breed_reports").doc(breedId);

    const unlockedSnap = await unlockedRef.get();
    if (unlockedSnap.exists) {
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

      const prompt = `
        You are an expert cynologist for the 'Dogality' app. Respond in English only.
        Generate a detailed breed profile for: ${breedName}.
        
        Format the entire response in Markdown. Use emojis to make it engaging.
        Keep each section to 3–5 sentences maximum.
        Use exactly these sections in this order:

        ## 🏆 At a Glance
        ## 🧠 Temperament & Training
        ## 🏠 Living with a ${breedName}
        ## 🩺 Health & Grooming
        ## 💰 Cost Estimates
        ## 💡 Fun Fact
        ## 🏷️ Name Ideas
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
        breedId,
        breedName,
        markdown: markdownContent,
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
      };
      await globalCacheRef.set(reportData);
      source = "gemini";
    }

    await unlockedRef.set({
      unlockedAt: admin.firestore.FieldValue.serverTimestamp(),
      breedId,
      breedName,
    });

    logger.info(
      hasUnlimited
        ? `Unlimited user ${userId} accessed report: ${breedId}`
        : `Consumed 1 credit for breed report: ${breedId}`
    );

    return { status: "success", report: reportData, source };
  }
);

export const compareBreeds = onCall(
  { secrets: [geminiApiKey], timeoutSeconds: 60, enforceAppCheck: true },
  async (request) => {
    const { data, auth } = request;

    if (!auth) throw new HttpsError("unauthenticated", "User must be logged in.");

    const { breed1, breed2 } = data;
    if (!breed1 || !breed2) {
      throw new HttpsError("invalid-argument", "Please provide two breeds to compare.");
    }

    const sortedBreeds = [breed1, breed2].sort();
    const docId = `${sortedBreeds[0]}_vs_${sortedBreeds[1]}`
      .toLowerCase()
      .replace(/\s+/g, "_");

    const userId = auth.uid;
    const userRef = db.collection("users").doc(userId);
    const unlockedRef = userRef.collection("unlocked_comparisons").doc(docId);
    const comparisonRef = db.collection("breed_comparisons").doc(docId);

    const unlockedSnap = await unlockedRef.get();
    if (unlockedSnap.exists) {
      const globalSnap = await comparisonRef.get();
      if (globalSnap.exists) {
        logger.info(`Returning unlocked cached comparison for user ${userId}`);
        return { markdown: globalSnap.data()?.markdown, source: "unlocked_cache" };
      }
    }

    const hasUnlimited = await consumeCreditInTransaction(userRef);

    const comparisonSnap = await comparisonRef.get();
    let markdownContent: string | undefined = comparisonSnap.data()?.markdown;
    let source = "cache";

    if (!comparisonSnap.exists) {
      logger.info(`Cache miss for ${docId}. Calling Gemini...`);

      const model = getGeminiModel(geminiApiKey.value());

      const prompt = `
        You are an expert cynologist for the 'Dogality' app. Respond in English only.
        Compare these two dog breeds: ${sortedBreeds[0]} vs ${sortedBreeds[1]}.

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

      markdownContent = result.response.text();
      source = "gemini";

      await comparisonRef.set({
        breed1: sortedBreeds[0],
        breed2: sortedBreeds[1],
        markdown: markdownContent,
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
        generatedBy: userId,
      });
    }

    await unlockedRef.set({
      unlockedAt: admin.firestore.FieldValue.serverTimestamp(),
      breed1: sortedBreeds[0],
      breed2: sortedBreeds[1],
    });

    logger.info(
      hasUnlimited
        ? `Unlimited user ${userId} accessed comparison: ${docId}`
        : `Consumed 1 credit for comparison: ${docId}`
    );

    return { markdown: markdownContent, source };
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

function generateSessionCode() {
  const alphabet = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
  let out = "";
  for (let i = 0; i < 6; i++) {
    out += alphabet[Math.floor(Math.random() * alphabet.length)];
  }
  return out;
}


exports.createFamilyQuizSession = onCall(
  { enforceAppCheck: true, timeoutSeconds: 30 },
  async (request) => {
    const displayName = String(request.data?.displayName || "").trim();
    const rawDeviceId = String(request.data?.deviceId || "").trim();
    const deviceId = request.auth?.uid || rawDeviceId;

    if (!displayName || displayName.length < 2 || displayName.length > 30) {
      throw new HttpsError("invalid-argument", "Valid displayName is required.");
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
      throw new HttpsError("resource-exhausted", "Could not allocate session code.");
    }

    await sessionRef.set({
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
    });

    return {
      sessionId: sessionRef.id,
      code,
      participantId,
      role: "host",
    };
  }
);

