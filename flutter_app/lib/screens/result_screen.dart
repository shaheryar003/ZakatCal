import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/zakat_result.dart';

class ResultScreen extends StatelessWidget {
  final ZakatResult result;

  const ResultScreen({super.key, required this.result});

  static const Color mosGreen = Color(0xFF2C3E2D);
  static const Color gold = Color(0xFFC9A84C);

  String _fmt(double value) {
    final formatter = NumberFormat('#,##0.00');
    return '${result.currencySymbol} ${formatter.format(value)}';
  }

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat('#,##0.00');

    return Scaffold(
      backgroundColor: const Color(0xFFFAF6EE),
      appBar: AppBar(
        backgroundColor: mosGreen,
        foregroundColor: Colors.white,
        title: Text(
          'Detailed Breakdown',
          style: GoogleFonts.cormorantGaramond(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Nisab Status Banner ────────────────────────────────────────
          _buildNisabBanner(),
          const SizedBox(height: 16),

          // ── Asset Breakdown ───────────────────────────────────────────
          _buildSectionTitle('Asset Breakdown'),
          Card(
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
            elevation: 2,
            child: Column(
              children: [
                ...result.breakdown
                    .where((item) => !item.isDeduction)
                    .map((item) => _buildBreakdownRow(item, formatter)),
                const Divider(height: 1, thickness: 1),
                _buildBreakdownRow(
                  result.breakdown.firstWhere((i) => i.isDeduction),
                  formatter,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ── Summary ───────────────────────────────────────────────────
          _buildSectionTitle('Summary'),
          Card(
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
            elevation: 2,
            child: Column(
              children: [
                _buildSummaryRow('Total Assets', result.totalAssets),
                _buildSummaryRow(
                    'Total Liabilities', -result.totalLiabilities,
                    isNegative: true),
                const Divider(height: 1, thickness: 1),
                _buildSummaryRow('Net Wealth', result.netWealth,
                    isBold: true),
                const Divider(height: 1, thickness: 1),
                _buildSummaryRow(
                    'Silver Nisab Threshold', result.silverNisabValue,
                    subtitle: '52.5 Tola × silver price'),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ── Zakat Due ─────────────────────────────────────────────────
          if (result.isEligible) _buildZakatDueCard(formatter),
          if (!result.isEligible) _buildNotEligibleCard(),
          const SizedBox(height: 16),

          // ── Nisab Details ─────────────────────────────────────────────
          _buildSectionTitle('Nisab Details'),
          Card(
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _nisabDetailRow(
                    'Silver Nisab',
                    '52.5 Tola = 612.36g',
                    '${result.currencySymbol} ${formatter.format(result.silverNisabValue)}',
                    Colors.blueGrey,
                  ),
                  const SizedBox(height: 10),
                  _nisabDetailRow(
                    'Gold Nisab',
                    '7.5 Tola = 87.48g',
                    '${result.currencySymbol} ${formatter.format(result.goldNisabValue)}',
                    gold,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Note: Zakat is calculated using the Silver Nisab (Hanafi/Pakistan standard), which is the lower threshold and benefits more people.',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                      fontStyle: FontStyle.italic,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // ── Quranic References ────────────────────────────────────────
          _buildSectionTitle('Quranic References'),
          _buildQuranCard(
            'Al-Baqarah 2:110',
            '"And establish prayer and give Zakah, and whatever good you put forward for yourselves — you will find it with Allah."',
          ),
          const SizedBox(height: 8),
          _buildQuranCard(
            'Al-Tawbah 9:103',
            '"Take from their wealth a charity by which you purify them and cause them increase."',
          ),
          const SizedBox(height: 8),
          _buildQuranCard(
            'Al-Baqarah 2:177',
            '"...and give wealth, in spite of love for it, to relatives, orphans, the needy, the traveler, those who ask for help, and for freeing slaves."',
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildNisabBanner() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: result.isEligible
              ? [const Color(0xFF2C3E2D), const Color(0xFF3D5E3F)]
              : [const Color(0xFF1565C0), const Color(0xFF1976D2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: (result.isEligible ? mosGreen : Colors.blue).withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              result.isEligible
                  ? Icons.check_circle_outline
                  : Icons.info_outline,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  result.isEligible
                      ? 'Zakat is Obligatory'
                      : 'Below Nisab Threshold',
                  style: GoogleFonts.cormorantGaramond(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  result.isEligible
                      ? 'Your net wealth exceeds the Silver Nisab'
                      : 'Your net wealth is below the Silver Nisab',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white.withOpacity(0.85),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBreakdownRow(BreakdownItem item, NumberFormat formatter) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Text(item.icon, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.category,
                  style: TextStyle(
                    fontWeight: item.isDeduction
                        ? FontWeight.w600
                        : FontWeight.normal,
                    color:
                        item.isDeduction ? Colors.red[700] : Colors.black87,
                  ),
                ),
                Text(
                  'Value: ${result.currencySymbol} ${formatter.format(item.value.abs())}',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          if (result.isEligible && !item.isDeduction && item.zakatDue > 0)
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Text('Zakat',
                    style:
                        TextStyle(fontSize: 11, color: Colors.grey)),
                Text(
                  '${result.currencySymbol} ${formatter.format(item.zakatDue)}',
                  style: const TextStyle(
                    color: mosGreen,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(
    String label,
    double value, {
    bool isBold = false,
    bool isNegative = false,
    String? subtitle,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontWeight:
                        isBold ? FontWeight.bold : FontWeight.normal,
                    fontSize: isBold ? 15 : 14,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                  ),
              ],
            ),
          ),
          Text(
            '${result.currencySymbol} ${NumberFormat('#,##0.00').format(value.abs())}',
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
              fontSize: isBold ? 15 : 14,
              color: isNegative
                  ? Colors.red[700]
                  : (isBold ? mosGreen : Colors.black87),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildZakatDueCard(NumberFormat formatter) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFC9A84C), Color(0xFFE8C97A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: gold.withOpacity(0.35),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            'Total Zakat Due',
            style: GoogleFonts.cormorantGaramond(
              fontSize: 16,
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${result.currencySymbol} ${formatter.format(result.zakatAmount)}',
            style: GoogleFonts.cormorantGaramond(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '2.5% of net wealth',
            style: TextStyle(
              fontSize: 13,
              color: Colors.white.withOpacity(0.85),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotEligibleCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.blue[200]!),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: Colors.blue[700], size: 28),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Zakat Not Obligatory',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[700],
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Your net wealth is below the Silver Nisab threshold. Zakat is not obligatory, but voluntary charity (Sadaqah) is always encouraged.',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.blue[900],
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 4),
      child: Text(
        title,
        style: GoogleFonts.cormorantGaramond(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: mosGreen,
        ),
      ),
    );
  }

  Widget _nisabDetailRow(
      String title, String weight, String value, Color color) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 40,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              Text(weight,
                  style:
                      TextStyle(fontSize: 12, color: Colors.grey[600])),
            ],
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildQuranCard(String reference, String text) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              reference,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: gold,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              text,
              style: GoogleFonts.cormorantGaramond(
                fontSize: 15,
                fontStyle: FontStyle.italic,
                color: Colors.black87,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
