import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/currencies.dart';
import '../models/currency.dart';
import '../models/zakat_result.dart';
import '../services/api_service.dart';

enum PriceUnit { tola, gram }
enum HoldingUnit { tola, gram, value }

class AppProvider extends ChangeNotifier {
  // ─── Constants ───────────────────────────────────────────────────────────
  static const double kTolaInGrams = 11.664;
  static const double kGoldNisabTola = 7.5; // 87.48 g
  static const double kSilverNisabTola = 52.5; // 612.36 g
  static const double kGoldNisabGrams = kGoldNisabTola * kTolaInGrams;
  static const double kSilverNisabGrams = kSilverNisabTola * kTolaInGrams;
  static const double kZakatRate = 0.025;

  // ─── Currency ────────────────────────────────────────────────────────────
  Currency _selectedCurrency = getCurrencyByCode('PKR');
  Map<String, double> _exchangeRates = {};

  Currency get selectedCurrency => _selectedCurrency;
  Map<String, double> get exchangeRates => _exchangeRates;

  // ─── Metal Prices (stored in USD/gram internally) ────────────────────────
  double _goldPricePerGramUSD = 0.0;
  double _silverPricePerGramUSD = 0.0;

  // These are what the user sees/enters in selected currency
  PriceUnit _goldPriceUnit = PriceUnit.tola;
  PriceUnit _silverPriceUnit = PriceUnit.tola;

  double get goldPricePerGramUSD => _goldPricePerGramUSD;
  double get silverPricePerGramUSD => _silverPricePerGramUSD;
  PriceUnit get goldPriceUnit => _goldPriceUnit;
  PriceUnit get silverPriceUnit => _silverPriceUnit;

  // Gold price in selected currency (per gram or per tola depending on unit)
  double get goldPriceDisplay {
    double perGram = _goldPricePerGramUSD * _currencyRate;
    return _goldPriceUnit == PriceUnit.tola ? perGram * kTolaInGrams : perGram;
  }

  double get goldPricePerGramInCurrency => _goldPricePerGramUSD * _currencyRate;
  double get goldPricePerTolaInCurrency =>
      _goldPricePerGramUSD * _currencyRate * kTolaInGrams;
  double get silverPricePerGramInCurrency =>
      _silverPricePerGramUSD * _currencyRate;
  double get silverPricePerTolaInCurrency =>
      _silverPricePerGramUSD * _currencyRate * kTolaInGrams;

  double get silverPriceDisplay {
    double perGram = _silverPricePerGramUSD * _currencyRate;
    return _silverPriceUnit == PriceUnit.tola
        ? perGram * kTolaInGrams
        : perGram;
  }

  double get _currencyRate {
    if (_exchangeRates.isEmpty) return 1.0;
    return _exchangeRates[_selectedCurrency.code] ?? 1.0;
  }

  // ─── Nisab Values ────────────────────────────────────────────────────────
  double get silverNisabValue =>
      kSilverNisabGrams * _silverPricePerGramUSD * _currencyRate;
  double get goldNisabValue =>
      kGoldNisabGrams * _goldPricePerGramUSD * _currencyRate;

  // ─── Holdings ────────────────────────────────────────────────────────────
  HoldingUnit _goldHoldingUnit = HoldingUnit.tola;
  HoldingUnit _silverHoldingUnit = HoldingUnit.tola;
  double _goldHolding = 0.0;
  double _silverHolding = 0.0;

  HoldingUnit get goldHoldingUnit => _goldHoldingUnit;
  HoldingUnit get silverHoldingUnit => _silverHoldingUnit;
  double get goldHolding => _goldHolding;
  double get silverHolding => _silverHolding;

  // ─── Cash & Savings ──────────────────────────────────────────────────────
  double _cashOnHand = 0.0;
  double _bankBalance = 0.0;
  double _fixedDeposits = 0.0;
  double _foreignCurrency = 0.0;

  double get cashOnHand => _cashOnHand;
  double get bankBalance => _bankBalance;
  double get fixedDeposits => _fixedDeposits;
  double get foreignCurrency => _foreignCurrency;

  // ─── Investments ─────────────────────────────────────────────────────────
  double _stocksValue = 0.0;
  double _mutualFunds = 0.0;
  double _businessInventory = 0.0;
  double _loansGiven = 0.0;

