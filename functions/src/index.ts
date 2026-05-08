import * as admin from "firebase-admin";
import * as logger from "firebase-functions/logger";
import { defineSecret } from "firebase-functions/params";
import { HttpsError, onCall, onRequest } from "firebase-functions/v2/https";
import OpenAI from "openai";

admin.initializeApp();
const db = admin.firestore();

const openAiApiKey = defineSecret("OPENAI_API_KEY");

export const loginWithRevenueCat = onCall(async (request) => {
  const rcUserId = request.data.rcUserId;

  if (
    !rcUserId ||
    typeof rcUserId !== 'string' ||
    rcUserId.length < 10 ||
    rcUserId.length > 128
  ) {
    throw new HttpsError(
      'invalid-argument',
      "The function must be called with a valid 'rcUserId'."
    );
  }

  try {
    const userRef = admin.firestore().collection('users').doc(rcUserId);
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
  } catch (error) {
    logger.error('Error in loginWithRevenueCat:', error);
    throw new HttpsError('internal', 'Unable to create custom token.');
  }
});

export const generateBreedReport = onCall(
  {
    secrets: [openAiApiKey],
    timeoutSeconds: 60,
  },
  async (request) => {
    const { data, auth } = request;

    if (!auth) {
      throw new HttpsError("unauthenticated", "User must be logged in.");
    }

    const userId = auth.uid;

    const { breedName, breedId } = data as { breedName?: string; breedId?: string };

    if (!breedName || !breedId) {
      throw new HttpsError("invalid-argument", "Missing breedName or breedId.");
    }

    const db = admin.firestore();
    const userRef = db.collection("users").doc(userId);

    const unlockedRef = userRef.collection("unlocked_reports").doc(breedId);

    const globalCacheRef = db.collection("breed_reports").doc(breedId);


    const unlockedSnap = await unlockedRef.get();

    if (unlockedSnap.exists) {

      const globalSnap = await globalCacheRef.get();

      if (globalSnap.exists) {
        logger.info(`Returning UNLOCKED cached report for user ${userId}`);
        return {
          status: "success",
          report: globalSnap.data(),
          source: "unlocked_cache"
        };
      }
    }

    let hasUnlimited = false;
    let credits = 0;

    if (!unlockedSnap.exists) {
      const userSnap = await userRef.get();
      const wallet = userSnap.data()?.wallet || {};
      hasUnlimited = wallet.has_unlimited_comparisons === true;
      credits = wallet.report_credits || 0;

      if (!hasUnlimited && credits <= 0) {
        throw new HttpsError(
          "resource-exhausted",
          "Insufficient credits to generate new report."
        );
      }
    }

    let reportData = (await globalCacheRef.get()).data();
    let source = "cache";

    if (!reportData) {
      logger.info(`Cache miss for breed ${breedId}. Calling OpenAI...`);
      const openai = new OpenAI({ apiKey: openAiApiKey.value() });

      try {
        const systemPrompt = `
          You are an expert cynologist working for the 'Dogality' app.
          Generate a detailed profile for the dog breed: ${breedName}.
          
          Structure your response in strict Markdown format.
          Use emojis liberally to make it engaging.
          
          Include these exact sections:
          1. 🏆 **At a Glance** (2-sentence summary)
          2. 🧠 **Temperament & Training** (Intelligence, trainability tips)
          3. 🏠 **Living with a ${breedName}** (Apartment friendly? Kids?)
          4. 🩺 **Health & Grooming** (Common risks, shedding level)
          5. 💰 **Cost Estimates** (Monthly food/vet costs)
          6. 💡 **Fun Fact** (Something surprising)
          7. 🏷️ **Name Ideas** (5 creative names list)

          Keep the tone professional but fun. Start directly with Markdown.
        `;

        const completion = await openai.chat.completions.create({
          model: "gpt-4o-mini",
          messages: [
            { role: "system", content: systemPrompt },
          ],
          temperature: 0.7,
        });

        const markdownContent = completion.choices[0].message.content;
        if (!markdownContent) throw new Error("No content from AI");

        reportData = {
          breedId,
          breedName,
          markdown: markdownContent,
          createdAt: admin.firestore.FieldValue.serverTimestamp(),
        };

        await globalCacheRef.set(reportData);
        source = "openai";

      } catch (error) {
        logger.error("AI Error:", error);
        throw new HttpsError("internal", "AI generation failed.");
      }
    }

    if (!unlockedSnap.exists) {
      const batch = db.batch();

      batch.set(unlockedRef, {
        unlockedAt: admin.firestore.FieldValue.serverTimestamp(),
        breedId: breedId,
        breedName: breedName
      });

      if (!hasUnlimited) {
        batch.update(userRef, {
          "wallet.report_credits": admin.firestore.FieldValue.increment(-1),
        });
        logger.info(`Consumed 1 credit for breed report: ${breedId}`);
      }

      await batch.commit();
    }

    return {
      status: "success",
      report: reportData,
      source: source
    };
  }
);

