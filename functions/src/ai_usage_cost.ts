// Gemini 3.1 Flash-Lite standard text rates, checked 2026-09-29.
// https://ai.google.dev/gemini-api/docs/pricing
const INPUT_USD_PER_MILLION = 0.25;
const OUTPUT_USD_PER_MILLION = 1.5;

type UsageMetadata = {
  promptTokenCount?: unknown;
  candidatesTokenCount?: unknown;
  thoughtsTokenCount?: unknown;
  totalTokenCount?: unknown;
};

function tokens(value: unknown): number {
  return typeof value === "number" && Number.isInteger(value) && value >= 0 ?
    value : 0;
}

export function geminiTextUsageCost(raw: unknown): {
  usageMetadataAvailable: boolean;
  inputTokens: number;
  outputTokens: number;
  thinkingTokens: number;
  billedOutputTokens: number;
  totalTokens: number;
  estimatedCostUsd: number;
} {
  const usage = raw && typeof raw === "object" ? raw as UsageMetadata : undefined;
  const inputTokens = tokens(usage?.promptTokenCount);
  const outputTokens = tokens(usage?.candidatesTokenCount);
  const thinkingTokens = tokens(usage?.thoughtsTokenCount);
  const billedOutputTokens = outputTokens + thinkingTokens;
  const totalTokens = tokens(usage?.totalTokenCount) ||
    inputTokens + billedOutputTokens;
  const estimatedCostUsd = Number((
    inputTokens / 1000000 * INPUT_USD_PER_MILLION +
    billedOutputTokens / 1000000 * OUTPUT_USD_PER_MILLION
  ).toFixed(6));
  return {
    usageMetadataAvailable: usage !== undefined,
    inputTokens,
    outputTokens,
    thinkingTokens,
    billedOutputTokens,
    totalTokens,
    estimatedCostUsd,
  };
}
