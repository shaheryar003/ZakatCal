import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../widgets/amount_input_field.dart';
import '../widgets/section_card.dart';
import 'result_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const Color mosGreen = Color(0xFF2C3E2D);
  static const Color gold = Color(0xFFC9A84C);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF6EE),
      appBar: _buildAppBar(context),
      body: const _HomeBody(),
    );
  }

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: mosGreen,
      foregroundColor: Colors.white,
      elevation: 0,
      title: Consumer<AppProvider>(
        builder: (context, provider, _) {
          return Row(
            children: [
              Text(
                'زکوٰۃ ',
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: gold,
                ),
              ),
              Text(
                'Zakat Calculator',
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          );
        },
      ),
      actions: [
        Consumer<AppProvider>(
          builder: (context, provider, _) {
            return Container(
              margin: const EdgeInsets.only(right: 6),
              child: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const SettingsScreen()),
                  );
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: gold.withOpacity(0.5)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        provider.selectedCurrency.flag,
                        style: const TextStyle(fontSize: 16),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        provider.selectedCurrency.code,
                        style: const TextStyle(
                          color: gold,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        IconButton(
          icon: const Icon(Icons.settings_outlined),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            );
          },
        ),
      ],
    );
  }
}

class _HomeBody extends StatelessWidget {
  const _HomeBody();

  static const Color mosGreen = Color(0xFF2C3E2D);
  static const Color gold = Color(0xFFC9A84C);

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        final sym = provider.selectedCurrency.symbol;
        final formatter = NumberFormat('#,##0.00');