  double get stocksValue => _stocksValue;
  double get mutualFunds => _mutualFunds;
  double get businessInventory => _businessInventory;
  double get loansGiven => _loansGiven;

  // ─── Liabilities ─────────────────────────────────────────────────────────
  double _debtsOwed = 0.0;
  double _monthlyExpenses = 0.0;
  double _taxesDue = 0.0;

  double get debtsOwed => _debtsOwed;
  double get monthlyExpenses => _monthlyExpenses;
  double get taxesDue => _taxesDue;

  // ─── API / Prices State ──────────────────────────────────────────────────
  bool _isFetchingPrices = false;
  String _fetchError = '';
  DateTime? _lastFetchTime;

  // Metadata from prices.json (set by GitHub Actions cron job daily at 8 AM)
  String _pricesDateDisplay = '';    // e.g. "March 24, 2026"
  String _pricesTimeDisplay = '';    // e.g. "08:00 AM UTC"
  String _pricesTimestamp   = '';    // ISO-8601 string
  double _goldChangePercent   = 0.0;
  double _silverChangePercent = 0.0;
  double _goldChangeUSD       = 0.0;
  double _silverChangeUSD     = 0.0;

  bool     get isFetchingPrices    => _isFetchingPrices;
  String   get fetchError          => _fetchError;
  DateTime? get lastFetchTime      => _lastFetchTime;
  String   get pricesDateDisplay   => _pricesDateDisplay;
  String   get pricesTimeDisplay   => _pricesTimeDisplay;
  String   get pricesTimestamp     => _pricesTimestamp;
  double   get goldChangePercent   => _goldChangePercent;
  double   get silverChangePercent => _silverChangePercent;
  double   get goldChangeUSD       => _goldChangeUSD;
  double   get silverChangeUSD     => _silverChangeUSD;

  /// True if we have at least cached price data to show.
  bool get hasPrices => _goldPricePerGramUSD > 0 && _silverPricePerGramUSD > 0;

  // ─── Result ──────────────────────────────────────────────────────────────
  ZakatResult? _result;
  ZakatResult? get result => _result;

  // ─── Initialize from SharedPreferences ──────────────────────────────────
  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();

    final currencyCode = prefs.getString('selectedCurrency') ?? 'PKR';
    _selectedCurrency = getCurrencyByCode(currencyCode);

    _goldPriceUnit =
        PriceUnit.values[prefs.getInt('goldPriceUnit') ?? 0];
    _silverPriceUnit =
        PriceUnit.values[prefs.getInt('silverPriceUnit') ?? 0];
    _goldHoldingUnit =
        HoldingUnit.values[prefs.getInt('goldHoldingUnit') ?? 0];
    _silverHoldingUnit =
        HoldingUnit.values[prefs.getInt('silverHoldingUnit') ?? 0];

    // Restore cached prices so the UI shows something immediately
    _goldPricePerGramUSD   = prefs.getDouble('goldPricePerGramUSD')   ?? 0.0;
    _silverPricePerGramUSD = prefs.getDouble('silverPricePerGramUSD') ?? 0.0;
    _pricesDateDisplay     = prefs.getString('pricesDateDisplay')      ?? '';
    _pricesTimeDisplay     = prefs.getString('pricesTimeDisplay')      ?? '';
    _pricesTimestamp       = prefs.getString('pricesTimestamp')        ?? '';
    _goldChangePercent     = prefs.getDouble('goldChangePercent')      ?? 0.0;
    _silverChangePercent   = prefs.getDouble('silverChangePercent')    ?? 0.0;

    // Restore cached exchange rates
    final ratesJson = prefs.getString('exchangeRates');
    if (ratesJson != null) {
      _exchangeRates = {};
      for (final part in ratesJson.split(';')) {
        final kv = part.split('=');
        if (kv.length == 2) {
          _exchangeRates[kv[0]] = double.tryParse(kv[1]) ?? 0.0;
        }
      }
    }

    notifyListeners();