export const compareBreeds = onCall(
  {
    secrets: [openAiApiKey],
    timeoutSeconds: 60,
  },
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

    const unlockedSnap = await unlockedRef.get();

    if (unlockedSnap.exists) {
      const globalCacheSnap = await db.collection("breed_comparisons").doc(docId).get();
      if (globalCacheSnap.exists) {
        logger.info(`Returning UNLOCKED cached report for user ${userId}`);
        return {
          markdown: globalCacheSnap.data()?.markdown,
          source: "unlocked_cache",
        };
      }
    }

    let hasUnlimited = false;
    let credits = 0;

    if (!unlockedSnap.exists) {
      const userSnap = await userRef.get();
      const wallet = userSnap.data()?.wallet || {};
      hasUnlimited = wallet.has_unlimited_comparisons === true;
      credits = wallet.report_credits || 0;

      if (!hasUnlimited && credits <= 0) {
        throw new HttpsError(
          "resource-exhausted",
          "Insufficient credits to generate new report."
        );
      }
    }

    const comparisonRef = db.collection("breed_comparisons").doc(docId);
    let comparisonSnap = await comparisonRef.get();

    let markdownContent = comparisonSnap.data()?.markdown;
    let source = "cache";

    if (!comparisonSnap.exists) {
      logger.info(`Cache miss for ${docId}. Calling OpenAI...`);
      const openai = new OpenAI({ apiKey: openAiApiKey.value() });

      const systemPrompt = `
        You are an expert cynologist working for the 'Dogality' app.
        Compare the following two dog breeds: ${sortedBreeds[0]} and ${sortedBreeds[1]}.
        Structure your response in strict Markdown format.
        Use emojis liberally.
        Include sections: 🏆 At a Glance, 🏠 Living Conditions, ⚡ Energy & Activity, 🧠 Trainability, 🛁 Grooming & Health, 💡 Final Verdict.
        Start directly with Markdown.
      `;

      try {
        const completion = await openai.chat.completions.create({
          model: "gpt-4o-mini",
          messages: [{ role: "system", content: systemPrompt }],
          temperature: 0.7,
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
      } catch (error) {
        logger.error("OpenAI Error:", error);
        throw new HttpsError("internal", "Failed to generate report.");
      }
    }

    if (!unlockedSnap.exists) {
      const batch = db.batch();

      batch.set(unlockedRef, {
        unlockedAt: admin.firestore.FieldValue.serverTimestamp(),
        breed1: sortedBreeds[0],
        breed2: sortedBreeds[1],
      });

      if (!hasUnlimited) {
        batch.update(userRef, {
          "wallet.report_credits": admin.firestore.FieldValue.increment(-1),
        });
        logger.info(`Consumed 1 credit from user ${userId}`);
      } else {
        logger.info(`User ${userId} has unlimited access. No credit consumed.`);
      }

      await batch.commit();
    }

    return {
      markdown: markdownContent,
      source: source,
    };
  }
);


export const onRevenueCatEvent = onRequest(async (req, res) => {
  try {
    const event = req.body.event;

    if (!event || !event.app_user_id) {
      res.status(400).send("Invalid event data");
      return;
    }

    const userId = event.app_user_id;
    const productId = event.product_id;
    const type = event.type;

    if (type !== "INITIAL_PURCHASE" && type !== "NON_RENEWING_PURCHASE" && type !== "RENEWAL") {
      res.status(200).send("Ignored event type");
      return;
    }

    const userRef = db.collection("users").doc(userId);

    if (productId === "dogality_lifetime_access") {
      await userRef.set(
        {
          wallet: {
            has_unlimited_comparisons: true,
          },
        },
        { merge: true }
      );
      logger.info(`Granted UNLIMITED access to user: ${userId}`);

    } else if (productId === "dogality_credits_3") {
      await userRef.set(
        {
          wallet: {
            report_credits: admin.firestore.FieldValue.increment(3),
          },
        },
        { merge: true }
      );
      logger.info(`Added 3 credits to user: ${userId}`);
    }

    res.status(200).send("OK");
  } catch (error) {
    logger.error("Error processing RevenueCat event:", error);
    res.status(500).send("Internal Server Error");
  }
});
