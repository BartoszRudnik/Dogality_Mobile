export const familyQuizQuestionIds = [
  "living_space",
  "dog_size",
  "activity_level",
  "experience",
  "time_commitment",
  "trainability_preference",
  "kids",
  "climate",
  "barking",
  "grooming",
  "hypoallergenic",
  "budget",
  "dog_role",
] as const;

export const familyQuizQuestionCount = familyQuizQuestionIds.length;

/**
 * Validates the structured answers persisted for a Family Quiz checkpoint.
 * @param {unknown} value Untrusted client answer payload.
 * @return {Record<string, unknown>} A validated answer map.
 */
export function familyQuizAnswersFromRequest(
  value: unknown
): Record<string, unknown> {
  if (!value || typeof value !== "object" || Array.isArray(value)) {
    throw new Error("answers object is required.");
  }

  const input = value as Record<string, unknown>;
  const answers: Record<string, unknown> = {};

  for (const [key, answer] of Object.entries(input)) {
    if (!(familyQuizQuestionIds as readonly string[]).includes(key)) {
      throw new Error("Unknown Family Quiz answer.");
    }

    if (
      typeof answer !== "boolean" &&
      (typeof answer !== "number" || ![1, 3, 5].includes(answer))
    ) {
      throw new Error("Invalid Family Quiz answer.");
    }

    answers[key] = answer;
  }

  return answers;
}

/**
 * Validates the zero-based index of the next Family Quiz question.
 * @param {unknown} value Untrusted client progress value.
 * @return {number} A valid next-question index.
 */
export function familyQuizProgressIndex(value: unknown): number {
  const progressIndex = Number(value);
  if (
    !Number.isInteger(progressIndex) ||
    progressIndex < 0 ||
    progressIndex > familyQuizQuestionCount
  ) {
    throw new Error("Invalid Family Quiz progress.");
  }

  return progressIndex;
}

/**
 * Gets a safe fallback for private records created before checkpoints.
 * @param {Object} participant Persisted participant checkpoint data.
 * @return {number} The next question index to restore.
 */
export function storedFamilyQuizProgressIndex(participant: {
  answers: Record<string, unknown> | null;
  currentQuestionIndex?: number;
}): number {
  const value = participant.currentQuestionIndex;
  if (typeof value === "number" && Number.isInteger(value)) {
    return Math.max(0, Math.min(familyQuizQuestionCount, value));
  }

  return Math.min(
    familyQuizQuestionCount,
    Object.keys(participant.answers || {}).length
  );
}
