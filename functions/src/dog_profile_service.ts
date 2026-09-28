import * as crypto from "crypto";
import * as admin from "firebase-admin";
import {HttpsError} from "firebase-functions/v2/https";
import {hasConfirmedDogPremium} from "./training_catalog";

type DogInput = {
  breedId: string;
  breedName: string;
  name: string;
  breedImageEndpointUrl: string;
  birthDateMs: number | null;
  approximateAge: string | null;
  matchPercent: number | null;
  quizSessionId: string | null;
  trainingFocus: string | null;
  isConsidering: boolean;
  ownerExperience: string | null;
  dailyTrainingMinutes: number | null;
  homeEnvironment: string | null;
};

type SaveDogRequest = {
  requestId: string;
  dogId: string | null;
  profile: DogInput;
  hash: string;
};

type SaveDogResult = {
  dogId: string;
  createdAtMs: number;
  replayed: boolean;
};

function optionalString(value: unknown, maxLength: number): string | null {
  if (value === null || value === undefined) return null;
  if (typeof value !== "string" || value.length > maxLength) {
    throw new HttpsError("invalid-argument", "Invalid dog profile field.");
  }
  return value;
}

function requiredString(value: unknown, maxLength: number): string {
  const parsed = optionalString(value, maxLength)?.trim();
  if (!parsed) {
    throw new HttpsError("invalid-argument", "Invalid dog profile field.");
  }
  return parsed;
}

function optionalInteger(value: unknown, min: number, max: number): number | null {
  if (value === null || value === undefined) return null;
  if (!Number.isInteger(value) || (value as number) < min || (value as number) > max) {
    throw new HttpsError("invalid-argument", "Invalid dog profile field.");
  }
  return value as number;
}

function documentId(value: unknown): string {
  if (typeof value !== "string" || !/^[A-Za-z0-9_-]{8,128}$/.test(value)) {
    throw new HttpsError("invalid-argument", "Invalid request ID.");
  }
  return value;
}

export function parseSaveDogRequest(raw: unknown): SaveDogRequest {
  if (!raw || typeof raw !== "object" || Array.isArray(raw)) {
    throw new HttpsError("invalid-argument", "Invalid dog profile.");
  }
  const request = raw as Record<string, unknown>;
  const requestId = documentId(request.requestId);
  const dogId = request.dogId == null ? null : documentId(request.dogId);
  const rawProfile = request.profile;
  if (!rawProfile || typeof rawProfile !== "object" || Array.isArray(rawProfile)) {
    throw new HttpsError("invalid-argument", "Invalid dog profile.");
  }
  const input = rawProfile as Record<string, unknown>;
  const allowedKeys = new Set([
    "breedId", "breedName", "name", "breedImageEndpointUrl", "birthDateMs",
    "approximateAge", "matchPercent", "quizSessionId", "trainingFocus",
    "isConsidering", "ownerExperience", "dailyTrainingMinutes", "homeEnvironment",
  ]);
  if (Object.keys(input).some((key) => !allowedKeys.has(key)) ||
      typeof input.isConsidering !== "boolean") {
    throw new HttpsError("invalid-argument", "Invalid dog profile field.");
  }
  const profile: DogInput = {
    breedId: requiredString(input.breedId, 128),
    breedName: requiredString(input.breedName, 128),
    name: requiredString(input.name, 80),
    breedImageEndpointUrl: optionalString(input.breedImageEndpointUrl, 2048) ?? "",
    birthDateMs: optionalInteger(input.birthDateMs, 0, Date.now()),
    approximateAge: optionalString(input.approximateAge, 40),
    matchPercent: optionalInteger(input.matchPercent, 0, 100),
    quizSessionId: optionalString(input.quizSessionId, 128),
    trainingFocus: optionalString(input.trainingFocus, 40),
    isConsidering: input.isConsidering,
    ownerExperience: optionalString(input.ownerExperience, 40),
    dailyTrainingMinutes: optionalInteger(input.dailyTrainingMinutes, 1, 240),
    homeEnvironment: optionalString(input.homeEnvironment, 40),
  };
  if (profile.birthDateMs !== null && profile.approximateAge !== null) {
    throw new HttpsError("invalid-argument", "Choose a birth date or age range.");
  }
  const hash = crypto.createHash("sha256")
    .update(JSON.stringify({dogId, profile}))
    .digest("hex");
  return {requestId, dogId, profile, hash};
}