        return ListView(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          children: [
            // ── Hadith Banner ──────────────────────────────────────────
            _buildHadithBanner(),
            const SizedBox(height: 12),

            // ── Live Prices Card ───────────────────────────────────────
            _buildLivePricesCard(context, provider),
            const SizedBox(height: 12),

            // ── Gold & Silver Prices ───────────────────────────────────
            _buildMetalPricesCard(context, provider, sym, formatter),
            const SizedBox(height: 12),

            // ── Cash & Savings ─────────────────────────────────────────
            SectionCard(
              icon: Icons.account_balance_wallet,
              title: 'Cash & Savings',
              subtitle: 'Liquid assets and bank holdings',
              body: Column(
                children: [
                  AmountInputField(
                    label: 'Cash on Hand',
                    currencySymbol: sym,
                    initialValue: provider.cashOnHand,
                    onChanged: provider.setCashOnHand,
                  ),
                  const SizedBox(height: 10),
                  AmountInputField(
                    label: 'Bank Balance',
                    currencySymbol: sym,
                    initialValue: provider.bankBalance,
                    onChanged: provider.setBankBalance,
                  ),
                  const SizedBox(height: 10),
                  AmountInputField(
                    label: 'Fixed Deposits / Savings',
                    currencySymbol: sym,
                    initialValue: provider.fixedDeposits,
                    onChanged: provider.setFixedDeposits,
                  ),
                  const SizedBox(height: 10),
                  AmountInputField(
                    label: 'Foreign Currency (in ${provider.selectedCurrency.code})',
                    currencySymbol: sym,
                    initialValue: provider.foreignCurrency,
                    onChanged: provider.setForeignCurrency,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // ── Gold Holdings ──────────────────────────────────────────
            _buildMetalHoldingsCard(
              context,
              provider,
              sym,
              formatter,
              isGold: true,
            ),
            const SizedBox(height: 12),

            // ── Silver Holdings ────────────────────────────────────────
            _buildMetalHoldingsCard(
              context,
              provider,
              sym,
              formatter,
              isGold: false,
            ),
            const SizedBox(height: 12),

            // ── Investments ────────────────────────────────────────────
            SectionCard(
              icon: Icons.trending_up,
              title: 'Investments & Receivables',
              subtitle: 'Stocks, business & loans',
              body: Column(
                children: [
                  AmountInputField(
                    label: 'Stocks & Shares',
                    currencySymbol: sym,
                    initialValue: provider.stocksValue,
                    onChanged: provider.setStocksValue,
                  ),
                  const SizedBox(height: 10),
                  AmountInputField(
                    label: 'Mutual Funds',
                    currencySymbol: sym,
                    initialValue: provider.mutualFunds,
                    onChanged: provider.setMutualFunds,
                  ),
                  const SizedBox(height: 10),
                  AmountInputField(
                    label: 'Business Inventory',
                    currencySymbol: sym,
                    initialValue: provider.businessInventory,
                    onChanged: provider.setBusinessInventory,
                  ),
                  const SizedBox(height: 10),
                  AmountInputField(
                    label: 'Loans Given (Receivables)',
                    currencySymbol: sym,
                    initialValue: provider.loansGiven,
                    onChanged: provider.setLoansGiven,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // ── Liabilities ────────────────────────────────────────────
            SectionCard(
              icon: Icons.remove_circle_outline,
              title: 'Liabilities & Deductions',
              subtitle: 'Debts and outstanding obligations',
              headerColor: const Color(0xFF5D3A1A),
              body: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: Colors.orange[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.orange[200]!),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline,
                            color: Colors.orange[700], size: 16),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'These amounts will be deducted from your total assets before Zakat calculation.',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.orange[900],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  AmountInputField(
                    label: 'Outstanding Debts',
                    currencySymbol: sym,
                    initialValue: provider.debtsOwed,
                    onChanged: provider.setDebtsOwed,
                  ),
                  const SizedBox(height: 10),
                  AmountInputField(
                    label: 'Monthly Expenses Due',
                    currencySymbol: sym,
                    initialValue: provider.monthlyExpenses,
                    onChanged: provider.setMonthlyExpenses,
                  ),
                  const SizedBox(height: 10),
                  AmountInputField(
                    label: 'Taxes Due',
                    currencySymbol: sym,
                    initialValue: provider.taxesDue,
                    onChanged: provider.setTaxesDue,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // ── Calculate Button ───────────────────────────────────────
            ElevatedButton(
              onPressed: () {
                provider.calculate();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: mosGreen,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 4,
                shadowColor: mosGreen.withOpacity(0.4),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.calculate_outlined, size: 22),
                  const SizedBox(width: 10),
                  Text(
                    'Calculate My Zakat',
                    style: GoogleFonts.cormorantGaramond(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── Results Summary ────────────────────────────────────────
            if (provider.result != null) ...[
              _buildResultSummary(context, provider, formatter),
              const SizedBox(height: 16),
            ],

            // ── Reset Button ───────────────────────────────────────────
            TextButton.icon(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Reset All Values'),
                    content: const Text(
                        'Are you sure you want to reset all entered values?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () {
                          provider.resetAll();
                          Navigator.pop(ctx);
                        },
                        child: const Text('Reset',
                            style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                );
              },
              icon: const Icon(Icons.refresh, color: Colors.grey),
              label: const Text('Reset All',
                  style: TextStyle(color: Colors.grey)),
            ),
            const SizedBox(height: 24),
          ],
        );
      },
    );
  }

  Widget _buildHadithBanner() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [mosGreen, Color(0xFF3D5E3F)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(
            'وَأَقِيمُوا الصَّلَاةَ وَآتُوا الزَّكَاةَ',
            style: GoogleFonts.cormorantGaramond(
              fontSize: 18,
              color: gold,
              fontStyle: FontStyle.italic,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            '"Establish prayer and give Zakah..." — Quran 2:110',
            style: TextStyle(
              fontSize: 12,
              color: Colors.white.withOpacity(0.85),
              fontStyle: FontStyle.italic,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildLivePricesCard(
      BuildContext context, AppProvider provider) {
    final hasTimestamp = provider.pricesDateDisplay.isNotEmpty;

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header row ─────────────────────────────────────────────
            Row(
              children: [
                const Icon(Icons.cloud_done_outlined,
                    color: mosGreen, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Live Prices',
                  style: GoogleFonts.cormorantGaramond(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: mosGreen,
                  ),
                ),
                const Spacer(),
                // Spinning indicator while fetching
                if (provider.isFetchingPrices)
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: mosGreen,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),

            // ── "Updated daily at 8 AM" banner ─────────────────────────
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F7EE),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                    color: mosGreen.withOpacity(0.25)),
              ),
              child: Row(
                children: [
                  const Text('🕗', style: TextStyle(fontSize: 14)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Auto-updated every day at 8:00 AM UTC',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: mosGreen,
                          ),
                        ),
                        if (hasTimestamp) ...[
                          const SizedBox(height: 2),
                          Text(
                            'Source date: ${provider.pricesDateDisplay} · ${provider.pricesTimeDisplay}',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // ── Gold & Silver change badges ─────────────────────────────
            if (provider.hasPrices)
              Row(
                children: [
                  _changeBadge(
                    '🥇 Gold',
                    provider.goldChangePercent,
                    provider.goldChangeUSD,
                  ),
                  const SizedBox(width: 8),
                  _changeBadge(
                    '🥈 Silver',
                    provider.silverChangePercent,
                    provider.silverChangeUSD,
                  ),
                ],
              ),

            if (provider.hasPrices) const SizedBox(height: 10),

            // ── Error message ───────────────────────────────────────────
            if (provider.fetchError.isNotEmpty)
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.red[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red[200]!),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.error_outline,
                        color: Colors.red[700], size: 16),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        provider.fetchError,
                        style: TextStyle(
                            fontSize: 12, color: Colors.red[700]),
                      ),
                    ),
                  ],
                ),
              ),

            // ── Refresh button ──────────────────────────────────────────
            Row(
              children: [
                Expanded(
                  child: Text(
                    provider.lastFetchTime != null
                        ? 'App fetched: ${_timeAgo(provider.lastFetchTime!)}'
                        : !provider.hasPrices
                            ? 'No cached prices — tap Refresh'
                            : 'Showing cached prices',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey[500],
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: provider.isFetchingPrices
                      ? null
                      : () => provider.fetchLivePrices(silent: false),
                  icon: provider.isFetchingPrices
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.refresh, size: 16),
                  label: Text(
                    provider.isFetchingPrices ? 'Refreshing…' : 'Refresh',
                    style: const TextStyle(fontSize: 13),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: mosGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Small +/- change badge shown next to gold and silver.
  Widget _changeBadge(String label, double percent, double usd) {
    final isUp = percent >= 0;
    final color = isUp ? Colors.green[700]! : Colors.red[700]!;
    final bgColor = isUp ? Colors.green[50]! : Colors.red[50]!;
    final sign  = isUp ? '+' : '';
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isUp ? Icons.trending_up : Icons.trending_down,
              size: 14,
              color: color,
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                '$label  $sign${percent.toStringAsFixed(2)}%',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetalPricesCard(
    BuildContext context,
    AppProvider provider,
    String sym,
    NumberFormat formatter,
  ) {
    return SectionCard(
      icon: Icons.monetization_on,
      title: 'Metal Prices',
      subtitle: 'Gold & Silver per gram / tola',
      headerColor: const Color(0xFF8B6914),
      body: Column(
        children: [
          // Gold
          _buildMetalPriceSection(
            context,
            provider,
            sym,
            formatter,
            isGold: true,
          ),
          const Divider(height: 24, thickness: 1),
          // Silver
          _buildMetalPriceSection(
            context,
            provider,
            sym,
            formatter,
            isGold: false,
          ),
        ],
      ),
    );
  }

  Widget _buildMetalPriceSection(
    BuildContext context,
    AppProvider provider,
    String sym,
    NumberFormat formatter, {
    required bool isGold,
  }) {
    final priceUnit =
        isGold ? provider.goldPriceUnit : provider.silverPriceUnit;
    final displayPrice =
        isGold ? provider.goldPriceDisplay : provider.silverPriceDisplay;
    final perGram = isGold
        ? provider.goldPricePerGramInCurrency
        : provider.silverPricePerGramInCurrency;
    final perTola = isGold
        ? provider.goldPricePerTolaInCurrency
        : provider.silverPricePerTolaInCurrency;
    final nisabGrams =
        isGold ? AppProvider.kGoldNisabGrams : AppProvider.kSilverNisabGrams;
    final nisabTola =
        isGold ? AppProvider.kGoldNisabTola : AppProvider.kSilverNisabTola;
    final nisabValue = isGold
        ? provider.goldNisabValue
        : provider.silverNisabValue;
    final metalColor = isGold ? const Color(0xFFC9A84C) : Colors.blueGrey;
    final metalName = isGold ? 'Gold' : 'Silver';
    final metalIcon = isGold ? '🥇' : '🥈';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(metalIcon, style: const TextStyle(fontSize: 18)),
            const SizedBox(width: 8),
            Text(
              '$metalName Price',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: metalColor,
                fontSize: 15,
              ),
            ),
            const Spacer(),
            // Unit toggle
            Container(
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _priceUnitTab(
                    label: 'Tola',
                    selected: priceUnit == PriceUnit.tola,
                    onTap: () => isGold
                        ? provider.setGoldPriceUnit(PriceUnit.tola)
                        : provider.setSilverPriceUnit(PriceUnit.tola),
                  ),
                  _priceUnitTab(
                    label: 'Gram',
                    selected: priceUnit == PriceUnit.gram,
                    onTap: () => isGold
                        ? provider.setGoldPriceUnit(PriceUnit.gram)
                        : provider.setSilverPriceUnit(PriceUnit.gram),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _ManualPriceField(
          key: ValueKey('${metalName}_${priceUnit.index}'),
          label:
              '$metalName price per ${priceUnit == PriceUnit.tola ? 'Tola' : 'Gram'}',
          currencySymbol: sym,
          initialValue: displayPrice,
          onChanged: (v) => isGold
              ? provider.setGoldPriceManual(v)
              : provider.setSilverPriceManual(v),
        ),
        const SizedBox(height: 8),
        // Equivalents
        if (perGram > 0)
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              _priceChip(
                  'Per Gram: $sym ${formatter.format(perGram)}',
                  metalColor),
              _priceChip(
                  'Per Tola: $sym ${formatter.format(perTola)}',
                  metalColor),
            ],
          ),
        const SizedBox(height: 8),
        if (nisabValue > 0)
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: metalColor.withOpacity(0.08),
              borderRadius: BorderRadius.circular(8),
              border:
                  Border.all(color: metalColor.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, size: 14, color: metalColor),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '$metalName Nisab: ${nisabTola.toStringAsFixed(1)} Tola (${nisabGrams.toStringAsFixed(2)}g) = $sym ${formatter.format(nisabValue)}',
                    style: TextStyle(
                      fontSize: 11,
                      color: metalColor.withOpacity(0.9),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildMetalHoldingsCard(
    BuildContext context,
    AppProvider provider,
    String sym,
    NumberFormat formatter, {
    required bool isGold,
  }) {
    final holdingUnit =
        isGold ? provider.goldHoldingUnit : provider.silverHoldingUnit;
    final holding = isGold ? provider.goldHolding : provider.silverHolding;
    final pricePerGram = isGold
        ? provider.goldPricePerGramInCurrency
        : provider.silverPricePerGramInCurrency;
    final metalName = isGold ? 'Gold' : 'Silver';
    final metalIcon = isGold ? '🥇' : '🥈';
    final metalColor =
        isGold ? const Color(0xFFC9A84C) : Colors.blueGrey[700]!;
    final nisabTola =
        isGold ? AppProvider.kGoldNisabTola : AppProvider.kSilverNisabTola;

    // Compute value in currency
    double gramsHeld;
    switch (holdingUnit) {
      case HoldingUnit.tola:
        gramsHeld = holding * AppProvider.kTolaInGrams;
        break;
      case HoldingUnit.gram:
        gramsHeld = holding;
        break;
      case HoldingUnit.value:
        gramsHeld =
            pricePerGram > 0 ? holding / pricePerGram : 0;
        break;
    }
    final valueInCurrency = gramsHeld * pricePerGram;

    return SectionCard(
      icon: Icons.workspace_premium,
      title: '$metalIcon $metalName Holdings',
      subtitle:
          'Physical $metalName (Nisab: $nisabTola Tola)',
      headerColor: isGold ? const Color(0xFF8B6914) : Colors.blueGrey[800],
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Unit selector
          Row(
            children: [
              Text('Unit: ',
                  style: TextStyle(
                      color: Colors.grey[600], fontSize: 13)),
              const SizedBox(width: 4),
              ...[HoldingUnit.tola, HoldingUnit.gram, HoldingUnit.value]
                  .map((unit) {
                final label = unit == HoldingUnit.tola
                    ? 'Tola'
                    : unit == HoldingUnit.gram
                        ? 'Gram'
                        : 'Value ($sym)';
                final selected = holdingUnit == unit;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: GestureDetector(
                    onTap: () => isGold
                        ? provider.setGoldHoldingUnit(unit)
                        : provider.setSilverHoldingUnit(unit),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: selected ? metalColor : Colors.grey[100],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: selected
                              ? metalColor
                              : Colors.grey[300]!,
                        ),
                      ),
                      child: Text(
                        label,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color:
                              selected ? Colors.white : Colors.black87,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
          const SizedBox(height: 10),
          _ManualPriceField(
            key: ValueKey('${metalName}Holding_${holdingUnit.index}'),
            label: holdingUnit == HoldingUnit.value
                ? '$metalName value ($sym)'
                : '$metalName in ${holdingUnit == HoldingUnit.tola ? 'Tola' : 'Grams'}',
            currencySymbol:
                holdingUnit == HoldingUnit.value ? sym : '',
            initialValue: holding,
            onChanged: (v) => isGold
                ? provider.setGoldHolding(v)
                : provider.setSilverHolding(v),
          ),
          if (valueInCurrency > 0 &&
              holdingUnit != HoldingUnit.value) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                _priceChip(
                  '$metalName: ${formatter.format(gramsHeld)}g',
                  metalColor,
                ),
                _priceChip(
                  'Value: $sym ${formatter.format(valueInCurrency)}',
                  metalColor,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildResultSummary(
    BuildContext context,
    AppProvider provider,
    NumberFormat formatter,
  ) {
    final result = provider.result!;
    final sym = provider.selectedCurrency.symbol;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: result.isEligible
              ? [mosGreen, const Color(0xFF3D5E3F)]
              : [Colors.blue[700]!, Colors.blue[600]!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: (result.isEligible ? mosGreen : Colors.blue)
                .withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                result.isEligible
                    ? Icons.check_circle
                    : Icons.info,
                color: Colors.white,
                size: 26,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      result.isEligible
                          ? 'Zakat is Obligatory'
                          : 'Below Nisab — No Zakat',
                      style: GoogleFonts.cormorantGaramond(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'Net Wealth: $sym ${formatter.format(result.netWealth)}',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.85),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (result.isEligible) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(
                  vertical: 12, horizontal: 16),
              decoration: BoxDecoration(
                color: gold.withOpacity(0.25),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: gold.withOpacity(0.5)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '$sym ${formatter.format(result.zakatAmount)}',
                    style: GoogleFonts.cormorantGaramond(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: gold,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Zakat Due',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ResultScreen(result: result),
                  ),
                );
              },
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.white, width: 1.5),
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'View Full Breakdown →',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _priceUnitTab({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding:
            const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? mosGreen : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : Colors.black87,
          ),
        ),
      ),
    );
  }

  Widget _priceChip(String label, Color color) {
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: color,
        ),
      ),
    );
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inDays < 1) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}

// ─── Manual price entry field that doesn't update while typing ────────────────
class _ManualPriceField extends StatefulWidget {
  final String label;
  final String currencySymbol;
  final double initialValue;
  final ValueChanged<double> onChanged;

  const _ManualPriceField({
    super.key,
    required this.label,
    required this.currencySymbol,
    required this.initialValue,
    required this.onChanged,
  });

  @override
  State<_ManualPriceField> createState() => _ManualPriceFieldState();
}

class _ManualPriceFieldState extends State<_ManualPriceField> {
  late TextEditingController _controller;
  bool _hasBeenEdited = false;

  static const Color mosGreen = Color(0xFF2C3E2D);

  @override
  void initState() {
    super.initState();
    final v = widget.initialValue;
    _controller = TextEditingController(
      text: v == 0 ? '' : _fmtValue(v),
    );
  }

  String _fmtValue(double v) {
    if (v == v.truncateToDouble()) {
      return v.toStringAsFixed(0);
    }
    return v.toStringAsFixed(2);
  }

  @override
  void didUpdateWidget(_ManualPriceField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_hasBeenEdited &&
        oldWidget.initialValue != widget.initialValue) {
      final v = widget.initialValue;
      _controller.text = v == 0 ? '' : _fmtValue(v);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool hasSymbol = widget.currencySymbol.isNotEmpty;
    return Focus(
      onFocusChange: (hasFocus) {
        if (!hasFocus) {
          setState(() => _hasBeenEdited = false);
        }
      },
      child: TextField(
        controller: _controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: widget.label,
          hintText: '0.00',
          prefixText: hasSymbol ? '${widget.currencySymbol} ' : null,
          prefixStyle: const TextStyle(
            color: mosGreen,
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
          labelStyle: TextStyle(color: Colors.grey[600], fontSize: 13),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.grey[300]!),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.grey[300]!),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: mosGreen, width: 2),
          ),
          filled: true,
          fillColor: Colors.grey[50],
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          isDense: true,
        ),
        onChanged: (text) {
          _hasBeenEdited = true;
          final value = double.tryParse(text) ?? 0.0;
          widget.onChanged(value);
        },
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
      ),
    );
  }
}
