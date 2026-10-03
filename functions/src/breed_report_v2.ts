import {SupportedContentLocale} from "./localized_content";

export const BREED_REPORT_CONTENT_VERSION = 2;

export type GeneratedBreedReportV2 = {
  adoptionQuestions: string[];
  first30Days: {
    firstWeek: string[];
    restOfMonth: string[];
  };
  trainingPriorities: string[];
};

export type BreedReportV2Sections = GeneratedBreedReportV2 & {
  whyFits: string[];
  topTradeoff: string;
};

export type CatalogFacts = {
  id: string;
  name: string;
  scores: {
    energy: number;
    size: number;
    trainability: number;
    barking: number;
    grooming: number;
    children: number;
    independence: number;
  };
};

export function verifiedBreedReportFacts(raw: {
  id: string;
  name: string;
  specs?: Record<string, unknown>;
}): CatalogFacts {
  const requiredScore = (key: string): number => {
    const value = raw.specs?.[key];
    if (typeof value !== "number" || !Number.isInteger(value) ||
      value < 1 || value > 5) {
      throw new Error(`Missing verified breed rating: ${raw.id}.${key}`);
    }
    return value;
  };
  return {
    id: raw.id,
    name: raw.name,
    scores: {
      energy: requiredScore("energy_level"),
      size: requiredScore("size"),
      trainability: requiredScore("trainability"),
      barking: requiredScore("barking_level"),
      grooming: requiredScore("grooming_needs"),
      children: requiredScore("kids_friendly"),
      independence: requiredScore("independence_level"),
    },
  };
}

const labels: Record<SupportedContentLocale, {
  why: string;
  tradeoff: string;
  questions: string;
  first30: string;
  firstWeek: string;
  restOfMonth: string;
  training: string;
  costs: string;
  health: string;
  costNote: string;
  healthNote: string;
  sourceNote: string;
}> = {
  en: {
    why: "Why this may fit you", tradeoff: "The main trade-off",
    questions: "Questions before adoption", first30: "Your first 30 days",
    firstWeek: "First week", restOfMonth: "Weeks 2–4",
    training: "Training priorities", costs: "Plan your costs", health: "Health planning",
    costNote: "Budget for food, preventive veterinary care, supplies, training, grooming and unexpected care. Prices vary by location and individual dog; request local quotes before deciding. We do not have a verified price estimate for this breed.",
    healthNote: "Ask a veterinarian about screening and care relevant to this individual dog. Request health records and breed-relevant test results from the breeder or rescue. This report does not diagnose conditions or estimate their likelihood.",
    sourceNote: "Breed-fit statements use Dogality catalogue ratings (1 = low, 5 = high) and your quiz answers as a decision aid, not a guarantee about an individual dog.",
  },
  es: {
    why: "Por qué podría encajarte", tradeoff: "El principal compromiso",
    questions: "Preguntas antes de adoptar", first30: "Tus primeros 30 días",
    firstWeek: "Primera semana", restOfMonth: "Semanas 2–4",
    training: "Prioridades de educación", costs: "Planifica los gastos", health: "Planificación de salud",
    costNote: "Prevé comida, atención veterinaria preventiva, accesorios, educación, peluquería e imprevistos. Los precios dependen del lugar y del perro; pide presupuestos locales. No tenemos una estimación verificada para esta raza.",
    healthNote: "Pregunta a un veterinario por las pruebas y cuidados pertinentes para este perro. Solicita historial médico y pruebas relevantes al criador o protectora. Este informe no diagnostica enfermedades ni estima su probabilidad.",
    sourceNote: "La compatibilidad se basa en las valoraciones del catálogo Dogality (1 = bajo, 5 = alto) y tus respuestas, no es una garantía sobre un perro concreto.",
  },
  fr: {
    why: "Pourquoi cette race pourrait vous convenir", tradeoff: "Le principal compromis",
    questions: "Questions avant l'adoption", first30: "Vos 30 premiers jours",
    firstWeek: "Première semaine", restOfMonth: "Semaines 2 à 4",
    training: "Priorités d'éducation", costs: "Prévoir les dépenses", health: "Préparer le suivi de santé",
    costNote: "Prévoyez nourriture, soins vétérinaires préventifs, équipement, éducation, toilettage et imprévus. Les prix varient selon le lieu et le chien ; demandez des devis locaux. Nous ne disposons pas de prix vérifiés pour cette race.",
    healthNote: "Demandez à un vétérinaire quels examens et soins conviennent à ce chien. Réclamez le dossier médical et les tests pertinents à l'éleveur ou au refuge. Ce rapport ne diagnostique aucune maladie et n'en estime pas la fréquence.",
    sourceNote: "La compatibilité s'appuie sur les notes du catalogue Dogality (1 = faible, 5 = élevé) et vos réponses ; elle ne garantit rien pour un chien donné.",
  },
  de: {
    why: "Warum diese Rasse passen könnte", tradeoff: "Der wichtigste Kompromiss",
    questions: "Fragen vor der Adoption", first30: "Die ersten 30 Tage",
    firstWeek: "Erste Woche", restOfMonth: "Wochen 2–4",
    training: "Trainingsschwerpunkte", costs: "Kosten planen", health: "Gesundheit planen",
    costNote: "Plane Futter, vorbeugende tierärztliche Versorgung, Ausstattung, Training, Pflege und unerwartete Behandlungen ein. Preise hängen von Ort und Hund ab; hole Angebote vor Ort ein. Für diese Rasse liegt keine verifizierte Kostenschätzung vor.",
    healthNote: "Frage eine Tierarztpraxis nach Untersuchungen und Pflege für diesen einzelnen Hund. Bitte Züchter oder Tierschutz um Gesundheitsunterlagen und relevante Tests. Dieser Bericht stellt keine Diagnose und schätzt keine Krankheitswahrscheinlichkeit.",
    sourceNote: "Die Einschätzung beruht auf Bewertungen im Dogality-Katalog (1 = niedrig, 5 = hoch) und deinen Quizantworten; sie ist keine Garantie für einen einzelnen Hund.",
  },
  pl: {
    why: "Dlaczego ta rasa może pasować", tradeoff: "Najważniejszy kompromis",
    questions: "Pytania przed adopcją", first30: "Pierwsze 30 dni",
    firstWeek: "Pierwszy tydzień", restOfMonth: "Tygodnie 2–4",
    training: "Priorytety treningowe", costs: "Zaplanuj koszty", health: "Zaplanuj opiekę zdrowotną",
    costNote: "Uwzględnij karmę, profilaktykę weterynaryjną, akcesoria, trening, pielęgnację i nieprzewidziane leczenie. Ceny zależą od miejsca i konkretnego psa; poproś o lokalne wyceny. Nie mamy zweryfikowanej kwoty dla tej rasy.",
    healthNote: "Zapytaj lekarza weterynarii o badania i opiekę właściwe dla konkretnego psa. Poproś hodowcę lub organizację adopcyjną o dokumentację zdrowia i odpowiednie wyniki badań. Raport nie diagnozuje chorób ani nie szacuje ich częstości.",
    sourceNote: "Ocena dopasowania opiera się na katalogu Dogality (1 = niski poziom, 5 = wysoki) i odpowiedziach z quizu; nie gwarantuje cech konkretnego psa.",
  },
};

