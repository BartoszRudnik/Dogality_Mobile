import {familyQuizClimatePenalty} from "./family_quiz_climate";

export type BackendBreedSpecs = {
  energyLevel: number;
  size: number;
  trainability: number;
  barkingLevel: number;
  groomingNeeds: number;
  coldTolerance: number;
  heatTolerance: number;
  kidsFriendly: number;
  independenceLevel: number;
  protectiveness: number;
  hypoallergenic: boolean;
};

export type BackendBreed = {
  id: string;
  name: string;
  apiBreedKey: string;
  specs: BackendBreedSpecs;
  description: string;
  tags: string[];
  imageUrlEndpoint: string;
};

export type BackendScoredBreed = {
  breed: BackendBreed;
  matchPercentage: number;
  matchReasons: string[];
  warnings: string[];
  exactMatches: number;
  softMatches: number;
  penalty: number;
  perfectCoreMatch: boolean;
};

export type FamilyQuizBreedMatch = {
  breedId: string;
  breedName: string;
  score: number;
  reasons: string[];
  warnings: string[];
};

export const FAMILY_SCORING_VERSION = 2;

const MATCHING_MIN_SCORE = 10;
const MATCHING_MAX_SCORE = 100;
const MATCHING_NON_PERFECT_CAP = 95;
const MATCHING_MAX_RESULTS = 5;
const MATCHING_SOFT_MATCH_THRESHOLD = 40;

function asBool(value: unknown): boolean {
  return value === true || value === 1;
}

function asInt(value: unknown, fallback: number): number {
  return typeof value === "number" && Number.isFinite(value) ? value : fallback;
}

function addUniqueString(target: string[], value: string): void {
  if (!target.includes(value)) target.push(value);
}

