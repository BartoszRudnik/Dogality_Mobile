export const supportedContentLocales = ["en", "es", "fr", "de", "pl"] as const;

export type SupportedContentLocale = (typeof supportedContentLocales)[number];

export const defaultContentLocale: SupportedContentLocale = "en";

export function parseContentLocale(
  value: unknown
): SupportedContentLocale | undefined {
  if (value == null) return defaultContentLocale;
  if (typeof value !== "string") return undefined;
  const candidate = value.trim().toLowerCase().split(/[-_]/)[0];
  if (supportedContentLocales.includes(candidate as SupportedContentLocale)) {
    return candidate as SupportedContentLocale;
  }
  return undefined;
}

export function localizedCacheId(
  baseId: string,
  locale: SupportedContentLocale
): string {
  // English keeps its existing document ID. This lets legacy cache entries be
  // reused without a mass migration.
  return locale === defaultContentLocale ? baseId : `${baseId}__${locale}`;
}

export function markdownForLocale({
  data,
  locale,
}: {
  data: Record<string, unknown> | undefined;
  locale: SupportedContentLocale;
}): string | undefined {
  if (!data) return undefined;
  const byLocale = data.markdownByLocale;
  if (typeof byLocale === "object" && byLocale !== null) {
    const value = (byLocale as Record<string, unknown>)[locale];
    if (typeof value === "string" && value.trim()) return value;
  }

  // `markdown` is the legacy English value. It must never be used as a
  // translation for another language.
  if (locale === defaultContentLocale &&
      typeof data.markdown === "string" && data.markdown.trim()) {
    return data.markdown;
  }

  return undefined;
}

export function firstAvailableMarkdown(
  data: Record<string, unknown> | undefined
): {locale: SupportedContentLocale; markdown: string} | undefined {
  if (!data) return undefined;

  for (const locale of supportedContentLocales) {
    const markdown = markdownForLocale({data, locale});
    if (markdown) return {locale, markdown};
  }

  return undefined;
}

export function localizedMarkdownFields({
  existing,
  locale,
  markdown,
}: {
  existing: Record<string, unknown> | undefined;
  locale: SupportedContentLocale;
  markdown: string;
}): Record<string, unknown> {
  const currentByLocale =
    typeof existing?.markdownByLocale === "object" &&
    existing.markdownByLocale !== null ?
      existing.markdownByLocale as Record<string, unknown> :
      {};
  const currentLocales = Array.isArray(existing?.availableLocales) ?
    existing?.availableLocales.filter((value): value is string =>
      typeof value === "string"
    ) :
    [];
  const availableLocales = [...new Set([...currentLocales, locale])];

  return {
    markdownByLocale: {...currentByLocale, [locale]: markdown},
    availableLocales,
    // Preserve the legacy reader contract for English clients. For new
    // localized documents it is intentionally absent outside English.
    ...(locale === defaultContentLocale ? {markdown} : {}),
  };
}
