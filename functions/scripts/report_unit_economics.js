const fs = require("node:fs");

const reportTypes = ["breed", "comparison", "family_addendum", "premium"];
const reportProducts = new Map([
  ["com.rudnik.dogality.starter", 1],
  ["com.rudnik.dogality.decision", 5],
]);

function eventParameters(event) {
  if (event.parameters) return event.parameters;
  if (event.params) return event.params;
  return Object.fromEntries((event.event_params || []).map((parameter) => {
    const value = parameter.value || {};
    return [
      parameter.key,
      value.string_value ?? value.int_value ?? value.double_value ?? null,
    ];
  }));
}

function emptyRow() {
  return {
    generated: 0,
    opened: 0,
    creditsConsumed: 0,
    aiCostUsd: 0,
    paywallViews: 0,
    storePurchases: 0,
    creditGrantsObserved: 0,
    netProceedsUsd: null,
    aiCostPerGeneratedUsd: null,
    aiCostPerOpenedUsd: null,
    estimatedAiContributionUsd: null,
  };
}

function safeDivide(numerator, denominator) {
  return denominator > 0 ? Number((numerator / denominator).toFixed(6)) : null;
}

function summarizeUnitEconomics({logs, events, proceeds}) {
  const rows = Object.fromEntries(reportTypes.map((type) => [type, emptyRow()]));
  const seenPurchaseEvents = new Set();
  const seenProceeds = new Set();
  let purchasedCredits = 0;
  let creditProceedsUsd = 0;
  let premiumProceedsUsd = 0;

  for (const entry of logs) {
    const payload = entry.jsonPayload || entry;
    const row = rows[payload.reportType];
    if (!row) continue;
    if (payload.metricEvent === "ai_usage") {
      const cost = Number(payload.estimatedCostUsd);
      if (Number.isFinite(cost) && cost >= 0) row.aiCostUsd += cost;
      if (payload.operation === "breed_report" ||
          payload.operation === "comparison" ||
          payload.operation === "family_addendum") {
        row.generated += 1;
      }
    }
    if (payload.metricEvent === "report_unlock" && payload.charged === true) {
      row.creditsConsumed += 1;
    }
  }

  for (const event of events) {
    const name = event.event_name || event.name;
    const parameters = eventParameters(event);
    const type = parameters.report_type ||
      (name === "comparison_report_viewed" ? "comparison" :
        name === "family_plan_unlocked" ? "family_addendum" :
        name === "report_viewed" ? "breed" : null);
    const row = rows[type];
    if (!row) continue;
    if (name === "report_viewed" || name === "comparison_report_viewed" ||
        name === "family_plan_unlocked") {
      row.opened += 1;
    } else if (name === "paywall_viewed" ||
               name === "premium_paywall_viewed") {
      row.paywallViews += 1;
    } else if (name === "credit_granted") {
      row.creditGrantsObserved += 1;
    } else if (name === "purchase_completed" ||
               name === "premium_purchase_completed") {
      const transactionId = parameters.transaction_id;
      const key = transactionId ? `${name}:${transactionId}` : null;
      if (key && seenPurchaseEvents.has(key)) continue;
      if (key) seenPurchaseEvents.add(key);
      row.storePurchases += 1;
    }
  }

  for (const item of proceeds || []) {
    const productId = item.product_id;
    const rowId = item.transaction_id || item.row_id;
    const amount = Number(item.net_proceeds_usd);
    const units = Number(item.units ?? 1);
    if (!productId || !Number.isFinite(amount) ||
        !Number.isInteger(units) || units < 1) continue;
    if (rowId && seenProceeds.has(rowId)) continue;
    if (rowId) seenProceeds.add(rowId);
    const credits = reportProducts.get(productId);
    if (credits != null) {
      purchasedCredits += credits * units;
      creditProceedsUsd += amount;
    } else if (productId.includes(".subscription.premium.")) {
      premiumProceedsUsd += amount;
    }
  }

  for (const type of reportTypes) {
    const row = rows[type];
    row.aiCostUsd = Number(row.aiCostUsd.toFixed(6));
    row.aiCostPerGeneratedUsd = safeDivide(row.aiCostUsd, row.generated);
    row.aiCostPerOpenedUsd = safeDivide(row.aiCostUsd, row.opened);
    if (proceeds) {
      const revenue = type === "premium" ? premiumProceedsUsd :
        purchasedCredits > 0 ?
          (creditProceedsUsd / purchasedCredits) * row.creditsConsumed : 0;
      row.netProceedsUsd = Number(revenue.toFixed(6));
      row.estimatedAiContributionUsd = Number(
        (revenue - row.aiCostUsd).toFixed(6)
      );
    }
  }

  return {purchasedCredits, rows};
}

function readLines(filePath) {
  const raw = fs.readFileSync(filePath, "utf8").trim();
  if (raw.startsWith("[")) return JSON.parse(raw);
  return raw.split(/\r?\n/)
    .filter((line) => line.trim()).map((line) => JSON.parse(line));
}

if (require.main === module) {
  const args = process.argv.slice(2);
  const valueFor = (flag) => args[args.indexOf(flag) + 1];
  if (!args.includes("--logs") || !args.includes("--events")) {
    process.stderr.write(
      "Usage: node scripts/report_unit_economics.js " +
      "--logs ai.ndjson --events analytics.ndjson " +
      "[--proceeds apple-proceeds.ndjson]\n"
    );
    process.exitCode = 2;
  } else {
    const report = summarizeUnitEconomics({
      logs: readLines(valueFor("--logs")),
      events: readLines(valueFor("--events")),
      proceeds: args.includes("--proceeds") ?
        readLines(valueFor("--proceeds")) : null,
    });
    process.stdout.write(`${JSON.stringify(report, null, 2)}\n`);
  }
}

module.exports = {summarizeUnitEconomics};
