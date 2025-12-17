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

  if (!rcUserId) {
    throw new HttpsError(
      "invalid-argument",
      "The function must be called with a valid 'rcUserId'."
    );
  }

  try {
    const customToken = await admin.auth().createCustomToken(rcUserId);
    return { token: customToken };
  } catch (error) {
    logger.error("Error creating custom token:", error);
    throw new HttpsError(
      "internal",
      "Unable to create custom token."
    );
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

    const reportRef = db
      .collection("users")
      .doc(userId)
      .collection("reports")
      .doc(breedId);

    const existingReport = await reportRef.get();
    if (existingReport.exists) {
      return { status: "already_exists", report: existingReport.data() };
    }

    const openai = new OpenAI({ apiKey: openAiApiKey.value() });

    try {
      const completion = await openai.chat.completions.create({
        model: "gpt-4o-mini",
        messages: [
          {
            role: "system",
            content: "You are a canine expert. Generate a detailed dog breed report in JSON format.",
          },
          {
            role: "user",
            content: `Generate a detailed report for the dog breed: ${breedName}. Ensure "suggested_names" contains exactly 5 creative names that fit the breed's personality or origin.
            JSON Structure:
            {
              "summary": "2 sentences intro",
              "training_tips": ["tip1", "tip2", "tip3"],
              "health_risks": ["risk1", "risk2"],
              "monthly_cost_estimate_usd": 100,
              "best_for": "Families with kids",
              "fun_fact": "Did you know...",
              "suggested_names": ["Name1", "Name2", "Name3", "Name4", "Name5"]
            }
            Return ONLY raw JSON, no markdown.`,
          },
        ],
        response_format: { type: "json_object" },
      });

      const content = completion.choices[0].message.content;
      if (!content) throw new Error("No content from AI");

      const reportData = JSON.parse(content);

      const finalData = {
        ...reportData,
        breedId,
        breedName,
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
      };

      await reportRef.set(finalData);

      return { status: "created", report: finalData };
    } catch (error) {
      logger.error("AI Error:", error);
      throw new HttpsError("internal", "AI generation failed.");
    }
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

    const comparisonRef = db.collection("breed_comparisons").doc(docId);
    const docSnap = await comparisonRef.get();

    if (docSnap.exists) {
      logger.info(`Cache hit for ${docId}`);
      return {
        markdown: docSnap.data()?.markdown,
        source: "cache",
      };
    }

    logger.info(`Cache miss for ${docId}. Calling OpenAI...`);
    const openai = new OpenAI({ apiKey: openAiApiKey.value() });

    const systemPrompt = `
      You are an expert cynologist working for the 'Dogality' app.
      Compare the following two dog breeds: ${breed1} and ${breed2}.
      
      Structure your response in strict Markdown format.
      Use emojis liberally to make it engaging.
      
      Include these exact sections:
      1. 🏆 **At a Glance** (A quick summary of who fits whom better)
      2. 🏠 **Living Conditions** (Apartment vs House)
      3. ⚡ **Energy & Activity** (Exercise needs)
      4. 🧠 **Trainability** (Intelligence and stubbornness)
      5. 🛁 **Grooming & Health** (Shedding and common issues)
      6. 💡 **Final Verdict** (Summary)

      Keep the tone professional but fun.
      Do not add any introductory text, start directly with Markdown.
    `;

    try {
      const completion = await openai.chat.completions.create({
        model: "gpt-4o-mini",
        messages: [{ role: "system", content: systemPrompt }],
        temperature: 0.7,
      });

      const generatedText = completion.choices[0].message.content;

      await comparisonRef.set({
        breed1: sortedBreeds[0],
        breed2: sortedBreeds[1],
        markdown: generatedText,
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
        generatedBy: auth.uid,
      });

      return {
        markdown: generatedText,
        source: "openai",
      };
    } catch (error) {
      logger.error("OpenAI Comparison Error:", error);
      throw new HttpsError("internal", "Failed to generate comparison report.");
    }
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
