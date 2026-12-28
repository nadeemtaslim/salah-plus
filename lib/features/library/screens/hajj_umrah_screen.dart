import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/salah_colors.dart';
import '../../../shared/widgets/luxury_components.dart';

class HajjUmrahScreen extends StatefulWidget {
  const HajjUmrahScreen({super.key});

  @override
  State<HajjUmrahScreen> createState() => _HajjUmrahScreenState();
}

class _HajjUmrahScreenState extends State<HajjUmrahScreen> {
  int _tawaf = 0;
  int _sai = 0;
  final Set<String> _checked = {};

  static const _checklist = [
    'Ihram garments (2 unstitched white sheets for men)',
    'Unscented soap & toiletries',
    'Passport, Visa & Hajj/Umrah permit copies',
    'Comfortable walking sandals / footwear bag',
    'Personal medications & prescription copy',
    'Small pocket Dua book / offline Salah Plus pack',
    'Hotel address & group meeting point card',
  ];

  static const _umrahSteps = [
    ('1. Miqat & Ihram', 'Enter state of Ihram before crossing Miqat, pray two rak\'at if appropriate, and recite Talbiyah.'),
    ('2. Tawaf (7 Rounds)', 'Begin at Hajar al-Aswad keeping the Kaaba on your left. Complete 7 circuits with remembrance & dua.'),
    ('3. Maqam Ibrahim & Zamzam', 'Pray 2 rak\'at behind Maqam Ibrahim (or anywhere in the Haram) and drink Zamzam water.'),
    ('4. Sa\'i (7 Laps)', 'Walk between As-Safa and Al-Marwah 7 times (Safa→Marwah is 1 lap; Marwah→Safa is 2nd).'),
    ('5. Halq or Taqsir', 'Men shave head (Halq) or trim hair evenly (Taqsir); women trim a fingertip length.'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: const Text('Hajj & Umrah Companion'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: SalahColors.deepEmerald,
            child: const Padding(
              padding: EdgeInsets.all(18),
              child: Column(
                children: [
                  Text('TALBIYAH', style: TextStyle(color: SalahColors.champagneGold, fontWeight: FontWeight.w700, fontSize: 12, letterSpacing: 1.5)),
                  SizedBox(height: 8),
                  ArabicText(
                    'لَبَّيْكَ ٱللَّٰهُمَّ لَبَّيْكَ، لَبَّيْكَ لَا شَرِيكَ لَكَ لَبَّيْكَ، إِنَّ ٱلْحَمْدَ وَٱلنِّعْمَةَ لَكَ وَٱلْمُلْكَ، لَا شَرِيكَ لَكَ',
                    size: 21,
                    color: Colors.white,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _counterCard('Tawaf Rounds', _tawaf, 7, () => setState(() { HapticFeedback.mediumImpact(); _tawaf = _tawaf >= 7 ? 0 : _tawaf + 1; }))),
              const SizedBox(width: 12),
              Expanded(child: _counterCard('Sa\'i Laps', _sai, 7, () => setState(() { HapticFeedback.mediumImpact(); _sai = _sai >= 7 ? 0 : _sai + 1; }))),
            ],
          ),
          const SizedBox(height: 18),
          SectionHeader(title: 'Step-by-Step Umrah Guide'),
          const SizedBox(height: 8),
          ..._umrahSteps.map((s) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Card(
                  child: ListTile(
                    leading: const Icon(Icons.mosque_outlined, color: SalahColors.champagneGold),
                    title: Text(s.$1, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(s.$2),
                  ),
                ),
              )),
          const SizedBox(height: 14),
          SectionHeader(title: 'Packing & Indian Pilgrim Checklist'),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: _checklist.map((item) => CheckboxListTile(
                    value: _checked.contains(item),
                    title: Text(item, style: const TextStyle(fontSize: 13.5)),
                    onChanged: (v) => setState(() => v == true ? _checked.add(item) : _checked.remove(item)),
                  )).toList(),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Note for Indian pilgrims: Check verified official announcements from the Haj Committee of India (hajcommittee.gov.in) and Saudi Ministry of Hajj & Umrah (nusuk.sa).',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _counterCard(String title, int val, int max, VoidCallback onTap) => InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Text('$val / $max', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: SalahColors.champagneGold)),
                Text(val >= max ? 'Completed ✓ (tap reset)' : 'Tap to count', style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ),
      );
}
