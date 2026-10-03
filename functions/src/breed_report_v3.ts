import {Schema, SchemaType} from "@google/generative-ai";
import {
  BreedReportV2Sections,
  CatalogFacts,
  GeneratedBreedReportV2,
  breedReportV2Prompt,
  parseBreedReportV2,
  breedReportV2Blocks,
} from "./breed_report_v2";
import {SupportedContentLocale} from "./localized_content";

export const BREED_REPORT_CONTENT_VERSION = 3;
export const BREED_REPORT_MAX_OUTPUT_TOKENS = 4800;
export const BREED_REPORT_TRANSLATION_MAX_OUTPUT_TOKENS = 5200;

const actionList = (length: number): Schema => ({
  type: SchemaType.ARRAY,
  minItems: length,
  maxItems: length,
  items: {type: SchemaType.STRING},
});

export const BREED_REPORT_RESPONSE_SCHEMA: Schema = {
  type: SchemaType.OBJECT,
  properties: {
    adoptionQuestions: actionList(3),
    first30Days: {
      type: SchemaType.OBJECT,
      properties: {firstWeek: actionList(3), restOfMonth: actionList(3)},
      required: ["firstWeek", "restOfMonth"],
    },
    trainingPriorities: actionList(2),
    dailyRoutine: actionList(3),
    decisionChecks: actionList(3),
    firstYearChecklist: actionList(4),
  },
  required: ["adoptionQuestions", "first30Days", "trainingPriorities",
    "dailyRoutine", "decisionChecks", "firstYearChecklist"],
};

export type GeneratedBreedReportV3 = GeneratedBreedReportV2 & {
  dailyRoutine: string[];
  decisionChecks: string[];
  firstYearChecklist: string[];
};

export type BreedReportV3Sections = BreedReportV2Sections & GeneratedBreedReportV3;

const headings: Record<SupportedContentLocale, {
  dailyRoutine: string;
  decisionChecks: string;
  firstYearChecklist: string;
}> = {
  en: {
    dailyRoutine: "A realistic daily routine",
    decisionChecks: "Before you commit: practical decision checks",
    firstYearChecklist: "Your first-year checklist",
  },
  es: {
    dailyRoutine: "Una rutina diaria realista",
    decisionChecks: "Antes de decidir: comprobaciones prácticas",
    firstYearChecklist: "Tu lista para el primer año",
  },
  fr: {
    dailyRoutine: "Une routine quotidienne réaliste",
    decisionChecks: "Avant de vous engager : vérifications pratiques",
    firstYearChecklist: "Votre liste pour la première année",
  },
  de: {
    dailyRoutine: "Ein realistischer Tagesablauf",
    decisionChecks: "Vor der Entscheidung: praktische Prüfungen",
    firstYearChecklist: "Deine Checkliste für das erste Jahr",
  },
  pl: {
    dailyRoutine: "Realistyczna codzienna rutyna",
    decisionChecks: "Zanim zdecydujesz: praktyczne warunki decyzji",
    firstYearChecklist: "Twoja checklista pierwszego roku",
  },
};

