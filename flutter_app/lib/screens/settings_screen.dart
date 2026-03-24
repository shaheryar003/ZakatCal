import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../constants/currencies.dart';
import '../models/currency.dart';
import '../providers/app_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const Color mosGreen = Color(0xFF2C3E2D);
  static const Color gold = Color(0xFFC9A84C);

  String _searchQuery = '';
  Currency? _selectedCurrency;

  @override
  void initState() {
    super.initState();
    _selectedCurrency = context.read<AppProvider>().selectedCurrency;
  }

  List<Currency> get _filteredCurrencies {
    final query = _searchQuery.toLowerCase();
    if (query.isEmpty) return kAllCurrencies;
    return kAllCurrencies.where((c) {
      return c.code.toLowerCase().contains(query) ||
          c.name.toLowerCase().contains(query) ||
          c.country.toLowerCase().contains(query);
    }).toList();
  }

  void _save() {
    final provider = context.read<AppProvider>();
    if (_selectedCurrency != null) {
      provider.setSelectedCurrency(_selectedCurrency!);
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Settings saved successfully'),
        backgroundColor: mosGreen,
        behavior: SnackBarBehavior.floating,
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF6EE),
      appBar: AppBar(
        backgroundColor: mosGreen,
        foregroundColor: Colors.white,
        title: Text(
          'Settings',
          style: GoogleFonts.cormorantGaramond(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        elevation: 0,
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text(
              'Save',
              style: TextStyle(
                color: gold,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Currency Selection ──────────────────────────────────────
          _buildSectionHeader(Icons.currency_exchange, 'Currency'),
          Card(
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Search currencies...',
                      prefixIcon: const Icon(Icons.search, color: mosGreen),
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
                        borderSide:
                            const BorderSide(color: mosGreen, width: 2),
                      ),
                      filled: true,
                      fillColor: Colors.grey[50],
                      contentPadding:
                          const EdgeInsets.symmetric(vertical: 12),
                      isDense: true,
                    ),
                    onChanged: (v) => setState(() => _searchQuery = v),
                  ),
                ),
                SizedBox(
                  height: 300,
                  child: ListView.builder(
                    itemCount: _filteredCurrencies.length,
                    itemBuilder: (context, index) {
                      final currency = _filteredCurrencies[index];
                      final isSelected = _selectedCurrency?.code == currency.code;
                      return ListTile(
                        dense: true,
                        leading: Text(
                          currency.flag,
                          style: const TextStyle(fontSize: 22),
                        ),
                        title: Text(
                          '${currency.code} — ${currency.name}',
                          style: TextStyle(
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: isSelected ? mosGreen : Colors.black87,
                          ),
                        ),
                        subtitle: Text(
                          currency.country,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                        trailing: isSelected
                            ? const Icon(Icons.check_circle, color: mosGreen)
                            : null,
                        onTap: () {
                          setState(() => _selectedCurrency = currency);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // ── Live Prices Info ─────────────────────────────────────────
          _buildSectionHeader(Icons.schedule, 'Live Prices'),
          Card(
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Consumer<AppProvider>(
                builder: (context, provider, _) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // "How it works" banner
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0F7EE),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                              color: mosGreen.withOpacity(0.3)),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('🕗',
                                style: TextStyle(fontSize: 18)),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Auto-updated every day at 8:00 AM UTC',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: mosGreen,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Gold & silver prices are fetched from goldapi.io by a background server job and stored centrally. Every time you open the app, the latest prices load automatically — no API key or setup needed.',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[700],
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (provider.pricesDateDisplay.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Icon(Icons.check_circle_outline,
                                color: mosGreen, size: 16),
                            const SizedBox(width: 6),
                            Text(
                              'Last price update: ${provider.pricesDateDisplay} · ${provider.pricesTimeDisplay}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[700],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 20),

          // ── Weight Unit ──────────────────────────────────────────────
          _buildSectionHeader(Icons.balance, 'Default Weight Unit'),
          Card(
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Consumer<AppProvider>(
                builder: (context, provider, _) {
                  return Row(
                    children: [
                      Expanded(
                        child: _unitButton(
                          label: 'Tola',
                          subtitle: '11.664g',
                          selected:
                              provider.goldHoldingUnit == HoldingUnit.tola,
                          onTap: () {
                            provider.setGoldHoldingUnit(HoldingUnit.tola);
                            provider
                                .setSilverHoldingUnit(HoldingUnit.tola);
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _unitButton(
                          label: 'Gram',
                          subtitle: '1g',
                          selected:
                              provider.goldHoldingUnit == HoldingUnit.gram,
                          onTap: () {
                            provider.setGoldHoldingUnit(HoldingUnit.gram);
                            provider
                                .setSilverHoldingUnit(HoldingUnit.gram);
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 30),

          // ── Save Button ──────────────────────────────────────────────
          ElevatedButton(
            onPressed: _save,
            style: ElevatedButton.styleFrom(
              backgroundColor: mosGreen,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 2,
            ),
            child: Text(
              'Save Settings',
              style: GoogleFonts.cormorantGaramond(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(IconData icon, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 4),
      child: Row(
        children: [
          Icon(icon, color: mosGreen, size: 18),
          const SizedBox(width: 8),
          Text(
            title,
            style: GoogleFonts.cormorantGaramond(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: mosGreen,
            ),
          ),
        ],
      ),
    );
  }

  Widget _unitButton({
    required String label,
    required String subtitle,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? mosGreen : Colors.grey[100],
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? mosGreen : Colors.grey[300]!,
          ),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: selected ? Colors.white : Colors.black87,
              ),
            ),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                color:
                    selected ? Colors.white70 : Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