export function breedReportV2Prompt({
  facts,
  profileSummary,
  language,
}: {
  facts: CatalogFacts;
  profileSummary?: string;
  language: string;
}): string {
  return [
    `Create a practical dog ownership decision plan in ${language}. Return ONLY a JSON object.`,
    "Use only the following verified Dogality catalogue scores (editorial 1–5 ratings) for breed-specific claims:",
    JSON.stringify(facts),
    profileSummary ? `Self-reported quiz context, not independently verified:\n${profileSummary}` :
      "No quiz profile is available; do not claim a personal match.",
    "Do not invent prices, life expectancy, exercise durations, medical conditions, disease risks, prevalence, screening recommendations, or other missing breed facts.",
    "Do not name a medical condition. Health and cost guidance is inserted separately by the server.",
    "Do not use digits or currency symbols in any JSON string value.",
    "Address uncertainty and individual variation; never promise that a dog is safe with children or allergy-free.",
    "Write only actionable questions and steps. The server separately writes breed-fit facts and the main trade-off from catalogue scores; do not assert breed-specific traits in your text.",
    "No markdown, no extra keys.",
    "JSON schema: {\"adoptionQuestions\":[3 specific questions to ask a breeder, rescue or yourself],\"first30Days\":{\"firstWeek\":[3 concrete actions],\"restOfMonth\":[3 concrete actions]},\"trainingPriorities\":[2 practical priorities]}.",
  ].join("\n");
}

function requiredText(value: unknown, field: string): string {
  if (typeof value !== "string" || !value.trim() || value.length > 500) {
    throw new Error(`Invalid report field: ${field}`);
  }
  // The generated action text has no authoritative numeric source. All score
  // values and the 30-day structure are inserted by the server.
  if (/[0-9€$£]/.test(value)) {
    throw new Error(`Unsupported numeric claim in: ${field}`);
  }
  return value.trim();
}

function requiredList(value: unknown, field: string, length: number): string[] {
  if (!Array.isArray(value) || value.length !== length) {
    throw new Error(`Invalid report list: ${field}`);
  }
  return value.map((item, index) => requiredText(item, `${field}.${index}`));
}