    // ── Auto-fetch in background on every app open ─────────────────────────
    // This runs silently after the UI has rendered cached data.
    // Users always get today's prices (updated daily at 8 AM UTC via cron job)
    // without requiring any API key or app update.
    fetchLivePrices(silent: true);
  }

  Future<void> _savePreferences() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selectedCurrency', _selectedCurrency.code);
    await prefs.setInt('goldPriceUnit',     _goldPriceUnit.index);
    await prefs.setInt('silverPriceUnit',   _silverPriceUnit.index);
    await prefs.setInt('goldHoldingUnit',   _goldHoldingUnit.index);
    await prefs.setInt('silverHoldingUnit', _silverHoldingUnit.index);
    await prefs.setDouble('goldPricePerGramUSD',   _goldPricePerGramUSD);
    await prefs.setDouble('silverPricePerGramUSD', _silverPricePerGramUSD);
    await prefs.setString('pricesDateDisplay',   _pricesDateDisplay);
    await prefs.setString('pricesTimeDisplay',   _pricesTimeDisplay);
    await prefs.setString('pricesTimestamp',      _pricesTimestamp);
    await prefs.setDouble('goldChangePercent',    _goldChangePercent);
    await prefs.setDouble('silverChangePercent',  _silverChangePercent);

    if (_exchangeRates.isNotEmpty) {
      final encoded =
          _exchangeRates.entries.map((e) => '${e.key}=${e.value}').join(';');
      await prefs.setString('exchangeRates', encoded);
    }
  }

  // ─── Setters ─────────────────────────────────────────────────────────────

  void setSelectedCurrency(Currency currency) {
    _selectedCurrency = currency;
    _savePreferences();
    notifyListeners();
  }

  void setGoldPriceUnit(PriceUnit unit) {
    _goldPriceUnit = unit;
    _savePreferences();
    notifyListeners();
  }

  void setSilverPriceUnit(PriceUnit unit) {
    _silverPriceUnit = unit;
    _savePreferences();
    notifyListeners();
  }

  void setGoldHoldingUnit(HoldingUnit unit) {
    _goldHoldingUnit = unit;
    _savePreferences();
    notifyListeners();
  }

  void setSilverHoldingUnit(HoldingUnit unit) {
    _silverHoldingUnit = unit;
    _savePreferences();
    notifyListeners();
  }

  void setGoldPriceManual(double displayValue) {
    // Convert display value to USD/gram for internal storage
    double perGramInCurrency = _goldPriceUnit == PriceUnit.tola
        ? displayValue / kTolaInGrams
        : displayValue;
    double rate = _currencyRate == 0 ? 1.0 : _currencyRate;
    _goldPricePerGramUSD = perGramInCurrency / rate;
    notifyListeners();
  }

  void setSilverPriceManual(double displayValue) {
    double perGramInCurrency = _silverPriceUnit == PriceUnit.tola
        ? displayValue / kTolaInGrams
        : displayValue;
    double rate = _currencyRate == 0 ? 1.0 : _currencyRate;
    _silverPricePerGramUSD = perGramInCurrency / rate;
    notifyListeners();
  }

  void setGoldHolding(double value) {
    _goldHolding = value;
    notifyListeners();
  }

  void setSilverHolding(double value) {
    _silverHolding = value;
    notifyListeners();
  }

  void setCashOnHand(double v) {
    _cashOnHand = v;
    notifyListeners();
  }

  void setBankBalance(double v) {
    _bankBalance = v;
    notifyListeners();
  }

  void setFixedDeposits(double v) {
    _fixedDeposits = v;
    notifyListeners();
  }

  void setForeignCurrency(double v) {
    _foreignCurrency = v;
    notifyListeners();
  }

  void setStocksValue(double v) {
    _stocksValue = v;
    notifyListeners();
  }

  void setMutualFunds(double v) {
    _mutualFunds = v;
    notifyListeners();
  }

  void setBusinessInventory(double v) {
    _businessInventory = v;
    notifyListeners();
  }

  void setLoansGiven(double v) {
    _loansGiven = v;
    notifyListeners();
  }

  void setDebtsOwed(double v) {
    _debtsOwed = v;
    notifyListeners();
  }

  void setMonthlyExpenses(double v) {
    _monthlyExpenses = v;
    notifyListeners();
  }

  void setTaxesDue(double v) {
    _taxesDue = v;
    notifyListeners();
  }

  // ─── Fetch Live Prices ───────────────────────────────────────────────────
  //
  // [silent] = true  → called automatically on app open; suppresses the
  //                     loading indicator so cached data shows immediately.
  // [silent] = false → called by the user tapping "Refresh"; shows spinner.

  Future<void> fetchLivePrices({bool silent = false}) async {
    if (_isFetchingPrices) return;

    if (!silent) {
      _isFetchingPrices = true;
      _fetchError = '';
      notifyListeners();
    }

    try {
      // 1. Fetch prices.json from GitHub (updated daily at 8 AM UTC by cron).
      //    No API key required on the device.
      final prices = await ApiService.fetchStoredPrices();

      _goldPricePerGramUSD   = prices.goldPerGramUSD;
      _silverPricePerGramUSD = prices.silverPerGramUSD;
      _pricesDateDisplay     = prices.dateDisplay;
      _pricesTimeDisplay     = prices.timeDisplay;
      _pricesTimestamp       = prices.timestamp;
      _goldChangePercent     = prices.goldChangePercent;
      _silverChangePercent   = prices.silverChangePercent;
      _goldChangeUSD         = prices.goldChangeUSD;
      _silverChangeUSD       = prices.silverChangeUSD;
      _lastFetchTime         = DateTime.now();

      // 2. Fetch live exchange rates so prices convert correctly into the
      //    user's selected currency. Still free, no API key needed.
      try {
        final rates = await ApiService.fetchExchangeRates();
        _exchangeRates = rates;
      } catch (_) {
        // Exchange rate fetch failed — keep previous cached rates; prices
        // will still display in USD until rates can be refreshed.
      }

      if (!silent) _fetchError = '';
      await _savePreferences();
    } catch (e) {
      if (!silent) {
        _fetchError = e.toString().replaceFirst('Exception: ', '');
      }
    } finally {
      if (!silent) {
        _isFetchingPrices = false;
      }
      notifyListeners();
    }
  }

  // ─── Calculate ───────────────────────────────────────────────────────────

  void calculate() {
    final double goldGrams = _toGrams(_goldHolding, _goldHoldingUnit,
        _goldPricePerGramUSD * _currencyRate);
    final double silverGrams = _toGrams(_silverHolding, _silverHoldingUnit,
        _silverPricePerGramUSD * _currencyRate);

    final double goldValue = goldGrams * _goldPricePerGramUSD * _currencyRate;
    final double silverValue =
        silverGrams * _silverPricePerGramUSD * _currencyRate;

    final double cash =
        _cashOnHand + _bankBalance + _fixedDeposits + _foreignCurrency;
    final double investments =
        _stocksValue + _mutualFunds + _businessInventory;
    final double receivables = _loansGiven;
    final double totalAssets =
        goldValue + silverValue + cash + investments + receivables;
    final double totalLiabilities =
        _debtsOwed + _monthlyExpenses + _taxesDue;
    final double netWealth = totalAssets - totalLiabilities;

    final double silverNisab = silverNisabValue;
    final bool eligible = netWealth >= silverNisab && silverNisab > 0;
    final double zakat = eligible ? netWealth * kZakatRate : 0.0;

    _result = ZakatResult(
      goldValueInCurrency: goldValue,
      silverValueInCurrency: silverValue,
      cashAndSavings: cash,
      investments: investments,
      receivables: receivables,
      totalAssets: totalAssets,
      totalLiabilities: totalLiabilities,
      netWealth: netWealth,
      silverNisabValue: silverNisab,
      goldNisabValue: goldNisabValue,
      isEligible: eligible,
      zakatAmount: zakat,
      goldGrams: goldGrams,
      silverGrams: silverGrams,
      currencySymbol: _selectedCurrency.symbol,
      currencyCode: _selectedCurrency.code,
    );

    notifyListeners();
  }

  double _toGrams(
      double holding, HoldingUnit unit, double pricePerGramInCurrency) {
    switch (unit) {
      case HoldingUnit.tola:
        return holding * kTolaInGrams;
      case HoldingUnit.gram:
        return holding;
      case HoldingUnit.value:
        if (pricePerGramInCurrency == 0) return 0;
        return holding / pricePerGramInCurrency;
    }
  }

  void clearResult() {
    _result = null;
    notifyListeners();
  }

  void resetAll() {
    _goldHolding = 0;
    _silverHolding = 0;
    _cashOnHand = 0;
    _bankBalance = 0;
    _fixedDeposits = 0;
    _foreignCurrency = 0;
    _stocksValue = 0;
    _mutualFunds = 0;
    _businessInventory = 0;
    _loansGiven = 0;
    _debtsOwed = 0;
    _monthlyExpenses = 0;
    _taxesDue = 0;
    _result = null;
    notifyListeners();
  }
}