export function breedReportV3Prompt(args: {
  facts: CatalogFacts;
  profileSummary?: string;
  language: string;
}): string {
  // Reuse the factual safety constraints, not the shorter v2 schema.
  const safety = breedReportV2Prompt(args).split("\n")
    .filter((line) => !line.startsWith("JSON schema:")).join("\n");
  return [
    safety,
    "Write a substantive ownership workbook, approximately eight hundred to one thousand words in total, not terse slogans. Avoid padding and repeated advice.",
    "Each item must have two or three useful sentences: the concrete action or question, why it matters in this household, and an observable check or next step. Aim for thirty to fifty words per item, between one hundred twenty and five hundred characters.",
    "When a quiz profile is available, explicitly connect actions to its relevant living space, time alone, owner experience, activity, children and care preferences. Do not invent profile answers. With no profile, phrase household checks as questions instead of pretending to know the reader.",
    "Each training priority must name a specific exercise, explain its starting setup, a cue or action followed by a reward, an observable sign of progress, and when to simplify or seek qualified help. Avoid generic advice such as build trust or practise commands without explaining how. Never recommend punishment or forced exposure.",
    "Do not claim biological or medical effects of routines, or that training guarantees prevention of anxiety. Use appropriately cautious language. Do not assume the dog is a puppy: milestones are relative to adoption, not age. Any unsupervised toys or equipment must first be assessed for this individual's safety; do not recommend forced isolation or unsafe off-leash practice.",
    "Daily routine covers a morning setup, daytime care and an evening review without prescribing unsupported exercise durations. Decision checks cover the largest catalogue/profile gap, dependable care coverage, and a realistic workload; use conditional checks, not absolute breed suitability claims.",
    "First-year checklist covers settling and records, gradually practising everyday skills, reviewing care and actual local costs, and reassessing routines as the individual dog develops. It is not a medical schedule; defer individual healthcare decisions to a veterinarian.",
    "No extra keys. JSON schema: {\"adoptionQuestions\":[3 detailed questions],\"first30Days\":{\"firstWeek\":[3 detailed actions],\"restOfMonth\":[3 detailed actions]},\"trainingPriorities\":[2 detailed how-to priorities],\"dailyRoutine\":[3 detailed actions],\"decisionChecks\":[3 detailed conditional checks],\"firstYearChecklist\":[4 detailed milestones]}.",
  ].join("\n");
}

export function parseBreedReportV3(value: string): GeneratedBreedReportV3 {
  const base = parseBreedReportV2(value);
  const parsed = JSON.parse(value) as Record<string, unknown>;
  const list = (key: string, length: number): string[] => {
    const items = parsed[key];
    if (!Array.isArray(items) || items.length !== length) {
      throw new Error(`Invalid report list: ${key}`);
    }
    return items as string[];
  };
  const generated = {
    ...base,
    dailyRoutine: list("dailyRoutine", 3),
    decisionChecks: list("decisionChecks", 3),
    firstYearChecklist: list("firstYearChecklist", 4),
  };
  const items = [
    ...generated.adoptionQuestions,
    ...generated.first30Days.firstWeek,
    ...generated.first30Days.restOfMonth,
    ...generated.trainingPriorities,
    ...generated.dailyRoutine,
    ...generated.decisionChecks,
    ...generated.firstYearChecklist,
  ];
  for (const item of items) {
    if (typeof item !== "string" || item.trim().length < 120 ||
        item.length > 500 || /[0-9€$£]/.test(item)) {
      throw new Error("Incomplete or unsupported detailed report action");
    }
  }
  if (new Set(items.map((item) => item.trim().toLowerCase())).size !== items.length ||
      items.join(" ").length < 4000) {
    throw new Error("Detailed report is too short or repeats actions");
  }
  return generated;
}

export function renderBreedReportV3({sections, locale}: {
  sections: BreedReportV3Sections;
  locale: SupportedContentLocale;
}): string {
  const t = headings[locale];
  const blocks = breedReportV2Blocks({sections, locale});
  const bullets = (items: string[], checklist = false): string =>
    items.map((item) => `- ${checklist ? "[ ] " : ""}${item.trim()}`).join("\n");
  // Keep the verified fit/trade-off first and existing cost/health disclaimers.
  return [
    ...blocks.slice(0, 2),
    `## ${t.decisionChecks}\n${bullets(sections.decisionChecks)}`,
    blocks[2],
    `## ${t.dailyRoutine}\n${bullets(sections.dailyRoutine)}`,
    ...blocks.slice(3, 5),
    `## ${t.firstYearChecklist}\n${bullets(sections.firstYearChecklist, true)}`,
    ...blocks.slice(5),
  ].join("\n\n");
}
