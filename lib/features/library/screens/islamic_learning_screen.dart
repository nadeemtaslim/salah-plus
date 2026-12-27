import 'package:flutter/material.dart';
import '../../../core/theme/salah_colors.dart';

class IslamicLearningScreen extends StatefulWidget {
  const IslamicLearningScreen({super.key});

  @override
  State<IslamicLearningScreen> createState() => _IslamicLearningScreenState();
}

class _IslamicLearningScreenState extends State<IslamicLearningScreen> {
  bool _kidsMode = false;

  static const _rakahChart = [
    ('Fajr', '2 Sunnah Mu\'akkadah', '2 Fard', '—', '—'),
    ('Dhuhr', '4 Sunnah Mu\'akkadah', '4 Fard', '2 Sunnah', '2 Nafl (opt)'),
    ('Asr', '4 Sunnah Ghayr M. (opt)', '4 Fard', '—', '—'),
    ('Maghrib', '—', '3 Fard', '2 Sunnah', '2 Nafl (opt)'),
    ('Isha', '4 Sunnah Ghayr M. (opt)', '4 Fard', '2 Sunnah + 3 Witr', '2 Nafl (opt)'),
    ('Jummah', '4 Sunnah', '2 Fard (Congreg.)', '4 Sunnah', '2 Nafl (opt)'),
  ];

  static const _pillars = [
    ('1. Shahadah', 'Testimony of faith: La ilaha illallah, Muhammadur Rasulullah.'),
    ('2. Salah', 'Five daily obligatory prayers connecting the servant directly to Allah.'),
    ('3. Zakat', 'Obligatory annual charity (2.5%) for those holding wealth above Nisab for a lunar year.'),
    ('4. Sawm', 'Fasting from dawn (Fajr) to sunset (Maghrib) during the blessed month of Ramadan.'),
    ('5. Hajj', 'Pilgrimage to Makkah once in a lifetime for those physically and financially able.'),
  ];

  static const _iman = [
    '1. Belief in Allah (Tawhid)',
    '2. Belief in His Angels',
    '3. Belief in His Revealed Books',
    '4. Belief in His Prophets & Messengers',
    '5. Belief in the Day of Judgment',
    '6. Belief in Divine Decree (Qadar)',
  ];

  static const _wuduSteps = [
    '1. Intention (Niyyah) in the heart & say Bismillah.',
    '2. Wash both hands up to the wrists (3×).',
    '3. Rinse mouth thoroughly (3×).',
    '4. Cleanse nostrils with water (3×).',
    '5. Wash the entire face from hairline to chin, ear to ear (3×).',
    '6. Wash right arm then left arm up to and including elbows (3×).',
    '7. Wipe the head (Masah) and clean ears (1×).',
    '8. Wash right foot then left foot up to and including ankles (3×).',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_kidsMode ? "Children's Islamic Corner" : 'Salah Learning Academy'),
        actions: [
          FilterChip(
            label: Text(_kidsMode ? 'Kids ON' : 'Kids Mode', style: const TextStyle(fontSize: 11)),
            selected: _kidsMode,
            onSelected: (v) => setState(() => _kidsMode = v),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: SalahColors.deepEmerald,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                _kidsMode
                    ? 'Assalamu Alaikum, young learner! Zero ads, gentle font size, simple stories & manners — NO visual depictions of Prophets.'
                    : 'Beginner-to-advanced authentic Salah, Wudu, Five Pillars, Six Articles of Faith, and Rak\'ah reference. Consult qualified scholars for detailed madhhab rulings.',
                style: const TextStyle(color: Colors.white, fontSize: 13.5),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text('Five Pillars of Islam', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(height: 8),
          ..._pillars.map((p) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Card(
                  child: ListTile(
                    leading: const Icon(Icons.star_outline, color: SalahColors.champagneGold),
                    title: Text(p.$1, style: TextStyle(fontWeight: FontWeight.w700, fontSize: _kidsMode ? 17 : 15)),
                    subtitle: Text(p.$2, style: TextStyle(fontSize: _kidsMode ? 15 : 13)),
                  ),
                ),
              )),
          const SizedBox(height: 14),
          const Text('Six Articles of Iman', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: _iman.map((x) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(x, style: TextStyle(fontSize: _kidsMode ? 16 : 14, fontWeight: FontWeight.w500)),
                    )).toList(),
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Text('Step-by-Step Wudu Guide', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: _wuduSteps.map((x) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(x, style: TextStyle(fontSize: _kidsMode ? 15.5 : 13.5)),
                    )).toList(),
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Text("Daily Rak'ah Reference Chart (Hanafi Note)", style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(height: 8),
          Card(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: const [
                  DataColumn(label: Text('Prayer')),
                  DataColumn(label: Text('Before')),
                  DataColumn(label: Text('Fard')),
                  DataColumn(label: Text('After')),
                  DataColumn(label: Text('Nafl')),
                ],
                rows: _rakahChart
                    .map((r) => DataRow(cells: [
                          DataCell(Text(r.$1, style: const TextStyle(fontWeight: FontWeight.w700))),
                          DataCell(Text(r.$2)),
                          DataCell(Text(r.$3, style: const TextStyle(fontWeight: FontWeight.w700))),
                          DataCell(Text(r.$4)),
                          DataCell(Text(r.$5)),
                        ]))
                    .toList(),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Note on Jurisprudential Differences: Shafi, Maliki, and Hanbali schools differ in details such as Witr classification, raising hands (Rafa al-Yadayn), and Qunoot. Follow the qualified scholars of your tradition.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
