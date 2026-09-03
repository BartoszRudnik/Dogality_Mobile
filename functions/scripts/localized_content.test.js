const test = require("node:test");
const assert = require("node:assert/strict");

const {
  defaultContentLocale,
  firstAvailableMarkdown,
  localizedCacheId,
  localizedMarkdownFields,
  markdownForLocale,
  parseContentLocale,
} = require("../lib/localized_content");

test("uses English as the safe default for absent or unsupported locales", () => {
  assert.equal(parseContentLocale(undefined), defaultContentLocale);
  assert.equal(parseContentLocale("pt-BR"), "en");
  assert.equal(parseContentLocale("PL_pl"), "pl");
});

test("preserves legacy English cache identifiers", () => {
  assert.equal(localizedCacheId("maltese", "en"), "maltese");
  assert.equal(localizedCacheId("maltese", "fr"), "maltese__fr");
});

test("never treats legacy English markdown as a foreign-language report", () => {
  const legacy = {markdown: "# English report"};
  assert.equal(markdownForLocale({data: legacy, locale: "en"}), "# English report");
  assert.equal(markdownForLocale({data: legacy, locale: "de"}), undefined);
});

test("writes localized markdown without losing already cached locales", () => {
  const fields = localizedMarkdownFields({
    existing: {
      markdown: "# English",
      markdownByLocale: {en: "# English", fr: "# Français"},
      availableLocales: ["en", "fr"],
    },
    locale: "pl",
    markdown: "# Polski",
  });

  assert.deepEqual(fields.markdownByLocale, {
    en: "# English",
    fr: "# Français",
    pl: "# Polski",
  });
  assert.deepEqual(fields.availableLocales, ["en", "fr", "pl"]);
  assert.equal(Object.hasOwn(fields, "markdown"), false);
});

test("finds a reusable source markdown in a known locale", () => {
  assert.deepEqual(
    firstAvailableMarkdown({markdownByLocale: {de: "# Deutsch"}}),
    {locale: "de", markdown: "# Deutsch"},
  );
});
