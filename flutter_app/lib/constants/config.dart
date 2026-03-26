// ─────────────────────────────────────────────────────────────────────────────
// config.dart  —  App-level constants
// ─────────────────────────────────────────────────────────────────────────────
//
// HOW IT WORKS
// ─────────────
// A GitHub Actions cron job runs every day at 8:00 AM UTC and updates
// data/prices.json in this repository with live gold & silver prices.
//
// The file is served through jsDelivr CDN which:
//   • Adds  Access-Control-Allow-Origin: *  headers  → works in Chrome & browsers
//   • Works on Android, iOS, Flutter Web, and all platforms
//   • The CDN cache is automatically purged by the cron job right after each
//     update, so the app always receives today's prices without any delay.
//
// SETUP (one-time, by the developer)
// ────────────────────────────────────
//  1. Push this repo to GitHub.
//  2. Go to GitHub → Settings → Secrets & Variables → Actions
//  3. Add a new secret named  GOLD_API_KEY  with your free key from goldapi.io
//  4. Build & publish the app — the URL below already points to your repo.
//
// URL format:  https://cdn.jsdelivr.net/gh/USERNAME/REPO@BRANCH/PATH
// ─────────────────────────────────────────────────────────────────────────────

/// jsDelivr CDN URL for prices.json.
/// Served with CORS headers — works on Android, web (Chrome), and all platforms.
/// CDN cache is purged automatically by the GitHub Actions cron job after each update.
const String kPricesJsonUrl =
    'https://cdn.jsdelivr.net/gh/shaheryar003/ZakatCal@main/data/prices.json';

/// jsDelivr purge endpoint — called by the cron job to clear CDN cache
/// immediately after prices.json is updated, so the app always gets fresh data.
const String kPricesPurgeUrl =
    'https://purge.jsdelivr.net/gh/shaheryar003/ZakatCal@main/data/prices.json';
