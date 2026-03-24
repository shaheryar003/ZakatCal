#!/usr/bin/env node
/**
 * fetch_prices.js
 * ───────────────
 * Fetches the latest gold (XAU) and silver (XAG) spot prices from GoldAPI.io
 * and writes them to data/prices.json.
 *
 * Called by GitHub Actions cron job every day at 8:00 AM UTC.
 * Requires env var: GOLD_API_KEY (stored as a GitHub Secret)
 *
 * No npm dependencies — uses only Node.js built-in modules.
 */

const https = require('https');
const fs    = require('fs');
const path  = require('path');

const API_KEY       = process.env.GOLD_API_KEY;
const TROY_TO_GRAM  = 31.1035;   // grams per troy ounce
const OUTPUT_FILE   = path.join(__dirname, '..', 'data', 'prices.json');

// ── helpers ─────────────────────────────────────────────────────────────────

function httpsGet(url, headers) {
  return new Promise((resolve, reject) => {
    const req = https.get(url, { headers }, (res) => {
      let body = '';
      res.on('data', chunk => (body += chunk));
      res.on('end', () => {
        if (res.statusCode === 200) {
          try { resolve(JSON.parse(body)); }
          catch (e) { reject(new Error(`JSON parse error: ${e.message}`)); }
        } else {
          reject(new Error(`HTTP ${res.statusCode} from ${url}:\n${body}`));
        }
      });
    });
    req.on('error', reject);
    req.setTimeout(15000, () => {
      req.destroy(new Error(`Request to ${url} timed out after 15s`));
    });
  });
}

function formatDate(date) {
  return date.toLocaleDateString('en-US', {
    year:  'numeric',
    month: 'long',
    day:   'numeric',
    timeZone: 'UTC',
  });
}

function formatTime(date) {
  return date.toLocaleTimeString('en-US', {
    hour:   '2-digit',
    minute: '2-digit',
    timeZone: 'UTC',
    hour12: true,
  }) + ' UTC';
}

// ── main ────────────────────────────────────────────────────────────────────

async function main() {
  if (!API_KEY) {
    throw new Error(
      'GOLD_API_KEY environment variable is not set.\n' +
      'Add it as a GitHub Secret: Settings → Secrets → GOLD_API_KEY'
    );
  }

  const headers = {
    'x-access-token': API_KEY,
    'Content-Type':   'application/json',
  };

  console.log('⏳ Fetching gold price (XAU/USD)...');
  const goldData = await httpsGet('https://www.goldapi.io/api/XAU/USD', headers);

  console.log('⏳ Fetching silver price (XAG/USD)...');
  const silverData = await httpsGet('https://www.goldapi.io/api/XAG/USD', headers);

  // GoldAPI returns price_gram_24k for gold; for silver use price / TROY_TO_GRAM
  const goldPerGram   = goldData.price_gram_24k   ?? (goldData.price   / TROY_TO_GRAM);
  const silverPerGram = silverData.price_gram_24k  ?? (silverData.price / TROY_TO_GRAM);

  const now = new Date();

  const prices = {
    timestamp:    now.toISOString(),
    date_display: formatDate(now),
    time_display: formatTime(now),
    gold: {
      usd_per_gram:    parseFloat(goldPerGram.toFixed(6)),
      usd_per_troy_oz: parseFloat(goldData.price.toFixed(4)),
      change_usd:      parseFloat((goldData.ch  ?? 0).toFixed(4)),
      change_percent:  parseFloat((goldData.chp ?? 0).toFixed(4)),
    },
    silver: {
      usd_per_gram:    parseFloat(silverPerGram.toFixed(6)),
      usd_per_troy_oz: parseFloat(silverData.price.toFixed(4)),
      change_usd:      parseFloat((silverData.ch  ?? 0).toFixed(4)),
      change_percent:  parseFloat((silverData.chp ?? 0).toFixed(4)),
    },
    source:   'goldapi.io',
    schedule: 'Daily at 8:00 AM UTC',
  };

  // Ensure the data/ directory exists
  const dir = path.dirname(OUTPUT_FILE);
  if (!fs.existsSync(dir)) fs.mkdirSync(dir, { recursive: true });

  fs.writeFileSync(OUTPUT_FILE, JSON.stringify(prices, null, 2) + '\n');

  console.log('✅ prices.json updated successfully!');
  console.log(`   🥇 Gold  : $${prices.gold.usd_per_troy_oz}/oz  ($${prices.gold.usd_per_gram.toFixed(4)}/g)  ${prices.gold.change_percent >= 0 ? '+' : ''}${prices.gold.change_percent}%`);
  console.log(`   🥈 Silver: $${prices.silver.usd_per_troy_oz}/oz  ($${prices.silver.usd_per_gram.toFixed(4)}/g)  ${prices.silver.change_percent >= 0 ? '+' : ''}${prices.silver.change_percent}%`);
  console.log(`   📅 Timestamp: ${prices.timestamp}`);
}

main().catch(err => {
  console.error('❌ Error:', err.message);
  process.exit(1);
});
