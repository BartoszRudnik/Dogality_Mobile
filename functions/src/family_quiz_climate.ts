type FamilyQuizClimateTargets = {
  coldTolerance: number;
  heatTolerance: number;
};

/**
 * Returns the breed-tolerance targets for a Family Quiz climate preference.
 * @param {number} climate Family Quiz value: 1 hot, 3 temperate, 5 cold.
 * @return {FamilyQuizClimateTargets} Desired heat and cold tolerance levels.
 */
export function familyQuizClimateTargets(
  climate: number
): FamilyQuizClimateTargets {
  if (climate <= 2) {
    return {coldTolerance: 2, heatTolerance: 4};
  }

  if (climate >= 4) {
    return {coldTolerance: 4, heatTolerance: 2};
  }

  return {coldTolerance: 3, heatTolerance: 3};
}

/**
 * Calculates the climate mismatch used by Family Quiz breed scoring.
 * @param {Object} options Family climate and breed climate tolerances.
 * @return {number} A lower value means a better climate fit.
 */
export function familyQuizClimatePenalty({
  climate,
  coldTolerance,
  heatTolerance,
}: {
  climate: number;
  coldTolerance: number;
  heatTolerance: number;
}): number {
  const targets = familyQuizClimateTargets(climate);
  return (
    Math.abs(targets.coldTolerance - coldTolerance) +
    Math.abs(targets.heatTolerance - heatTolerance)
  );
}
