/// Facts that describe the shared home. Only the host answers these once.
const familyQuizHouseholdQuestionIds = <String>[
  'living_space',
  'time_commitment',
  'kids',
  'climate',
];

/// Preferences that each family member answers for themselves.
const familyQuizPreferenceQuestionIds = <String>[
  'dog_size',
  'activity_level',
  'experience',
  'trainability_preference',
  'barking',
  'grooming',
  'hypoallergenic',
  'budget',
  'dog_role',
];

List<String> familyQuizQuestionIdsForHost({required bool isHost}) {
  if (isHost) {
    return const [
      ...familyQuizHouseholdQuestionIds,
      ...familyQuizPreferenceQuestionIds,
    ];
  }

  return familyQuizPreferenceQuestionIds;
}

bool isFamilyQuizHouseholdQuestion(String questionId) =>
    familyQuizHouseholdQuestionIds.contains(questionId);
