import * as admin from "firebase-admin";
import * as logger from "firebase-functions/logger";
import { defineSecret } from "firebase-functions/params";
import { HttpsError, onCall, onRequest } from "firebase-functions/v2/https";
import OpenAI from "openai";

admin.initializeApp();
const db = admin.firestore();

const openAiApiKey = defineSecret("OPENAI_API_KEY");
const rcWebhookSecret = defineSecret("RC_WEBHOOK_SECRET");

function creditsForProductId(productId: string): number {
  switch (productId) {
    case "com.rudnik.dogality.starter": return 1;
    case "com.rudnik.dogality.decision": return 5;
    default: return 0;
  }
}

async function consumeCreditInTransaction(
  userRef: admin.firestore.DocumentReference
): Promise<boolean> {
  return db.runTransaction(async (tx) => {
    const snap = await tx.get(userRef);
    const wallet = snap.data()?.wallet || {};
    const hasUnlimited: boolean = wallet.has_unlimited_comparisons === true;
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

export const loginWithRevenueCat = onCall(async (request) => {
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
      is_anonymous: true,
      wallet: {
        report_credits: 0,
        has_unlimited_comparisons: false,
      },
    });
  }

  const customToken = await admin.auth().createCustomToken(rcUserId);
  return { token: customToken };
});

export const generateBreedReport = onCall(
  { secrets: [openAiApiKey], timeoutSeconds: 60 },
  async (request) => {
    const { data, auth } = request;

    if (!auth) {
      throw new HttpsError("unauthenticated", "User must be logged in.");
    }

    const userId = auth.uid;
    const { breedName, breedId } = data as {
      breedName?: string;
      breedId?: string;
    };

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
      logger.info(`Cache miss for breed ${breedId}. Calling OpenAI...`);
      const openai = new OpenAI({ apiKey: openAiApiKey.value() });

      const completion = await openai.chat.completions.create({
        model: "gpt-4o-mini",
        messages: [
          {
            role: "system",
            content: `
              You are an expert cynologist working for the 'Dogality' app.
              Generate a detailed profile for the dog breed: ${breedName}.
              Structure your response in strict Markdown format.
              Use emojis liberally to make it engaging.
              Include these exact sections:
              1. 🏆 **At a Glance** (2-sentence summary)
              2. 🧠 **Temperament & Training**
              3. 🏠 **Living with a ${breedName}**
              4. 🩺 **Health & Grooming**
              5. 💰 **Cost Estimates**
              6. 💡 **Fun Fact**
              7. 🏷️ **Name Ideas** (5 creative names)
              Start directly with Markdown.
            `,
          },
        ],
        temperature: 0.7,
      }).catch((error) => {
        logger.error("OpenAI error:", error);
        throw new HttpsError("internal", "AI generation failed.");
      });

      const markdownContent = completion.choices[0].message.content;
      if (!markdownContent) throw new HttpsError("internal", "No content from AI.");

      reportData = {
        breedId,
        breedName,
        markdown: markdownContent,
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
      };

      await globalCacheRef.set(reportData);
      source = "openai";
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
  { secrets: [openAiApiKey], timeoutSeconds: 60 },
  async (request) => {
    const { data, auth } = request;

    if (!auth) {
      throw new HttpsError("unauthenticated", "User must be logged in.");
    }

    const { breed1, breed2 } = data as { breed1?: string; breed2?: string };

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
    let markdownContent = comparisonSnap.data()?.markdown;
    let source = "cache";

    if (!comparisonSnap.exists) {
      logger.info(`Cache miss for ${docId}. Calling OpenAI...`);
      const openai = new OpenAI({ apiKey: openAiApiKey.value() });

      const completion = await openai.chat.completions.create({
        model: "gpt-4o-mini",
        messages: [
          {
            role: "system",
            content: `
              You are an expert cynologist working for the 'Dogality' app.
              Compare the following two dog breeds: ${sortedBreeds[0]} and ${sortedBreeds[1]}.
              Structure your response in strict Markdown format. Use emojis liberally.
              Include sections: 🏆 At a Glance, 🏠 Living Conditions, ⚡ Energy & Activity,
              🧠 Trainability, 🛁 Grooming & Health, 💡 Final Verdict.
              Start directly with Markdown.
            `,
          },
        ],
        temperature: 0.7,
      }).catch((error) => {
        logger.error("OpenAI error:", error);
        throw new HttpsError("internal", "Failed to generate comparison.");
      });

      markdownContent = completion.choices[0].message.content;
      source = "openai";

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

    try {
      const event = req.body.event;

      if (!event || !event.app_user_id) {
        res.status(400).send("Invalid event data");
        return;
      }

      const userId = event.app_user_id;
      const originalAppUserId = event.original_app_user_id || userId;
      const productId: string = event.product_id;
      const type: string = event.type;

      const allowedTypes = ["INITIAL_PURCHASE", "NON_RENEWING_PURCHASE", "RENEWAL"];
      if (!allowedTypes.includes(type)) {
        res.status(200).send("Ignored event type");
        return;
      }

      const credits = creditsForProductId(productId);
      if (credits === 0) {
        logger.warn(`Unknown productId: ${productId}`);
        res.status(200).send("Unknown product, ignored");
        return;
      }

      const userRef = db.collection("users").doc(userId);
      const purchasesRef = db.collection("purchases").doc(originalAppUserId);

      const batch = db.batch();

      batch.set(
        userRef,
        { wallet: { report_credits: admin.firestore.FieldValue.increment(credits) } },
        { merge: true }
      );

      batch.set(
        purchasesRef,
        {
          total_credits_purchased: admin.firestore.FieldValue.increment(credits),
          last_purchase_at: admin.firestore.FieldValue.serverTimestamp(),
          last_product_id: productId,
        },
        { merge: true }
      );

      await batch.commit();

      logger.info(`Added ${credits} credits to user ${userId} (product: ${productId})`);
      res.status(200).send("OK");
    } catch (error) {
      logger.error("Error processing RevenueCat event:", error);
      res.status(500).send("Internal Server Error");
    }
  }
);