export function parseBreedReportV2(value: string): GeneratedBreedReportV2 {
  const parsed = JSON.parse(value) as Record<string, unknown>;
  if (!parsed || typeof parsed !== "object" || Array.isArray(parsed)) {
    throw new Error("Invalid report response");
  }
  const first30 = parsed.first30Days as Record<string, unknown> | undefined;
  if (!first30 || typeof first30 !== "object" || Array.isArray(first30)) {
    throw new Error("Invalid first 30 days");
  }
  return {
    adoptionQuestions: requiredList(parsed.adoptionQuestions, "adoptionQuestions", 3),
    first30Days: {
      firstWeek: requiredList(first30.firstWeek, "firstWeek", 3),
      restOfMonth: requiredList(first30.restOfMonth, "restOfMonth", 3),
    },
    trainingPriorities: requiredList(parsed.trainingPriorities, "trainingPriorities", 2),
  };
}

type EvidenceKey = "energy" | "size" | "trainability" | "barking" | "grooming";

const evidenceLabels: Record<SupportedContentLocale, Record<EvidenceKey, string>> = {
  en: {
    energy: "energy", size: "size", trainability: "trainability",
    barking: "vocality", grooming: "grooming needs",
  },
  es: {
    energy: "energía", size: "tamaño", trainability: "facilidad de educación",
    barking: "tendencia a ladrar", grooming: "necesidad de cuidados del pelaje",
  },
  fr: {
    energy: "énergie", size: "taille", trainability: "facilité d'éducation",
    barking: "tendance à aboyer", grooming: "besoin de toilettage",
  },
  de: {
    energy: "Energie", size: "Größe", trainability: "Trainierbarkeit",
    barking: "Bellfreude", grooming: "Pflegebedarf",
  },
  pl: {
    energy: "poziom energii", size: "rozmiar", trainability: "łatwość szkolenia",
    barking: "skłonność do szczekania", grooming: "potrzeby pielęgnacyjne",
  },
};

const evidenceCopy: Record<SupportedContentLocale, {
  close: (label: string, preference: number, score: number) => string;
  catalog: (label: string, score: number) => string;
  gap: (label: string, preference: number, score: number) => string;
  check: (label: string, score: number) => string;
}> = {
  en: {
    close: (label, preference, score) =>
      `Your ${label} preference is ${preference}/5; the catalogue rates this breed ${score}/5. These are close on the quiz scale.`,
    catalog: (label, score) =>
      `Dogality rates this breed's ${label} ${score}/5. Check whether that suits your routine.`,
    gap: (label, preference, score) =>
      `The largest gap is ${label}: your preference is ${preference}/5, while the catalogue rating is ${score}/5. Check this with the individual dog before deciding.`,
    check: (label, score) =>
      `Even with close quiz ratings, check ${label} in real life (catalogue rating: ${score}/5) before deciding.`,
  },
  es: {
    close: (label, preference, score) =>
      `Tu preferencia de ${label} es ${preference}/5 y el catálogo valora esta raza con ${score}/5. Son valores próximos en el cuestionario.`,
    catalog: (label, score) =>
      `Dogality valora ${label} de esta raza con ${score}/5. Comprueba si encaja en tu rutina.`,
    gap: (label, preference, score) =>
      `La mayor diferencia es ${label}: prefieres ${preference}/5 y el catálogo indica ${score}/5. Compruébalo con el perro concreto antes de decidir.`,
    check: (label, score) =>
      `Aunque las valoraciones sean próximas, comprueba ${label} en la práctica (catálogo: ${score}/5) antes de decidir.`,
  },
  fr: {
    close: (label, preference, score) =>
      `Votre préférence pour ${label} est de ${preference}/5 ; le catalogue note cette race ${score}/5. Ces valeurs sont proches dans le quiz.`,
    catalog: (label, score) =>
      `Dogality note ${label} de cette race ${score}/5. Vérifiez si cela convient à votre quotidien.`,
    gap: (label, preference, score) =>
      `Le plus grand écart concerne ${label} : votre préférence est de ${preference}/5 et la note du catalogue de ${score}/5. Vérifiez avec le chien concerné.`,
    check: (label, score) =>
      `Même avec des notes proches, vérifiez ${label} en situation réelle (catalogue : ${score}/5) avant de décider.`,
  },
  de: {
    close: (label, preference, score) =>
      `Deine Vorliebe bei ${label}: ${preference}/5; der Katalog bewertet diese Rasse mit ${score}/5. Auf der Quizskala liegt das nah beieinander.`,
    catalog: (label, score) =>
      `Dogality bewertet ${label} dieser Rasse mit ${score}/5. Prüfe, ob das zu deinem Alltag passt.`,
    gap: (label, preference, score) =>
      `Der größte Unterschied betrifft ${label}: deine Vorliebe liegt bei ${preference}/5, die Katalogbewertung bei ${score}/5. Prüfe dies beim einzelnen Hund.`,
    check: (label, score) =>
      `Prüfe trotz ähnlicher Quizwerte ${label} im Alltag (Katalog: ${score}/5), bevor du entscheidest.`,
  },
  pl: {
    close: (label, preference, score) =>
      `Twoja preferencja dotycząca: ${label} to ${preference}/5; katalog ocenia tę rasę na ${score}/5. To bliskie wartości w skali quizu.`,
    catalog: (label, score) =>
      `Dogality ocenia ${label} tej rasy na ${score}/5. Sprawdź, czy pasuje to do twojej rutyny.`,
    gap: (label, preference, score) =>
      `Największa różnica dotyczy: ${label}. Twoja preferencja to ${preference}/5, a ocena w katalogu to ${score}/5. Zweryfikuj to u konkretnego psa.`,
    check: (label, score) =>
      `Mimo zbliżonych ocen quizu sprawdź w praktyce ${label} (katalog: ${score}/5), zanim podejmiesz decyzję.`,
  },
};

