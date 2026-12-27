import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/services/local_db.dart';
import '../../../core/theme/salah_colors.dart';
import '../../../shared/widgets/luxury_components.dart';

/// Redesigned Easy & Helpful Zakat + Zakat al-Fitr (Fitrah) Calculator for India (INR ₹).
class ZakatScreen extends StatefulWidget {
  const ZakatScreen({super.key});

  @override
  State<ZakatScreen> createState() => _ZakatScreenState();
}

class _ZakatScreenState extends State<ZakatScreen> {
  final _cash = TextEditingController();
  final _goldQty = TextEditingController();
  final _silverQty = TextEditingController();
  final _invest = TextEditingController();
  final _debt = TextEditingController();
  final _goldPrice = TextEditingController(text: '7800');
  final _silverPrice = TextEditingController(text: '92');
  final _fitrahRate = TextEditingController(text: '100');
  int _familyMembers = 4;

  String _unit = 'tola'; // tola, grams
  String _nisabBasis = 'silver';
  int _purity = 22;

  double _v(TextEditingController c) => double.tryParse(c.text.trim()) ?? 0;

  @override
  void dispose() {
    for (final c in [_cash, _goldQty, _silverQty, _invest, _debt, _goldPrice, _silverPrice, _fitrahRate]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gFactor = _unit == 'tola' ? 11.6638 : 1.0;
    final goldVal = _v(_goldQty) * gFactor * (_purity / 24.0) * _v(_goldPrice);
    final silverVal = _v(_silverQty) * gFactor * _v(_silverPrice);
    final totalAssets = _v(_cash) + _v(_invest) + goldVal + silverVal;
    final net = (totalAssets - _v(_debt)).clamp(0.0, double.infinity);
    final nisab = _nisabBasis == 'gold' ? 87.48 * _v(_goldPrice) : 612.36 * _v(_silverPrice);
    final eligible = net >= nisab && nisab > 0;
    final zakatDue = eligible ? net * 0.025 : 0.0;
    final fitrahTotal = _familyMembers * _v(_fitrahRate);

    return Scaffold(
      appBar: AppBar(title: const Text('Easy Zakat & Fitrah (India ₹)')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Big Instant Result Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(colors: [SalahColors.deepEmerald, SalahColors.royalEmerald]),
              border: Border.all(color: SalahColors.champagneGold, width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  eligible ? 'YOUR ANNUAL ZAKAT DUE (2.5%)' : 'NOT ELIGIBLE YET (BELOW NISAB)',
                  style: const TextStyle(color: SalahColors.champagneGold, fontSize: 11.5, fontWeight: FontWeight.w800, letterSpacing: 1.1),
                ),
                const SizedBox(height: 4),
                Text('₹ ${zakatDue.toStringAsFixed(0)}', style: const TextStyle(color: Colors.white, fontSize: 38, fontWeight: FontWeight.w900)),
                const Divider(color: Colors.white24, height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Net Wealth: ₹${net.toStringAsFixed(0)}', style: const TextStyle(color: Colors.white70, fontSize: 12.5)),
                    Text('Nisab: ₹${nisab.toStringAsFixed(0)}', style: const TextStyle(color: SalahColors.softGold, fontSize: 12.5, fontWeight: FontWeight.w700)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Step 1: Cash & Bank
          const SectionHeader(title: 'Step 1 — Cash, Bank & Investments'),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  _field(_cash, 'Cash + Bank Savings (₹)', Icons.account_balance_wallet_outlined),
                  _field(_invest, 'Shares, Mutual Funds & Business Stock (₹)', Icons.trending_up_outlined),
                  _field(_debt, 'Loans / Bills Due Right Now (Subtract ₹)', Icons.remove_circle_outline),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Step 2: Gold & Silver with Easy Quick Presets!
          const SectionHeader(title: 'Step 2 — Gold & Silver'),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: SegmentedButton<String>(
                          segments: const [
                            ButtonSegment(value: 'tola', label: Text('Tola')),
                            ButtonSegment(value: 'grams', label: Text('Grams')),
                          ],
                          selected: {_unit},
                          onSelectionChanged: (v) => setState(() => _unit = v.first),
                        ),
                      ),
                      const SizedBox(width: 10),
                      DropdownButton<int>(
                        value: _purity,
                        items: const [24, 22, 18].map((k) => DropdownMenuItem(value: k, child: Text('${k}K Gold'))).toList(),
                        onChanged: (v) => setState(() => _purity = v ?? 22),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    children: ['1', '5', '10', '20'].map((n) => ActionChip(
                          label: Text('$n $_unit gold', style: const TextStyle(fontSize: 11)),
                          onPressed: () => setState(() => _goldQty.text = n),
                        )).toList(),
                  ),
                  const SizedBox(height: 8),
                  _field(_goldQty, 'Gold Quantity ($_unit)', Icons.diamond_outlined),
                  _field(_silverQty, 'Silver Quantity ($_unit)', Icons.circle_outlined),
                  Row(
                    children: [
                      Expanded(child: _field(_goldPrice, '24K Gold ₹/g', Icons.currency_rupee)),
                      const SizedBox(width: 8),
                      Expanded(child: _field(_silverPrice, 'Silver ₹/g', Icons.currency_rupee)),
                    ],
                  ),
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'silver', label: Text('Silver Nisab (612g)')),
                      ButtonSegment(value: 'gold', label: Text('Gold Nisab (87.5g)')),
                    ],
                    selected: {_nisabBasis},
                    onSelectionChanged: (v) => setState(() => _nisabBasis = v.first),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Step 3: Zakat al-Fitr (Fitrah) Family Calculator
          const SectionHeader(title: 'Step 3 — Zakat al-Fitr (Eid Fitrah)'),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Expanded(child: Text('Family Members', style: TextStyle(fontWeight: FontWeight.w700))),
                      IconButton(icon: const Icon(Icons.remove_circle_outline), onPressed: () => setState(() => _familyMembers = (_familyMembers - 1).clamp(1, 50))),
                      Text('$_familyMembers', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                      IconButton(icon: const Icon(Icons.add_circle_outline), onPressed: () => setState(() => _familyMembers++)),
                    ],
                  ),
                  _field(_fitrahRate, 'Rate per person (₹ — check local masjid)', Icons.volunteer_activism_outlined),
                  Text('Total Family Fitrah Due: ₹ ${fitrahTotal.toStringAsFixed(0)}',
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: SalahColors.champagneGold)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () async {
                    await LocalDb.instance.upsert('zakat_history', {
                      'id': 'z_${DateTime.now().millisecondsSinceEpoch}',
                      'year_label': '${DateTime.now().year}',
                      'currency': 'INR',
                      'net_wealth': net,
                      'nisab': nisab,
                      'zakat_due': zakatDue,
                      'breakdown_json': jsonEncode({'gold': goldVal, 'silver': silverVal, 'fitrah': fitrahTotal}),
                      'created_at': DateTime.now().millisecondsSinceEpoch,
                    });
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved Zakat calculation privately!')));
                    }
                  },
                  icon: const Icon(Icons.save_outlined),
                  label: const Text('Save'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => Share.share(
                    'SALAH PLUS Zakat Summary\nTotal Assets: ₹${totalAssets.toStringAsFixed(0)}\nDebts: ₹${_v(_debt).toStringAsFixed(0)}\nNet Wealth: ₹${net.toStringAsFixed(0)}\nNisab (${_nisabBasis.toUpperCase()}): ₹${nisab.toStringAsFixed(0)}\nZakat Due (2.5%): ₹${zakatDue.toStringAsFixed(0)}\nFamily Fitrah ($_familyMembers × ₹${_v(_fitrahRate).toStringAsFixed(0)}): ₹${fitrahTotal.toStringAsFixed(0)}',
                  ),
                  icon: const Icon(Icons.share_outlined),
                  label: const Text('Share Receipt'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(14),
              child: Text(
                'Who receives Zakat? (Quran 9:60 — 8 Categories):\n'
                '1. The poor (Fuqara)   2. The needy (Masakin)\n'
                '3. Zakat administrators   4. Reconciling hearts\n'
                '5. Freeing captives   6. Those in debt\n'
                '7. In the cause of Allah   8. Stranded travelers\n\n'
                'Tip: Your primary home, daily clothes, car, and tools of trade are EXEMPT from Zakat.',
                style: TextStyle(fontSize: 12.5, height: 1.55),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _field(TextEditingController c, String label, IconData icon) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: TextField(
          controller: c,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon, size: 19)),
        ),
      );
}
