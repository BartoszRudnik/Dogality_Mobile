const test = require("node:test");
const assert = require("node:assert/strict");
const {
  BREED_REPORT_CONTENT_VERSION, BREED_REPORT_MAX_OUTPUT_TOKENS,
  BREED_REPORT_RESPONSE_SCHEMA,
  breedReportV3Prompt, parseBreedReportV3, renderBreedReportV3,
} = require("../lib/breed_report_v3");
const {buildBreedReportV2Sections, reportContentVersion,
  versionedBreedReportCacheId} = require("../lib/breed_report_v2");

const facts = {id: "maltese", name: "Maltese", scores: {
  energy: 3, size: 1, trainability: 4, barking: 3,
  grooming: 5, children: 3, independence: 2,
}};
const action = (topic) => `${topic}: discuss a concrete arrangement with the household before adopting. Practise gently in a quiet setting and observe the individual dog's response rather than assuming catalogue scores guarantee behaviour. Review what worked together and simplify the setup if the dog appears uncomfortable.`;
const payload = () => ({
  adoptionQuestions: ["Records", "Visitors", "Support"].map(action),
  first30Days: {firstWeek: ["Rest area", "Introductions", "Care contact"].map(action),
    restOfMonth: ["Routine", "Rewards", "Review"].map(action)},
  trainingPriorities: ["Check-ins", "Short departures"].map(action),
  dailyRoutine: ["Morning", "Daytime", "Evening"].map(action),
  decisionChecks: ["Care coverage", "Workload", "Grooming preference gap"].map(action),
  firstYearChecklist: ["Settling", "Everyday skills", "Local costs", "Changing needs"].map(action),
});

test("v3 workbook has complete detailed actions, ten sections and first-year checklist", () => {
  const generated = parseBreedReportV3(JSON.stringify(payload()));
  const sections = {...generated, ...buildBreedReportV2Sections({generated, facts, locale: "en"})};
  const markdown = renderBreedReportV3({sections, locale: "en"});
  assert.equal((markdown.match(/^## /gm) || []).length, 10);
  assert.equal((markdown.match(/- \[ \]/g) || []).length, 10);
  assert.ok(markdown.length > 6000);
  assert.match(markdown, /individual dog/);
  assert.match(markdown, /does not diagnose/);
  assert.match(markdown, /request local quotes/);
  assert.ok(markdown.indexOf("practical decision checks") < markdown.indexOf("Questions before adoption"));
  assert.ok(markdown.indexOf("first-year checklist") < markdown.indexOf("Plan your costs"));
});

test("short, duplicate, missing and invented-numeric content fails before credit completion", () => {
  for (const alter of [
    (p) => p.adoptionQuestions.fill("Ask about this dog."),
    (p) => p.dailyRoutine.pop(),
    (p) => p.dailyRoutine[0] = p.dailyRoutine[1],
    (p) => p.decisionChecks[0] = action("Expect $500 costs"),
    (p) => p.firstYearChecklist[0] = 123,
  ]) {
    const p = payload(); alter(p);
    assert.throws(() => parseBreedReportV3(JSON.stringify(p)));
  }
});

test("v1/v2 ownership and translation cache IDs survive introduction of v3", () => {
  assert.equal(BREED_REPORT_CONTENT_VERSION, 3);
  for (const version of [1, 2, 3]) {
    assert.equal(reportContentVersion({contentVersion: version}), version);
    assert.equal(versionedBreedReportCacheId("maltese", version),
      version === 1 ? "maltese" : `maltese__v${version}`);
  }
  assert.equal(reportContentVersion({contentVersion: 999}), 1);
  assert.equal(versionedBreedReportCacheId("maltese", 999), "maltese");
});

test("API schema constrains arrays to strings and preserves required item counts", () => {
  const schema = BREED_REPORT_RESPONSE_SCHEMA;
  assert.equal(schema.type, "object");
  for (const [key, count] of Object.entries({adoptionQuestions: 3, trainingPriorities: 2,
    dailyRoutine: 3, decisionChecks: 3, firstYearChecklist: 4})) {
    assert.equal(schema.properties[key].items.type, "string");
    assert.equal(schema.properties[key].minItems, count);
    assert.equal(schema.properties[key].maxItems, count);
    assert.ok(schema.required.includes(key));
  }
});

test("paragraph breaks in action text cannot disrupt section ordering", () => {
  const p = payload();
  p.adoptionQuestions[0] = p.adoptionQuestions[0].replace(" Practise", "\n\nPractise");
  const generated = parseBreedReportV3(JSON.stringify(p));
  const sections = {...generated, ...buildBreedReportV2Sections({generated, facts, locale: "en"})};
  const markdown = renderBreedReportV3({sections, locale: "en"});
  const headings = ["Questions before adoption", "A realistic daily routine", "Your first 30 days",
    "Training priorities", "Your first-year checklist", "Plan your costs", "Health planning"];
  for (let i = 1; i < headings.length; i++) {
    assert.ok(markdown.indexOf(headings[i]) > markdown.indexOf(headings[i - 1]));
  }
});

test("all locale headings render and generation stays bounded with existing factual safeguards", () => {
  const generated = parseBreedReportV3(JSON.stringify(payload()));
  for (const locale of ["en", "es", "fr", "de", "pl"]) {
    const sections = {...generated, ...buildBreedReportV2Sections({generated, facts, locale})};
    assert.equal((renderBreedReportV3({sections, locale}).match(/^## /gm) || []).length, 10);
    const prompt = breedReportV3Prompt({facts, profileSummary: "living_space: apartment", language: locale});
    assert.match(prompt, /living_space: apartment/);
    assert.match(prompt, /Do not name a medical condition/);
    assert.match(prompt, /Do not use digits or currency/);
    assert.match(prompt, /do not assert breed-specific traits/);
    assert.match(prompt, /firstYearChecklist/);
  }
  assert.equal(BREED_REPORT_MAX_OUTPUT_TOKENS, 4800);
});