const factors: {key: EvidenceKey; answerKey: string}[] = [
  {key: "energy", answerKey: "activity_level"},
  {key: "size", answerKey: "dog_size"},
  {key: "trainability", answerKey: "trainability_preference"},
  {key: "barking", answerKey: "barking"},
  {key: "grooming", answerKey: "grooming"},
];

export function buildBreedReportV2Sections({
  generated,
  facts,
  profileAnswers,
  locale,
}: {
  generated: GeneratedBreedReportV2;
  facts: CatalogFacts;
  profileAnswers?: Record<string, boolean | number>;
  locale: SupportedContentLocale;
}): BreedReportV2Sections {
  const compared = factors.flatMap(({key, answerKey}) => {
    const answer = profileAnswers?.[answerKey];
    return typeof answer === "number" ?
      [{key, answer, score: facts.scores[key], gap: Math.abs(answer - facts.scores[key])}] :
      [];
  });
  const close = compared.filter((item) => item.gap <= 1)
    .sort((a, b) => a.gap - b.gap);
  const chosen = close.slice(0, 3);
  const whyFits = chosen.map(({key, answer, score}) =>
    evidenceCopy[locale].close(evidenceLabels[locale][key], answer, score));
  for (const {key} of factors) {
    if (whyFits.length === 3) break;
    if (chosen.some((item) => item.key === key)) continue;
    whyFits.push(evidenceCopy[locale].catalog(
      evidenceLabels[locale][key], facts.scores[key]));
  }

  const largestGap = [...compared].sort((a, b) => b.gap - a.gap)[0];
  const fallbackKey: EvidenceKey =
    facts.scores.grooming >= 4 ? "grooming" :
      facts.scores.energy >= 4 ? "energy" :
        facts.scores.barking >= 4 ? "barking" : "grooming";
  const topTradeoff = largestGap && largestGap.gap >= 2 ?
    evidenceCopy[locale].gap(
      evidenceLabels[locale][largestGap.key],
      largestGap.answer,
      largestGap.score
    ) :
    evidenceCopy[locale].check(
      evidenceLabels[locale][fallbackKey],
      facts.scores[fallbackKey]
    );

  return {...generated, whyFits, topTradeoff};
}

function bullets(items: string[]): string {
  return items.map((item) => `- ${item}`).join("\n");
}

function checklist(items: string[]): string {
  return items.map((item) => `- [ ] ${item}`).join("\n");
}

export function breedReportV2Blocks({
  sections,
  locale,
}: {
  sections: BreedReportV2Sections;
  locale: SupportedContentLocale;
}): string[] {
  const t = labels[locale];
  return [
    `## ${t.why}\n${bullets(sections.whyFits)}`,
    `## ${t.tradeoff}\n${sections.topTradeoff}`,
    `## ${t.questions}\n${bullets(sections.adoptionQuestions)}`,
    `## ${t.first30}\n### ${t.firstWeek}\n${checklist(sections.first30Days.firstWeek)}` +
      `\n### ${t.restOfMonth}\n${checklist(sections.first30Days.restOfMonth)}`,
    `## ${t.training}\n${bullets(sections.trainingPriorities)}`,
    `## ${t.costs}\n${t.costNote}`,
    `## ${t.health}\n${t.healthNote}`,
    `*${t.sourceNote}*`,
  ];
}

export function renderBreedReportV2(args: {
  sections: BreedReportV2Sections;
  locale: SupportedContentLocale;
}): string {
  return breedReportV2Blocks(args).join("\n\n");
}

export function reportContentVersion(data: Record<string, unknown> | undefined): number {
  return data?.contentVersion === 2 || data?.contentVersion === 3 ?
    data.contentVersion : 1;
}

export function versionedBreedReportCacheId(reportId: string, contentVersion: number): string {
  return contentVersion === 2 || contentVersion === 3 ?
    `${reportId}__v${contentVersion}` : reportId;
}
