import * as crypto from "crypto";
import * as admin from "firebase-admin";
import {HttpsError} from "firebase-functions/v2/https";
import {markdownForLocale, SupportedContentLocale} from "./localized_content";
import {BREED_REPORT_CONTENT_VERSION} from "./breed_report_v2";

type ReserveParams = {
  db: FirebaseFirestore.Firestore;
  userRef: FirebaseFirestore.DocumentReference;
  unlockedRef: FirebaseFirestore.DocumentReference;
  breedId: string;
  breedName: string;
  reportId: string;
  isPersonalized: boolean;
  profileVersion: number | null;
  locale: SupportedContentLocale;
};

export type BreedReportReservation =
  | {kind: "cached"; markdown: string; charged: false}
  | {kind: "existing"; markdown: ""; charged: false}
  | {kind: "reserved"; markdown: ""; charged: boolean; generationToken: string};

// Callable timeout is 60 seconds. A longer lease lets a normal request finish,
// while a later retry can reclaim credits left by a terminated process.
const GENERATION_LEASE_MS = 2 * 60 * 1000;

export async function reserveBreedReportCredit({
  db, userRef, unlockedRef, breedId, breedName, reportId,
  isPersonalized, profileVersion, locale,
}: ReserveParams): Promise<BreedReportReservation> {
  const generationToken = crypto.randomUUID();
  return db.runTransaction(async (tx) => {
    const [currentUnlockSnap, userSnap] = await Promise.all([
      tx.get(unlockedRef),
      tx.get(userRef),
    ]);
    const currentUnlock = currentUnlockSnap.data();
    const isGenerating = currentUnlock?.status === "generating";
    const currentMarkdown = markdownForLocale({data: currentUnlock, locale});
    if (!isGenerating && currentMarkdown) {
      return {kind: "cached", markdown: currentMarkdown, charged: false};
    }
    const reservedAt = currentUnlock?.reservedAt;
    const reservedAtMs =
      reservedAt && typeof reservedAt.toMillis === "function" ?
        reservedAt.toMillis() : 0;
    const staleReservation = isGenerating &&
      Date.now() - reservedAtMs >= GENERATION_LEASE_MS;
    if (currentUnlockSnap.exists && !staleReservation) {
      return {kind: "existing", markdown: "", charged: false};
    }
    if (!userSnap.exists) {
      throw new HttpsError("failed-precondition", "User account is not ready.", {
        reason: "USER_WALLET_MISSING",
      });
    }
    const wallet = userSnap.data()?.wallet || {};
    const hasUnlimited = wallet.has_unlimited_comparisons === true;
    const credits = Number(wallet.report_credits || 0);
    const reclaimCredit = staleReservation && currentUnlock?.creditReserved === true;
    if (!hasUnlimited && credits + Number(reclaimCredit) <= 0) {
      throw new HttpsError("resource-exhausted", "Insufficient credits.", {
        reason: "INSUFFICIENT_CREDITS",
      });
    }
    const walletDelta = Number(reclaimCredit) - Number(!hasUnlimited);
    if (walletDelta !== 0) {
      tx.update(userRef, {
        "wallet.report_credits": admin.firestore.FieldValue.increment(walletDelta),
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
      profileVersion,
      contentVersion: BREED_REPORT_CONTENT_VERSION,
    });
    return {
      kind: "reserved", markdown: "", charged: !hasUnlimited, generationToken,
    };
  });
}

export async function completeBreedReportReservation({
  db, unlockedRef, generationToken, data,
}: {
  db: FirebaseFirestore.Firestore;
  unlockedRef: FirebaseFirestore.DocumentReference;
  generationToken: string;
  data: FirebaseFirestore.DocumentData;
}): Promise<void> {
  await db.runTransaction(async (tx) => {
    const currentUnlockSnap = await tx.get(unlockedRef);
    if (currentUnlockSnap.data()?.generationToken !== generationToken) {
      throw new HttpsError("aborted", "The report request changed. Please try again.", {
        reason: "REPORT_RESERVATION_CHANGED",
      });
    }
    tx.set(unlockedRef, data, {merge: true});
  });
}

export async function refundBreedReportReservation({
  db, userRef, unlockedRef, generationToken,
}: {
  db: FirebaseFirestore.Firestore;
  userRef: FirebaseFirestore.DocumentReference;
  unlockedRef: FirebaseFirestore.DocumentReference;
  generationToken: string;
}): Promise<void> {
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
}

export async function finishReservedBreedReport<T>({
  db, userRef, unlockedRef, generationToken, action,
}: {
  db: FirebaseFirestore.Firestore;
  userRef: FirebaseFirestore.DocumentReference;
  unlockedRef: FirebaseFirestore.DocumentReference;
  generationToken: string;
  action: () => Promise<{data: FirebaseFirestore.DocumentData; result: T}>;
}): Promise<T> {
  try {
    const generated = await action();
    await completeBreedReportReservation({
      db, unlockedRef, generationToken, data: generated.data,
    });
    return generated.result;
  } catch (error) {
    await refundBreedReportReservation({
      db, userRef, unlockedRef, generationToken,
    });
    throw error;
  }
}
