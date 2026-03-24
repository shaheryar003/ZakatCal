class ZakatResult {
  final double goldValueInCurrency;
  final double silverValueInCurrency;
  final double cashAndSavings;
  final double investments;
  final double receivables;
  final double totalAssets;
  final double totalLiabilities;
  final double netWealth;
  final double silverNisabValue;
  final double goldNisabValue;
  final bool isEligible;
  final double zakatAmount;
  final double goldGrams;
  final double silverGrams;
  final String currencySymbol;
  final String currencyCode;

  const ZakatResult({
    required this.goldValueInCurrency,
    required this.silverValueInCurrency,
    required this.cashAndSavings,
    required this.investments,
    required this.receivables,
    required this.totalAssets,
    required this.totalLiabilities,
    required this.netWealth,
    required this.silverNisabValue,
    required this.goldNisabValue,
    required this.isEligible,
    required this.zakatAmount,
    required this.goldGrams,
    required this.silverGrams,
    required this.currencySymbol,
    required this.currencyCode,
  });

  List<BreakdownItem> get breakdown => [
        BreakdownItem(
          category: 'Gold Holdings',
          value: goldValueInCurrency,
          zakatDue: isEligible ? goldValueInCurrency * 0.025 : 0,
          icon: '🥇',
        ),
        BreakdownItem(
          category: 'Silver Holdings',
          value: silverValueInCurrency,
          zakatDue: isEligible ? silverValueInCurrency * 0.025 : 0,
          icon: '🥈',
        ),
        BreakdownItem(
          category: 'Cash & Savings',
          value: cashAndSavings,
          zakatDue: isEligible ? cashAndSavings * 0.025 : 0,
          icon: '💵',
        ),
        BreakdownItem(
          category: 'Investments',
          value: investments,
          zakatDue: isEligible ? investments * 0.025 : 0,
          icon: '📈',
        ),
        BreakdownItem(
          category: 'Receivables',
          value: receivables,
          zakatDue: isEligible ? receivables * 0.025 : 0,
          icon: '🤝',
        ),
        BreakdownItem(
          category: 'Liabilities (Deducted)',
          value: -totalLiabilities,
          zakatDue: 0,
          icon: '📉',
          isDeduction: true,
        ),
      ];
}

class BreakdownItem {
  final String category;
  final double value;
  final double zakatDue;
  final String icon;
  final bool isDeduction;

  const BreakdownItem({
    required this.category,
    required this.value,
    required this.zakatDue,
    required this.icon,
    this.isDeduction = false,
  });
}
