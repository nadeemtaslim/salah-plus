import 'dart:convert';
import 'package:flutter/material.dart';
import '../../../core/services/local_db.dart';
import '../../../core/theme/salah_colors.dart';

class ZakatScreen extends StatefulWidget {
  const ZakatScreen({super.key});

  @override
  State<ZakatScreen> createState() => _ZakatScreenState();
}

class _ZakatScreenState extends State<ZakatScreen> {
  final _cash = TextEditingController();
  final _bank = TextEditingController();
  final _investments = TextEditingController();
  final _business = TextEditingController();
  final _receivables = TextEditingController();
  final _liabilities = TextEditingController();
  final _goldQty = TextEditingController();
  final _silverQty = TextEditingController();
  final _goldPrice = TextEditingController(text: '7800'); // user-editable INR/g
  final _silverPrice = TextEditingController(text: '92'); // user-editable INR/g

  String _currency = 'INR ₹';
  String _unit = 'grams'; // grams, tola, oz, kg
  String _nisabBasis = 'silver'; // silver (612.36g), gold (87.48g)
  int _goldPurityK = 24;

  double _val(TextEditingController c) => double.tryParse(c.text.trim()) ?? 0.0;

  double _toGrams(double qty) {
    switch (_unit) {
      case 'tola':
        return qty * 11.6638; // South Asian tola
      case 'oz':
        return qty * 31.1035;
      case 'kg':
        return qty * 1000.0;
      default:
        return qty;
    }
  }

  @override
  void dispose() {
    for (final c in [_cash, _bank, _investments, _business, _receivables, _liabilities, _goldQty, _silverQty, _goldPrice, _silverPrice]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final goldGrams = _toGrams(_val(_goldQty)) * (_goldPurityK / 24.0);
    final silverGrams = _toGrams(_val(_silverQty));
    final goldValue = goldGrams * _val(_goldPrice);
    final silverValue = silverGrams * _val(_silverPrice);
    final gross = _val(_cash) + _val(_bank) + _val(_investments) + _val(_business) + _val(_receivables) + goldValue + silverValue;
    final net = (gross - _val(_liabilities)).clamp(0.0, double.infinity);
    final nisab = _nisabBasis == 'gold' ? 87.48 * _val(_goldPrice) : 612.36 * _val(_silverPrice);
    final eligible = net >= nisab && nisab > 0;
    final due = eligible ? net * 0.025 : 0.0;

    return Scaffold(
      appBar: AppBar(title: const Text('Zakat Calculator (India INR)')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: const LinearGradient(colors: [SalahColors.deepEmerald, SalahColors.royalEmerald]),
              border: Border.all(color: SalahColors.champagneGold.withValues(alpha: 0.45)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(eligible ? 'ZAKAT DUE (2.5%)' : 'BELOW NISAB THRESHOLD',
                    style: const TextStyle(color: SalahColors.champagneGold, fontSize: 11.5, fontWeight: FontWeight.w700, letterSpacing: 1.2)),
                const SizedBox(height: 6),
                Text('$_currency ${due.toStringAsFixed(0)}',
                    style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Text('Net Eligible Wealth: $_currency ${net.toStringAsFixed(0)}  •  Nisab (${_nisabBasis.toUpperCase()}): $_currency ${nisab.toStringAsFixed(0)}',
                    style: const TextStyle(color: SalahColors.softGold, fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _currency,
                  decoration: const InputDecoration(labelText: 'Currency'),
                  items: const ['INR ₹', 'USD \$', 'GBP £', 'EUR €', 'SAR', 'AED', 'BDT ৳']
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (v) => setState(() => _currency = v ?? 'INR ₹'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _nisabBasis,
                  decoration: const InputDecoration(labelText: 'Nisab Standard'),
                  items: const [
                    DropdownMenuItem(value: 'silver', child: Text('Silver (612.36g)')),
                    DropdownMenuItem(value: 'gold', child: Text('Gold (87.48g)')),
                  ],
                  onChanged: (v) => setState(() => _nisabBasis = v ?? 'silver'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _unit,
                  decoration: const InputDecoration(labelText: 'Metal Unit'),
                  items: const [
                    DropdownMenuItem(value: 'grams', child: Text('Grams')),
                    DropdownMenuItem(value: 'tola', child: Text('Tola (11.66g)')),
                    DropdownMenuItem(value: 'oz', child: Text('Troy Oz')),
                    DropdownMenuItem(value: 'kg', child: Text('Kilogram')),
                  ],
                  onChanged: (v) => setState(() => _unit = v ?? 'grams'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: DropdownButtonFormField<int>(
                  value: _goldPurityK,
                  decoration: const InputDecoration(labelText: 'Gold Purity'),
                  items: const [24, 22, 21, 18]
                      .map((k) => DropdownMenuItem(value: k, child: Text('${k}K')))
                      .toList(),
                  onChanged: (v) => setState(() => _goldPurityK = v ?? 24),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text('Manual Metal Rates (per gram — verify current local rate)', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(child: _numField(_goldPrice, 'Gold / gram')),
              const SizedBox(width: 8),
              Expanded(child: _numField(_silverPrice, 'Silver / gram')),
            ],
          ),
          const SizedBox(height: 12),
          const Text('Assets & Liabilities', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
          const SizedBox(height: 6),
          _numField(_cash, 'Cash in hand'),
          _numField(_bank, 'Bank savings & balances'),
          _numField(_investments, 'Eligible investments / shares'),
          _numField(_business, 'Business inventory'),
          _numField(_receivables, 'Eligible receivables'),
          Row(
            children: [
              Expanded(child: _numField(_goldQty, 'Gold ($_unit)')),
              const SizedBox(width: 8),
              Expanded(child: _numField(_silverQty, 'Silver ($_unit)')),
            ],
          ),
          _numField(_liabilities, 'Deductible immediate liabilities'),
          const SizedBox(height: 10),
          ElevatedButton.icon(
            onPressed: () async {
              await LocalDb.instance.upsert('zakat_history', {
                'id': 'z_${DateTime.now().millisecondsSinceEpoch}',
                'year_label': '${DateTime.now().year}',
                'currency': _currency,
                'net_wealth': net,
                'nisab': nisab,
                'zakat_due': due,
                'breakdown_json': jsonEncode({
                  'gold_value': goldValue,
                  'silver_value': silverValue,
                  'cash': _val(_cash),
                  'bank': _val(_bank),
                  'liabilities': _val(_liabilities),
                }),
                'created_at': DateTime.now().millisecondsSinceEpoch,
              });
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Annual Zakat calculation saved privately on device.')),
                );
              }
            },
            icon: const Icon(Icons.save_outlined),
            label: const Text('Save Annual Zakat Record'),
          ),
          const SizedBox(height: 8),
          Text(
            'Disclaimer: Enter your current local gold/silver rate manually. Hawl (1 lunar year above Nisab) and scholarly differences (e.g., personal jewelry rulings) should be confirmed with a qualified scholar.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _numField(TextEditingController c, String label) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: TextField(
          controller: c,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(labelText: label),
        ),
      );
}
