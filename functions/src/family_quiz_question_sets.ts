export const familyQuizHouseholdQuestionIds = [
  "living_space",
  "time_commitment",
  "kids",
  "climate",
] as const;

export const familyQuizPreferenceQuestionIds = [
  "dog_size",
  "activity_level",
  "experience",
  "trainability_preference",
  "barking",
  "grooming",
  "hypoallergenic",
  "budget",
  "dog_role",
] as const;

export function familyQuizExpectedQuestionIds(
  isHost: boolean
): readonly string[] {
  return isHost ?
    [...familyQuizHouseholdQuestionIds, ...familyQuizPreferenceQuestionIds] :
    familyQuizPreferenceQuestionIds;
}

export function hasExpectedFamilyQuizAnswers(
  answers: Record<string, unknown>,
  isHost: boolean
): boolean {
  const expected = familyQuizExpectedQuestionIds(isHost);
  return Object.keys(answers).length === expected.length &&
    expected.every((key) => Object.prototype.hasOwnProperty.call(answers, key));
}