export async function saveDogProfile(
  db: admin.firestore.Firestore,
  userId: string,
  request: SaveDogRequest
): Promise<SaveDogResult> {
  const userRef = db.collection("users").doc(userId);
  const dogsRef = userRef.collection("dogs");
  const targetId = request.dogId ?? request.requestId;
  const dogRef = dogsRef.doc(targetId);
  const requestRef = userRef.collection("dog_profile_requests").doc(request.requestId);
  // Every callable mutation writes this document. Transactions contend here,
  // so two simultaneous creations cannot both claim the first free dog slot.
  const lockRef = userRef.collection("dog_profile_control").doc("write_lock");
  const premiumRef = userRef.collection("premium_status").doc("my_dogs");

  return db.runTransaction(async (tx) => {
    const [user, priorRequest, lock, dog, premium, allDogs] = await Promise.all([
      tx.get(userRef),
      tx.get(requestRef),
      tx.get(lockRef),
      tx.get(dogRef),
      tx.get(premiumRef),
      tx.get(dogsRef),
    ]);
    if (!user.exists) {
      throw new HttpsError("not-found", "User account was not found.");
    }
    if (priorRequest.exists) {
      const prior = priorRequest.data();
      if (prior?.hash !== request.hash || prior?.dogId !== targetId) {
        throw new HttpsError("already-exists", "Request ID was used for another save.");
      }
      return {
        dogId: targetId,
        createdAtMs: Number(prior.createdAtMs),
        replayed: true,
      };
    }

    const existing = dog.data();
    if (existing && existing.userId !== userId) {
      throw new HttpsError("permission-denied", "Dog profile has another owner.");
    }
    if (!request.dogId && existing) {
      // Handles a retry after an account migration copied the dog but not its
      // request ledger. A different operation may never overwrite this ID.
      if (existing.creationRequestId !== request.requestId) {
        throw new HttpsError("already-exists", "Dog profile already exists.");
      }
      const createdAt = existing.createdAt as admin.firestore.Timestamp;
      return {dogId: targetId, createdAtMs: createdAt.toMillis(), replayed: true};
    }
    if (request.dogId && !existing) {
      throw new HttpsError("not-found", "Dog profile was not found.");
    }

    const ownedOtherDogs = allDogs.docs.filter((item) =>
      item.id !== targetId && item.data().isConsidering !== true
    ).length;
    const becomesOwned = request.profile.isConsidering === false &&
      (!existing || existing.isConsidering === true);
    if (becomesOwned && ownedOtherDogs >= 1 &&
        !hasConfirmedDogPremium(premium.data(), Date.now())) {
      throw new HttpsError(
        "failed-precondition",
        "An active Premium subscription is required for another dog.",
        {reason: "premium_required"}
      );
    }

    const createdAt = existing?.createdAt instanceof admin.firestore.Timestamp ?
      existing.createdAt as admin.firestore.Timestamp :
      admin.firestore.Timestamp.now();
    const profile = request.profile;
    const updates: FirebaseFirestore.UpdateData = {
      userId,
      breedId: profile.breedId,
      breedName: profile.breedName,
      name: profile.name,
      breedImageEndpointUrl: profile.breedImageEndpointUrl,
      birthDate: profile.birthDateMs === null ? null :
        admin.firestore.Timestamp.fromMillis(profile.birthDateMs),
      approximateAge: profile.approximateAge,
      matchPercent: profile.matchPercent,
      quizSessionId: profile.quizSessionId,
      trainingFocus: profile.trainingFocus,
      isConsidering: profile.isConsidering,
      ownerExperience: profile.ownerExperience,
      dailyTrainingMinutes: profile.dailyTrainingMinutes,
      homeEnvironment: profile.homeEnvironment,
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    };
    if (existing) {
      // Keep backend-owned progress, creation time, and photo untouched.
      tx.update(dogRef, updates);
    } else {
      tx.create(dogRef, {
        ...updates,
        creationRequestId: request.requestId,
        createdAt,
        completedSessionIds: [],
        currentStreak: 0,
        longestStreak: 0,
        xp: 0,
        behaviorScores: {leash: 0, recall: 0, focus: 0, calm: 0, impulse: 0},
      });
    }
    const createdAtMs = createdAt.toMillis();
    tx.create(requestRef, {
      dogId: targetId,
      hash: request.hash,
      createdAtMs,
      completedAt: admin.firestore.FieldValue.serverTimestamp(),
    });
    tx.set(lockRef, {
      version: Number(lock.data()?.version || 0) + 1,
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });
    return {dogId: targetId, createdAtMs, replayed: false};
  });
}
