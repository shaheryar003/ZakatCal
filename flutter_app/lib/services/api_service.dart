import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/config.dart';

// ─────────────────────────────────────────────────────────────────────────────
// StoredPrices  —  parsed from data/prices.json (updated daily by cron job)
// ─────────────────────────────────────────────────────────────────────────────

class StoredPrices {
  final double goldPerGramUSD;
  final double silverPerGramUSD;
  final double goldPerTroyOzUSD;
  final double silverPerTroyOzUSD;
  final String timestamp;      // ISO-8601, e.g. "2026-03-24T08:00:00.000Z"
  final String dateDisplay;    // e.g. "March 24, 2026"
  final String timeDisplay;    // e.g. "08:00 AM UTC"
  final double goldChangePercent;
  final double silverChangePercent;
  final double goldChangeUSD;
  final double silverChangeUSD;

  const StoredPrices({
    required this.goldPerGramUSD,
    required this.silverPerGramUSD,
    required this.goldPerTroyOzUSD,
    required this.silverPerTroyOzUSD,
    required this.timestamp,
    required this.dateDisplay,
    required this.timeDisplay,
    required this.goldChangePercent,
    required this.silverChangePercent,
    required this.goldChangeUSD,
    required this.silverChangeUSD,
  });

  /// Build from the raw JSON map.
  factory StoredPrices.fromJson(Map<String, dynamic> json) {
    final gold   = json['gold']   as Map<String, dynamic>;
    final silver = json['silver'] as Map<String, dynamic>;

    return StoredPrices(
      goldPerGramUSD:       (gold['usd_per_gram']    as num).toDouble(),
      silverPerGramUSD:     (silver['usd_per_gram']  as num).toDouble(),
      goldPerTroyOzUSD:     (gold['usd_per_troy_oz'] as num).toDouble(),
      silverPerTroyOzUSD:   (silver['usd_per_troy_oz'] as num).toDouble(),
      timestamp:            json['timestamp']    as String? ?? '',
      dateDisplay:          json['date_display'] as String? ?? '',
      timeDisplay:          json['time_display'] as String? ?? '',
      goldChangePercent:    (gold['change_percent']   as num?)?.toDouble() ?? 0.0,
      silverChangePercent:  (silver['change_percent'] as num?)?.toDouble() ?? 0.0,
      goldChangeUSD:        (gold['change_usd']       as num?)?.toDouble() ?? 0.0,
      silverChangeUSD:      (silver['change_usd']     as num?)?.toDouble() ?? 0.0,
    );
  }

  /// Serialize to a flat map for SharedPreferences caching.
  Map<String, dynamic> toPrefsMap() => {
    'goldPerGramUSD':      goldPerGramUSD,
    'silverPerGramUSD':    silverPerGramUSD,
    'goldPerTroyOzUSD':    goldPerTroyOzUSD,
    'silverPerTroyOzUSD':  silverPerTroyOzUSD,
    'timestamp':           timestamp,
    'dateDisplay':         dateDisplay,
    'timeDisplay':         timeDisplay,
    'goldChangePercent':   goldChangePercent,
    'silverChangePercent': silverChangePercent,
    'goldChangeUSD':       goldChangeUSD,
    'silverChangeUSD':     silverChangeUSD,
  };

  factory StoredPrices.fromPrefsMap(Map<String, dynamic> m) => StoredPrices(
    goldPerGramUSD:       (m['goldPerGramUSD']      as num).toDouble(),
    silverPerGramUSD:     (m['silverPerGramUSD']    as num).toDouble(),
    goldPerTroyOzUSD:     (m['goldPerTroyOzUSD']    as num).toDouble(),
    silverPerTroyOzUSD:   (m['silverPerTroyOzUSD']  as num).toDouble(),
    timestamp:            m['timestamp']    as String? ?? '',
    dateDisplay:          m['dateDisplay']  as String? ?? '',
    timeDisplay:          m['timeDisplay']  as String? ?? '',
    goldChangePercent:    (m['goldChangePercent']   as num?)?.toDouble() ?? 0.0,
    silverChangePercent:  (m['silverChangePercent'] as num?)?.toDouble() ?? 0.0,
    goldChangeUSD:        (m['goldChangeUSD']       as num?)?.toDouble() ?? 0.0,
    silverChangeUSD:      (m['silverChangeUSD']     as num?)?.toDouble() ?? 0.0,
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// ApiService
// ─────────────────────────────────────────────────────────────────────────────

class ApiService {
  static const String _exchangeRateUrl =
      'https://api.exchangerate-api.com/v4/latest/USD';

  // ── Fetch prices from GitHub-hosted prices.json (no API key needed) ────────

  /// Downloads the daily-updated prices.json from GitHub.
  /// The file is updated every day at 8 AM UTC by the GitHub Actions cron job.
  /// No API key is required on the user's device.
  static Future<StoredPrices> fetchStoredPrices() async {
    final response = await http
        .get(
          Uri.parse(kPricesJsonUrl),
          headers: {
            // Prevent GitHub from serving a stale CDN-cached response
            'Cache-Control': 'no-cache',
          },
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception(
          'Could not download prices (HTTP ${response.statusCode}).\n'
          'Check your internet connection and try again.');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return StoredPrices.fromJson(data);
  }

  // ── Fetch currency exchange rates (completely free, no API key) ───────────

  /// Fetches live USD-based exchange rates for ~160 currencies.
  /// Uses the free endpoint from exchangerate-api.com — no key required.
  static Future<Map<String, double>> fetchExchangeRates() async {
    final response = await http
        .get(Uri.parse(_exchangeRateUrl))
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      final data  = jsonDecode(response.body) as Map<String, dynamic>;
      final rates = data['rates'] as Map<String, dynamic>;
      return rates.map((k, v) => MapEntry(k, (v as num).toDouble()));
    } else {
      throw Exception(
          'Failed to fetch exchange rates: HTTP ${response.statusCode}');
    }
  }
}
