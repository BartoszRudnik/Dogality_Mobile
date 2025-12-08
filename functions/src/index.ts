import * as admin from "firebase-admin";
import * as functions from "firebase-functions";
import { HttpsError, onCall } from "firebase-functions/v2/https";
import OpenAI from "openai";

admin.initializeApp();

export const loginWithRevenueCat = functions.https.onCall(async (data) => {
  const rcUserId = (data as any).rcUserId;

  if (!rcUserId) {
    throw new functions.https.HttpsError(
      "invalid-argument",
      "The function must be called with a valid 'rcUserId'."
    );
  }

  try {
    const customToken = await admin.auth().createCustomToken(rcUserId);
    return {token: customToken};
  } catch (error) {
    console.error("Error creating custom token:", error);
    throw new functions.https.HttpsError(
      "internal",
      "Unable to create custom token."
    );
  }
});

export const generateBreedReport = onCall(
  {
    secrets: ["OPENAI_API_KEY"], 
    timeoutSeconds: 60,          
  },
  async (request) => {
    const { data, auth } = request;

    if (!auth) {
      throw new HttpsError(
        "unauthenticated",
        "User must be logged in."
      );
    }

    const userId = auth.uid;
    const { breedName, breedId } = data as any;

    if (!breedName || !breedId) {
      throw new HttpsError(
        "invalid-argument",
        "Missing breedName or breedId."
      );
    }

    const reportRef = admin.firestore()
      .collection("users")
      .doc(userId)
      .collection("reports")
      .doc(breedId);

    const existingReport = await reportRef.get();
    if (existingReport.exists) {
      return { status: "already_exists", report: existingReport.data() };
    }

    const openai = new OpenAI({
      apiKey: process.env.OPENAI_API_KEY,
    });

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
            Return ONLY raw JSON, no markdown.`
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
      console.error("AI Error:", error);
      throw new HttpsError("internal", "AI generation failed.");
    }
  }
);