/** Pure scoring: no Firebase reads, writes, clocks, or mutable shared state. */
export function scoreSingleBreedForFamily(
  breed: BackendBreed,
  answers: Record<string, unknown>
): BackendScoredBreed | null {
  const specs = breed.specs;
  const livingSpace = asInt(answers["living_space"], 3);
  const activityLevel = asInt(answers["activity_level"], 3);
  const experience = asInt(answers["experience"], 3);
  const timeCommitment = asInt(answers["time_commitment"], 3);
  const hasKids = asBool(answers["kids"]);
  const climate = asInt(answers["climate"], 3);
  const noiseTolerance = asInt(answers["barking"], 3);
  const groomingTime = asInt(answers["grooming"], 3);
  const trainingPreference = asInt(answers["trainability_preference"], 5);
  const preferredSize = asInt(answers["dog_size"], 3);
  const dogRole = asInt(answers["dog_role"], 3);
  const budget = asInt(answers["budget"], 3);
  const needsHypoallergenic = asBool(answers["hypoallergenic"]);

  const reasons: string[] = [];
  const warnings: string[] = [];
  let penalty = 0.0;
  let bonus = 0.0;
  let exactMatches = 0;
  let softMatches = 0;

  if (needsHypoallergenic && !specs.hypoallergenic) return null;
  if (hasKids && specs.kidsFriendly <= 2) return null;

  const energyDiff = Math.abs(activityLevel - specs.energyLevel);
  penalty += energyDiff * 3.0;
  if (energyDiff === 0) {
    exactMatches++;
    addUniqueString(reasons, "Perfect energy match");
  } else if (energyDiff === 1) {
    softMatches++;
  } else {
    addUniqueString(warnings, "Activity level mismatch");
  }

  if (livingSpace === 1 && specs.energyLevel >= 5) {
    penalty += 12.0;
    addUniqueString(warnings, "Needs a lot of daily exercise");
  }

  const sizeDiff = Math.abs(preferredSize - specs.size);
  penalty += sizeDiff * 4.0;
  if (sizeDiff === 0) {
    exactMatches++;
    addUniqueString(reasons, "Ideal size");
  } else if (sizeDiff === 1) {
    softMatches++;
  } else if (preferredSize <= 2 && specs.size >= 4) {
    addUniqueString(warnings, "Large breed for apartment living");
  }

  if (livingSpace === 1 && specs.size >= 4) {
    penalty += 25.0;
    addUniqueString(warnings, "Large breed for apartment living");
  } else if (livingSpace <= 3 && specs.size === 5) {
    penalty += 10.0;
    addUniqueString(warnings, "Needs more room than average");
  }

  const trainabilityDiff = Math.abs(trainingPreference - specs.trainability);
  penalty += trainabilityDiff * 2.5;
  if (trainabilityDiff === 0) {
    exactMatches++;
    addUniqueString(reasons, "Training style aligns well");
  } else if (trainabilityDiff === 1) {
    softMatches++;
  }

  if (experience <= 2 && specs.trainability <= 2) {
    penalty += 10.0;
    addUniqueString(warnings, "Very challenging for first-time owners");
  }

  const independencePenalty = Math.max(0, timeCommitment - specs.independenceLevel);
  penalty += independencePenalty * 2.0;
  if (timeCommitment <= 2 && specs.independenceLevel <= 2) {
    addUniqueString(reasons, "Enjoys close companionship");
  } else if (timeCommitment >= 4 && specs.independenceLevel <= 2) {
    addUniqueString(warnings, "Separation anxiety risk");
  }

  // A quieter dog never exceeds a household's noise tolerance. A lower
  // grooming requirement never exceeds the time available for grooming.
  const barkingExcess = Math.max(0, specs.barkingLevel - noiseTolerance);
  penalty += barkingExcess * 1.8;
  if (barkingExcess === 0) {
    softMatches++;
  } else if (barkingExcess >= 2) {
    addUniqueString(warnings, "Barking tolerance mismatch");
  }

  const groomingExcess = Math.max(0, specs.groomingNeeds - groomingTime);
  penalty += groomingExcess * 1.6;
  if (groomingExcess === 0) {
    softMatches++;
  } else if (groomingExcess >= 2) {
    addUniqueString(warnings, "Grooming needs may feel high");
  }

  const climatePenalty = familyQuizClimatePenalty({
    climate,
    coldTolerance: specs.coldTolerance,
    heatTolerance: specs.heatTolerance,
  });
  penalty += climatePenalty * 1.3;
  if (climatePenalty <= 1) softMatches++;

  if (dogRole === 1) {
    // A companion preference should not reward high protectiveness.
    if (specs.protectiveness <= 2) {
      exactMatches++;
      bonus += 4.0;
      addUniqueString(reasons, "Companion-oriented temperament");
    } else if (specs.protectiveness >= 5) {
      penalty += 4.0;
      addUniqueString(warnings, "Strong guarding instincts");
    } else {
      softMatches++;
    }
  } else {
    const roleTargetMap: Partial<Record<number, keyof BackendBreedSpecs>> = {
      2: "trainability",
      3: "independenceLevel",
      4: "energyLevel",
      5: "protectiveness",
    };
    const preferredRoleSpec = roleTargetMap[dogRole];
    if (preferredRoleSpec) {
      const roleValue = specs[preferredRoleSpec];
      if (typeof roleValue === "number" && roleValue >= 4) {
        exactMatches++;
        bonus += 4.0;
        addUniqueString(reasons, "Strong fit for preferred dog role");
      } else if (typeof roleValue === "number" && roleValue >= 3) {
        softMatches++;
      } else {
        penalty += 4.0;
      }
    }
  }

  if (budget <= 2 && specs.groomingNeeds >= 4) {
    penalty += 6.0;
    addUniqueString(warnings, "Grooming upkeep may stretch budget");
  }

  let rawScore = MATCHING_MAX_SCORE - penalty + bonus;
  if (exactMatches >= 4) rawScore += 4;

  const perfectCoreMatch =
    energyDiff === 0 &&
    sizeDiff === 0 &&
    penalty === 0 &&
    warnings.length === 0;
  if (!perfectCoreMatch) rawScore = Math.min(rawScore, MATCHING_NON_PERFECT_CAP);

  return {
    breed,
    matchPercentage: Math.max(
      MATCHING_MIN_SCORE,
      Math.min(MATCHING_MAX_SCORE, Math.round(rawScore))
    ),
    matchReasons: reasons,
    warnings,
    exactMatches,
    softMatches,
    penalty,
    perfectCoreMatch,
  };
}

export function scoreBreedsForFamily(
  breeds: readonly BackendBreed[],
  aggregateProfile: Record<string, unknown>
): FamilyQuizBreedMatch[] {
  const scored = breeds
    .map((breed) => scoreSingleBreedForFamily(breed, aggregateProfile))
    .filter((result): result is BackendScoredBreed => result !== null);

  scored.sort((a, b) =>
    b.matchPercentage - a.matchPercentage ||
    Number(b.perfectCoreMatch) - Number(a.perfectCoreMatch) ||
    b.exactMatches - a.exactMatches ||
    b.softMatches - a.softMatches ||
    a.penalty - b.penalty ||
    a.breed.id.localeCompare(b.breed.id)
  );

  const strongMatches = scored.filter(
    (item) => item.matchPercentage >= MATCHING_SOFT_MATCH_THRESHOLD
  ).slice(0, MATCHING_MAX_RESULTS);
  const source = strongMatches.length > 0 ?
    strongMatches : scored.slice(0, MATCHING_MAX_RESULTS);

  return source.map((item) => ({
    breedId: item.breed.id,
    breedName: item.breed.name,
    score: item.matchPercentage,
    reasons: item.matchReasons,
    warnings: item.warnings,
  }));
}
