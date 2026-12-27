import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/services/share_helper.dart';
import '../../../core/theme/salah_colors.dart';
import '../../../shared/widgets/luxury_components.dart';

/// Authentic Quranic & Sahih Hadith-backed Daily Wazifa, Azkar & Zikraza/WeMuslim-style tools.
class WazifaScreen extends StatefulWidget {
  const WazifaScreen({super.key});

  @override
  State<WazifaScreen> createState() => _WazifaScreenState();
}

class _WazifaScreenState extends State<WazifaScreen> {
  final Set<String> _fridayDone = {};
  final Map<String, int> _counts = {};

  static const _wazifas = [
    ('istighfar', 'Istighfar for Relief & Barakah', 'أَسْتَغْفِرُ ٱللَّهَ ٱلْعَظِيمَ وَأَتُوبُ إِلَيْهِ', 'Astaghfirullaha al-Azim wa atubu ilayh', 100, 'Seeking forgiveness opens ease & mercy (Quran 71:10–12).'),
    ('salawat', 'Durood / Salawat on Prophet ﷺ', 'ٱللَّٰهُمَّ صَلِّ عَلَىٰ مُحَمَّدٍ وَعَلَىٰ آلِ مُحَمَّدٍ', 'Allahumma salli ala Muhammad wa ala aali Muhammad', 100, 'Whoever sends one blessing, Allah sends ten upon him (Sahih Muslim 408).'),
    ('tasbih_fatimi', 'SubhanAllah (Post-Salah)', 'سُبْحَانَ ٱللَّهِ', 'SubhanAllah', 33, 'Part of Tasbih Fatimi (Sahih al-Bukhari 843).'),
    ('tahmid', 'Alhamdulillah (Post-Salah)', 'ٱلْحَمْدُ لِلَّهِ', 'Alhamdulillah', 33, 'Fills the scale of good deeds (Sahih Muslim 223).'),
    ('takbir', 'Allahu Akbar (Post-Salah)', 'ٱللَّٰهُ أَكْبَرُ', 'Allahu Akbar', 34, 'Completes the 100 post-Salah remembrance.'),
    ('tawheed', 'SubhanAllahi wa bihamdihi', 'سُبْحَانَ ٱللَّهِ وَبِحَمْدِهِ، سُبْحَانَ ٱللَّهِ ٱلْعَظِيمِ', 'SubhanAllahi wa bihamdihi, SubhanAllahi al-Azim', 100, 'Two phrases light on the tongue, heavy on the scale (Sahih al-Bukhari 6406).'),
    ('hawqala', 'La hawla wa la quwwata illa billah', 'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِٱللَّهِ', 'La hawla wa la quwwata illa billah', 33, 'A treasure from the treasures of Paradise (Sahih al-Bukhari 4205).'),
  ];

  static const _fridaySunnah = [
    'Perform Ghusl (ritual bath)',
    'Use Miswak & wear clean clothes / perfume (for men)',
    'Read Surah Al-Kahf (Chapter 18)',
    'Send abundant Salawat / Durood on Prophet ﷺ',
    'Go early to Jummah prayer',
    'Make heartfelt Dua during the last hour before Maghrib',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Authentic Wazifa & Sunnah')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: SalahColors.champagneGold.withValues(alpha: 0.14),
            child: const Padding(
              padding: EdgeInsets.all(12),
              child: Text(
                'All remembrances below come strictly from the Quran & Sahih Hadith — zero fabricated rituals or guaranteed worldly outcome claims.',
                style: TextStyle(fontSize: 12.5),
              ),
            ),
          ),
          const SizedBox(height: 14),
          const SectionHeader(title: 'Friday (Jummah) Checklist'),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: _fridaySunnah.map((item) => CheckboxListTile(
                    dense: true,
                    activeColor: SalahColors.royalEmerald,
                    value: _fridayDone.contains(item),
                    title: Text(item, style: const TextStyle(fontSize: 13.5)),
                    onChanged: (v) => setState(() => v == true ? _fridayDone.add(item) : _fridayDone.remove(item)),
                  )).toList(),
            ),
          ),
          const SizedBox(height: 16),
          const SectionHeader(title: 'Daily Authentic Wazifa Counters'),
          const SizedBox(height: 8),
          ..._wazifas.map((w) {
            final cur = _counts[w.$1] ?? 0;
            final done = cur >= w.$5;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(w.$2, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                      const SizedBox(height: 6),
                      ArabicText(w.$3, size: 22),
                      Text(w.$4, style: const TextStyle(fontStyle: FontStyle.italic, fontSize: 12.5)),
                      const SizedBox(height: 4),
                      Text(w.$6, style: Theme.of(context).textTheme.bodySmall),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          ElevatedButton.icon(
                            onPressed: () {
                              HapticFeedback.lightImpact();
                              setState(() => _counts[w.$1] = done ? 0 : cur + 1);
                            },
                            icon: Icon(done ? Icons.check_circle : Icons.touch_app_outlined, size: 18),
                            label: Text(done ? 'Completed ($cur/${w.$5})' : '$cur / ${w.$5}'),
                          ),
                          const Spacer(),
                          TextButton(onPressed: () => setState(() => _counts[w.$1] = 0), child: const Text('Reset')),
                          IconButton(
                            tooltip: 'Share Wazifa',
                            visualDensity: VisualDensity.compact,
                            icon: const Icon(Icons.share_outlined, size: 19, color: SalahColors.champagneGold),
                            onPressed: () => ShareHelper.shareText(
                              title: '${w.$2} (${w.$5}×)',
                              arabic: w.$3,
                              transliteration: w.$4,
                              body: w.$6,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
