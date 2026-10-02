const test = require("node:test");
const assert = require("node:assert/strict");
const {
  BREED_REPORT_CONTENT_VERSION,
  buildBreedReportV2Sections,
  breedReportV2Prompt,
  parseBreedReportV2,
  renderBreedReportV2,
  reportContentVersion,
  verifiedBreedReportFacts,
} = require("../lib/breed_report_v2");
const catalog = require("../src/data/breeds_data.json");

const payload = JSON.stringify({
  adoptionQuestions: ["What care records are available?", "How does this dog respond to visitors?", "What support is available after adoption?"],
  first30Days: {
    firstWeek: ["Arrange a vet visit.", "Set up a rest area.", "Keep introductions calm."],
    restOfMonth: ["Build a walking routine.", "Start reward-based training.", "Review progress."],
  },
  trainingPriorities: ["Reward calm check-ins.", "Practise short departures."],
});

const facts = {id: "maltese", name: "Maltese", scores: {
  energy: 3, size: 1, trainability: 4, barking: 3,
  grooming: 5, children: 3, independence: 2,
}};

test("all shipped report ratings are present; missing scores never default to a number", () => {
  for (const raw of catalog) {
    const verified = verifiedBreedReportFacts(raw);
    assert.equal(verified.id, raw.id);
    for (const score of Object.values(verified.scores)) {
      assert.ok(Number.isInteger(score) && score >= 1 && score <= 5);
    }
  }
  assert.throws(() => verifiedBreedReportFacts({
    id: "incomplete", name: "Incomplete", specs: {energy_level: 3},
  }), /Missing verified breed rating/);
});

test("old reports default to v1 while new reports retain v2", () => {
  assert.equal(reportContentVersion({markdown: "# Legacy"}), 1);
  assert.equal(reportContentVersion({contentVersion: 1, markdown: "# Legacy"}), 1);
  assert.equal(reportContentVersion({contentVersion: 2, sections: {}}), BREED_REPORT_CONTENT_VERSION);
});

test("v2 report has decision-first sections and no fabricated price", () => {
  const sections = buildBreedReportV2Sections({
    generated: parseBreedReportV2(payload),
    facts,
    profileAnswers: {activity_level: 3, dog_size: 1, grooming: 1},
    locale: "en",
  });
  const markdown = renderBreedReportV2({sections, locale: "en"});
  const headings = [
    "Why this may fit you", "The main trade-off", "Questions before adoption",
    "Your first 30 days", "Training priorities", "Plan your costs", "Health planning",
  ];
  let previous = -1;
  for (const heading of headings) {
    const at = markdown.indexOf(heading);
    assert.ok(at > previous, `${heading} must appear in order`);
    previous = at;
  }
  assert.match(markdown, /request local quotes/);
  assert.match(markdown, /does not diagnose/);
  assert.match(markdown, /grooming.*1\/5.*5\/5/);
  assert.equal((markdown.match(/- \[ \]/g) || []).length, 6);
  assert.doesNotMatch(markdown, /\$\d/);
});

test("v2 rejects invented numeric claims and incomplete AI responses", () => {
  assert.throws(() => parseBreedReportV2(payload.replace("Arrange a vet visit.", "Grooming costs $75 monthly.")));
  assert.throws(() => parseBreedReportV2(JSON.stringify({whyFits: []})));
  assert.throws(() => parseBreedReportV2("not json"));
});

test("breed-fit facts come from catalog scores, not AI text", () => {
  const hostile = JSON.stringify({
    ...JSON.parse(payload),
    whyFits: ["This breed never barks."],
    topTradeoff: "No health risks.",
  });
  const sections = buildBreedReportV2Sections({
    generated: parseBreedReportV2(hostile),
    facts,
    profileAnswers: {activity_level: 3, dog_size: 1},
    locale: "de",
  });
  assert.equal(sections.whyFits.length, 3);
  assert.match(sections.whyFits[0], /3\/5/);
  assert.match(sections.topTradeoff, /5\/5/);
  assert.doesNotMatch(renderBreedReportV2({sections, locale: "de"}), /never barks|No health risks/);
});

test("v2 renders practical sections in all supported languages", () => {
  const generated = parseBreedReportV2(payload);
  for (const locale of ["en", "es", "fr", "de", "pl"]) {
    const sections = buildBreedReportV2Sections({
      generated,
      facts,
      locale,
    });
    const markdown = renderBreedReportV2({sections, locale});
    assert.equal(sections.whyFits.length, 3);
    assert.equal((markdown.match(/- \[ \]/g) || []).length, 6);
    assert.match(markdown, /1.*5/);
    assert.doesNotMatch(markdown, /\$\d|€\d/);
  }
});

test("AI prompt uses catalogue facts and prohibits missing cost and medical claims", () => {
  const prompt = breedReportV2Prompt({
    facts,
    profileSummary: "Lifestyle: apartment; first-time owner.",
    language: "English",
  });
  assert.match(prompt, /"id":"maltese"/);
  assert.match(prompt, /apartment; first-time owner/);
  assert.match(prompt, /Do not invent prices/);
  assert.match(prompt, /server separately writes breed-fit facts/);
  assert.doesNotMatch(prompt, /\$\d/);
});
