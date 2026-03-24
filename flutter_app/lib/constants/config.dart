// ─────────────────────────────────────────────────────────────────────────────
// config.dart  —  App-level constants
// ─────────────────────────────────────────────────────────────────────────────
//
// HOW IT WORKS
// ─────────────
// A GitHub Actions cron job runs every day at 8:00 AM UTC and updates
// data/prices.json in this repository with live gold & silver prices.
//
// The Flutter app fetches that file on every launch — so users always see
// today's prices without any app update or API key.
//
// SETUP (one-time, by the developer)
// ────────────────────────────────────
//  1. Push this repo to GitHub.
//  2. Go to GitHub → Settings → Secrets & Variables → Actions
//  3. Add a new secret named  GOLD_API_KEY  with your free key from goldapi.io
//  4. Replace the URL below with your actual GitHub username and repo name.
//  5. Build & publish the app — done! Prices update automatically forever.
//
// ─────────────────────────────────────────────────────────────────────────────

/// Raw URL to the prices.json file that is updated daily by GitHub Actions.
/// Replace YOUR_USERNAME and YOUR_REPO_NAME with your actual GitHub details.
const String kPricesJsonUrl =
    'https://raw.githubusercontent.com/YOUR_USERNAME/YOUR_REPO_NAME/main/data/prices.json';
