import * as admin from "firebase-admin";
import * as functions from "firebase-functions";

admin.initializeApp();

export const loginWithRevenueCat = functions.https.onCall(async (data, context) => {
  
  const rcUserId = (data as any).rcUserId;

  if (!rcUserId) {
    throw new functions.https.HttpsError(
      "invalid-argument",
      "The function must be called with a valid 'rcUserId'."
    );
  }

  try {
    const customToken = await admin.auth().createCustomToken(rcUserId);
    return { token: customToken };
  } catch (error) {
    console.error("Error creating custom token:", error);
    throw new functions.https.HttpsError(
      "internal",
      "Unable to create custom token."
    );
  }
});
